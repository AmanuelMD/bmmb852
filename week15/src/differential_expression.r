library(edgeR)
library(ggplot2)

dir.create("results", showWarnings = FALSE)

# Load data
samples <- read.csv("data/design.csv")
counts <- read.csv("data/count-matrix.csv",
                   check.names = FALSE)

# Prepare count matrix
mat <- as.matrix(counts[, samples$sample])
rownames(mat) <- counts$id

# Set control as the reference group
samples$group <- factor(samples$group,
                        levels = c("Ctrl", "Dex"))
samples$celltype <- factor(samples$celltype)

# Paired experimental design
design <- model.matrix(~ celltype + group,
                       data = samples)

# Create edgeR object
y <- DGEList(
    counts = mat,
    genes = counts[, c("id", "name")]
)

# Filter low-expression genes
keep <- filterByExpr(y, design = design)
y <- y[keep, , keep.lib.sizes = FALSE]

# TMM normalization
y <- normLibSizes(y)

# Estimate dispersion and fit model
y <- estimateDisp(y, design)
fit <- glmQLFit(y, design, robust = TRUE)

# Compare dexamethasone versus control
test <- glmQLFTest(fit, coef = "groupDex")

# Extract results
res <- topTags(test, n = Inf)$table

# Remove Ensembl version suffix
res$ensembl <- sub("\\..*$", "", res$id)

# Classify differential expression
res$status <- "Not significant"

res$status[res$FDR < 0.05 &
           res$logFC >= 1] <- "Upregulated"

res$status[res$FDR < 0.05 &
           res$logFC <= -1] <- "Downregulated"

# Save results
write.csv(res,
          "results/differential_expression.csv",
          row.names = FALSE)

deg <- res[res$status != "Not significant", ]

write.csv(deg,
          "results/significant_genes.csv",
          row.names = FALSE)

# Print summary
cat("\nOriginal genes:", nrow(counts), "\n")
cat("Retained genes:", nrow(y), "\n")
cat("Significant DEGs:", nrow(deg), "\n")

print(table(res$status))

cat("\nTop 10 differentially expressed genes:\n")
print(head(res, 10))

cat("\nCRISPLD2 results:\n")
print(res[res$name == "CRISPLD2", ])

# Volcano plot
p <- ggplot(res, aes(
    x = logFC,
    y = -log10(pmax(FDR, .Machine$double.xmin)),
    color = status
)) +
    geom_point(alpha = 0.6, size = 1.3) +
    geom_vline(xintercept = c(-1, 1),
               linetype = "dashed") +
    geom_hline(yintercept = -log10(0.05),
               linetype = "dashed") +
    scale_color_manual(values = c(
        "Downregulated" = "#0057B8",
        "Not significant" = "grey75",
        "Upregulated" = "#B2182B"
    )) +
    labs(
        title = "Dexamethasone vs Control",
        x = "Log2 fold change",
        y = "-Log10 FDR",
        color = NULL
    ) +
    theme_classic(base_size = 13) +
    theme(legend.position = "bottom")

ggsave("results/volcano.png", p,
       width = 8, height = 6, dpi = 300)

library(edgeR)
library(ggplot2)
library(ggrepel)

# Load data
design <- read.csv("data/design.csv")
counts <- read.csv("data/count-matrix.csv")

# Match count matrix to sample design
mat <- as.matrix(counts[, design$sample])
rownames(mat) <- counts$id

# Filter and normalize
y <- DGEList(counts = mat, group = design$group)
keep <- filterByExpr(y)
y <- y[keep, , keep.lib.sizes = FALSE]
y <- normLibSizes(y, method = "TMM")

# Log2 CPM transformation
expr <- cpm(y, log = TRUE, prior.count = 2)

# Group colors
colors <- c(NT = "#005B8E", NaP = "#AA4B00")

# PCA plotting function
plot_pca <- function(x, label, filename) {

    pca <- prcomp(t(x), center = TRUE, scale. = FALSE)
    variance <- 100 * pca$sdev^2 / sum(pca$sdev^2)

    scores <- data.frame(
        sample = design$sample,
        group = design$group,
        PC1 = pca$x[, 1],
        PC2 = pca$x[, 2]
    )

    p <- ggplot(scores, aes(PC1, PC2, color = group)) +
        geom_point(size = 4) +
        geom_text_repel(aes(label = sample),
                  size = 3.5, seed = 42,
                  box.padding = 0.5,
                  max.overlaps = Inf,
                  show.legend = FALSE) +
        scale_color_manual(values = colors) +
        scale_x_continuous(expand = expansion(mult = 0.15)) +
        scale_y_continuous(expand = expansion(mult = 0.15)) +
        labs(
            title = label,
            subtitle = paste(nrow(x), "genes | TMM-normalized log2 CPM"),
            x = sprintf("PC1 (%.1f%%)", variance[1]),
            y = sprintf("PC2 (%.1f%%)", variance[2]),
            color = "Group"
        ) +
        theme_classic(base_size = 13) +
        theme(legend.position = "bottom")

    ggsave(filename, p, width = 7, height = 5, dpi = 300)

    cat("\n", label, "\n")
    print(round(variance, 2))
    print(scores)

    write.csv(scores, sub("\\.png$", "_scores.csv", filename),
              row.names = FALSE)
}

dir.create("results", showWarnings = FALSE)

# PCA using all retained genes
plot_pca(expr, "PCA: All retained genes",
         "results/pca_all.png")

# PCA using the 500 most variable genes
gene_var <- apply(expr, 1, var)
top <- head(order(gene_var, decreasing = TRUE), 500)

plot_pca(expr[top, ], "PCA: Top 500 variable genes",
         "results/pca_top500.png")

cat("\nOriginal genes:", nrow(mat), "\n")
cat("Retained genes:", nrow(expr), "\n")

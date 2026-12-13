library(edgeR)
library(pheatmap)

# Load data
design <- read.csv("data/design.csv")
counts <- read.csv("data/count-matrix.csv")

# Prepare count matrix
mat <- as.matrix(counts[, design$sample])
rownames(mat) <- counts$id

# Filter and normalize
y <- DGEList(counts = mat, group = design$group)
keep <- filterByExpr(y)
y <- y[keep, , keep.lib.sizes = FALSE]
y <- normLibSizes(y, method = "TMM")

# Log2 CPM transformation
expr <- cpm(y, log = TRUE, prior.count = 2)

# Sample annotations
annotation <- data.frame(Group = design$group)
rownames(annotation) <- design$sample

colors <- list(
    Group = c(NT = "#005B8E", NaP = "#AA4B00")
)

# Select top 50 variable genes
gene_var <- apply(expr, 1, var)
top <- head(order(gene_var, decreasing = TRUE), 50)
selected <- expr[top, ]

# Assign readable gene names
gene_names <- counts$name[
    match(rownames(selected), counts$id)
]

missing <- is.na(gene_names) | gene_names == ""
gene_names[missing] <- rownames(selected)[missing]
rownames(selected) <- make.unique(gene_names)

# Row-wise Z-score transformation
z <- t(scale(t(selected)))

# Gene expression heatmap
pheatmap(
    z,
    annotation_col = annotation,
    annotation_colors = colors,
    color = colorRampPalette(
        c("#2166AC", "white", "#B2182B")
    )(100),
    breaks = seq(-2, 2, length.out = 101),
    clustering_distance_rows = "euclidean",
    clustering_distance_cols = "euclidean",
    clustering_method = "complete",
    border_color = NA,
    fontsize_row = 8,
    angle_col = 0,
    main = "Top 50 variable genes (row Z-scores)",
    filename = "results/heatmap_top50.png",
    width = 7,
    height = 10
)

# Sample correlation across all retained genes
cor_mat <- cor(expr, method = "pearson")

pheatmap(
    cor_mat,
    annotation_col = annotation,
    annotation_row = annotation,
    annotation_colors = colors,
    display_numbers = TRUE,
    number_format = "%.3f",
    number_color = "black",
    fontsize_number = 11,
    color = colorRampPalette(
        c("white", "#90CAF9")
    )(100),
    clustering_distance_rows = as.dist(1 - cor_mat),
    clustering_distance_cols = as.dist(1 - cor_mat),
    clustering_method = "complete",
    angle_col = 0,
    main = "Sample-to-sample Pearson correlation",
    filename = "results/sample_correlation.png",
    width = 7,
    height = 6
)

write.csv(cor_mat, "results/sample_correlation.csv")

cat("\nSample correlation matrix:\n")
print(round(cor_mat, 4))

# Quantify replicate consistency
pairs <- upper.tri(cor_mat)
same_group <- outer(design$group, design$group, "==")

cat("\nMean within-group correlation:",
    mean(cor_mat[pairs & same_group]), "\n")

cat("Mean between-group correlation:",
    mean(cor_mat[pairs & !same_group]), "\n")

cat("\nHeatmaps generated successfully.\n")

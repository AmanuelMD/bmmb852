library(org.Hs.eg.db)
library(AnnotationDbi)

res <- read.csv("results/differential_expression.csv")

# Map Ensembl IDs to Entrez IDs
mapping <- AnnotationDbi::select(
    org.Hs.eg.db,
    keys = unique(res$ensembl),
    columns = "ENTREZID",
    keytype = "ENSEMBL"
)

# Remove unmapped identifiers
mapping <- mapping[!is.na(mapping$ENTREZID), ]
mapping <- unique(mapping)

# Combine differential expression and annotation
mapped <- merge(
    res,
    mapping,
    by.x = "ensembl",
    by.y = "ENSEMBL"
)

# Save annotated results
write.csv(
    mapped,
    "results/annotated_genes.csv",
    row.names = FALSE
)

cat("\nTested Ensembl genes:",
    length(unique(res$ensembl)), "\n")

cat("Mapped Ensembl genes:",
    length(unique(mapped$ensembl)), "\n")

cat("Unique background Entrez genes:",
    length(unique(mapped$ENTREZID)), "\n")

cat("Mapped upregulated Entrez genes:",
    length(unique(mapped$ENTREZID[
        mapped$status == "Upregulated"
    ])), "\n")

cat("Mapped downregulated Entrez genes:",
    length(unique(mapped$ENTREZID[
        mapped$status == "Downregulated"
    ])), "\n")

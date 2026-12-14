library(limma)

genes <- read.csv("results/annotated_genes.csv")

# Define background and directional gene lists
background <- unique(as.character(genes$ENTREZID))

up <- unique(as.character(
    genes$ENTREZID[genes$status == "Upregulated"]
))

down <- unique(as.character(
    genes$ENTREZID[genes$status == "Downregulated"]
))

# Remove ambiguous directional assignments
ambiguous <- intersect(up, down)
up <- setdiff(up, ambiguous)
down <- setdiff(down, ambiguous)

# KEGG pathway enrichment
kegg <- kegga(
    list(Up = up, Down = down),
    universe = background,
    species = "Hs"
)

kegg$KEGG_ID <- rownames(kegg)

# Multiple-testing correction
kegg$FDR.Up <- p.adjust(kegg$P.Up, method = "BH")
kegg$FDR.Down <- p.adjust(kegg$P.Down, method = "BH")

# Save complete results
write.csv(
    kegg,
    "results/kegg_enrichment.csv",
    row.names = FALSE
)

# Extract significant pathways
up_kegg <- subset(kegg, FDR.Up < 0.05)
down_kegg <- subset(kegg, FDR.Down < 0.05)

up_kegg <- up_kegg[order(up_kegg$FDR.Up), ]
down_kegg <- down_kegg[order(down_kegg$FDR.Down), ]

write.csv(up_kegg,
          "results/kegg_upregulated.csv",
          row.names = FALSE)

write.csv(down_kegg,
          "results/kegg_downregulated.csv",
          row.names = FALSE)

# Print results
cat("\nSignificant upregulated pathways:",
    nrow(up_kegg), "\n")

cat("\nSignificant downregulated pathways:",
    nrow(down_kegg), "\n")

cat("\nTop upregulated pathways:\n")
print(head(up_kegg, 10))

cat("\nTop downregulated pathways:\n")
print(head(down_kegg, 10))

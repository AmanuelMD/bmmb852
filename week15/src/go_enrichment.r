library(limma)
library(org.Hs.eg.db)
library(ggplot2)

# Load mapped genes
genes <- read.csv("results/annotated_genes.csv")

# Define background and DEG lists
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

cat("Background genes:", length(background), "\n")
cat("Ambiguous directional IDs:", length(ambiguous), "\n")
cat("Upregulated genes:", length(up), "\n")
cat("Downregulated genes:", length(down), "\n")

# Perform GO over-representation analysis
go <- goana(
    list(Up = up, Down = down),
    universe = background,
    species = "Hs"
)

go$GO_ID <- rownames(go)

# Multiple-testing correction
go$FDR.Up <- p.adjust(go$P.Up, method = "BH")
go$FDR.Down <- p.adjust(go$P.Down, method = "BH")

# Save complete results
write.csv(go,
          "results/go_enrichment.csv",
          row.names = FALSE)

# Extract significant GO terms
up_go <- go[go$FDR.Up < 0.05, ]
down_go <- go[go$FDR.Down < 0.05, ]

up_go <- up_go[order(up_go$FDR.Up), ]
down_go <- down_go[order(down_go$FDR.Down), ]

write.csv(up_go,
          "results/go_upregulated.csv",
          row.names = FALSE)

write.csv(down_go,
          "results/go_downregulated.csv",
          row.names = FALSE)

# Print summary
cat("\nSignificant GO terms (upregulated):",
    nrow(up_go), "\n")

print(table(up_go$Ont))

cat("\nSignificant GO terms (downregulated):",
    nrow(down_go), "\n")

print(table(down_go$Ont))

cat("\nTop 10 upregulated biological processes:\n")

print(head(
    up_go[up_go$Ont == "BP",
          c("Term", "N", "Up", "P.Up", "FDR.Up")],
    10
))

cat("\nTop 10 downregulated biological processes:\n")

print(head(
    down_go[down_go$Ont == "BP",
            c("Term", "N", "Down", "P.Down", "FDR.Down")],
    10
))

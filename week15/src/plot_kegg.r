library(ggplot2)

kegg <- read.csv("results/kegg_enrichment.csv")
genes <- read.csv("results/annotated_genes.csv")

# Calculate directional gene list sizes
up_ids <- unique(genes$ENTREZID[
    genes$status == "Upregulated"
])

down_ids <- unique(genes$ENTREZID[
    genes$status == "Downregulated"
])

ambiguous <- intersect(up_ids, down_ids)

n_up <- length(setdiff(up_ids, ambiguous))
n_down <- length(setdiff(down_ids, ambiguous))

# Select significant pathways
up <- subset(kegg, FDR.Up < 0.05)
down <- subset(kegg, FDR.Down < 0.05)

up <- head(up[order(up$FDR.Up), ], 10)
down <- head(down[order(down$FDR.Down), ], 10)

# Prepare plotting data
plot_data <- rbind(
    data.frame(
        Pathway = up$Pathway,
        Direction = "Upregulated",
        Count = up$Up,
        GeneRatio = up$Up / n_up,
        FDR = up$FDR.Up
    ),
    data.frame(
        Pathway = down$Pathway,
        Direction = "Downregulated",
        Count = down$Down,
        GeneRatio = down$Down / n_down,
        FDR = down$FDR.Down
    )
)

plot_data$Label <- paste(
    plot_data$Pathway,
    plot_data$Direction,
    sep = "___"
)

plot_data$Label <- reorder(
    plot_data$Label,
    -log10(plot_data$FDR)
)

# KEGG enrichment dot plot
p <- ggplot(plot_data, aes(
    x = GeneRatio,
    y = Label,
    size = Count,
    color = -log10(FDR)
)) +
    geom_point(alpha = 0.85) +
    facet_wrap(
        ~ Direction,
        scales = "free_y",
        ncol = 1
    ) +
    scale_y_discrete(
        labels = function(x)
            sub("___.*$", "", x)
    ) +
    scale_color_gradient(
        low = "#2166AC",
        high = "#B2182B"
    ) +
    labs(
        title = "KEGG Pathway Enrichment",
        x = "Gene ratio",
        y = NULL,
        size = "Gene count",
        color = "-Log10 FDR"
    ) +
    theme_bw(base_size = 12) +
    theme(
        legend.position = "bottom",
        panel.grid.minor = element_blank(),
        strip.background = element_rect(
            fill = "grey95"
        )
    )

ggsave(
    "results/kegg_dotplot.png",
    p,
    width = 13,
    height = 8,
    dpi = 300
)

cat("KEGG enrichment plot generated successfully.\n")

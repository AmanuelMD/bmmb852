library(ggplot2)

go <- read.csv("results/go_enrichment.csv")

# Select significant biological processes
up <- subset(go, Ont == "BP" & FDR.Up < 0.05)
down <- subset(go, Ont == "BP" & FDR.Down < 0.05)

up <- head(up[order(up$FDR.Up), ], 10)
down <- head(down[order(down$FDR.Down), ], 10)

# Prepare plotting data
plot_data <- rbind(
    data.frame(
        Term = up$Term,
        Direction = "Upregulated",
        Count = up$Up,
        GeneRatio = up$Up / 400,
        FDR = up$FDR.Up
    ),
    data.frame(
        Term = down$Term,
        Direction = "Downregulated",
        Count = down$Down,
        GeneRatio = down$Down / 321,
        FDR = down$FDR.Down
    )
)

# Order terms independently within each panel
plot_data$Label <- paste(
    plot_data$Term,
    plot_data$Direction,
    sep = "___"
)

plot_data$Label <- reorder(
    plot_data$Label,
    -log10(plot_data$FDR)
)

# GO enrichment dot plot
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
        labels = function(x) sub("___.*$", "", x)
    ) +
    scale_color_gradient(
        low = "#2166AC",
        high = "#B2182B"
    ) +
    labs(
        title = "GO Biological Process Enrichment",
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
    "results/go_dotplot.png",
    p, width = 12, height = 10, dpi = 300
)

# Summarize significant GO terms
categories <- c("BP", "CC", "MF")

summary_data <- rbind(
    data.frame(
        Category = categories,
        Direction = "Upregulated",
        Count = sapply(categories, function(x)
            sum(go$Ont == x & go$FDR.Up < 0.05))
    ),
    data.frame(
        Category = categories,
        Direction = "Downregulated",
        Count = sapply(categories, function(x)
            sum(go$Ont == x & go$FDR.Down < 0.05))
    )
)

summary_data$Category <- factor(
    summary_data$Category,
    levels = categories,
    labels = c(
        "Biological Process",
        "Cellular Component",
        "Molecular Function"
    )
)

# GO category bar plot
p2 <- ggplot(summary_data, aes(
    x = Category,
    y = Count,
    fill = Direction
)) +
    geom_col(
        position = position_dodge(0.8),
        width = 0.7
    ) +
    geom_text(
        aes(label = Count),
        position = position_dodge(0.8),
        vjust = -0.4
    ) +
    scale_fill_manual(values = c(
        "Upregulated" = "#B2182B",
        "Downregulated" = "#0057B8"
    )) +
    scale_y_continuous(
        expand = expansion(mult = c(0, 0.12))
    ) +
    labs(
        title = "Significant GO Terms by Category",
        x = NULL,
        y = "Number of enriched GO terms",
        fill = NULL
    ) +
    theme_classic(base_size = 12) +
    theme(legend.position = "bottom")

ggsave(
    "results/go_summary.png",
    p2, width = 9, height = 5, dpi = 300
)

cat("GO enrichment plots generated successfully.\n")

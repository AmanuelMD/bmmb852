# Evaluate differential expression results

truth <- read.csv("simulated_counts.csv")

evaluate <- function(file, method) {

    data <- read.csv(file)

    # Keep genes with valid FDR values
    tested <- data[!is.na(data$FDR), ]

    # Compare known status with statistical significance
    changed <- truth$status[match(tested$id, truth$id)] == "changed"
    significant <- tested$FDR < 0.05

    TP <- sum(changed & significant)
    FP <- sum(!changed & significant)
    TN <- sum(!changed & !significant)
    FN <- sum(changed & !significant)

    # Performance metrics
    accuracy <- (TP + TN) / (TP + FP + TN + FN)
    precision <- TP / (TP + FP)
    recall <- TP / (TP + FN)
    F1 <- 2 * TP / (2 * TP + FP + FN)

    data.frame(
        Method = method,
        Tested = nrow(tested),
        Not_tested = nrow(truth) - nrow(tested),
        TP = TP,
        FP = FP,
        TN = TN,
        FN = FN,
        Accuracy = accuracy,
        Precision = precision,
        Recall = recall,
        F1 = F1
    )
}

# Evaluate both methods
results <- rbind(
    evaluate("edger.csv", "edgeR"),
    evaluate("deseq2.csv", "DESeq2")
)

print(results)

# Save results
write.csv(results, "results/performance.csv", row.names = FALSE)

# Evaluate all simulated genes
evaluate_all <- function(file, method) {

    data <- read.csv(file)

    fdr <- data$FDR[match(truth$id, data$id)]

    changed <- truth$status == "changed"
    significant <- !is.na(fdr) & fdr < 0.05

    TP <- sum(changed & significant)
    FP <- sum(!changed & significant)
    TN <- sum(!changed & !significant)
    FN <- sum(changed & !significant)

    data.frame(
        Method = method,
        Total = nrow(truth),
        TP = TP,
        FP = FP,
        TN = TN,
        FN = FN,
        Accuracy = (TP + TN) / nrow(truth),
        Precision = TP / (TP + FP),
        Recall = TP / (TP + FN),
        F1 = 2 * TP / (2 * TP + FP + FN)
    )
}

all_results <- rbind(
    evaluate_all("edger.csv", "edgeR"),
    evaluate_all("deseq2.csv", "DESeq2")
)

print(all_results)

write.csv(all_results,
          "results/performance_all.csv",
          row.names = FALSE)

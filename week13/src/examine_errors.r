truth <- read.csv("simulated_counts.csv")

for (file in c("edger.csv", "deseq2.csv")) {

    d <- read.csv(file)

    fp <- subset(d, status == "unchanged" & FDR < 0.05)
    fn <- subset(d, status == "changed" & FDR >= 0.05)

    cols <- c("id", "status", "A1", "A2", "A3",
              "B1", "B2", "B3")

    cat("\n", file, "- False positives\n")
    print(head(truth[match(fp$id, truth$id), cols], 3))

    cat("\n", file, "- False negatives\n")
    print(head(truth[match(fn$id, truth$id), cols], 3))
}

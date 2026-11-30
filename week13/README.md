# Week 13: Evaluate RNA-Seq Simulations

## Objective

The objective of this assignment is to evaluate the
performance of edgeR and DESeq2 by comparing their
differential expression results with known simulated
gene expression changes.

## Simulation

RNA-seq counts were generated using the PROPER package
with the following parameters:

- Total genes: 10,000
- Experimental groups: A and B
- Replicates: 3 per group
- Library size: 1 million reads
- Dispersion: low (bottomly)
- Minimum total count: 10
- Random seeds: 84 and 85

## Methods

The simulated counts were analyzed using edgeR and DESeq2.
Genes with FDR < 0.05 were considered significantly
differentially expressed.

The results were compared with the known simulation status:

- True positive (TP): Changed and FDR < 0.05.
- False positive (FP): Unchanged and FDR < 0.05.
- True negative (TN): Unchanged and FDR >= 0.05.
- False negative (FN): Changed and FDR >= 0.05.

## Performance Metrics

The following formulas were used:

- Accuracy = (TP + TN) / (TP + TN + FP + FN)
- Precision = TP / (TP + FP)
- Recall = TP / (TP + FN)
- F1-score = 2TP / (2TP + FP + FN)

F1-score combines precision and recall and is useful
because relatively few simulated genes are truly changed.

## Results

### Simulation 1 (Seed 84)

Of the 10,000 simulated genes, 163 were truly changed.

| Metric | edgeR | DESeq2 |
|---|---:|---:|
| Tested genes | 2201 | 2804 |
| TP | 46 | 57 |
| FP | 4 | 18 |
| TN | 2097 | 2654 |
| FN | 54 | 75 |
| Accuracy | 97.36% | 96.68% |
| Precision | 92.00% | 76.00% |
| Recall | 46.00% | 43.18% |
| F1-score | 0.6133 | 0.5507 |

### Simulation 2 (Seed 85)

Of the 10,000 simulated genes, 160 were truly changed.

| Metric | edgeR | DESeq2 |
|---|---:|---:|
| Tested genes | 2250 | 2882 |
| TP | 60 | 69 |
| FP | 3 | 15 |
| TN | 2148 | 2735 |
| FN | 39 | 63 |
| Accuracy | 98.13% | 97.29% |
| Precision | 95.24% | 82.14% |
| Recall | 60.61% | 52.27% |
| F1-score | 0.7407 | 0.6389 |

## Evaluation Across All Simulated Genes

Because edgeR and DESeq2 filtered different numbers of
genes, an additional evaluation was performed using all
10,000 simulated genes.

Filtered genes were treated as not detected, rather than
being assigned an FDR value.

| Seed | Method | TP | FP | TN | FN | F1 |
|---|---|---:|---:|---:|---:|---:|
| 84 | edgeR | 46 | 4 | 9833 | 117 | 0.4319 |
| 84 | DESeq2 | 57 | 18 | 9819 | 106 | 0.4790 |
| 85 | edgeR | 60 | 3 | 9837 | 100 | 0.5381 |
| 85 | DESeq2 | 69 | 15 | 9825 | 91 | 0.5656 |

## Examination of Incorrect Predictions

### False Positives

The following genes were simulated as unchanged but were
identified as significant by both methods in simulation 1.

| Gene | A1 | A2 | A3 | B1 | B2 | B3 |
|---|---:|---:|---:|---:|---:|---:|
| GENE-7570 | 302 | 326 | 372 | 821 | 944 | 712 |
| GENE-8549 | 68 | 143 | 73 | 11 | 18 | 22 |
| GENE-8104 | 113 | 115 | 82 | 239 | 438 | 280 |

Although these genes were simulated as unchanged, random
variation produced substantial differences between the
two groups. This may explain the false-positive results.

### False Negatives

| Gene | Method | A1 | A2 | A3 | B1 | B2 | B3 |
|---|---|---:|---:|---:|---:|---:|---:|
| GENE-2181 | edgeR | 98 | 94 | 88 | 142 | 165 | 170 |
| GENE-4246 | edgeR | 17 | 14 | 18 | 6 | 2 | 5 |
| GENE-4547 | DESeq2 | 17 | 38 | 22 | 9 | 9 | 1 |

GENE-2181 shows a relatively modest expression difference.
GENE-4246 has low read counts, while GENE-4547 has low
counts and variability among replicates. These factors
may reduce statistical power and contribute to false
negatives.

## Observations and Conclusion

edgeR and DESeq2 did not produce identical results.
DESeq2 detected more truly changed genes, but edgeR
produced fewer false positives.

Among tested genes, edgeR achieved higher accuracy,
precision, recall, and F1-score in both simulations.

However, when all simulated genes were considered,
DESeq2 achieved higher recall and F1-score, while
edgeR maintained higher precision.

Accuracy alone is not a reliable measure because most
simulated genes are unchanged.

Changing the random seed produced different results.
However, the relative performance patterns remained
consistent across the two simulations.

Running the Makefile again with the same seeds reproduced
the same performance metrics.

These findings are limited to two simulations and do not
establish that either method is universally superior.

## Requirements

- GNU Make
- R
- PROPER
- edgeR
- DESeq2
- optparse
- Dependencies required by the instructor's R scripts

## Reproducing the Analysis

Run:

    make

The Makefile automatically performs both simulations,
differential expression analyses, performance evaluations,
and examination of incorrectly classified genes.

## Output Files

- simulated_counts.csv: Simulated gene expression counts.
- simulated_design.csv: Experimental design.
- edger.csv: edgeR differential expression results.
- deseq2.csv: DESeq2 differential expression results.
- results/performance.csv: Evaluation of tested genes.
- results/performance_all.csv: Evaluation of all genes.
- results/error_examples.txt: Incorrect prediction examples.
- repeat/: Results from the second simulation.

## References

- [Applied Bioinformatics](https://www.biostarhandbook.com/)
- [PROPER](https://bioconductor.org/packages/PROPER/)
- [edgeR](https://bioconductor.org/packages/edgeR/)
- [DESeq2](https://bioconductor.org/packages/DESeq2/)

The simulation and differential expression scripts were
provided by the course instructor. The evaluation and
error examination scripts were developed for this assignment.

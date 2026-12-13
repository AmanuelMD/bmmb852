# Week 14: Generate RNA-Seq Plots

## Objective

Generate PCA plots and heatmaps from RNA-seq count data,
compare the results with the instructor's reference scripts,
and assess experimental quality and replicate consistency.

## Dataset

The MRSA dataset contains 2,928 genes and six RNA-seq samples
from two experimental groups.

| Group | Samples | Replicates |
|---|---|---:|
| NT | NT1, NT2, NT3 | 3 |
| NaP | NaP1, NaP2, NaP3 | 3 |

## Methods

The independent analysis was performed in R using edgeR,
ggplot2, ggrepel, and pheatmap.

1. Match the count matrix to the experimental design.
2. Remove low-expression genes using filterByExpr.
3. Apply TMM normalization.
4. Transform normalized counts to log2 CPM.
5. Perform PCA using all retained genes.
6. Repeat PCA using the 500 most variable genes.
7. Generate a clustered heatmap of the 50 most variable genes
   using row-wise Z-scores.
8. Calculate Pearson correlations between samples using
   all retained genes.

After filtering, 1,797 of the original 2,928 genes were retained.

## Results

### 1. PCA using all retained genes

![PCA all genes](results/pca_all.png)

PC1 explains 84.49% of the variance, while PC2 explains 7.05%.
The NT and NaP samples are clearly separated along PC1.

NT1 and NT2 cluster closely together, while NT3 shows
additional variation along PC2. The NaP replicates form
a relatively compact group.

### 2. PCA using the top 500 variable genes

![PCA top 500 genes](results/pca_top500.png)

Selecting the 500 most variable genes increases the
variance explained by PC1 to 91.24%.

The separation between NT and NaP remains consistent,
suggesting that the main expression pattern is robust
to the tested gene selection approaches.

### 3. Gene expression heatmap

![Gene expression heatmap](results/heatmap_top50.png)

Hierarchical clustering separates the samples into
their respective experimental groups.

Most of the displayed genes show lower relative expression
in NaP than in NT, while a smaller block shows the opposite
pattern.

Examples of genes with lower relative expression in NaP
include lrgA, lukG, splA, splB, and splC.

Genes including pmtR, pmtC, pmtA, and pfkB show higher
relative expression in NaP.

The colors represent row-wise Z-scores rather than
absolute expression levels or fold changes.

These genes were selected by variability, not statistical
significance. Therefore, the heatmap alone does not establish
significant differential expression.

### 4. Sample correlation heatmap

![Sample correlation](results/sample_correlation.png)

Pearson correlations were calculated using all 1,797
retained genes.

| Comparison | Mean Pearson correlation |
|---|---:|
| Within NT | 0.9786 |
| Within NaP | 0.9863 |
| Overall within-group | 0.9825 |
| Between groups | 0.8608 |

Both groups demonstrate high internal consistency.
NaP replicates are slightly more consistent than NT
replicates.

NT3 has lower correlations with NT1 and NT2 than those
two samples have with each other, supporting the PCA
observations.

## Comparison with the Instructor's Results

The instructor's original scripts were executed on the
same MRSA dataset using their default parameters.

### Reference plots

- [Instructor PCA](results/reference/pca.pdf)
- [Instructor heatmap](results/reference/heatmap.pdf)

### PCA comparison

| Method | PC1 | PC2 | Combined |
|---|---:|---:|---:|
| Instructor | 92% | 4% | 96% |
| Independent PCA: all retained genes | 84.49% | 7.05% | 91.54% |
| Independent PCA: top 500 genes | 91.24% | 4.40% | 95.64% |

The instructor's PCA retained 1,806 genes before applying
a variance-stabilizing transformation and selecting the
500 most variable features.

Our approach retained 1,797 genes using edgeR filtering
and applied TMM normalization followed by log2 CPM
transformation.

Despite these methodological differences, both approaches
identified strong separation between NT and NaP and
additional variability in NT3.

### Heatmap comparison

The instructor's heatmap displayed 2,673 genes, with
27 visible gene labels.

Our heatmap focuses on the 50 most variable genes,
allowing all selected gene labels to be displayed.

Both heatmaps identify distinct expression patterns
between the experimental groups. The instructor's
heatmap provides a broader overview, while our heatmap
provides a more focused and readable representation.

## Improvements

- Compared PCA across two gene selection strategies.
- Used an alternative normalization and transformation
  approach to assess consistency of the findings.
- Applied consistent group colors across all figures.
- Used automatic PCA label repulsion to reduce overlap.
- Improved gene label readability in the expression heatmap.
- Added a sample-to-sample correlation heatmap.
- Quantified within-group and between-group correlations.
- Exported PCA coordinates and correlation values as CSV files.

## Was the Experiment Successful?

The experiment appears successful based on the strong
separation between experimental groups and high
within-group correlations.

PC1 explains substantially more variance than the
equal-variance reference baseline of 20% for six samples.

The heatmaps also demonstrate consistent expression
patterns across biological replicates.

## Is the Data Robust?

The main findings are consistent across the instructor's
approach and our alternative preprocessing and gene
selection methods.

However, NT3 shows greater variability than the other
NT replicates. This sample should be investigated further
but should not be excluded based solely on PCA.

The small number of biological replicates and the
possibility of unmeasured batch effects limit broader
conclusions. PCA and heatmaps provide exploratory evidence
of experimental quality rather than definitive proof
of biological validity.

## Requirements

- GNU Make
- curl
- R
- edgeR
- DESeq2
- ggplot2
- ggrepel
- pheatmap
- ComplexHeatmap
- optparse

## Reproducibility

Run the complete workflow using:

    make

The Makefile downloads the input data, executes the
instructor's reference scripts, and generates the
independent PCA plots and heatmaps.

The complete workflow was tested successfully, reproducing
the reported numerical results.

## Directory Structure

    week14/
    ├── Makefile
    ├── README.md
    ├── data/
    │   ├── design.csv
    │   └── count-matrix.csv
    ├── src/
    │   ├── pca.r
    │   ├── heatmap.r
    │   └── reference/
    │       ├── pca.r
    │       └── heatmap.r
    └── results/
        ├── pca_all.png
        ├── pca_all_scores.csv
        ├── pca_top500.png
        ├── pca_top500_scores.csv
        ├── heatmap_top50.png
        ├── sample_correlation.png
        ├── sample_correlation.csv
        └── reference/
            ├── pca.pdf
            └── heatmap.pdf

## References

- [Applied Bioinformatics: Generate plots](https://www.biostarhandbook.com/courses/2026/appbio/plots/plotting-assignment/)
- [PCA plot of RNA-Seq counts](https://www.biostarhandbook.com/courses/2026/appbio/plots/pca-plot-example/)
- [Heatmap of RNA-Seq counts](https://www.biostarhandbook.com/courses/2026/appbio/plots/heatmap-example/)

The scripts in src/reference/ were provided by the
course instructor through the Biostar Handbook.
The independent analysis scripts are in src/.

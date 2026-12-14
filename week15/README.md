# Week 15: Differential Expression and Functional Enrichment Analysis

## Objective

The objective of this assignment is to identify differentially expressed
genes following dexamethasone treatment in human airway smooth muscle
cells and investigate their biological functions using Gene Ontology
(GO) and KEGG pathway enrichment analyses.

## Dataset

The human airway RNA-seq dataset contains eight samples from four
cell lines, each with a control and a dexamethasone-treated sample.

The dataset is associated with the study:

RNA-Seq Transcriptome Profiling Identifies CRISPLD2 as a
Glucocorticoid Responsive Gene that Modulates Cytokine Function
in Airway Smooth Muscle Cells (2014).

- [Experimental design](https://data.biostarhandbook.com/data/design.airway.2026.csv)
- [Gene count matrix](https://data.biostarhandbook.com/data/gene_counts.airway.2026.csv)
- [Original publication](https://doi.org/10.1371/journal.pone.0099625)

## Methods

### Differential expression analysis

Differential expression analysis was performed using edgeR.

The analysis included:

- Filtering lowly expressed genes using filterByExpr.
- TMM normalization.
- Accounting for paired cell lines in the experimental design.
- Dispersion estimation.
- Quasi-likelihood negative binomial regression.
- Benjamini-Hochberg multiple-testing correction.

Genes were classified as differentially expressed using:

- FDR < 0.05
- Absolute log2 fold change >= 1

### Functional enrichment analysis

Ensembl gene identifiers were mapped to Entrez identifiers using
org.Hs.eg.db.

GO and KEGG over-representation analyses were performed using
limma's goana and kegga functions, respectively.

Upregulated and downregulated genes were analyzed separately.
All successfully mapped tested genes were used as the background.

Enrichment significance was defined as FDR < 0.05.

## Results

### Differential expression

| Metric | Count |
|---|---:|
| Original gene entries | 78,733 |
| Genes retained after filtering | 13,688 |
| Differentially expressed genes | 808 |
| Upregulated genes | 455 |
| Downregulated genes | 353 |
| Mapped Ensembl genes | 12,110 |
| Background Entrez genes | 12,193 |
| Upregulated Entrez genes | 400 |
| Downregulated Entrez genes | 321 |

### Volcano plot

![Volcano plot](results/volcano.png)

The analysis identified 808 differentially expressed genes.
The most statistically significant genes included ZBTB16,
MAOA, DUSP1, SPARCL1, and KCNK6.

CRISPLD2 was significantly upregulated following dexamethasone
treatment, consistent with the original publication.

| CRISPLD2 metric | Result |
|---|---:|
| Log2 fold change | 2.6319 |
| Fold change | 6.20 |
| P-value | 4.45e-10 |
| FDR | 1.43e-07 |

### Gene Ontology enrichment

| GO category | Upregulated | Downregulated |
|---|---:|---:|
| Biological Process | 85 | 145 |
| Cellular Component | 11 | 18 |
| Molecular Function | 5 | 21 |
| Total | 101 | 184 |

![GO summary](results/go_summary.png)

![GO enrichment dot plot](results/go_dotplot.png)

Upregulated genes were enriched in tissue development,
cell adhesion, cell differentiation, and regulation of cell migration.

Downregulated genes were enriched in developmental processes,
system development, and cell differentiation.

These findings suggest that dexamethasone influences multiple
biological processes associated with cellular organization
and tissue remodeling.

### KEGG pathway enrichment

Three pathways were significantly enriched among upregulated
genes, while 21 pathways were significantly enriched among
downregulated genes.

| Pathway | Direction | FDR |
|---|---|---:|
| Cytoskeleton in muscle cells | Up | 0.0240 |
| Tryptophan metabolism | Up | 0.0294 |
| Hippo signaling pathway | Up | 0.0344 |
| Cytokine-cytokine receptor interaction | Down | 7.36e-05 |
| Inflammatory mediator regulation of TRP channels | Down | 1.66e-04 |
| Calcium signaling pathway | Down | 0.00688 |

![KEGG enrichment dot plot](results/kegg_dotplot.png)

The enrichment of cytokine-related and inflammatory signaling
pathways among downregulated genes is consistent with the
known anti-inflammatory effects of dexamethasone.

### Conclusion

Dexamethasone treatment produced substantial transcriptional
changes in human airway smooth muscle cells. The significant
upregulation of CRISPLD2 agrees with the original study.

Functional enrichment analysis identified biological processes
associated with tissue development, cell adhesion, cellular
organization, and inflammatory signaling.

### Limitations

- The dataset contains only four paired biological samples.
- Approximately 11.5% of tested Ensembl identifiers could not
  be mapped to Entrez identifiers.
- Some Ensembl identifiers mapped to multiple Entrez identifiers.
- GO terms may overlap and are not statistically independent.
- Over-representation analysis does not directly establish
  pathway activation, inhibition, or causality.
- KEGG annotations are retrieved online and may change over time.

## Reproducibility

### Requirements

- GNU Make
- curl
- R
- edgeR
- limma
- org.Hs.eg.db
- AnnotationDbi
- ggplot2
- Internet access

### Run the complete analysis

```bash
make
```

### Preview the workflow

```bash
make -n
```

### Remove generated results

```bash
make clean
```

## Project structure

```text
week15/
├── Makefile
├── README.md
├── data/
│   ├── design.csv
│   └── count-matrix.csv
├── src/
│   ├── differential_expression.r
│   ├── gene_mapping.r
│   ├── go_enrichment.r
│   ├── kegg_enrichment.r
│   ├── plot_go.r
│   └── plot_kegg.r
└── results/
    ├── differential_expression.csv
    ├── significant_genes.csv
    ├── annotated_genes.csv
    ├── go_enrichment.csv
    ├── go_upregulated.csv
    ├── go_downregulated.csv
    ├── kegg_enrichment.csv
    ├── kegg_upregulated.csv
    ├── kegg_downregulated.csv
    ├── volcano.png
    ├── go_dotplot.png
    ├── go_summary.png
    └── kegg_dotplot.png
```

## References

- Himes et al. (2014). PLoS ONE, 9(6), e99625.
- Bioconductor edgeR and limma packages.
- Gene Ontology Consortium.
- Kyoto Encyclopedia of Genes and Genomes (KEGG).
- Biostar Handbook.

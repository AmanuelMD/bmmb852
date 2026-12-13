.PHONY: all data reference pca heatmap

all: reference pca heatmap

data:
	mkdir -p data results/reference
	curl -fsSL https://data.biostarhandbook.com/data/design.mrsa.2026.csv -o data/design.csv
	curl -fsSL https://data.biostarhandbook.com/data/gene_counts.mrsa.2026.csv -o data/count-matrix.csv

reference: data
	Rscript src/reference/pca.r -d data/design.csv -c data/count-matrix.csv -o results/reference/pca.pdf
	Rscript src/reference/heatmap.r -d data/design.csv -c data/count-matrix.csv -o results/reference/heatmap.pdf

pca: data
	Rscript src/pca.r

heatmap: data
	Rscript src/heatmap.r

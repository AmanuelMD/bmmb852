.PHONY: all download de mapping go kegg plots clean

all: plots

download: data/design.csv data/count-matrix.csv

data/design.csv:
	mkdir -p data
	curl -fsSL https://data.biostarhandbook.com/data/design.airway.2026.csv -o $@

data/count-matrix.csv:
	mkdir -p data
	curl -fsSL https://data.biostarhandbook.com/data/gene_counts.airway.2026.csv -o $@

de: download
	mkdir -p results
	Rscript src/differential_expression.r

mapping: de
	Rscript src/gene_mapping.r

go: mapping
	Rscript src/go_enrichment.r

kegg: mapping
	Rscript src/kegg_enrichment.r

plots: go kegg
	Rscript src/plot_go.r
	Rscript src/plot_kegg.r

clean:
	rm -rf results

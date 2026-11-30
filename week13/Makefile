.PHONY: all simulate edger deseq2 evaluate errors repeat

all: errors repeat

simulate:
	mkdir -p results
	Rscript src/simulate_counts.r -s 84

edger: simulate
	Rscript src/edger.r -c simulated_counts.csv -d simulated_design.csv

deseq2: simulate
	Rscript src/deseq2.r -c simulated_counts.csv -d simulated_design.csv

evaluate: edger deseq2
	Rscript src/evaluate.r

errors: evaluate
	Rscript src/examine_errors.r > results/error_examples.txt

repeat:
	mkdir -p repeat/results
	cd repeat && Rscript ../src/simulate_counts.r -s 85
	cd repeat && Rscript ../src/edger.r -c simulated_counts.csv -d simulated_design.csv
	cd repeat && Rscript ../src/deseq2.r -c simulated_counts.csv -d simulated_design.csv
	cd repeat && Rscript ../src/evaluate.r
	cd repeat && Rscript ../src/examine_errors.r > results/error_examples.txt

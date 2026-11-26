.PHONY: all
all:
	mkdir -p results/84 results/85
	for seed in 84 85; do \
		cd results/$$seed && \
		Rscript ../../src/simulate_counts.r -s $$seed && \
		Rscript ../../src/edger.r -c simulated_counts.csv -d simulated_design.csv && \
		Rscript ../../src/deseq2.r -c simulated_counts.csv -d simulated_design.csv && \
		cd ../.. || exit 1; \
	done
	Rscript src/evaluate.R

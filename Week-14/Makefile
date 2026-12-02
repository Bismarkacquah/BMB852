.PHONY: all reference
all: data/design.csv data/counts.csv
	mkdir -p results
	Rscript src/plots.R

data/design.csv:
	mkdir -p data
	curl -fsSL https://data.biostarhandbook.com/data/design.mrsa.2026.csv -o $@.tmp
	mv $@.tmp $@

data/counts.csv:
	mkdir -p data
	curl -fsSL https://data.biostarhandbook.com/data/gene_counts.mrsa.2026.csv -o $@.tmp
	mv $@.tmp $@

reference: data/design.csv data/counts.csv
	mkdir -p results/reference
	curl -fsSL https://data.biostarhandbook.com/rscript/pca.2026.r -o results/reference/pca.R
	curl -fsSL https://data.biostarhandbook.com/rscript/heatmap.2026.r -o results/reference/heatmap.R
	Rscript results/reference/pca.R -d data/design.csv -c data/counts.csv -o results/reference/pca.pdf
	Rscript results/reference/heatmap.R -d data/design.csv -c data/counts.csv -o results/reference/heatmap.pdf

.PHONY: all reference
all: design.csv counts.csv
	Rscript src/plots.R

design.csv:
	curl -fsSL https://data.biostarhandbook.com/data/design.mrsa.2026.csv -o $@.tmp
	mv $@.tmp $@

counts.csv:
	curl -fsSL https://data.biostarhandbook.com/data/gene_counts.mrsa.2026.csv -o $@.tmp
	mv $@.tmp $@

reference: design.csv counts.csv
	curl -fsSL https://data.biostarhandbook.com/rscript/pca.2026.r -o reference-pca.R
	curl -fsSL https://data.biostarhandbook.com/rscript/heatmap.2026.r -o reference-heatmap.R
	Rscript reference-pca.R -d design.csv -c counts.csv -o reference-pca.pdf
	Rscript reference-heatmap.R -d design.csv -c counts.csv -o reference-heatmap.pdf

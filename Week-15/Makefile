.PHONY: all
all: data/design.csv data/counts.csv data/reactome.tsv
	Rscript src/analyze.R

data:
	mkdir -p $@

data/design.csv: | data
	curl -fsSL https://data.biostarhandbook.com/data/design.airway.2026.csv -o $@.tmp
	mv $@.tmp $@

data/counts.csv: | data
	curl -fsSL https://data.biostarhandbook.com/data/gene_counts.airway.2026.csv -o $@.tmp
	mv $@.tmp $@

data/reactome.tsv: | data
	bash -o pipefail -c 'curl -fsSL https://reactome.org/download/current/Ensembl2Reactome_All_Levels.txt | awk -F "\t" '\''$$1 ~ /^ENSG[0-9]+$$/ && $$6 == "Homo sapiens"'\'' > "$@.tmp"'
	mv $@.tmp $@

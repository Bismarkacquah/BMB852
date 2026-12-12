# Week 15 - Functional enrichment in human airway cells

I used the human airway RNA-seq count matrix to see which genes changed after dexamethasone treatment and which pathways were overrepresented among those genes. I had four cell lines, each with one treated sample and one control.

## What I ran

I kept genes with at least 10 counts in at least four samples. I used DESeq2 to compare dexamethasone to the control and included cell line in the model so each treated sample was compared with its paired control. I called genes differentially expressed at an adjusted p-value below 0.05 and split them by whether expression was higher or lower after treatment.

I removed the version suffixes from the Ensembl gene IDs so I could match them to human Reactome pathways. My background was the set of genes with a DESeq2 adjusted p-value that mapped to at least one Reactome pathway. I tested pathways with 10 to 500 genes in that background using a one-sided hypergeometric test and adjusted the p-values across both directions with the Benjamini–Hochberg method. [Reactome pathway annotations](https://reactome.org/download-data)

## What I found

I kept 12,899 genes after filtering. At a 5% false discovery rate, I found 1,423 differentially expressed genes. Of those, 836 had higher expression after treatment and 587 had lower expression. Reactome mapped 511 of the higher-expression genes and 358 of the lower-expression genes to pathways. My enrichment background had 6,974 genes.

I found 37 enriched pathways among genes with higher expression and 40 among genes with lower expression at an adjusted p-value below 0.05. I plotted the eight pathways with the smallest adjusted p-values in each group. The horizontal axis shows how many times more genes I observed than expected from the background, and larger dots represent more overlapping genes.

![Dot plot of the top Reactome pathways among genes with higher and lower expression after dexamethasone treatment](reactome-enrichment.png)

Smooth muscle contraction stood out among genes with higher expression. I found 17 genes in that pathway, about 6.8 times the expected number. Among genes with lower expression, extracellular matrix organization had the smallest adjusted p-value, and collagen formation was about 6.1 times enriched. Extracellular matrix organization appeared in both groups, with 37 higher-expression genes and 39 lower-expression genes. I read that as evidence that different genes in the same broad pathway responded in different directions. The enrichment tests describe changes in RNA abundance, so I would need other measurements to tell how contraction or matrix formation changed in the cells.

## How to reproduce my results

Run `make` from this folder in a shell with GNU Make, Bash, curl, awk, R, DESeq2, and ggplot2 installed. The Makefile downloads the course count matrix and design and keeps the human Ensembl mappings from Reactome. It then runs [my R script](src/analyze.R). I used Reactome release 98. The download points to Reactome's current release, so future runs may return different pathway results.

- [Differential expression results](differential-expression.csv)
- [Reactome enrichment results](reactome-enrichment.csv)
- [R session information](session-info.txt)

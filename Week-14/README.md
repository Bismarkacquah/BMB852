# Week 14 - Make a PCA plot and heatmap

This week I used RNA-seq counts from the [Biostar plotting assignment](https://www.biostarhandbook.com/courses/2026/appbio/function/plotting-assignment/) to see how well two groups of MRSA samples separated. The count matrix had 2,928 genes and six samples. The design file identified three samples as NT and three as NaP.

## What I ran

I converted the raw counts to counts per million (CPM) so samples with different total read counts could be compared. I kept genes with at least 1 CPM in at least three samples, then applied a log transformation to reduce the influence of large counts.

I used all 2,514 genes that passed the filter for PCA. Each point on the plot is one sample. For the heatmap, I used the 30 genes that varied the most across samples and grouped samples with similar expression patterns. Each row is one gene. The colors show which samples are above or below that gene's average.

To rerun my plots, install GNU Make, curl, and R with Cairo graphics, then run `make` from this folder. It downloads both input files and runs [src/plots.R](src/plots.R). To rerun the instructor's scripts on the same data, install optparse, ggplot2, DESeq2, and ComplexHeatmap, then run `make reference`.

## What I found

In my PCA plot, PC1 explained 67.2% of the variation and separated all three NT samples from all three NaP samples. PC2 explained 12.3%. NT1 and NT2 were close together, while NT3 was farther away along PC2. [PCA plot](results/pca.png) · [Sample scores](results/pca-scores.csv)

In the heatmap, the three NT samples clustered together, and so did the three NaP samples. Most of the displayed genes had higher expression in NT, while a smaller set had higher expression in NaP. [Heatmap](results/heatmap.png) · [Heatmap values](results/heatmap-z-scores.csv)

The experiment looks successful at separating the groups in these six samples. The NaP samples were more consistent on the PCA plot. The spread within NT shows that the replicates agreed more closely on some expression patterns than on others.

## How my plots compared with Biostar's

The instructor's PCA also separated the two groups and showed NT3 apart from NT1 and NT2. Its first two components explained 92% and 4% of the variation. The instructor used DESeq2's variance-stabilizing transformation and the 500 most variable genes. I used log-transformed CPM and all 2,514 genes that passed my filter. [Instructor's PCA](results/reference/pca.pdf)

The instructor's heatmap showed 2,673 genes and grouped the samples the same way. I limited mine to 30 genes so I could see individual rows more clearly. Both of my plots use base R and save the plotted values as CSV files so I can check the results. [Instructor's heatmap](results/reference/heatmap.pdf)

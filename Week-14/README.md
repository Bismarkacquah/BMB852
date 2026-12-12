# Week 14 - Make a PCA plot and heatmap

This week I used RNA-seq counts from the Biostar plotting assignment to see how well two groups of MRSA samples separated. The count matrix had 2,928 genes and six samples. The design file identified three samples as NT and three as NaP.

## What I ran

I converted the raw counts to counts per million (CPM) so samples with different total read counts could be compared. I kept genes with at least 1 CPM in at least three samples, then applied a log transformation to reduce the influence of large counts.

I used all 2,514 genes that passed the filter for PCA. Each point on the plot is one sample.

For the heatmap, I gave DESeq2 the original counts for those 2,514 genes. It estimated a normalization factor for each sample, compared NaP against NT, and applied a variance-stabilizing transformation. I kept genes with adjusted p-values below 0.05 and drew the 60 that varied most across the transformed samples.

Each heatmap row is scaled to a z-score. Red means above that gene's average, blue means below, and white is near the average. The colors stop at −2 and +2. The trees show which genes and samples have similar profiles. The strip above the heatmap identifies each sample's group, and I used gene IDs when a name was missing or repeated.

## How to rerun my plots

From the repository root, run the commands below in a shell with GNU Make, curl, and R with Cairo graphics and DESeq2 installed.

```sh
cd Week-14
make
```

`make` downloads any missing input files and runs [my R script](src/plots.R) to generate `pca.png`, `heatmap.png`, `pca-scores.csv`, and `heatmap-z-scores.csv`. To reproduce Dr. Albert's plots on the same data, also install optparse, ggplot2, and ComplexHeatmap, then run `make reference` from `Week-14`.

## What I found

In my PCA plot, PC1 explained 67.2% of the variation and separated all three NT samples from all three NaP samples. PC2 explained 12.3%. NT1 and NT2 were close together, while NT3 was farther away along PC2.

![PCA plot showing NT and NaP separated along PC1](pca.png)

DESeq2 found 858 genes below the 0.05 FDR cutoff. Relative to NT, 414 had higher expression in NaP and 444 had lower expression in NaP. Of the 60 genes shown in the heatmap, 11 were higher and 49 were lower in NaP. The larger blue block on the NaP side reflects how I selected the most variable genes.

![Clustered heatmap showing the six NT and NaP samples and the 60 most variable differentially expressed genes](heatmap.png)

Both plots separate the three NT samples from the three NaP samples. The NaP branches in the heatmap are shorter, and NT3 joins NT1 and NT2 later. That matches the greater spread within NT on the PCA plot. I chose heatmap genes using the same group labels, so the PCA across all filtered genes gives a broader view of the group separation.

I think the experiment was successful at distinguishing NT from NaP. I saw the same group separation in both PCA plots even though they used different preprocessing. That gives me confidence in the separation for these six samples. I would be cautious about assuming the same separation in a new experiment because I only had three replicates per group and NT3 was farther from the other NT samples.

## How my plots compared with Dr. Albert's

Dr. Albert's PCA also separated the two groups and showed NT3 apart from NT1 and NT2. Its first two components explained 92% and 4% of the variation. Dr. Albert used DESeq2's variance-stabilizing transformation and the 500 most variable genes. I used log-transformed CPM and all 2,514 genes that passed my filter.

Dr. Albert's heatmap on the assigned counts showed 2,673 genes and also grouped samples by NT and NaP. [Reference PCA](reference-pca.pdf) · [Reference heatmap](reference-heatmap.pdf)

## What I improved

I followed the tutorial's differential-expression example and limited my heatmap to 60 genes so I could label every row. I also saved the [PCA scores](pca-scores.csv) and a [heatmap table](heatmap-z-scores.csv) with gene IDs, sample z-scores, log2 fold changes, and adjusted p-values so I could look up the values behind the plots.

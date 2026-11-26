# Week 13 - Evaluate RNA-seq simulations

This week I used simulated RNA-seq counts to see how well edgeR and DESeq2 could pick out genes that I knew had changed. I started with seed 84 to match the walkthrough and ran the simulation again with seed 85 to see how much my results would change.

## What I ran

I used the Biostar scripts with the default settings: 10,000 genes, three samples in each group, low dispersion based on the Bottomly data, and a target of one million reads per sample. To rerun it, install R with optparse, PROPER, edgeR, and DESeq2, then run `make` from this folder.

I matched each gene in the edgeR and DESeq2 output to its status in the simulated counts. I used an FDR cutoff of 0.05. Below that cutoff, a changed gene is a true positive (TP) and an unchanged gene is a false positive (FP). At or above the cutoff, a changed gene is a false negative (FN) and an unchanged gene is a true negative (TN). I counted genes without a reported FDR as untested. The course scripts write some missing adjusted p-values as 1, so those rows count as non-calls.

## What I found

| Seed | Method | TP | FP | TN | FN | Untested | Untested changed | Accuracy | F1 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 84 | edgeR | 46 | 4 | 2,097 | 54 | 7,799 | 63 | 97.36% | 0.613 |
| 84 | DESeq2 | 57 | 18 | 2,654 | 75 | 7,196 | 31 | 96.68% | 0.551 |
| 85 | edgeR | 60 | 3 | 2,148 | 39 | 7,750 | 61 | 98.13% | 0.741 |
| 85 | DESeq2 | 69 | 15 | 2,735 | 63 | 7,118 | 28 | 97.29% | 0.639 |

In the first run, edgeR called 50 genes significant, which matched the walkthrough. Checking those 50 against the simulation showed that 46 really had changed. I got the same 163 changed genes as the walkthrough, although the downloaded simulator marked 132 of them as passing its total-count filter. The example in the walkthrough reports 99.

DESeq2 picked up more of the changed genes in both runs, but it also called more unchanged genes. edgeR had higher accuracy and F1 both times. I calculated accuracy as (TP + TN) / (TP + FP + TN + FN) and F1 as 2TP / (2TP + FP + FN). Each score is based on the genes that method reported. edgeR uses `filterByExpr` and DESeq2 uses a cutoff of 10 total reads, so the two methods started with different sets of genes. With seed 85, both methods found more true positives and had higher F1 scores.

## A closer look at a few genes

- **GENE-7570** was unchanged in the simulation, but I can see why both methods called it. The counts were 302, 326, and 372 in group A and 821, 944, and 712 in group B. The gap remained after normalization, and both methods estimated a log2 fold change of about +1.30. The FDR was 0.008014 in edgeR and 3.467e-7 in DESeq2.
- **GENE-2181** really changed, and the counts went from 98, 94, and 88 in A to 142, 165, and 170 in B. edgeR estimated a log2 fold change of +0.759. Its raw p-value was 0.00145, but after adjustment across genes the FDR was 0.0625, above my cutoff.
- **GENE-748** also changed. Its counts went from 53, 71, and 75 in A to 24, 41, and 24 in B. DESeq2 estimated a log2 fold change of -1.171, but the FDR was 0.05206, just above the cutoff.

The [results folder](results/) has the inputs and output for each seed, including the [summary CSV](results/summary.csv) and the raw and normalized counts for the example genes. I used the [Biostar simulation walkthrough](https://www.biostarhandbook.com/courses/2026/appbio/rnaseq/analysis/rnaseq-simulations/) for the workflow.

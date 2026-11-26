# Week 13 - Evaluate RNA-seq simulations

Run `make` with R, optparse, PROPER, edgeR, and DESeq2 installed. The Makefile runs the Biostar 2026 simulation and differential expression scripts under [src](src/) with seeds 84 and 85. Each run uses the course defaults of 10,000 genes, three replicates per group, low dispersion based on Bottomly, and a target library size of one million reads.

The [evaluation script](src/evaluate.R) matches method output to the simulated truth by gene ID. A gene is called differentially expressed at FDR < 0.05. A call on a changed gene is a TP and a call on an unchanged gene is an FP. A reported FDR of 0.05 or greater gives an FN for a changed gene or a TN for an unchanged gene. Genes absent from the method output or without a reported FDR are counted as untested. The Biostar scripts replace missing adjusted p-values with 1 before writing their tables, so those rows count as non-calls.

## Results

| Seed | Method | TP | FP | TN | FN | Untested | Untested changed | Accuracy | F1 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 84 | edgeR | 46 | 4 | 2,097 | 54 | 7,799 | 63 | 97.36% | 0.613 |
| 84 | DESeq2 | 57 | 18 | 2,654 | 75 | 7,196 | 31 | 96.68% | 0.551 |
| 85 | edgeR | 60 | 3 | 2,148 | 39 | 7,750 | 61 | 98.13% | 0.741 |
| 85 | DESeq2 | 69 | 15 | 2,735 | 63 | 7,118 | 28 | 97.29% | 0.639 |

Accuracy is (TP + TN) / (TP + FP + TN + FN). F1 is 2TP / (2TP + FP + FN). edgeR scored higher on both measures in each run. DESeq2 recovered more true changes and called more false positives. The scores apply to each method's reported genes. edgeR uses `filterByExpr`, while the DESeq2 script retains genes with at least 10 total reads, so the methods report different sets of genes.

Seed 84 reproduced the walkthrough's 163 changed genes, 2,201 edgeR fits, and 50 edgeR calls. Of those calls, 46 were true positives. The current simulator flagged 132 changed genes as passing its total-count filter, compared with 99 in the pasted walkthrough example. Under seed 85, the simulator marked 160 genes changed and both methods achieved higher F1 scores.

## Example errors from seed 84

- **GENE-7570, false positive in both methods.** Its simulated status was unchanged. Raw counts were 302, 326, and 372 in A and 821, 944, and 712 in B. The separation persisted after normalization. Both methods estimated a log2 fold change around +1.30, with FDR 0.008014 in edgeR and 3.467e-7 in DESeq2.
- **GENE-2181, edgeR false negative.** The gene was changed in the simulation. Raw counts rose from 98, 94, and 88 in A to 142, 165, and 170 in B. The estimated log2 fold change was +0.759 and the raw p-value was 0.00145. After multiple-testing adjustment, the FDR was 0.0625.
- **GENE-748, DESeq2 false negative.** The gene was changed in the simulation. Raw counts dropped from 53, 71, and 75 in A to 24, 41, and 24 in B. The estimated log2 fold change was -1.171 and the adjusted p-value was 0.05206, just above the cutoff.

The [summary CSV](results/summary.csv) and per-seed output under [results](results/) include the inputs, full DE tables, and selected errors with normalized and raw replicate counts. See the [course simulation walkthrough](https://www.biostarhandbook.com/courses/2026/appbio/rnaseq/analysis/rnaseq-simulations/) for the original workflow.

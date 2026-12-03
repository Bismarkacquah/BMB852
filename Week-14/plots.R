design <- read.csv("design.csv")
table <- read.csv("counts.csv", check.names = FALSE)
stopifnot(!anyDuplicated(design$sample), setequal(names(table)[-(1:2)], design$sample))
counts <- as.matrix(table[, design$sample])
stopifnot(all(is.finite(counts)), all(counts >= 0), all(colSums(counts) > 0))
cpm <- sweep(counts, 2, colSums(counts) / 1e6, "/")
keep <- rowSums(cpm >= 1) >= min(table(design$group))
expression <- log2(cpm[keep, , drop = FALSE] + 1)
pca <- prcomp(t(expression), center = TRUE)
variance <- 100 * pca$sdev^2 / sum(pca$sdev^2)
scores <- data.frame(design[, c("sample", "group")], pca$x[, 1:2], row.names = NULL)
write.csv(scores, "pca-scores.csv", row.names = FALSE)
cat(nrow(expression), "genes retained. PC1 and PC2:", round(variance[1:2], 2), "\n")

png("pca.png", width = 1600, height = 1100, res = 175, type = "cairo")
par(las = 1, mar = c(5, 5, 4, 2))
plot(PC2 ~ PC1, scores, type = "n", xlim = extendrange(scores$PC1, f = 0.18),
     ylim = extendrange(scores$PC2, f = 0.22),
     xlab = sprintf("PC1 (%.1f%%)", variance[1]), ylab = sprintf("PC2 (%.1f%%)", variance[2]),
     main = "MRSA RNA-seq sample PCA")
grid(col = "#E1E5E8")
shapes <- c(NT = 16, NaP = 17)
points(PC2 ~ PC1, scores, pch = shapes[design$group], col = design$color, cex = 1.6)
text(scores$PC1, scores$PC2, scores$sample,
     pos = ifelse(scores$sample == "NT2", 1, 3), cex = 0.9, offset = 0.8)
groups <- !duplicated(design$group)
legend("top", legend = design$group[groups], col = design$color[groups],
       pch = shapes[design$group[groups]], horiz = TRUE, bty = "n")
dev.off()

design$group <- factor(design$group, levels = c("NT", "NaP"))
rownames(design) <- design$sample
dds <- DESeq2::DESeqDataSetFromMatrix(counts[keep, , drop = FALSE], design, ~ group)
dds <- DESeq2::DESeq(dds, quiet = TRUE)
de <- DESeq2::results(dds, contrast = c("group", "NaP", "NT"), alpha = 0.05)
transformed <- SummarizedExperiment::assay(DESeq2::varianceStabilizingTransformation(
    dds, blind = FALSE
))
heatmap_variance <- apply(transformed, 1, var)
significant <- which(!is.na(de$padj) & de$padj < 0.05)
up <- sum(de$log2FoldChange[significant] > 0)
down <- sum(de$log2FoldChange[significant] < 0)
cat("FDR < 0.05: higher in NaP =", up, "; lower in NaP =", down, "\n")
top <- head(significant[order(heatmap_variance[significant], decreasing = TRUE)], 60)
scaled <- t(scale(t(transformed[top, , drop = FALSE])))
gene_tree <- as.dendrogram(hclust(dist(scaled), method = "complete"))
sample_tree <- as.dendrogram(hclust(dist(t(scaled)), method = "complete"))
row_order <- order.dendrogram(gene_tree)
sample_order <- order.dendrogram(sample_tree)
cat("Heatmap sample order:", colnames(scaled)[sample_order], "\n")
ordered_genes <- table[which(keep)[top[row_order]], c("id", "name")]
ordered_genes$log2_fold_change_NaP_vs_NT <- de$log2FoldChange[top[row_order]]
ordered_genes$adjusted_p_value <- de$padj[top[row_order]]
cat("Displayed genes: higher in NaP =", sum(ordered_genes$log2_fold_change_NaP_vs_NT > 0),
    "; lower in NaP =", sum(ordered_genes$log2_fold_change_NaP_vs_NT < 0), "\n")
has_unique_name <- !is.na(ordered_genes$name) & nzchar(ordered_genes$name) &
    !(duplicated(ordered_genes$name) | duplicated(ordered_genes$name, fromLast = TRUE))
gene_labels <- ifelse(has_unique_name, ordered_genes$name, ordered_genes$id)
write.csv(cbind(ordered_genes, scaled[row_order, sample_order]),
          "heatmap-z-scores.csv", row.names = FALSE)
limit <- 2
colors <- colorRampPalette(c("#2166AC", "#F7F7F7", "#B2182B"))(101)
display <- pmax(pmin(scaled[row_order, sample_order], limit), -limit)
sample_positions <- seq_len(ncol(display))
gene_positions <- seq_len(nrow(display))
sample_limits <- range(sample_positions) + c(-0.5, 0.5)
gene_limits <- range(gene_positions) + c(-0.5, 0.5)

png("heatmap.png", width = 1600, height = 3500, res = 175, type = "cairo")
layout(rbind(c(0, 1, 0, 0), c(0, 2, 0, 0), c(0, 3, 0, 0),
             c(4, 5, 6, 7), c(0, 8, 0, 0)),
       widths = c(0.65, 3.8, 2.05, 1.2), heights = c(1, 0.8, 0.24, 14, 0.85))
par(oma = c(0, 0.6, 0, 0), mar = rep(0, 4), xaxs = "i", yaxs = "i")
plot.new()
text(0.5, 0.65, "MRSA RNA-seq heatmap", font = 2, cex = 2)
text(0.5, 0.22, sprintf("%d most variable DE genes at FDR < 0.05", nrow(display)), cex = 1.3)
plot(sample_tree, leaflab = "none", axes = FALSE, xlim = sample_limits)

plot.new()
plot.window(xlim = sample_limits, ylim = c(0, 1))
rect(sample_positions - 0.5, 0.12, sample_positions + 0.5, 0.88,
     col = design$color[sample_order], border = NA)

plot(gene_tree, horiz = TRUE, leaflab = "none", axes = FALSE, ylim = gene_limits)
image(sample_positions, gene_positions, t(display), xlim = sample_limits, ylim = gene_limits,
      col = colors, zlim = c(-limit, limit), axes = FALSE, xlab = "", ylab = "")

plot.new()
plot.window(xlim = c(0, 1), ylim = gene_limits)
segments(0, gene_positions, 0.055, gene_positions, col = "grey55")
text(0.08, gene_positions, gene_labels, adj = c(0, 0.5), font = 2, cex = 1.4)

par(mar = c(0, 0, 0, 1))
plot.new()
plot.window(xlim = c(0, 1), ylim = c(0, 1))
legend("top", title = "Group", legend = design$group[groups],
       fill = design$color[groups], border = NA, bty = "n", cex = 1.4)
steps <- seq(-limit, limit, length.out = length(colors))
key_y <- function(z) 0.4 + 0.11 * z
text(0.06, 0.69, "Row z-score", adj = 0, font = 2, cex = 1.25)
rect(0.12, key_y(head(steps, -1)), 0.38, key_y(tail(steps, -1)),
     col = colors[-length(colors)], border = NA)
text(0.5, key_y(-limit:limit), -limit:limit, adj = 0, cex = 1.3)

par(mar = rep(0, 4))
plot.new()
plot.window(xlim = sample_limits, ylim = c(0, 1))
text(sample_positions, 0.58, colnames(display), font = 2, cex = 1.55)
dev.off()

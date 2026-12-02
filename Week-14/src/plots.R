design <- read.csv("data/design.csv")
table <- read.csv("data/counts.csv", check.names = FALSE)
stopifnot(!anyDuplicated(design$sample), setequal(names(table)[-(1:2)], design$sample))
counts <- as.matrix(table[, design$sample])
stopifnot(all(is.finite(counts)), all(counts >= 0), all(colSums(counts) > 0))
cpm <- sweep(counts, 2, colSums(counts) / 1e6, "/")
expression <- log2(cpm[rowSums(cpm >= 1) >= min(table(design$group)), ] + 1)
variability <- apply(expression, 1, var)
ranked <- order(variability, decreasing = TRUE)
pca <- prcomp(t(expression), center = TRUE)
variance <- 100 * pca$sdev^2 / sum(pca$sdev^2)
scores <- data.frame(design[, c("sample", "group")], pca$x[, 1:2], row.names = NULL)
write.csv(scores, "results/pca-scores.csv", row.names = FALSE)
cat(nrow(expression), "genes retained. PC1 and PC2:", round(variance[1:2], 2), "\n")

png("results/pca.png", width = 1600, height = 1100, res = 175, type = "cairo")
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

top <- head(ranked[variability[ranked] > 0], 30)
scaled <- t(scale(t(expression[top, , drop = FALSE])))
row_order <- hclust(dist(scaled), method = "complete")$order
sample_order <- hclust(dist(t(scaled)), method = "complete")$order
cat("Heatmap sample order:", colnames(scaled)[sample_order], "\n")
ordered_genes <- table[top[row_order], c("id", "name")]
write.csv(cbind(ordered_genes, scaled[row_order, sample_order]),
          "results/heatmap-z-scores.csv", row.names = FALSE)
limit <- 2
colors <- colorRampPalette(c("#17638C", "#FAFAFA", "#A84320"))(101)
display <- pmax(pmin(scaled[row_order, sample_order], limit), -limit)
png("results/heatmap.png", width = 1500, height = 1600, res = 170, type = "cairo")
layout(matrix(c(1, 2), nrow = 1), widths = c(5, 1.2))
par(mar = c(5, 2, 5, 2))
image(seq_len(ncol(display)), seq_len(nrow(display)), t(display),
      col = colors, zlim = c(-limit, limit), axes = FALSE,
      xlab = "", ylab = "", main = "Top 30 variable genes")
axis(1, at = seq_len(ncol(display)), labels = FALSE)
for (i in seq_along(sample_order)) {
    mtext(colnames(display)[i], side = 1, at = i, line = 1,
          col = design$color[sample_order[i]])
}
box()
par(mar = c(5, 1, 5, 3))
steps <- seq(-limit, limit, length.out = length(colors))
image(1, steps, matrix(steps, nrow = 1), col = colors, axes = FALSE,
      xlab = "", ylab = "", main = "Row z-score", cex.main = 0.9)
axis(4, at = -limit:limit, las = 1, cex.axis = 0.8)
box()
dev.off()

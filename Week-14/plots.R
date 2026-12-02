design <- read.csv("design.csv")
table <- read.csv("counts.csv", check.names = FALSE)
stopifnot(!anyDuplicated(design$sample), setequal(names(table)[-(1:2)], design$sample))
counts <- as.matrix(table[, design$sample])
stopifnot(all(is.finite(counts)), all(counts >= 0), all(colSums(counts) > 0))
cpm <- sweep(counts, 2, colSums(counts) / 1e6, "/")
keep <- rowSums(cpm >= 1) >= min(table(design$group))
expression <- log2(cpm[keep, , drop = FALSE] + 1)
variability <- apply(expression, 1, var)
ranked <- order(variability, decreasing = TRUE)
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

top <- head(ranked[variability[ranked] > 0], 30)
scaled <- t(scale(t(expression[top, , drop = FALSE])))
gene_tree <- as.dendrogram(hclust(dist(scaled), method = "complete"))
sample_tree <- as.dendrogram(hclust(dist(t(scaled)), method = "complete"))
row_order <- order.dendrogram(gene_tree)
sample_order <- order.dendrogram(sample_tree)
cat("Heatmap sample order:", colnames(scaled)[sample_order], "\n")
ordered_genes <- table[which(keep)[top[row_order]], c("id", "name")]
gene_labels <- ifelse(is.na(ordered_genes$name) | ordered_genes$name == "",
                      ordered_genes$id, ordered_genes$name)
write.csv(cbind(ordered_genes, scaled[row_order, sample_order]),
          "heatmap-z-scores.csv", row.names = FALSE)
limit <- 2
colors <- colorRampPalette(c("#2166AC", "#F7F7F7", "#B2182B"))(101)
display <- pmax(pmin(scaled[row_order, sample_order], limit), -limit)
sample_positions <- seq_len(ncol(display))
gene_positions <- seq_len(nrow(display))
sample_limits <- range(sample_positions) + c(-0.5, 0.5)
gene_limits <- range(gene_positions) + c(-0.5, 0.5)

png("heatmap.png", width = 1850, height = 1600, res = 175, type = "cairo")
layout(rbind(c(0, 1, 0, 0), c(0, 2, 0, 0), c(0, 3, 0, 0),
             c(4, 5, 6, 7), c(0, 8, 0, 0)),
       widths = c(1.25, 5, 2, 1.15), heights = c(0.65, 1, 0.25, 6.5, 0.8))
par(oma = c(0, 0.6, 0, 0), mar = rep(0, 4), xaxs = "i", yaxs = "i")
plot.new()
text(0.5, 0.57, "MRSA RNA-seq heatmap", font = 2, cex = 1.4)
text(0.5, 0.1, sprintf("%d most variable genes", nrow(display)), cex = 0.9)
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
segments(0, gene_positions, 0.07, gene_positions, col = "grey60")
text(0.1, gene_positions, gene_labels, adj = c(0, 0.5), cex = 0.68)

par(mar = c(0, 0, 0, 1))
plot.new()
plot.window(xlim = c(0, 1), ylim = c(0, 1))
legend("top", title = "Group", legend = design$group[groups],
       fill = design$color[groups], border = NA, bty = "n", cex = 0.9)
steps <- seq(-limit, limit, length.out = length(colors))
key_y <- function(z) 0.4 + 0.11 * z
text(0.06, 0.69, "Row z-score", adj = 0, font = 2, cex = 0.8)
rect(0.12, key_y(head(steps, -1)), 0.38, key_y(tail(steps, -1)),
     col = colors[-length(colors)], border = NA)
text(0.5, key_y(-limit:limit), -limit:limit, adj = 0, cex = 0.8)

par(mar = rep(0, 4))
plot.new()
plot.window(xlim = sample_limits, ylim = c(0, 1))
text(sample_positions, 0.76, colnames(display), srt = 45, adj = 1, cex = 0.85)
dev.off()

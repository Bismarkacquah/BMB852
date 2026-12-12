suppressPackageStartupMessages(library(DESeq2))
library(ggplot2)

design <- read.csv("data/design.csv", row.names = "sample")
input <- read.csv("data/counts.csv", check.names = FALSE)
stopifnot(setequal(colnames(input)[-(1:2)], rownames(design)))
counts <- as.matrix(input[rownames(design)])
rownames(counts) <- input$id
design$group <- factor(design$group, levels = c("Ctrl", "Dex"))
design$celltype <- factor(design$celltype)
stopifnot(all(table(design$celltype, design$group) == 1))

dds <- DESeqDataSetFromMatrix(counts, design, ~ celltype + group)
dds <- dds[rowSums(counts(dds) >= 10) >= 4, ]
dds <- DESeq(dds)
de <- as.data.frame(results(dds, contrast = c("group", "Dex", "Ctrl"), alpha = 0.05))
de$gene_id <- sub("\\.[0-9]+$", "", rownames(de))
stopifnot(!anyDuplicated(de$gene_id))
de$symbol <- input$name[match(rownames(de), input$id)]
de <- de[order(de$padj, de$pvalue), ]
write.csv(de, "differential-expression.csv", row.names = FALSE)

mapping <- read.delim("data/reactome.tsv", header = FALSE, quote = "",
                      col.names = c("gene", "id", "url", "pathway", "evidence", "species"))
mapping <- mapping[mapping$species == "Homo sapiens" & grepl("^ENSG[0-9]+$", mapping$gene), ]
universe <- intersect(de$gene_id[!is.na(de$padj)], mapping$gene)
pathways <- split(mapping$gene, mapping$id)
pathways <- lapply(pathways, intersect, y = universe)
pathways <- pathways[lengths(pathways) >= 10 & lengths(pathways) <= 500]

significant <- de[!is.na(de$padj) & de$padj < 0.05, ]
foregrounds <- list(`Higher in Dex` = significant$gene_id[significant$log2FoldChange > 0],
                    `Lower in Dex` = significant$gene_id[significant$log2FoldChange < 0])
enrichment <- Map(function(foreground, direction) {
    selected <- intersect(foreground, universe)
    overlap <- lapply(pathways, intersect, y = selected)
    hits <- lengths(overlap)
    sizes <- lengths(pathways)
    data.frame(direction = direction, pathway_id = names(pathways),
               pathway = mapping$pathway[match(names(pathways), mapping$id)],
               hits = hits, pathway_size = sizes, selected = length(selected),
               background = length(universe),
               fold_enrichment = hits / (sizes * length(selected) / length(universe)),
               pvalue = phyper(hits - 1, sizes, length(universe) - sizes,
                               length(selected), lower.tail = FALSE),
               genes = vapply(overlap, paste, character(1), collapse = ";"))
}, foregrounds, names(foregrounds))
enrichment <- do.call(rbind, enrichment)
enrichment$padj <- p.adjust(enrichment$pvalue, method = "BH")
enrichment <- enrichment[order(enrichment$padj, enrichment$pvalue), ]
write.csv(enrichment, "reactome-enrichment.csv", row.names = FALSE)

top <- do.call(rbind, lapply(split(enrichment, enrichment$direction), head, n = 8))
top$label <- vapply(top$pathway, function(name) paste(strwrap(name, 45), collapse = "\n"), "")
top$key <- paste(top$direction, top$pathway_id)
top$key <- factor(top$key, levels = rev(top$key))
top$significance <- ifelse(top$padj < 0.05, "FDR < 0.05", "FDR >= 0.05")
plot <- ggplot(top, aes(fold_enrichment, key, size = hits, color = significance)) +
    geom_point() +
    facet_grid(direction ~ ., scales = "free_y", space = "free_y") +
    scale_y_discrete(labels = setNames(top$label, top$key)) +
    scale_color_manual(values = c("FDR < 0.05" = "#176B87", "FDR >= 0.05" = "#767676")) +
    labs(title = "Reactome enrichment in human airway cells",
         subtitle = "Dexamethasone versus control, paired by cell line",
         x = "Fold enrichment (observed / expected)", y = NULL,
         size = "Overlapping genes", color = NULL) +
    theme_bw(base_size = 11) + theme(legend.position = "bottom")
ggsave("reactome-enrichment.png", plot, width = 10, height = 8, dpi = 180)
writeLines(trimws(capture.output(sessionInfo()), which = "right"), "session-info.txt")

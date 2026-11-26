evaluate <- function(seed, method) {
  folder <- file.path("results", seed)
  truth <- read.csv(file.path(folder, "simulated_counts.csv"))
  design <- read.csv(file.path(folder, "simulated_design.csv"))
  result <- read.csv(file.path(folder, paste0(method, ".csv")))
  gene <- names(truth)[1]
  rows <- match(result[[gene]], truth[[gene]])
  stopifnot(!anyNA(rows), !anyDuplicated(rows),
            all(result$status == truth$status[rows]))
  status <- truth$status[rows]
  tested <- !is.na(result$FDR)
  changed <- status == "changed"
  called <- tested & result$FDR < 0.05
  outcome <- rep("untested", nrow(result))
  outcome[tested] <- ifelse(changed[tested], ifelse(called[tested], "TP", "FN"),
                           ifelse(called[tested], "FP", "TN"))
  tallies <- table(factor(outcome, levels = c("TP", "FP", "TN", "FN")))
  for (error in c("FP", "FN")) {
    candidates <- which(outcome == error)
    examples <- head(candidates[order(result$FDR[candidates])], 3)
    raw_counts <- truth[rows[examples], design$sample, drop = FALSE]
    names(raw_counts) <- paste0("raw_", design$sample)
    write.csv(cbind(result[examples, ], raw_counts),
              file.path(folder, paste0(method, "_", error, ".csv")), row.names = FALSE)
  }
  tp <- unname(tallies["TP"])
  fp <- unname(tallies["FP"])
  tn <- unname(tallies["TN"])
  fn <- unname(tallies["FN"])
  data.frame(seed, method, TP = tp, FP = fp, TN = tn, FN = fn,
             untested = nrow(truth) - sum(tested),
             untested_changed = sum(truth$status == "changed") - tp - fn,
             accuracy = (tp + tn) / sum(tested),
             F1 = 2 * tp / (2 * tp + fp + fn))
}

runs <- expand.grid(seed = c(84, 85), method = c("edger", "deseq2"),
                    stringsAsFactors = FALSE)
summary <- do.call(rbind, Map(evaluate, runs$seed, runs$method))
summary <- summary[order(summary$seed), ]
write.csv(summary, "results/summary.csv", row.names = FALSE)
writeLines(capture.output(sessionInfo(), sapply(c("PROPER", "edgeR", "DESeq2", "optparse"),
                                               function(pkg) as.character(packageVersion(pkg)))),
           "results/session-info.txt")
print(summary, row.names = FALSE)


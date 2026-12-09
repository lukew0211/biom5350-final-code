# AI history — Results and implementation

Selected excerpts from the project conversations. English translations appear first, with the original Chinese excerpts underneath. Some prompts and responses are excerpted for relevance. An ellipsis in brackets marks a cut within a quoted passage. Earlier proposals are included as historical context. The final choices are documented in the [implementation plan](../implementation-plan.md).

The student asked how to interpret the near-zero within-HSC estimate and what each panel could establish. The student requested that the independent bulk comparison run inside the same Notebook, then ran the Notebook in CoCalc and exported Figure 1.

## Interpreting the within-HSC estimate

**Student prompt (English translation)**

“We did not observe a clear increase in advanced HSCs.” Does this prove my hypothesis is wrong?

**AI response (English translation)**

If the hypothesis was that advanced HSCs express more PDGFRB than early HSCs, this result did not support it. The estimate was −0.069 log₂ units (95% CI −0.438 to +0.301), an interval that allows a decrease or an increase.

<details>
<summary>Original Chinese excerpt</summary>

**Student prompt**

**没有观察到它在晚期 HSC 中明确升高**

这不是好事吧？这是不是证明我的 hypothesis 不成立啊？

**AI response**

**如果你的假设是「晚期 HSC 的 PDGFRB 表达比早期更高」，这次结果没有支持它。** 但这也没有证明两组表达相同。主分析估计的差异是 **−0.069 log₂**，点估计略偏低，接近零。**95% CI 是 −0.438 到 +0.301**，所以数据仍容许一定程度的降低或升高。

</details>

## What Panels C and D address

**Student prompt (English translation)**

I still don’t understand the explanation. Can you tell me in simple, direct language what each panel shows? […]

**AI response (English translation)**

Panel C asks where the higher overall PDGFRB detection in advanced samples comes from. Most of the increase is in the HSC component, and advanced samples also contain a higher proportion of captured HSC nuclei. Panel D asks whether bulk liver PDGFRB expression is higher in advanced fibrosis in another group of patients. The pilot showed higher expression in that group. Cell-level data are needed to investigate why the tissue-level expression was higher.

<details>
<summary>Original Chinese excerpt</summary>

**Student prompt**

你这个解释的我还是看不懂，能不能用简单直接的语言去告诉我这每个图证明了什么？ […]

**AI response**

| Panel | Original explanation |
| --- | --- |
| **C** | **为什么晚期样本里检出 PDGFRB 的核更多？** 你把所有核分开数，发现**多出来的那部分主要是 HSC**。晚期样本中捕获到的 HSC 占比也更高。 |
| **D** | **另一批患者的整块肝组织，晚期 PDGFRB 也更高吗？** 本机试跑显示更高。这个结果回答的是**组织总体表达**，至于为什么更高，还要靠细胞层面的数据来解释。 |

</details>

## Running the bulk comparison in the same Notebook

**Student prompt (English translation)**

Wouldn’t that leave me with two analysis R files? Why do I have to open an R script to do this?

[…]

Just give it to me directly.

**AI response (English translation)**

Paste the R code into one code cell after Panel C. It reads the two downloaded files, runs the bulk analysis and plots Panel D. The expected group counts are 40 F0–F1 and 32 F3–F4. The expected PDGFRB estimate is 0.27919, with a 95% CI of 0.10771 to 0.45068.

<details>
<summary>Original Chinese excerpt</summary>

**Student prompt**

你这样不是有两个 analyze R的文件了吗？还为什么一定要打开一个R脚本来做这个呢？

[…]

直接给我啊

**AI response**

把下面**整段代码**粘到 `analysis.ipynb` 里 **Panel C 后面的一个 R Code cell**，按 **Shift + Enter**。它会读取你已经下载好的两个文件，运行 bulk 分析，并直接画出 Panel D。

```r
bulk_results <- local({
  read_compressed_lines <- function(path) {
    connection <- gzfile(path, open = "rt")
    on.exit(close(connection))
    readLines(connection)
  }

  bulk_data <- path.expand(Sys.getenv(
    "BIOM5350_BULK_DATA", "~/P00_Final_Project_Data/GSE49541"
  ))
  expression_path <- file.path(bulk_data, "GSE49541_series_matrix.txt.gz")
  annotation_path <- file.path(bulk_data, "GPL570.annot.gz")
  stopifnot(file.exists(expression_path), file.exists(annotation_path))

  # Read the processed expression matrix and verify the sample groups.
  series_lines <- read_compressed_lines(expression_path)
  begin <- match("!series_matrix_table_begin", series_lines)
  end <- match("!series_matrix_table_end", series_lines)
  stopifnot(is.finite(begin), is.finite(end), end > begin + 2L)

  expression_table <- read.delim(
    expression_path, skip = begin, nrows = end - begin - 2L,
    check.names = FALSE
  )
  stopifnot(
    names(expression_table)[1L] == "ID_REF",
    !anyDuplicated(expression_table$ID_REF)
  )
  expression <- as.matrix(expression_table[-1L])
  rownames(expression) <- expression_table$ID_REF

  read_metadata <- function(key, prefix = "") {
    line <- grep(
      paste0("^", key, "\t", prefix),
      series_lines[seq_len(begin - 1L)],
      value = TRUE
    )
    stopifnot(length(line) == 1L)
    fields <- strsplit(line, "\t", fixed = TRUE)[[1L]][-1L]
    sub('^"(.*)"$', '\\1', fields)
  }

  sample_ids <- read_metadata("!Sample_geo_accession")
  stages <- read_metadata("!Sample_characteristics_ch1", '"Stage:')
  group <- factor(
    stages,
    levels = c(
      "Stage: mild (fibrosis stage 0-1)",
      "Stage: advanced (fibrosis stage 3-4)"
    ),
    labels = c("F0-F1", "F3-F4")
  )
  mild <- group == "F0-F1"
  advanced <- group == "F3-F4"
  description <- read_metadata("!Sample_description")

  stopifnot(
    identical(colnames(expression), sample_ids),
    !anyDuplicated(sample_ids),
    identical(dim(expression), c(54675L, 72L)),
    !anyNA(group),
    identical(as.integer(table(group)), c(40L, 32L)),
    all(description[mild] == "Gene expression data from mild NAFLD patient"),
    all(description[advanced] == "Gene expression data from advanced NAFLD patient"),
    all(read_metadata("!Sample_data_processing") == "GC-RMA"),
    all(read_metadata("!Sample_platform_id") == "GPL570"),
    is.numeric(expression),
    all(is.finite(expression))
  )

  cat("Biopsies by fibrosis stage:\n")
  print(table(group))

  # Screen for unusual samples using relative log expression and PCA.
  probe_medians <- apply(expression, 1L, median)
  rle <- expression - probe_medians
  rle_iqr <- apply(rle, 2L, IQR)
  rle_fence <- unname(quantile(rle_iqr, 0.75) + 1.5 * IQR(rle_iqr))
  flagged <- rle_iqr > rle_fence

  most_variable <- head(
    order(apply(expression, 1L, var), decreasing = TRUE), 1000L
  )
  pca <- prcomp(t(expression[most_variable, , drop = FALSE]))
  pca_coordinates <- pca$x[, 1:3]
  robust_pc_z <- sweep(pca_coordinates, 2L, apply(pca_coordinates, 2L, median))
  robust_pc_z <- sweep(robust_pc_z, 2L, apply(pca_coordinates, 2L, mad), "/")

  cat("PCA variance explained (%):\n")
  print(round(summary(pca)$importance[2L, 1:3] * 100, 2))
  cat("PCA screening flags:", sum(rowSums(abs(robust_pc_z) > 4) > 0L), "\n")
  cat("RLE screening flags:\n")
  print(rle_iqr[flagged])

  # Match GPL570 probes to genes and average eligible probes within each gene.
  ann_lines <- read_compressed_lines(annotation_path)
  ann_begin <- match("!platform_table_begin", ann_lines)
  ann_end <- match("!platform_table_end", ann_lines)
  stopifnot(is.finite(ann_begin), is.finite(ann_end), ann_end > ann_begin + 2L)

  annotation <- read.delim(
    annotation_path, skip = ann_begin, nrows = ann_end - ann_begin - 2L,
    check.names = FALSE, quote = "", colClasses = "character"
  )
  stopifnot(!anyDuplicated(annotation$ID))
  annotation <- annotation[match(rownames(expression), annotation$ID), ]
  stopifnot(identical(annotation$ID, rownames(expression)))

  symbols <- trimws(annotation[["Gene symbol"]])
  entrez <- trimws(annotation[["Gene ID"]])
  eligible <- !is.na(symbols) & nzchar(symbols) &
    !grepl("///", symbols, fixed = TRUE) &
    !is.na(entrez) & grepl("^[0-9]+$", entrez)

  targets <- c(PDGFRB = "5159", COL1A1 = "1277", ACTA2 = "59", TIMP1 = "7076")
  target_probes <- eligible & entrez %in% targets
  stopifnot(identical(
    symbols[target_probes],
    names(targets)[match(entrez[target_probes], targets)]
  ))

  average_probe_sets <- function(keep) {
    probe_counts <- table(entrez[keep])
    gene_sums <- rowsum(expression[keep, , drop = FALSE], entrez[keep])
    gene_sums / as.numeric(probe_counts[rownames(gene_sums)])
  }

  gene_expression <- average_probe_sets(eligible)
  stopifnot(all(targets %in% rownames(gene_expression)))

  # Fit the F3-F4 minus F0-F1 contrast and adjust across the four genes.
  design <- model.matrix(~ group)
  fit <- limma::eBayes(limma::lmFit(gene_expression, design))
  table_all <- limma::topTable(
    fit, coef = 2L, number = Inf, sort.by = "none",
    adjust.method = "none", confint = TRUE
  )

  result <- data.frame(
    gene = names(targets),
    probe_sets = as.integer(table(entrez[eligible])[targets]),
    F0_F1_mean = unname(rowMeans(gene_expression[targets, mild, drop = FALSE])),
    F3_F4_mean = unname(rowMeans(gene_expression[targets, advanced, drop = FALSE])),
    estimate = table_all[targets, "logFC"],
    CI_low = table_all[targets, "CI.L"],
    CI_high = table_all[targets, "CI.R"],
    p_value = table_all[targets, "P.Value"]
  )
  result$BH_p_value <- p.adjust(result$p_value, method = "BH")
  stopifnot(isTRUE(all.equal(
    result$estimate, result$F3_F4_mean - result$F0_F1_mean
  )))

  # Check results after separately excluding flagged samples and _x_at probes.
  fit_unflagged <- limma::eBayes(
    limma::lmFit(gene_expression[, !flagged], design[!flagged, ])
  )
  fit_without_x <- limma::eBayes(
    limma::lmFit(
      average_probe_sets(eligible & !grepl("_x_at$", rownames(expression))),
      design
    )
  )
  cat("Sensitivity checks:\n")
  print(data.frame(
    gene = names(targets),
    no_RLE_flags = unname(fit_unflagged$coefficients[targets, 2L]),
    no_x_at_probes = unname(fit_without_x$coefficients[targets, 2L])
  ), row.names = FALSE)

  result
})

# Plot the independent bulk result for PDGFRB.
bulk_pdgfrb <- subset(bulk_results, gene == "PDGFRB")
stopifnot(nrow(bulk_pdgfrb) == 1L)

plot(
  0, 1, type = "n", ylim = c(0.65, 1.35),
  xlim = range(c(0, bulk_pdgfrb$CI_low, bulk_pdgfrb$CI_high)),
  yaxt = "n", ylab = "",
  xlab = "F3-F4 minus F0-F1 (log2 expression)",
  main = "D. Bulk liver PDGFRB expression (GSE49541)"
)
abline(v = 0, col = "gray50", lty = 2)
with(bulk_pdgfrb, {
  segments(CI_low, 1, CI_high, 1, col = "#176381", lwd = 2)
  points(estimate, 1, col = "#176381", pch = 19)
})
print(
  bulk_pdgfrb[, c("gene", "estimate", "CI_low", "CI_high", "BH_p_value")],
  row.names = FALSE, digits = 5
)
```

看到 **F0–F1 = 40、F3–F4 = 32**，最后一行 PDGFRB 的 **`estimate = 0.27919`、`CI_low = 0.10771`、`CI_high = 0.45068`**，再加上图里零线右侧的一个点，就说明 **D 跑通了**。

</details>

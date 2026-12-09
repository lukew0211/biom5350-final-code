library(Matrix)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3L) {
  stop("Usage: Rscript build_compact.R AUTHOR.rds FAMILY.soft.gz NEW_OUTPUT.rds")
}
if (file.exists(args[3])) stop("Choose a new output path or move the prior output aside.")

soft <- readLines(gzfile(args[2]), warn = FALSE)
sample_start <- grep("^\\^SAMPLE = ", soft)
sample_end <- c(sample_start[-1L] - 1L, length(soft))
manifest <- do.call(rbind, lapply(seq_along(sample_start), function(i) {
  block <- soft[sample_start[i]:sample_end[i]]
  field <- function(prefix) {
    entry <- block[startsWith(block, prefix)]
    stopifnot(length(entry) == 1L)
    substring(entry, nchar(prefix) + 1L)
  }
  data.frame(
    GSM = field("^SAMPLE = "),
    donor = field("!Sample_title = "),
    group = field("!Sample_characteristics_ch1 = disease group: ")
  )
}))
stopifnot(nrow(manifest) == 48L, !anyDuplicated(manifest$donor))
manifest <- subset(manifest, group %in% c("eMASH", "aMASH"))

targets <- c("PDGFRB", "ACTA2", "COL1A1", "TIMP1")
obj <- readRDS(args[1])
meta <- attr(obj, "meta.data")
raw <- attr(attr(obj, "assays")[["RNA"]], "counts")
rm(obj)
stopifnot(inherits(raw, "dgCMatrix"),
          identical(rownames(meta), colnames(raw)),
          identical(dim(raw), c(24615L, 249233L)),
          all(targets %in% rownames(raw)),
          all(manifest$donor %in% meta$DonorID))

in_groups <- meta$DonorID %in% manifest$donor
cell_metadata <- meta[in_groups, c(
  "DonorID", "Disease_group", "Cell_type_broad",
  "Cell_type_detailed", "nCount_RNA"
)]
cell_metadata$GEO_group <- manifest$group[match(cell_metadata$DonorID, manifest$donor)]
stopifnot(all(as.character(cell_metadata$Disease_group) == cell_metadata$GEO_group))

hsc <- in_groups & !is.na(meta$Cell_type_broad) & meta$Cell_type_broad == "Stellate_cell"
hsc_donor <- factor(meta$DonorID[hsc], levels = manifest$donor)
manifest$hsc_nuclei <- as.integer(table(hsc_donor))
membership <- sparseMatrix(
  i = seq_along(hsc_donor), j = as.integer(hsc_donor), x = 1,
  dims = c(length(hsc_donor), nrow(manifest)),
  dimnames = list(NULL, manifest$donor)
)
marker_counts <- raw[targets, in_groups, drop = FALSE]
hsc_raw <- raw[, hsc, drop = FALSE]
hsc_pseudobulk <- hsc_raw %*% membership
stopifnot(
  identical(colnames(marker_counts), rownames(cell_metadata)),
  identical(colnames(hsc_pseudobulk), manifest$donor),
  identical(as.integer(Matrix::colSums(membership)), manifest$hsc_nuclei),
  sum(hsc_pseudobulk) == sum(hsc_raw)
)
saveRDS(list(manifest = manifest, cell_metadata = cell_metadata,
             marker_counts = marker_counts, hsc_pseudobulk = hsc_pseudobulk), args[3])
print(table(manifest$group))
print(dim(marker_counts))
print(dim(hsc_pseudobulk))

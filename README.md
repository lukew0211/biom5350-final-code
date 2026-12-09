# PDGFRB Expression in Human Liver Across MASH and Fibrosis Stages

Yixin (Luke) Wang · BIOM 5350

This analysis examines which human liver cell types express **PDGFRB**, whether expression within hepatic stellate cells (HSCs) differs between early and advanced MASH, and whether an independent bulk liver cohort shows a difference by fibrosis stage.

## Reproduce Figure 1 in CoCalc

1. In a CoCalc terminal, clone this repository.

   ```bash
   git clone https://github.com/lukew0211/biom5350-final-code.git
   ```

2. Verify that the following inputs are present in the designated course data folder.

   ```text
   ~/P00_Final_Project_Data/
   ├── pilot-compact.rds
   └── GSE49541/
       ├── GSE49541_series_matrix.txt.gz
       └── GPL570.annot.gz
   ```

3. Open `analysis.ipynb` with the R kernel. The course environment uses R 4.5.2. The Notebook uses `Matrix`, `edgeR`, `limma`, and `statmod`. For an R environment missing these packages, install `Matrix` and `statmod` from CRAN and `edgeR` and `limma` through Bioconductor.
4. Restart the R kernel and select **Run All**. The Figure 1 cell displays the plot and writes `figure-1-final.png` in the Notebook's working directory. The final cell prints the R environment. A copy of the [figure exported in CoCalc](figures/figure-1-final.png) is included for comparison.

Use the optional R environment variables `BIOM5350_COMPACT_RDS` and `BIOM5350_BULK_DATA` to set alternate locations for the compact RDS and the directory containing the two bulk files. The Panel A calculation is included in the Notebook.

### Expected output

| Panel | Check |
| --- | --- |
| A | The table has 96 cell type, gene, and stage combinations. HSC PDGFRB detection is about 45.6% in early and 44.1% in advanced MASH. |
| B | The primary model includes 8 early and 10 advanced donors. The PDGFRB log₂ fold change is −0.069 (95% CI −0.438 to 0.301). The sensitivity model includes 5 early and 10 advanced donors. |
| C | PDGFRB-detected HSCs account for 1.37% of retained nuclei in early and 2.04% in advanced MASH. The corresponding values for other cell types are 0.98% and 0.95%. |
| D | The bulk comparison includes 40 F0–F1 and 32 F3–F4 biopsies. The PDGFRB difference is +0.279 log₂ units (95% CI 0.108 to 0.451, BH-adjusted p = 0.00238). |

## Data sources and preparation

- **Panels A–C.** The compact RDS was prepared from the author-annotated human liver Seurat v4 object and GEO donor labels. It contains cell-level counts for the four target genes, cell metadata, and genome-wide HSC donor pseudobulk counts. [Hong et al.](https://pubmed.ncbi.nlm.nih.gov/40562914/) · [GSE289173](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE289173) · [Processed author data](https://zenodo.org/records/14586466)
- **Panel D.** The bulk analysis uses the processed GC-RMA series matrix and platform annotation. If needed, save both linked files under `GSE49541/` in the course data directory. [Moylan et al.](https://pubmed.ncbi.nlm.nih.gov/23913408/) · [Series matrix](https://ftp.ncbi.nlm.nih.gov/geo/series/GSE49nnn/GSE49541/matrix/GSE49541_series_matrix.txt.gz) · [GPL570 annotation](https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPLnnn/GPL570/annot/GPL570.annot.gz)

### Rebuild the compact RDS from source

Extract `MASLD_snRNA_seq_seurat_v4.rds` from the [Zenodo archive](https://zenodo.org/records/14586466) and download the [GSE289173 family SOFT file](https://ftp.ncbi.nlm.nih.gov/geo/series/GSE289nnn/GSE289173/soft/GSE289173_family.soft.gz). Run the following from the repo in an R environment with enough memory to load the full author object.

```bash
Rscript --vanilla build_compact.R \
  MASLD_snRNA_seq_seurat_v4.rds GSE289173_family.soft.gz pilot-compact.rds
```

Place the resulting RDS in the course data folder or point the Notebook to it through `BIOM5350_COMPACT_RDS`.

## AI use

I started with a bulk liver comparison and questioned what parallel changes in PDGFRB and the other fibrosis markers could establish. I shifted the main analysis to ask where PDGFRB is detected and whether its expression changes within hepatic stellate cells. I kept the independent bulk cohort as a tissue-level comparison, ran the R Notebook in CoCalc, and exported Figure 1.

I used ChatGPT and Codex to explore analysis options, run a local feasibility pilot, draft and debug R and plotting code, check reproducibility, and draft portions of the report. The [implementation plan](implementation-plan.md) documents the workflow. The [selected project prompts and responses](ai-history/) include English translations and the corresponding Chinese excerpts.

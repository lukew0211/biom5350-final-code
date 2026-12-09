# Implementation plan

## Original question and change in scope

The student began with GSE49541 to compare bulk liver PDGFRB expression between F3–F4 and F0–F1 fibrosis, alongside ACTA2, COL1A1, and TIMP1. After the AI-assisted feasibility run, the student questioned what parallel differences in group means could establish about the relationship between PDGFRB and the other markers. The main analysis moved to GSE289173 and distinguished two questions the student articulated during planning: where the markers are detected, and how their expression differs within HSCs by MASH stage. The student kept GSE49541 as an independent comparison at the tissue level. See the [original planning exchanges](ai-history/01-design-and-planning.md).

## Inputs through Figure 1

1. **Prepare the single-nucleus input.** Match the GEO sample manifest to the author Seurat object by donor. Keep the author-defined early and advanced MASH groups. Export the four marker counts, nucleus metadata, and raw gene counts summed across HSC nuclei within each donor. Preserve the compact-build recipe for evaluators with enough memory for the full object.
2. **Locate the four markers (A).** Exclude suspected doublets, unidentified nuclei, and nuclei with zero total counts. Within each donor and cell type, calculate the fraction of nuclei with a nonzero count and the mean log-normalized expression. Average those summaries equally across donors within each stage and cell type.
3. **Compare expression within HSCs (B).** Use each donor as the biological replicate. Filter pseudobulk counts with edgeR and apply TMM normalization before fitting a stage-only limma-voom model. Use at least 20 HSC nuclei per donor in the primary model and at least 50 in a sensitivity analysis. Report advanced-minus-early effects, individual 95% confidence intervals, and Benjamini–Hochberg adjustment across the four target genes within each analysis.
4. **Describe the composition of detected nuclei (C).** Within the primary donor set, use all retained nuclei per donor as the denominator. Calculate the fraction of those nuclei that are PDGFRB-detected HSCs and the fraction that are PDGFRB-detected nuclei of other types. Average each fraction across donors by stage. This exploratory comparison describes the captured nuclei.
5. **Compare bulk liver expression (D).** Use the GSE49541 processed microarray matrix and GPL570 annotation. Inspect PCA and RLE, average eligible probe sets per gene, and model F3–F4 minus F0–F1 with limma. Check the effect after excluding RLE-flagged samples or potentially cross-hybridizing probe sets. Show PDGFRB in Figure 1D and retain the four-marker testing context in the Notebook.
6. **Reproduce the final figure.** Render A–D in one figure from the analysis objects. Save the PNG used in the report and record the R session. Follow the README from a fresh kernel to verify the output against the supplied figure. The [analysis discussions](ai-history/02-analysis-and-figure.md) record how the comparison and final panels were chosen.

## Student and AI roles

The student requested a sensitivity-analysis explanation for the 20- and 50-nucleus cutoffs and asked to integrate the bulk comparison into the existing R Notebook. The student ran the Notebook and exported the four-panel Figure 1 in CoCalc. ChatGPT and Codex proposed analysis options, ran a local feasibility pilot, provided and debugged R and plotting code, checked reproducibility, and assisted with the report draft. The student's interpretation and final report are their responsibility.

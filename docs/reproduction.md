# Reproduction and repository guide

## Recorded environment

The original analysis used Nextflow 26.10.4, Singularity 4.5.1, R 4.4.3, DESeq2 1.46.0, and fgsea 1.32.4 on BU SCC. The full recorded package session is included in `rnaseq-analysis.html`. Typed Nextflow processes require a compatible Nextflow installation. The portfolio connection check uses Nextflow 26.04.6.

The modules declare containers under `ghcr.io/bu-cds-bf528/`. Their tags are `latest`, so the tags alone do not lock the historical image contents. The retained execution report provides run provenance. STAR processes request AVX2-capable nodes in the BU cluster profile.

## Pipeline inputs

The sample sheet has columns `name,r1,r2`, with one row per paired-end sample. `full_samplesheet.csv` and `subset_samplesheet.csv` retain the original cluster paths. Use an edited copy with absolute paths on your own system.

```csv
name,r1,r2
control_rep1,/path/to/control_rep1_R1.fastq.gz,/path/to/control_rep1_R2.fastq.gz
```

The recorded experiment has `control_rep1`, `control_rep2`, `control_rep3`, `exp_rep1`, `exp_rep2`, and `exp_rep3`. Keep these names when reproducing the supplied R analysis because the metadata construction expects those six columns in control-then-experimental order.

Use matching GRCh38 primary-assembly FASTA and GENCODE v45 primary-assembly GTF files. Pass paths explicitly to override the BU-specific defaults.

```bash
nextflow run main.nf -profile cluster,singularity \
  --full_reads /absolute/path/to/samples.csv \
  --genome /absolute/path/to/GRCh38.primary_assembly.genome.fa \
  --gtf /absolute/path/to/gencode.v45.primary_assembly.annotation.gtf \
  --outdir results -resume
```

For the original subset data, pass `--full_reads subset_samplesheet.csv`. `main.nf` reads the `full_reads` parameter, including when that parameter points to a subset sheet. `local,singularity` selects local execution on a compatible Linux host. The cluster profile uses SGE, the `bf528` allocation, and the `omp` parallel environment. Adjust those settings for another cluster.

## Published outputs

| Output | Purpose |
| --- | --- |
| `results/counts_matrix.csv` | Raw integer gene counts across samples |
| `results/gene_id_name.tsv` | GENCODE gene-ID/name mapping |
| `results/multiqc_report.html` | Combined FastQC and STAR QC |

The index, BAMs, individual QC files, and VERSE outputs remain in Nextflow task directories under `work/`. Retain these files for inspection or cached resumption. A six-sample run has 28 tasks across seven processes.

## R analysis

Run or render `rnaseq-analysis.Rmd` from the repository root after generating the count matrix and gene mapping. Required packages include tidyverse, DESeq2, fgsea, pheatmap, knitr, and rmarkdown. The source uses `gene_sets/c2.cp.v2026.2.Hs.symbols.gmt` for canonical-pathway analysis and saved directional DAVID tables under `analysis_results/`.

```r
rmarkdown::render("rnaseq-analysis.Rmd")
```

The analysis filters genes to at least ten counts in at least three samples. DESeq2 uses raw integer counts, `design = ~ condition`, and an experimental-versus-control contrast. The exploratory significance threshold is BH-adjusted p < 0.05. Publication comparison extracts DESeq2 results separately with `alpha = 0.01`, including threshold-specific independent filtering, and uses adjusted p < 0.01, while the publication's FDR procedure differs. DAVID uses directional significant-gene lists and a custom eligible-gene background. fgsea uses the full eligible log2-fold-change ranking.

Rendering the source regenerates files in `analysis_results/`. The committed HTML preserves figures and outputs from the recorded analysis. Its presentation was edited during portfolio cleanup without recalculating the biological results. The raw count matrix and mapping needed for a full R rerun are not committed.

## Retained evidence

- `analysis_results/` contains DESeq2 results, fgsea results, DAVID enrichment tables, and the directional gene lists and background needed to interpret them.
- `run_reports/full-report.html` retains the original completed Nextflow run, including cached tasks and execution metrics.
- `validation/` contains small fixtures for the count-concatenation and GTF-mapping utilities.
- `figures/volcano.png` is extracted from the recorded HTML report and uses the publication-comparison threshold.
- `gene_sets/` contains the canonical-pathway collection referenced by the R source. The unused broader C2 collection was removed.

Subset retry reports, the instructor's example execution report, and a stray cluster module listing were removed from the working tree. Their earlier versions remain in the Git history.

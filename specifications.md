# RNA-seq Pipeline Specifications

## Purpose and scope

Process paired-end RNA-seq reads from six human cell-line samples into a gene-count matrix and QC report, then analyze condition-associated expression and pathway differences in R. The recorded analysis concerns TYK2 loss during pancreatic endocrine development.

## Processing workflow

| Process | Input | Output |
| --- | --- | --- |
| FASTQC | One FASTQ per task | HTML and ZIP quality reports |
| PARSE_GTF | GENCODE GTF | Gene-ID/name mapping |
| STAR_INDEX | GRCh38 FASTA and matching GTF | Shared STAR index |
| STAR_ALIGN | Paired reads and index | Sample BAM and final alignment log |
| MULTIQC | FastQC ZIPs and STAR logs | Aggregated QC report |
| VERSE | Sample BAM and GTF | Per-sample exon/gene counts |
| CONCAT_CTS | All sample count files | Raw count matrix joined by gene ID |

[Workflow diagram](workflow-diagram.svg)

The sample-sheet fields are `name,r1,r2`. The current entry point uses `params.full_reads`. Reference inputs use `params.genome` and `params.gtf`. `params.outdir` sets the published-output directory, defaulting to `results/`.

## Recorded tools

| Tool | Version in the recorded analysis |
| --- | --- |
| Nextflow | 26.10.4 |
| Singularity | 4.5.1 |
| FastQC | 0.12.1 |
| STAR | 2.7.11b |
| VERSE | 0.1.5 |
| MultiQC | 1.33 |
| Python / Pandas | 3.14.3 / 3.0.1 |
| R / DESeq2 | 4.4.3 / 1.46.0 |
| fgsea | 1.32.4 |
| Reference / annotation | GRCh38 / GENCODE v45 |
| MSigDB canonical pathways | v2026.2 |

Container tags use `latest`. These version records describe the original run and do not independently lock future container contents. Detailed R package versions are retained in the rendered report.

## Resources

The BU cluster profile uses SGE and the `bf528` allocation. FastQC requests four CPUs. GTF parsing, MultiQC, VERSE, and count concatenation request one CPU. STAR indexing and alignment request 16 CPUs, `mem_per_core=4G`, and an AVX2-capable node. The local profile limits concurrent CPU allocation to one.

## Analysis and validation

The recorded raw-count matrix contains 63,241 unique genes and six sample columns. Counts are joined by gene ID, with checks for duplicate IDs, inconsistent gene sets, missing entries, and nonnegative integers. The GTF utility preserves gene-ID version suffixes and rejects conflicting mappings.

Count filtering retains 20,579 genes with at least ten counts in at least three samples. DESeq2 uses `design = ~ condition` and an experimental-versus-control contrast. At BH-adjusted p < 0.05, the saved table contains 570 upregulated and 674 downregulated genes. The saved fgsea results contain 32 significant pathways among 4,275 tested at adjusted p < 0.05.

Experimental replicate 3 is atypical in PCA and sample-distance analysis. All six samples are retained, and the report discusses limitations from sample heterogeneity and missing covariates. Publication-comparison analyses use a stricter adjusted-p threshold and acknowledge differences from the paper's FDR procedure.

The original full-run execution report is retained under `run_reports/`. Synthetic stub checks verify task connections and output publication. They create placeholder outputs. Full biological reproduction requires the external reads, reference files, raw counts, and matching analysis environment.

See [reproduction instructions](docs/reproduction.md) and the [analysis source](rnaseq-analysis.Rmd).

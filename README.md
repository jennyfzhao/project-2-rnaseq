# RNA-seq Analysis of TYK2 Loss During Pancreatic Endocrine Development

A Nextflow and R workflow for paired-end RNA-seq processing, differential expression, and pathway enrichment in human iPSC-derived pancreatic endocrine precursors.

**Biological question** — How does TYK2 loss affect gene-expression programs associated with pancreatic endocrine development?

The analysis compares three control and three experimental samples. DESeq2 identified **1,244 differentially expressed genes** at adjusted p < 0.05, with extracellular-matrix functions enriched among upregulated genes and developmental/neuronal annotations associated with lower expression.

![Volcano plot of experimental-versus-control expression differences](figures/volcano.png)

The volcano plot uses the stricter adjusted p < 0.01 threshold for comparison with the original publication. The main exploratory analysis uses adjusted p < 0.05.

## My contributions

- Connected the Nextflow processing workflow, including STAR indexing/alignment, VERSE quantification, MultiQC aggregation, and count-matrix generation.
- Wrote Python utilities to extract gene identifiers from GTF annotations and combine sample counts by gene ID, with checks for duplicate IDs, inconsistent gene sets, and invalid counts.
- Performed DESeq2 analysis, sample-level QC, directional DAVID enrichment, and ranked fgsea analysis.
- Interpreted an atypical experimental replicate and compared the expression and pathway results with the published TYK2 study.

The project uses the workflow scaffold, report template, and tool containers supplied through Boston University's BF528 course. The commit history retains that foundation and the subsequent implementation.

## Key results

| Measure | Result |
| --- | --- |
| Design | Three control and three experimental samples |
| Genes retained after count filtering | 20,579 of 63,241 |
| Upregulated genes, adjusted p < 0.05 | 570 |
| Downregulated genes, adjusted p < 0.05 | 674 |
| Significant fgsea pathways, adjusted p < 0.05 | 32 of 4,275 tested |
| Publication-comparison threshold, adjusted p < 0.01 | 329 upregulated and 402 downregulated |

The publication-comparison counts come from a separate DESeq2 `results(alpha = 0.01)` extraction, which recalculates independent filtering for that threshold.

Experimental replicate 3 showed an atypical PCA and sample-distance profile. All six samples were retained. The analysis discusses sample heterogeneity, limited covariate metadata, and the difference between enrichment and measured pathway activity.

Explore the [analysis source](rnaseq-analysis.Rmd), [rendered report](rnaseq-analysis.html), and [saved result tables](analysis_results/). Download the HTML report to view its figures, tables, code, and recorded R session information in a browser.

## Workflow

FastQC → STAR indexing and alignment → VERSE gene counts → count-matrix assembly → DESeq2 → DAVID and fgsea.

MultiQC aggregates read and alignment QC. The workflow also extracts a gene-ID/name mapping from the matching GENCODE annotation. [View the workflow diagram](workflow-diagram.svg).

## Run and inspect

The original workflow ran on BU SCC using Singularity containers. Raw reads, reference files, and the workflow-generated count matrix are external inputs. The committed results and rendered report can be inspected immediately.

```bash
git clone https://github.com/jennyfzhao/project-2-rnaseq.git
cd project-2-rnaseq
nextflow run main.nf -profile cluster,singularity \
  --full_reads /absolute/path/to/samples.csv \
  --genome /absolute/path/to/GRCh38.primary_assembly.genome.fa \
  --gtf /absolute/path/to/gencode.v45.primary_assembly.annotation.gtf
```

- [Setup, inputs, outputs, and analysis reproduction](docs/reproduction.md)
- [Pipeline specifications](specifications.md)
- [Original full-run execution report](run_reports/full-report.html)

The saved DESeq2 and fgsea results support the summary above. Pipeline cleanup is checked with synthetic inputs. The full sequencing and R analyses have not been rerun during this portfolio revision.

## Reference

Chandra et al. (2022). *The type 1 diabetes gene TYK2 regulates β-cell development and its responses to interferon-α.* Nature Communications. [Read the study](https://doi.org/10.1038/s41467-022-34069-z).

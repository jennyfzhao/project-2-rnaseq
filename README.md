# RNA-seq Analysis of TYK2 Loss During Pancreatic Endocrine Development

A Nextflow and R workflow for paired-end RNA-seq processing, differential expression, and pathway enrichment in human iPSC-derived pancreatic endocrine precursors.

**Biological question** — How does TYK2 loss affect gene-expression programs associated with pancreatic endocrine development?

The analysis compares three control and three experimental samples. DESeq2 identified **1,244 differentially expressed genes** at adjusted p < 0.05, with extracellular-matrix functions enriched among upregulated genes and developmental/neuronal annotations associated with lower expression.

![Volcano plot of experimental-versus-control expression differences](figures/volcano.png)

The exploratory gene analysis and DAVID input lists use BH-adjusted p < 0.05. The volcano plot and publication-comparison counts use BH-adjusted p < 0.01. Enrichment results use pathway-adjusted p < 0.05.

## Analysis approach

I first performed a **blind analysis** using anonymized control and experimental labels, interpreting QC, differential expression, and enrichment before reviewing the perturbation and original study. I then performed an **informed analysis**, using the TYK2 study to contextualize the findings and compare them with the published results.

## My contributions

- Built the modular Nextflow workflow to preserve paired-read and sample identity through STAR alignment, VERSE quantification, and MultiQC reporting.
- Wrote a count-matrix utility that joins genes by ID across differently ordered files and rejects duplicate IDs, inconsistent gene sets, missing values, and invalid counts. Wrote a GTF parser that preserves versioned gene IDs and checks conflicting names.
- Analyzed raw counts with a condition-only DESeq2 model, defined an eligible-gene background for directional DAVID enrichment, and used the full eligible ranking for fgsea.
- Used PCA, sample distances, assigned counts, and normalization factors to assess an atypical replicate and document its retention during blind analysis, then compared the findings with the TYK2 study during informed analysis.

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

Experimental replicate 3 separated from the other experimental samples in PCA and sample-distance analysis. Its assigned-count depth and size factor were comparable, providing no clear technical basis for exclusion. All six samples were retained, with the differing profile limiting confidence in a consistent condition effect.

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

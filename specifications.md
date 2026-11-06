# Provided Diagram

```mermaid
flowchart TD
    samplesheet[/"Samplesheet (CSV)<br/>paired-end FASTQ reads"/]
    genome[/"Reference genome FASTA"/]
    gtf[/"GTF annotation"/]

    samplesheet --> fastqc["FASTQC"]
    genome --> index["STAR genomeGenerate"]
    gtf --> index
    samplesheet --> align["STAR align"]
    index --> align
    align -->|BAM| verse["VERSE"]
    gtf --> verse
    verse --> concat["Concatenate VERSE counts"]
    gtf --> parse["Parse GTF<br/>(gene IDs → gene names)"]

    fastqc --> multiqc["MultiQC"]
    align -->|logs| multiqc

    multiqc --> multiqc_out[("MultiQC report")]
    concat --> counts_out[("Counts matrix")]
    parse --> map_out[("Gene ID / name mapping")]
```


# Objective

This workflow will process paired-end RNA-seq data from six human cell-line samples, consisting of three control samples and three experimental samples. It will assess sequencing quality with FastQC, build a reference genome index with STAR, align paired-end reads with STAR, and quantify gene-level expression using VERSE. It will combine sequencing and alignment quality metrics into a MultiQC report, combine per-sample counts into one gene-count matrix, and extract an Ensembl gene-ID-to-gene-name mapping from the matching GTF annotation. The workflow will be implemented in Nextflow using course-provided containers executed through Singularity.

# Inputs

- Development samplesheet: `subset_samplesheet.csv`, which is accessed through `params.subset_reads`
- Full-data samplesheet: `full_samplesheet.csv`, which is accessed through `params.full_reads` and later used in the full-data stage.
- Samplesheet columns: `name`, `r1`, `r2`
- Samples: 3 control and 3 experimental samples, a total of 6 samples
- Sequencing files: 12 gzipped FASTQs: 1 R1 and 1 R2 per sample
- Reference genome: GRCh38 primary assembly FASTA, accessed through `params.genome`
- Annotation: GENCODE v45 primary assembly GTF, which is accessed through `params.gtf`


- Downstream R-markdown notebook inputs: the published raw-count matrix, gene-ID/name mapping, and condition labels for three control and three experimental samples.
- Gene sets: human MSigDB v2026.2 C2 canonical pathways, `c2.cp.v2026.2.Hs.symbols.gmt`.
- Phase 2 enrichment inputs: saved DAVID upregulated and downregulated result tables (`analysis_results/david_upregulated.csv` and `analysis_results/david_downregulated.csv`).


# Outputs

Per Sample:
- 2 FastQC HTML reports, 1 for each mate
- 2 FastQC ZIP files, 1 for each mate
- 1 STAR alignment BAM file
- 1 STAR final alignment log ending in `.Log.final.out`
- 1 VERSE gene-count file ending in `.exon.txt`

Per pipeline run:
- 1 STAR index directory shared by all samples
- 1 Ensembl gene-ID-to-gene-name mapping file
- 1 `multiqc_report.html` aggregating FastQC and STAR metrics
- 1 combined raw-count matrix with genes as rows and six sample-count columns, plus a gene-ID identifier column when saved as a delimited file.

Downstream notebook outputs:
- Before/after count-distribution plots, a sample PCA plot, and a sample-distance heatmap.
- DESeq2 results (`analysis_results/deseq2_results.csv`), the top-ten gene table, and directional significant-gene summaries.
- DAVID input symbol lists and custom background; DAVID enrichment summaries.
- Saved fgsea results (`analysis_results/fgsea_results.rds`), enrichment tables, and a top-15 pathway plot.
- Phase 2 volcano and Reactome plots, paper-comparison tables, and the rendered HTML report with R session information.

# Pipeline Steps

## Pipeline Table

| Step | Input type | Depends on |
|---|---|---|
| FastQC | Record containing sample name and 1 FASTQ path | Input samplesheet |
| GTF parsing | GTF path | Supplied annotation |
| STAR genome indexing | Record containing FASTA and GTF paths | Supplied references |
| STAR alignment | Paired-sample record and STAR index directory | Input samplesheet and STAR genome indexing |
| MultiQC | List of FastQC ZIP paths and STAR final-log paths | FastQC and STAR alignment |
| VERSE quantification | STAR output record containing sample name, BAM and log paths; separate GTF path | STAR alignment and supplied annotation |
| Counts concatenation | List of all 6 VERSE count-file paths | VERSE quantification |

# Development Workflow

Every process will define a stub block that creates placeholder outputs matching its output declaration. During development, the workflow will be run with `-stub` to check channel connections, task counts, and output naming before executing real tools. Sample-specific placeholders will retain sample identity. FastQC placeholders will use the FASTQ basename so R1 and R2 outputs remain distinct. The STAR-index stub will create a directory. Successful stub execution will validate workflow structure but will not establish that real alignments, counts, or QC results are correct. Real execution will first be validated using the supplied subset data. The complete workflow passed stub testing with 28 tasks. Real execution on the subset data subsequently completed, including all seven processing stages.

# Environment and Reproducibility
For this project, we are switching over to using Docker containers through Singularity.

| Tool | Env file | Version |
|---|---|---|
| FastQC | `ghcr.io/bu-cds-bf528/fastqc:latest` | 0.12.1 |
| MultiQC| `ghcr.io/bu-cds-bf528/multiqc:latest` | 1.33 |
| STAR | `ghcr.io/bu-cds-bf528/star:latest` | 2.7.11b |
| VERSE | `ghcr.io/bu-cds-bf528/verse:latest` | 0.1.5 |
| Pandas/Python | `ghcr.io/bu-cds-bf528/pandas:latest` | Pandas 3.0.1; Python 3.14.3 |
| Nextflow | SCC Conda environment: `nextflow_latest` | 26.10.4 |
| Singularity | `work/singularity/` | 4.5.1-1.el8 |
| R | SCC R session | 4.4.3 |
| DESeq2 | R session | 1.46.0 |
| fgsea | R session | 1.32.4 |
| tidyverse | R session | 2.0.0 |
| ggplot2 | R session | 3.5.1 |
| pheatmap | R session | 1.0.12 |
| dplyr | R session | 1.1.4 |
| tidyr | R session | 1.3.1 |
| tibble | R session | 3.2.1 |
| stringr | R session | 1.5.1 |
| readr | R session | 2.1.5 |
| knitr | R session | 1.49 |
| rmarkdown | R session | 2.29 |
| Reference genome | Supplied human primary-assembly FASTA | GRCh38 |
| Gene annotation | Supplied primary-assembly GTF | GENCODE v45 |
| MSigDB | Human C2 canonical-pathway gene-symbol GMT | v2026.2 |
| DAVID | Web-based overrepresentation analysis | Knowledgebase v2026_2 |


# Resource Requirements

| CPUs | RAM | Label | Process |
|---|---|---|---|
| 4 | Not needed | `process_low` | FASTQC |
| 1 | Not needed | `process_single` | PARSE_GTF |
| 16 | mem_per_core=4G; nominal 64 GB share across 16 slots | `process_high` | STAR_INDEX |
| 16 | mem_per_core=4G; nominal 64 GB share across 16 slots | `process_high` | STAR_ALIGN |
| 1 | Not needed | `process_single` | MULTIQC |
| 1 | Not needed | `process_single` | VERSE |
| 1 | Not needed | `process_single` | CONCAT_CTS |
Resource choices were guided by the instructor-provided report, report-20261008-65645281.html. In that reference run, STAR indexing and alignment each received 16 CPUs and reached maximum virtual-memory usage of approximately 38.5 GiB and 31.1 GiB, respectively. These are measured usage values, not explicit memory requests recorded in the reference report.

The current workflow assigns 16 CPUs and mem_per_core=4G to both STAR processes, providing a nominal 64 GB memory share. Both processes also request AVX2-capable nodes. An initial indexing task failed with an illegal-instruction error; the retry with the AVX2 requirement completed indexing and all six alignments successfully.

VERSE requests one CPU in the current workflow, compared with eight allocated in the reference run. The reference command did not explicitly increase counting threads. Actual usage from the current subset-run report remains to be reviewed.

# Success Criteria

The stub-run correctly produces named placeholder outputs for each row in the original CSV.

- The input channels contain six paired-sample records and twelve individual-FASTQ records.
- All seven processes pass stub execution, producing 28 tasks with correctly named outputs and no filename collisions.
- Real execution completes successfully on all six subset samples.
- FastQC produces twelve HTML reports and twelve ZIP files.
- STAR produces one shared index, six BAM files and six final alignment logs.
- VERSE produces six gene-count files.
- The combined matrix contains 63,241 unique gene IDs and six correctly named sample-count columns, with nonnegative integer counts and no missing values. Every matrix entry matches its original VERSE output.
- The gene mapping contains 63,241 entries, preserves gene-ID versions, and agrees with inspected GTF entries.
- MultiQC includes all twelve FASTQ inputs and all six STAR samples.

Additional downstream success criteria:
- Count filtering retains 20,579 of 63,241 genes using at least 10 counts in at least three samples; raw integer counts are used for DESeq2.
- Sample metadata row names match count-matrix column names; all six samples remain in the condition-only model.
- PCA and distance plots are inspected and experimental replicate 3 is documented as atypical.
- DESeq2 produces an experimental-versus-control contrast, a top-ten table, and separate up/down counts at adjusted p < 0.05.
- DAVID uses separate directional lists and an explicitly defined custom background.
- fgsea uses the C2 canonical collection and a full eligible ranking without DE-significance filtering, and produces significant-pathway summaries and a plot.
- Phase 2 includes both requested comparison figures and counts at adjusted p < 0.01, with the different multiple-testing methods acknowledged.


# Out of Scope

The Week 1 processing workflow does not perform count filtering, normalization, differential-expression testing, gene-set enrichment analysis, or comparison with the original publication. These analyses belong to later project stages. Subset-data QC results are used to validate workflow behavior rather than support biological conclusions.

# Validation Table

For differential expression, include the model design used in DESeq2 in place of the parameter
justification.

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Sequencing quality control | Run FastQC separately on each mate using allocated threads and default analysis settings | Medium | All twelve FastQC tasks produced HTML and ZIP outputs. MultiQC includes all twelve inputs |
| Genome indexing | Use the supplied matching GRCh38 FASTA and GENCODE v45 GTF, STAR defaults, and allocated threads | High | Real indexing completed successfully after requesting an AVX2-capable node. The resulting index was used successfully by all six alignment tasks |
| Alignment | Align R1 and R2 together; decompress gzipped inputs with zcat; produce unsorted BAMs and sample-specific final logs. Leave other alignment settings at defaults | High | All six alignment tasks completed and produced BAMs and final logs. MultiQC includes all six samples |
| Quantification | Use the matching GTF and required VERSE -S option for paired-end BAMs not sorted by read name; retain other defaults | Medium | All six VERSE tasks completed. Each output contains gene IDs and nonnegative integer counts; identical gene-ID sets were confirmed during matrix validation |
| Counts concatenation | Use Pandas to align counts by gene ID, preserve raw counts, and reject duplicate IDs, inconsistent gene sets or invalid counts | High | Matrix contains 63,241 unique gene IDs and six sample columns. Every entry was compared with its source VERSE file and matched. A separate test with reordered gene rows also passed |
| GTF parsing | Extract gene_id and gene_name from gene entries in the supplied GTF, preserving version suffixes | High | The full-annotation task completed and produced 63,241 mapping rows. Three test mappings and the beginning of the full output matched inspected annotation entries |
| QC aggregation & reporting | Aggregate all FastQC ZIP files and STAR final alignment logs using MultiQC defaults | High | Confirmed that the input collection contains 18 files. Inspected the generated report and verified FastQC results for all 12 FASTQs and STAR alignment results for all six samples, with no missing sample identities |
| Differential Expression |  | `design = ~ condition`; control reference; contrast `c("condition", "experimental", "control")`. Wald testing on raw counts with default size-factor/dispersion estimation, independent filtering, and outlier handling; Phase 1 `alpha = 0.05`, BH-adjusted p < 0.05, no fold-change cutoff | Medium | Sample metadata matched count-matrix columns. At adjusted p < 0.05, DESeq2 identified 570 upregulated and 674 downregulated genes. PCA and sample-distance plots showed experimental replicate 3 was atypical; all six samples were retained |
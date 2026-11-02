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

> *Delete this instruction block once you've completed this section.*
- Development samplesheet: `subset_samplesheet.csv`, which is accessed through `params.subset_reads`
- Full-data samplesheet: `full_samplesheet.csv`, which is accessed trhough `params.full_reads` and later used in the full-data stage.
- Samplesheet columns: `name`, `r1`, `r2`
- Samples: 3 control and 3 experimental samples, a total of 6 samples
- Sequencing files: 12 gzipped FASTQs: 1 R1 and 1 R2 per sample
- Reference genome: GRCh38 primary assembly FASTA, accessed through `params.genome`
- Annotation: GENCODE v45 primary assembly GTF, which is accessed through `params.gtf`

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

# Pipeline Steps

## Pipeline Table

| Step | Input type | Depends on |
|---|---|---|
| FastQC | Record containing sample name and 1 FASTQ path | Input samplesheet |
| GTF parsing | GTF path | Supplied annotation |
| STAR genome indexing | Record containing FASTA and GTF paths | Supplied references |
| STAR alignment | Paired-sample record and STAR index directory | Input samplesheet and STAR genome indexing |
| MultiQC | List of FastQC ZIP paths and STAR final-log paths | FastQC and STAR alignment |
| VERSE quantification | STAR output record containing sample identity and BAM and separate GTF path | STAR alignment and supplied annotation |
| Counts concatenation | List of all 6 VERSE count-file paths | VERSE quantification |

# Development Workflow

Every process defines a `stub:` run that produces placeholder output files. All of
the stub runs should use the name from the CSV to identify outputs by their species
of origin.

Every process will define a stub block that creates placeholder outputs matching its output declaration. During development, the workflow will be run with `-stub` to check channel connections, task counts, and output naming before executing real tools. Sample-specific placeholders will retain sample identity. FastQC placeholders will use the FASTQ basename so R1 and R2 outputs remain distinct. The STAR-index stub will create a directory. Successful stub execution will validate workflow structure but will not establish that real alignments, counts, or QC results are correct. Real execution will first be validated using the supplied subset data.

# Environment and Reproducibility
For this project, we are switching over to using Docker containers through Singularity.

> **Instructions:** Look at the [Pipeline Containers](https://github.com/bu-cds-bf528/pipeline_containers)
> repository and fill in which versions of tools were used in your pipeline.
>
> *Delete this instruction block once you've completed this section.*


| Tool | Env file | Version |
|---|---|---|
| FastQC | ghcr.io/bu-cds-bf528/fastqc:latest |  |
| MultiQC| ghcr.io/bu-cds-bf528/multiqc:latest |  |
| STAR | ghcr.io/bu-cds-bf528/star:latest |  |
| VERSE | ghcr.io/bu-cds-bf528/verse:latest |  |
| Pandas/Python | ghcr.io/bu-cds-bf528/pandas:latest |  |
| Biopython/Python | ghcr.io/bu-cds-bf528/biopython:latest |  |
| Nextflow | | 26.10.4 |


# Resource Requirements

| CPUs | RAM | Label | Process |
|---|---|---|---|
| 4 | N/A | `process_low` | FASTQC |
| 1 | N/A | `process_single` | PARSE_GTF |
| 16 | mem_per_core=4G, 64GB | `process_high` | STAR_INDEX |
| 16 | mem_per_core=4G, 64GB | `process_high` | STAR_ALIGN |
| 1 | N/A | `process_single` | MULTIQC |
| 1 | N/A | `process_single` | VERSE |
| 1 | N/A | `process_single` | CONCAT_CTS |
Resource choices were guided by the instructor-provided execution report. STAR indexing and alignment used 16 CPUs and reached peak virtual-memory values of approximately 38.5 GiB and 31.1 GiB, respectively. Both STAR processes request 16 slots with mem_per_core=4G to provide memory headroom. They also request AVX2-capable nodes after an initial STAR indexing task failed with an illegal-instruction error. The retry progressed through genome and annotation loading into suffix-array construction. Actual resource usage and task completion will be reviewed in the subset-run execution report.

The STAR CPU allocations match the reference run. The STAR memory request provides headroom above its measured indexing and alignment memory usage. Both STAR processes additionally request AVX2-capable nodes following an illegal-instruction failure.

VERSE currently requests one CPU, whereas the reference run allocated eight. The reference VERSE command did not explicitly increase its counting threads, so its eight-CPU allocation is not treated as evidence that eight CPUs are required. Resource choices will be reviewed against the current workflow’s execution report after completion.

# Success Criteria

The stub-run correctly produces named placeholder outputs for each row in the original CSV.

# Out of Scope


# Validation Table

For differential expression, include the model design used in DESeq2 in place of the parameter
justification.

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Sequencing quality control |  |  |  |
| Genome indexing |  |  |  |
| Alignment |  |  |  |
| Quantification |  |  |  |
| Counts concatenation |  |  |  |
| GTF parsing |  |  |  |
| QC aggregation & reporting |  |  |  |
| Differential Expression | | | |
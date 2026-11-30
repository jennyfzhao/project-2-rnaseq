#!/usr/bin/env nextflow

nextflow.enable.types = true

// Modular read processing, quantification, and QC aggregation.
include { FASTQC } from './modules/fastqc/main.nf'
include { PARSE_GTF } from './modules/parse_gtf/main.nf'
include { STAR_INDEX } from './modules/star_index/main.nf'
include { STAR_ALIGN } from './modules/star_align/main.nf'
include { MULTIQC } from './modules/multiqc/main.nf'
include { VERSE } from './modules/verse/main.nf'
include { CONCAT_CTS } from './modules/concat_cts/main.nf'

workflow {
    main:

    // FASTQC
    // Read the samplesheet and create one record per sample
    samples_ch = channel
        .fromPath(params.full_reads, checkIfExists: true)
        .splitCsv(header: true)
        .map { row ->
            record(
                name: row.name,
                r1: file(row.r1, checkIfExists: true),
                r2: file(row.r2, checkIfExists: true)
            )
        }
    // Create 2 records per sample: 1 for R1 and 1 for R2
    fastqs_ch = samples_ch.flatMap { sample ->
        [
            record(name: sample.name, fastq: sample.r1),
            record(name: sample.name, fastq: sample.r2)
        ]
    }
    fastqc_ch = FASTQC(fastqs_ch)

    // PARSE_GTF
    gene_map_ch = PARSE_GTF(
        file(params.gtf, checkIfExists: true)
    )
    reference = record(
        genome: file(params.genome, checkIfExists: true),
        gtf: file(params.gtf, checkIfExists: true)
    )

    // STAR_INDEX
    star_index_ch = STAR_INDEX(reference)

    // STAR_ALIGN
    align_ch = STAR_ALIGN(samples_ch, star_index_ch)

    // MULTIQC
    fastqc_zips_ch = fastqc_ch.map { result -> result.zip }

    star_logs_ch = align_ch.map { result -> result.log }

    qc_files_ch = fastqc_zips_ch
        .mix(star_logs_ch)
        .collect()
        .map { files -> files.toSorted() }

    multiqc_ch = MULTIQC(qc_files_ch)

    // VERSE
    verse_ch = VERSE(
        align_ch,
        file(params.gtf, checkIfExists: true)
    )

    // CONCAT_CTS
    count_files_ch = verse_ch
        .collect()
        .map { files -> files.toSorted() }

    counts_matrix_ch = CONCAT_CTS(count_files_ch)

    publish:
    multiqc_report = multiqc_ch
    gene_mapping = gene_map_ch
    counts_matrix = counts_matrix_ch
}

output {
    multiqc_report {}
    gene_mapping {}
    counts_matrix {}
}

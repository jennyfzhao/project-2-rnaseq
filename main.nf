#!/usr/bin/env nextflow

nextflow.enable.types = true

// use include to make your module processes available here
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
    fastqc_ch.view { result ->
    "FASTQC OUTPUT: ${result.zip} | ${result.html}"
    }

    // Temporary checks while developing the workflow
    samples_ch.view { sample ->
        "PAIRED: ${sample.name} | ${sample.r1} | ${sample.r2}"
    }

    fastqs_ch.view { read ->
        "FASTQ: ${read.name} | ${read.fastq}"
    }

    samples_ch.count().view { n -> "PAIRED RECORD COUNT: ${n}" }
    fastqs_ch.count().view { n -> "FASTQ RECORD COUNT: ${n}" }

    // PARSE_GTF
    gene_map_ch = PARSE_GTF(
        file(params.gtf, checkIfExists: true)
    )
    gene_map_ch.view { mapping ->
        "GENE MAPPING OUTPUT: ${mapping}"
    }
    reference = record(
        genome: file(params.genome, checkIfExists: true),
        gtf: file(params.gtf, checkIfExists: true)
    )

    // STAR_INDEX
    star_index_ch = STAR_INDEX(reference)

    star_index_ch.view { index_dir ->
        "STAR INDEX OUTPUT: ${index_dir}"
    }

    // STAR_ALIGN
    align_ch = STAR_ALIGN(samples_ch, star_index_ch)

    align_ch.view { result ->
        "ALIGNMENT OUTPUT: ${result.name} | ${result.bam} | ${result.log}"
    }

    // MULTIQC
    fastqc_zips_ch = fastqc_ch.map { result -> result.zip }

    star_logs_ch = align_ch.map { result -> result.log }

    qc_files_ch = fastqc_zips_ch
        .mix(star_logs_ch)
        .collect()
        .map { files -> files.toSorted() }

    qc_files_ch.view { files ->
        "MULTIQC INPUT FILE COUNT: ${files.size()}"
    }

    multiqc_ch = MULTIQC(qc_files_ch)

    multiqc_ch.view { report ->
        "MULTIQC OUTPUT: ${report}"
    }

    // VERSE
    verse_ch = VERSE(
        align_ch,
        file(params.gtf, checkIfExists: true)
    )

    verse_ch.view { counts ->
        "VERSE OUTPUT: ${counts}"
    }

    // CONCAT_CTS
    count_files_ch = verse_ch
        .collect()
        .map { files -> files.toSorted() }

    count_files_ch.view { files ->
        "CONCAT INPUT FILE COUNT: ${files.size()}"
    }

    counts_matrix_ch = CONCAT_CTS(count_files_ch)

    counts_matrix_ch.view { matrix ->
        "COUNTS MATRIX OUTPUT: ${matrix}"
    }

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
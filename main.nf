#!/usr/bin/env nextflow

nextflow.enable.types = true

// use include to make your module processes available here
include { FASTQC } from './modules/fastqc/main.nf'
include { PARSE_GTF } from './modules/parse_gtf/main.nf'
include { STAR_INDEX } from './modules/star_index/main.nf'

workflow {
    main:

    // Read the samplesheet and create one record per sample
    samples_ch = channel
        .fromPath(params.subset_reads, checkIfExists: true)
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

    star_index_ch = STAR_INDEX(reference)

    star_index_ch.view { index_dir ->
        "STAR INDEX OUTPUT: ${index_dir}"
    }
}
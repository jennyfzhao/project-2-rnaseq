#!/usr/bin/env nextflow

nextflow.enable.types = true

record PairedReadsRec {
    name: String
    r1: Path
    r2: Path
}

process STAR_ALIGN {
    tag "${sample.name}"
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/star:latest'

    input:
    sample: PairedReadsRec
    index_dir: Path

    output:
    record(
        name: sample.name,
        bam: file("${sample.name}.Aligned.out.bam"),
        log: file("${sample.name}.Log.final.out")
    )

    script:
    """
    STAR \
      --runThreadN ${task.cpus} \
      --genomeDir "${index_dir}" \
      --readFilesIn "${sample.r1}" "${sample.r2}" \
      --readFilesCommand zcat \
      --outFileNamePrefix "${sample.name}." \
      --outSAMtype BAM Unsorted
    """

    stub:
    """
    touch "${sample.name}.Aligned.out.bam"
    touch "${sample.name}.Log.final.out"
    """
}

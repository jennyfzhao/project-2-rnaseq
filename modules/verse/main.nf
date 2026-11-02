#!/usr/bin/env nextflow

nextflow.enable.types = true

record AlignmentRec {
    name: String
    bam: Path
    log: Path
}

process VERSE {
    tag "${alignment.name}"
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/verse:latest'

    input:
    alignment: AlignmentRec
    gtf: Path

    output:
    file("${alignment.name}.exon.txt")

    script:
    """
    verse \
      -S \
      -a "${gtf}" \
      -o "${alignment.name}" \
      "${alignment.bam}"
    """

    stub:
    """
    touch "${alignment.name}.exon.txt"
    """
}

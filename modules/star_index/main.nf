#!/usr/bin/env nextflow

nextflow.enable.types = true

record ReferenceRec {
    genome: Path
    gtf: Path
}

process STAR_INDEX {
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/star:latest'

    input:
    reference: ReferenceRec

    output:
    file('star_index')

    script:
    """
    mkdir star_index

    STAR \
      --runMode genomeGenerate \
      --runThreadN ${task.cpus} \
      --genomeDir star_index \
      --genomeFastaFiles "${reference.genome}" \
      --sjdbGTFfile "${reference.gtf}"
    """

    stub:
    """
    mkdir star_index
    """
}

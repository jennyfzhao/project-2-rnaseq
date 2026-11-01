#!/usr/bin/env nextflow

nextflow.enable.types = true

process PARSE_GTF {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/pandas:latest'

    input:
    gtf: Path

    output:
    file('gene_id_name.tsv')

    script:
    """
    parse_gtf.py --gtf "${gtf}" --output gene_id_name.tsv
    """

    stub:
    """
    touch gene_id_name.tsv
    """
}

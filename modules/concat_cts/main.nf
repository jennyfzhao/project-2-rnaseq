#!/usr/bin/env nextflow

nextflow.enable.types = true

process CONCAT_CTS {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/pandas:latest'

    input:
    count_files: List<Path>

    output:
    file('counts_matrix.csv')

    script:
    """
    concat_cts.py \
      --output counts_matrix.csv \
      --inputs ${count_files.join(' ')}
    """

    stub:
    """
    touch counts_matrix.csv
    """
}

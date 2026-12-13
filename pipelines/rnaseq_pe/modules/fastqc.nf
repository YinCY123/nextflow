process fastqc {
    input:
    tuple val(sample_id), path(read1), path(read2)

    output:
    path "*_fastqc.{zip,html}", emit: fastqc

    script:
    """
    fastqc ${read1} ${read2}
    """
}

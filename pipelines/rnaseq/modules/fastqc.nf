process fastqc {
    input:
    tuple val(sample_id), path(file)

    output:
    path "*_fastqc.{zip,html}", emit: fastqc

    script:
    """
    fastqc -o "."  ${file}
    """
}

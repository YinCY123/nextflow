process fastqc {
    input: 
    tuple val(sample_id), path(read)

    output:
    path "*.{html,zip}", emit: qc

    script:
    """
    fastqc ${read}
    """
}

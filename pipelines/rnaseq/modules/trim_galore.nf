process trim_galore {
    input:
    tuple val(sample_id), path(file)

    output:
    path "*_trimming_report.txt", emit: trim_report
    tuple val(sample_id), path("*_trimmed.fq.gz"), emit: trimed_fq
    path "*_fastqc.{html,zip}", emit: fastqc

    script:
    """
    trim_galore --fastqc "${file}"
    """
}

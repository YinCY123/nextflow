process trim_galore {
    input:
    path file

    output:
    path "*_trimming_report.txt", emit: report
    path "*_trimmed.fq.gz", emit: fq
    path "*_fastqc.{html.zip}", emit: fastqc

    script:
    """
    trim_galore --fastqc "${file}"
    """
}

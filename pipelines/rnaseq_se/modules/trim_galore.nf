process trim_galore {
    input:
    tuple val(sample_id), path(read)

    output: 
    tuple val(sample_id), path("*.fq.gz"), emit: trimmed_fq
    path "*_trimming_report.{txt,json}", emit: trim_report
    path "*.{html,zip}", emit: qc

    script:
    """
    trim_galore ${read} --fastqc
    """
}

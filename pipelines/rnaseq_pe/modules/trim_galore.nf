process trim_galore {
    input:
    tuple val(sample_id), path(read1), path(read2)

    output:
    path "*_trimming_report.txt", emit: trim_report
    tuple val(sample_id), path("*val_1.fq.gz"), path("*_val_2.fq.gz"), emit: trimed_fq
    path "*_fastqc.{html,zip}", emit: fastqc

    script:
    """
    trim_galore --paired --fastqc ${read1} ${read2}
    """
}

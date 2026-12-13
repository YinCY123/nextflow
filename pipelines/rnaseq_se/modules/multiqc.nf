process multiqc {
    input:
    path qcs
    val report_index

    output:
    path "*.{html,data}", emit: merged_qc

    script:
    """
    multiqc ${qcs}  -n ${report_index}
    """
}

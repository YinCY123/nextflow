process multiqc {
    input:
    path input_dir
    val report_index

    output:
    path "${report_index}.html", emit: merged_html
    path "${report_index}_data", emit: merged_data

    script:
    """
    multiqc ${input_dir} -n ${report_index}
    """
}

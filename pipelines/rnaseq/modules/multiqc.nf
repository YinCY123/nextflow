process multiqc {
    input:
    path input_dir
    val output_name

    output:
    path "${output_name}.html", emit: merged_html
    path "${output_name}_data", emit: merged_data

    script:
    """
    multiqc ${input_dir} -n ${output_name}
    """
}

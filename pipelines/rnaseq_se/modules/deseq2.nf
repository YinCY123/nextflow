process deseq2 {
    input:
    path count_matrix
    path sample_meta
    val contrast_col
    val test_group
    val ref_group

    output:
    path "*_differential_results.csv", emit: diff_res
    path "normalized_counts.csv", emit: normalized_mtx
    path "PCA.pdf", emit: pca
    path "{volcano,heatmap}.pdf", emit: deg

    script:
    def prefix = "${test_group}_vs_${ref_group}"
    """
    Rscript ${projectDir}/bin/run_deseq2.R \\
        --counts ${count_matrix} \\
        --metadata ${sample_meta} \\
        --group ${contrast_col} \\
        --ref ${ref_group} \\
        --test ${test_group} \\
        --out_prefix ${prefix}
    """
}

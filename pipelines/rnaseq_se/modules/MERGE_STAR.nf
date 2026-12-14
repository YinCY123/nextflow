process MERGE_STAR {
    input:
    path samples
    val feat_index

    output:
    path "merged_star_matrix.txt", emit: merged_mtx

    script:
    """
    Rscript ${projectDir}/bin/merge_star.R \\
        --samples '${samples.join(',')}' \\
        --index ${feat_index}
    """
}

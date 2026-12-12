process star {
    input:
    tuple val(sample_id), path(reads)
    path index
    val threads

    output:
    tuple val(sample_id), path("${sample_id}.Aligned.sortedByCoord.out.bam"), emit: bam
    tuple val(sample_id), path("${sample_id}.ReadsPerGene.out.tab"), emit: counts
    tuple val(sample_id), path("${sample_id}.Log.final.out"), emit: log
    tuple val(sample_id), path("${sample_id}.*"), emit: star_out

    script:
    """
    STAR \
        --runMode alignReads \
        --runThreadN ${threads} \
        --readFilesIn ${reads} \
        --readFilesCommand zcat \
        --quantMode GeneCounts \
        --genomeDir ${index} \
        --outFileNamePrefix "${sample_id}." \
        --outSAMtype BAM SortedByCoordinate
    """
}

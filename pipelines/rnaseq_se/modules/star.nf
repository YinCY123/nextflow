process star {
    input:
    tuple val(sample_id), path(read)
    path index
    val threads

    output:
    tuple val(sample_id), path("*.sortedByCoord.out.bam"), emit: bam
    tuple val(sample_id), path("*ReadsPerGene.out.tab"), emit: count
    tuple val(sample_id), path("*.final.out"), emit: log
    tuple val(sample_id), path("*SJ.out.tab"), emit: sj

    script:
    """
    STAR \
        --runMode alignReads \
        --quantMode GeneCounts \
        --outSAMtype BAM SortedByCoordinate \
        --runThreadN "${threads}" \
        --outFileNamePrefix "${sample_id}." \
        --readFilesIn ${read} \
        --genomeDir "${index}" \
        --readFilesCommand zcat
    """
}

process star {
    input:
    tuple val(sample_id), path(read1), path(read2)
    path index
    val threads

    output:
    tuple val(sample_id), path("${sample_id}.Aligned.sortedByCoord.out.bam"), emit: bam
    tuple val(sample_id), path("${sample_id}.ReadsPerGene.out.tab"), emit: counts
    tuple val(sample_id), path("${sample_id}.*Log*"), emit: log
    tuple val(sample_id), path("${sample_id}.SJ.*"), emit: sj


    script:
    """
    STAR \
        --runMode alignReads \
        --runThreadN ${threads} \
        --readFilesIn ${read1} ${read2} \
        --readFilesCommand zcat \
        --quantMode GeneCounts \
        --genomeDir ${index} \
        --outFileNamePrefix "${sample_id}." \
        --outSAMtype BAM SortedByCoordinate
    """
}

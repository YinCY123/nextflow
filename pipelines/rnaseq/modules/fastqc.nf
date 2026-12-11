process fastqc {
    input:
    path file

    output:
    path "*_fastqc.html", emit: html
    path "*_fastqc.zip", emit: zip

    script:
    """
    fastqc -o "."  ${file}
    """
}

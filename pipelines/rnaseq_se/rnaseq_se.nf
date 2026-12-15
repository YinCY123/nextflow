include { fastqc } from "./modules/fastqc.nf"
include { multiqc as multiqc_raw } from "./modules/multiqc.nf"
include { trim_galore } from "./modules/trim_galore.nf"
include { multiqc as multiqc_trim } from "./modules/multiqc.nf"
include { star } from "./modules/star.nf"
include { MERGE_STAR } from "./modules/MERGE_STAR.nf"
include { deseq2 } from "./modules/deseq2.nf"

params {
    file: Path
    report_index: String

    index: Path
    threads: Integer

    feat_index: Integer
    contrast_col: String
    test_group: String
    ref_group: String
}

workflow {
    main:
    file_channel = channel.fromPath(params.file, checkIfExists: true)
                          .splitCsv( header: true )
                          .map{ row -> [row.sample_id, file(row.fastq_path)] }
                        //   .view{ fastq -> "Fastq: $fastq" }
    // 01 fastqc
    fastqc(file_channel)

    // merge fastqc results
    qc_ch = channel.empty().mix(fastqc.out.qc).collect()
    multiqc_raw(qc_ch, params.report_index)

    // 02 trimming
    trim_galore(file_channel)
    trim_ch = channel.empty().mix(trim_galore.out.qc).collect()
    multiqc_trim(trim_ch, params.report_index)

    // 03 alignment
    star(trim_galore.out.trimmed_fq, params.index, params.threads)

    // merge the pre-sample counts
    chs = star.out.count.map{ sample_id, count -> count }.collect()
    MERGE_STAR(chs, params.feat_index)

    // differntial expression analysis
    mtx = MERGE_STAR.out.merged_mtx
    deseq2(mtx, params.file, params.contrast_col, params.test_group, params.ref_group)


    publish:
    fastqc_outs = fastqc.out.qc
    merged_raw_qc = multiqc_raw.out.merged_qc
    
    // trimming
    trimmed_fq = trim_galore.out.trimmed_fq
    trim_report = trim_galore.out.trim_report
    trim_qc = trim_galore.out.qc
    merged_trim_qc = multiqc_trim.out.merged_qc

    // alignment
    star_bam = star.out.bam
    star_count = star.out.count
    star_log = star.out.log
    star_sj = star.out.sj

    // merged count matrix
    merged_mtx = MERGE_STAR.out.merged_mtx

    // DESeq2
    diff_table = deseq2.out.diff_res
    normalized_mtx = deseq2.out.normalized_mtx
    pca = deseq2.out.pca
    deg = deseq2.out.deg
}


output {
    fastqc_outs {
        path "01_fastqc"
        mode "copy"
    }
    merged_raw_qc {
        path "01_fastqc"
        mode "copy"
    }

    // trimming
    trimmed_fq {
        path "02_trim_output/trimmed_fastq"
        mode "copy"
    }
    trim_report {
        path "02_trim_output/report"
        mode "copy"
    }
    trim_qc {
        path "02_trim_output/qc"
    }
    merged_trim_qc {
        path "02_trim_output/qc"
        mode "copy"
    }

    star_bam {
        path {sample, outs -> "03_star_outs/$sample"}
        mode "copy"
    }
    star_count {
        path {sample, out -> "03_star_outs/$sample"}
        mode "copy"
    }
    star_log {
        path {sample, out -> "03_star_outs/$sample"}
        mode "copy"
    }
    star_sj {
        path {sample, out -> "03_star_outs/$sample"}
        mode "copy"
    }
    merged_mtx {
        path "03_star_outs"
        mode "copy"
    }

    // DESeq2
    diff_table {
        path "04_differential_test"
        mode "copy"
    }
    normalized_mtx {
        path "04_differential_test"
        mode "copy"
    }
    pca {
        path "04_differential_test"
        mode "copy"
    }
    deg {
        path "04_differential_test"
        mode "copy"
    }
}

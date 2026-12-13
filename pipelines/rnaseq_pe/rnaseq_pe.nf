include { fastqc } from "./modules/fastqc.nf"
include { multiqc as multiqc_raw } from "./modules/multiqc.nf"
include { trim_galore } from "./modules/trim_galore.nf"
include { multiqc as multiqc_trim } from "./modules/multiqc.nf"
include { star } from "./modules/star.nf"

params {
    file: Path
    report_index: String
    index: Path
    threads: Integer
}


workflow {
    main:
    file_channels = channel.fromPath(params.file, checkIfExists: true)
                          .splitCsv(header: true)
                          .map{ row -> [row.sample_id, file(row.fastq_1), file(row.fastq_2)] }
                        //   .view{ sample_id, fastq1, fastq2 -> "Sample: $sample_id | read1: $fastq1; read2: $fastq2" }

    // fastqc
    fastqc(file_channels)

    // merge fastqc report
    multiqc_ch = channel.empty().mix(fastqc.out.fastqc).collect()
    multiqc_raw(multiqc_ch, params.report_index)

    // trimming
    trim_galore(file_channels)

    // merge trim qc
    trimed_qc_ch = channel.empty().mix(trim_galore.out.fastqc).collect()
    multiqc_trim(trimed_qc_ch, params.report_index)

    // alignment
    star(trim_galore.out.trimed_fq, params.index, params.threads)

    publish:
    fastqc_outs = fastqc.out.fastqc
    multiqc_html = multiqc_raw.out.merged_html
    multiqc_data = multiqc_raw.out.merged_data

    // trimming
    trim_report = trim_galore.out.trim_report
    trimmed_fq = trim_galore.out.trimed_fq
    trim_fastqc = trim_galore.out.fastqc

    merged_trimqc_html = multiqc_trim.out.merged_html
    merged_trimqc_data = multiqc_trim.out.merged_data

    // star
    star_bam = star.out.bam
    star_counts = star.out.counts
    star_log = star.out.log
    star_sj = star.out.sj
}


output {
    // fastqc
    fastqc_outs {
        path "01_fastqc"
        mode "copy"
    }
    multiqc_html {
        path "01_fastqc"
        mode "copy"
    }
    multiqc_data {
        path "01_fastqc"
        mode "copy"
    }

    // trimming
    trim_report {
        path "02_trim_output/trim_report"
        mode "copy"
    }
    trim_fastqc {
        path "02_trim_output/trim_fastqc"
        mode "copy"
    }
    trimmed_fq {
        path "02_trim_output/trimmed_fastq"
        mode "copy"
    }

    merged_trimqc_html {
        path "02_trim_output/trim_fastqc"
        mode "copy"
    }
    merged_trimqc_data {
        path "02_trim_output/trim_fastqc"
        mode "copy"
    }

    // star
    star_bam {
        path "03_star_outs/bam"
        mode "copy"
    }
    star_counts {
        path "03_star_outs/counts"
        mode "copy"
    }
    star_log {
        path {sample_id, log -> "03_star_outs/$sample_id/"}
        mode "copy"
    }
    star_sj {
        path {sample_id, sj -> "03_star_outs/$sample_id/"}
    }
}

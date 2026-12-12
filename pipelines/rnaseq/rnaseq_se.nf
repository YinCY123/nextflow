include { fastqc } from "./modules/fastqc.nf"
include { multiqc as multiqc_raw } from "./modules/multiqc.nf"
include { multiqc as multiqc_trimmed } from "./modules/multiqc.nf"
include { trim_galore } from "./modules/trim_galore.nf"
include { star } from "./modules/star.nf"


params {
    // primary input fastq
    file: Path

    // report index
    report_index: String

    // star
    threads: Integer
    index: Path
}

workflow {
    main:
    file_channel = channel.fromPath(params.file, checkIfExists: true)
                          .splitCsv(header: true)
                          .map{ row -> [row.sample_id, file(row.fastq_path)] }
                        //   .view{ sample_id, fastq -> "Sample: $sample_id | Fastq: $fastq" }

    // fastqc
    fastqc(file_channel)

    // // merge fastqc
    multiqc_file_ch = channel.empty().mix(
        fastqc.out.fastqc
    )
    multiqc_file_list = multiqc_file_ch.collect()
                                    //    .view{ item -> "merged fastqc: $item"}
    multiqc_raw(multiqc_file_list, params.report_index)

    // // trimming
    trim_galore(file_channel)

    // // merge trimed fastqc
    trimed_multiqc_ch = trim_galore.out.fastqc.collect()
    multiqc_trimmed( trimed_multiqc_ch, "${params.report_index}_trimmed" )

    // // alignment
    star_index = file(params.index, checkIfExists: true)
    star(trim_galore.out.trimed_fq, star_index, params.threads)

    publish:
    // // fastqc
    fastqc_outs = fastqc.out.fastqc

    // // merged fastqc
    merged_fastqc = multiqc_raw.out.merged_html
    merged_data = multiqc_raw.out.merged_data

    // // trimming
    trim_report = trim_galore.out.trim_report
    trimed_fq = trim_galore.out.trimed_fq
    trimed_fastqc = trim_galore.out.fastqc

    // trimed multiqc
    trimed_multiqc_html = multiqc_trimmed.out.merged_html
    trimed_multiqc_data = multiqc_trimmed.out.merged_data

    // star
    star_bam = star.out.bam
    star_counts = star.out.counts
    star_log = star.out.log
    star_out = star.out.star_out
}

output {
    // fastqc
    fastqc_outs {
        path "01_fastqc"
        mode "copy"
    }

    // merged fastqc
    merged_fastqc {
        path "02_merged_fastqc"
        mode 'copy'
    }

    merged_data {
        path "02_merged_fastqc"
        mode 'copy'
    }

    // trimming
    trim_report {
        path "03_trim_report"
        mode "copy"
    }

    trimed_fq {
        path "03_trimmed_fastq"
        mode "copy"
    }
    trimed_fastqc{
        path "03_trimmed_fastqc"
        mode "copy"
    }

    trimed_multiqc_html {
        path "03_trimmed_fastqc"
        mode "copy"
    }
    trimed_multiqc_data {
        path "03_trimmed_fastqc"
        mode "copy"
    }

    // star
    star_bam {
        path { sample_id, file -> "04_star_outs/${sample_id}"}
        mode "copy"
    }
    star_counts {
        path {sample_id, file -> "04_star_outs/${sample_id}"}
        mode "copy"
    }
    star_log {
        path { sample_id, file -> "04_star_outs/${sample_id}"}
        mode "copy"
    }
    star_out {
        path {sample_id, file -> "04_star_outs/${sample_id}"}
        mode "copy"
    }
}

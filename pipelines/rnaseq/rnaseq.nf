include { fastqc } from "./modules/fastqc.nf"
include { trim_galore } from "./modules/trim_galore.nf"
include { multiqc } from "./modules/multiqc.nf"

params {
    // primary input fastq
    file: Path

    // report id
    output_name: String
}

workflow {
    main:
    file_channel = channel.fromPath(params.file)
                          .splitCsv(header: true)
                          .map{ row -> [file(row.fastq_1), file(row.fastq_2)] }
                          .view{ item -> "Fastq File: $item" }

    // fastqc
    fastqc(file_channel)

    // merge fastqc
    multiqc_file_ch = channel.empty().mix(
        fastqc.out.html, 
        fastqc.out.zip
    )
    multiqc_file_list = multiqc_file_ch.collect()
                                       .view{ item -> "merged fastqc: $item"}
    multiqc(multiqc_file_list, params.output_name)

    // adapter trimming
    // trim_galore(file_channel)

    // merge trimed fastqc
    // multiqc(trim_galore.out)

    publish:
    // fastqc
    fastqc_html = fastqc.out.html
    fastqc_zip = fastqc.out.zip

    // merged fastqc
    merged_fastqc = multiqc.out.merged_html
    merged_data = multiqc.out.merged_data

    // adapter trimming
    // trim_report = trim_galore.out.report
    // trimed_fq = trim_galore.out.fq
    // trimed_fastqc = trim_galore.out.fastqc
}

output {
    // fastqc
    fastqc_html {
        path "01_fastqc"
        mode "copy"
    }

    fastqc_zip {
        path '01_fastqc'
        mode "copy"
    }

    // //merged fastqc
    merged_fastqc {
        path "02_merged_fastqc"
        mode 'copy'
    }

    merged_data {
        path "02_merged_fastqc"
        mode 'copy'
    }

    // trim_report {
    //     path "02_trim_report"
    //     mode "copy"
    // }

    // trimed_fq {
    //     path "02_trimmed_fastq"
    //     mode "copy"
    // }
    // trimed_fastqc{
    //     path "02_trimmed_fastqc"
    //     mode "copy"
    // }
}

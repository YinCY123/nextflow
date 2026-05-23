#!/usr/bin/env nextflow

/*
 * Bulk RNA-seq Pipeline
 * From FASTQ to Differential Expression Analysis
 * 
 * Processes raw FASTQ files through QC, alignment, quantification, 
 * and differential expression analysis
 */

params.reads = "$project/data/*_{1,2}.fastq.gz"
params.sample_sheet = "$project/data/samples.csv"
params.genome = "$project/data/genome/genome.fasta"
params.gtf = "$project/data/genome/annotation.gtf"
params.outdir = "./results"
params.organism = "human"

// Reference genome indices
params.star_index = "$project/data/genome/star_index"
params.salmon_index = "$project/data/genome/salmon_index"

// Differential expression settings
params.contrasts = "${project}/design/contrasts.csv"
params.min_reads = 1000
params.qc_threshold = 20

/*
 * Process 1: Sample Sheet Parsing
 * Reads sample information from CSV file
 */
process SAMPLE_SHEET {
    input:
    path sample_sheet
    
    output:
    path "samples.txt", emit: samples
    
    script:
    """
    # Parse sample sheet and create sample manifest
    head -1 ${sample_sheet} > samples.txt
    tail -n +2 ${sample_sheet} | while IFS=, read -r sample_id condition replicate fastq1 fastq2; do
        echo -e "\${sample_id}\${condition}\${replicate}\${fastq1}\${fastq2}" >> samples.txt
    done
    """
}

/*
 * Process 2: Quality Control with FastQC
 * Generates quality metrics for raw reads
 */
process FASTQC {
    tag "$sample_id"
    
    input:
    tuple val(sample_id), path(reads)
    
    output:
    path "${sample_id}_fastqc.html", emit: html
    path "${sample_id}_fastqc.zip", emit: zip
    
    script:
    """
    fastqc -o . -f fastq ${reads} --threads $task.cpus
    """
}

/*
 * Process 3: MultiQC Summary
 * Aggregates QC results from all samples
 */
process MULTIQC {
    input:
    path fastqc_htmls
    path fastqc_zips
    
    output:
    path "multiqc_report.html", emit: report
    path "multiqc_data", emit: data
    
    script:
    """
    multiqc . --outdir multiqc_output --filename multiqc_report
    mv multiqc_output/multiqc_report.html .
    mv multiqc_output/multiqc_data .
    """
}

/*
 * Process 4: Read Trimming with Trim Galore
 * Removes adapters and low-quality bases
 */
process TRIM_GALORE {
    tag "$sample_id"
    
    input:
    tuple val(sample_id), path(reads)
    
    output:
    tuple val(sample_id), path("${sample_id}_1_val_1.fq.gz"), path("${sample_id}_2_val_2.fq.gz"), emit: reads
    path "${sample_id}_trimming_report.txt", emit: report
    
    script:
    """
    trim_galore --paired --quality 20 --length 36 --fastqc \\
        --output_dir . ${reads[0]} ${reads[1]} --threads $task.cpus
    
    # Rename output files for consistency
    mv ${sample_id}_1_val_1.fq.gz ${sample_id}_1_val_1.fq.gz
    mv ${sample_id}_2_val_2.fq.gz ${sample_id}_2_val_2.fq.gz
    """
}

/*
 * Process 5: Alignment with STAR
 * Maps reads to reference genome
 */
process STAR_ALIGN {
    tag "$sample_id"
    
    input:
    tuple val(sample_id), path(reads)
    path genome
    path gtf
    path star_index
    
    output:
    tuple val(sample_id), path("${sample_id}.bam"), emit: bam
    tuple val(sample_id), path("${sample_id}_Log.final.out"), emit: stats
    path "${sample_id}ReadsPerGene.out.tab", emit: counts
    
    script:
    """
    STAR --runThreadN $task.cpus \\
        --genomeDir ${star_index} \\
        --readFilesIn ${reads} \\
        --readFilesCommand zcat \\
        --outFileNamePrefix ${sample_id} \\
        --outSAMtype BAM SortedByCoordinate \\
        --outSAMunmapped Within \\
        --quantMode GeneCounts \\
        --twopassMode Basic
        
    # Index BAM file
    samtools index ${sample_id}.bam
    """
}

/*
 * Process 6: Gene-level Counts with featureCounts
 * Generates count matrix for differential expression
 */
process FEATURECOUNTS {
    tag "featureCounts"
    
    input:
    path bams, stageAs: "bams/*"
    path genome
    path gtf
    
    output:
    path "gene_counts.txt", emit: counts
    path "gene_counts.summary.txt", emit: summary
    
    script:
    """
    featureCounts -T $task.cpus -p -B -C \\
        -a ${gtf} -g gene_id \\
        -o gene_counts.txt \\
        bams/*.bam
    """
}

/*
 * Process 7: Transcript Quantification with Salmon (Optional)
 * Quasi-mapping based transcript quantification
 */
process SALMON_QUANT {
    tag "$sample_id"
    
    input:
    tuple val(sample_id), path(reads)
    path salmon_index
    
    output:
    tuple val(sample_id), path("quant.sf"), emit: quant
    tuple val(sample_id), path("libParams"), emit: lib_params
    
    script:
    """
    salmon quant -i ${salmon_index} \\
        -l A \\
        -1 ${reads[0]} -2 ${reads[1]} \\
        -p $task.cpus \\
        --validateMappings \\
        -o quant_${sample_id}
    
    mv quant_${sample_id}/quant.sf .
    mv quant_${sample_id}/libParams .
    """
}

/*
 * Process 8: Differential Expression Analysis with DESeq2
 * R-based statistical analysis
 */
process DESEQ2_ANALYSIS {
    input:
    path count_matrix
    path sample_info
    path contrasts_file
    
    output:
    path "deseq2_results", emit: results
    path "deseq2_plots", emit: plots
    
    script:
    """
    mkdir -p deseq2_results deseq2_plots
    
    Rscript << 'EOF'
    library(DESeq2)
    library(pheatmap)
    library(ggplot2)
    
    # Read count matrix
    counts <- read.table("${count_matrix}", header=TRUE, row.names=1, sep="\\t")
    
    # Read sample information
    coldata <- read.csv("${sample_info}", header=TRUE, row.names=1)
    
    # Ensure column order matches
    counts <- counts[, rownames(coldata)]
    
    # Create DESeq2 dataset
    dds <- DESeqDataSetFromMatrix(
        countData = counts,
        colData = coldata,
        design = ~ condition
    )
    
    # Pre-filter low counts
    keep <- rowSums(counts(dds) >= 10) >= ncol(counts(dds))/2
    dds <- dds[keep,]
    
    # Run DESeq2
    dds <- DESeq(dds)
    
    # Read contrasts
    contrasts <- read.csv("${contrasts_file}", header=TRUE)
    
    # Perform differential expression for each contrast
    for(i in 1:nrow(contrasts)) {
        contrast_name <- paste(contrasts\$name[i], sep="_")
        results_obj <- results(dds, 
            contrast=c("condition", 
                      contrasts\$numerator[i], 
                      contrasts\$denominator[i]))
        
        # Save results
        res <- as.data.frame(results_obj)
        res <- res[order(res\$padj),]
        write.csv(res, file=paste0("deseq2_results/", contrast_name, "_results.csv"))
        
        # Generate plots
        pdf(paste0("deseq2_plots/", contrast_name, "_plots.pdf"))
        
        # MA plot
        plotMA(results_obj, main=contrast_name, ylim=c(-5,5))
        
        # Volcano plot
        res\$significant <- ifelse(res\$padj < 0.05 & abs(res\$log2FoldChange) > 1, "Yes", "No")
        ggplot(res, aes(x=log2FoldChange, y=-log10(padj), color=significant)) +
            geom_point(alpha=0.6) +
            scale_color_manual(values=c("gray", "red")) +
            theme_minimal() +
            ggtitle(contrast_name)
        
        # PCA plot
        vsd <- vst(dds, blind=FALSE)
        plotPCA(vsd, intgroup="condition") + ggtitle(contrast_name)
        
        dev.off()
        
        # Heatmap of top genes
        top_genes <- head(rownames(res[!is.na(res\$padj),]), 50)
        mat <- assay(vsd)[top_genes,]
        pdf(paste0("deseq2_plots/", contrast_name, "_heatmap.pdf"))
        pheatmap(mat, 
            annotation=as.data.frame(colData(vsd)["condition"]),
            main=contrast_name)
        dev.off()
    }
    
    # Save normalized counts
    norm_counts <- counts(dds, normalized=TRUE)
    write.csv(norm_counts, "deseq2_results/normalized_counts.csv")
    
    # Save summary statistics
    summary_file <- file("deseq2_results/summary.txt")
    for(i in 1:nrow(contrasts)) {
        contrast_name <- paste(contrasts\$name[i], sep="_")
        res <- read.csv(paste0("deseq2_results/", contrast_name, "_results.csv"), row.names=1)
        cat(paste0("\\nContrast: ", contrast_name, "\\n"), file=summary_file, append=TRUE)
        cat(paste("Up-regulated:", sum(res\$log2FoldChange > 0 & res\$padj < 0.05, na.rm=TRUE), "\\n"), 
            file=summary_file, append=TRUE)
        cat(paste("Down-regulated:", sum(res\$log2FoldChange < 0 & res\$padj < 0.05, na.rm=TRUE), "\\n"), 
            file=summary_file, append=TRUE)
    }
    close(summary_file)
    
    cat("DESeq2 analysis completed successfully\\n")
    EOF
    """
}

/*
 * Process 9: Gene Set Enrichment Analysis (GSEA)
 * Pathway analysis using clusterProfiler
 */
process GSEA_ANALYSIS {
    input:
    path deseq2_dir
    
    output:
    path "gsea_results", emit: results
    path "gsea_plots", emit: plots
    
    script:
    """
    mkdir -p gsea_results gsea_plots
    
    Rscript << 'EOF'
    library(clusterProfiler)
    library(org.Hs.eg.db)
    library(enrichplot)
    library(ggplot2)
    
    # Read DESeq2 results
    deseq2_files <- list.files("${deseq2_dir}", pattern="_results.csv", full.names=TRUE)
    
    for(file in deseq2_files) {
        contrast_name <- gsub("_results.csv", "", basename(file))
        res <- read.csv(file, row.names=1)
        
        # Prepare gene list for GSEA
        gene_list <- res\$log2FoldChange
        names(gene_list) <- rownames(res)
        gene_list <- sort(gene_list, decreasing=TRUE)
        gene_list <- gene_list[!is.na(gene_list)]
        
        # Convert gene symbols to Entrez IDs
        gene_ids <- bitr(names(gene_list), fromType="SYMBOL", 
                        toType="ENTREZID", OrgDb=org.Hs.eg.db)
        
        # Run GSEA
        gsea_result <- GSEA(gene_list, 
            TERM2GENE=msigdbr(species="${params.organism}", 
                           category="C2"),
            pvalueCutoff=0.05,
            verbose=FALSE)
        
        # Save results
        write.csv(as.data.frame(gsea_result), 
                 file=paste0("gsea_results/", contrast_name, "_gsea.csv"))
        
        # Generate plots
        pdf(paste0("gsea_plots/", contrast_name, "_gsea.pdf"))
        
        if(nrow(gsea_result) > 0) {
            dotplot(gsea_result, showCategory=20) + 
                ggtitle(paste("GSEA:", contrast_name))
            
            gseaplot2(gsea_result, geneSetID=rownames(gsea_result)[1])
        }
        
        dev.off()
    }
    
    cat("GSEA analysis completed\\n")
    EOF
    """
}

/*
 * Workflow Definition
 */
workflow {
    // Take input from sample sheet
    sample_sheet_ch = channel.fromPath(params.sample_sheet)
    
    // Parse sample sheet
    SAMPLE_SHEET(sample_sheet_ch)
    
    // Read FASTQ files
    reads_ch = channel.fromFilePairs(params.reads, flat: false)
    
    // Quality Control
    fastqc_results = FASTQC(reads_ch)
    MULTIQC(fastqc_results.html, fastqc_results.zip)
    
    // Trimming
    trimmed_reads = TRIM_GALORE(reads_ch)
    
    // Alignment
    aligned_bam = STAR_ALIGN(trimmed_reads, params.genome, params.gtf, params.star_index)
    
    // Gene counting
    gene_counts = FEATURECOUNTS(aligned_bam.bam, params.genome, params.gtf)
    
    // Differential Expression
    deseq2_results = DESEQ2_ANALYSIS(gene_counts.counts, params.sample_sheet, params.contrasts)
    
    // GSEA (optional)
    if(params.run_gsea) {
        GSEA_ANALYSIS(deseq2_results.results)
    }
    
    // Output channels
    fastqc_results.html.view { "FastQC HTML: $it" }
    gene_counts.counts.view { "Gene counts: $it" }
    deseq2_results.results.view { "DESeq2 results: $it" }
}

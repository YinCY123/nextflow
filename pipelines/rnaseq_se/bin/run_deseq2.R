#!/usr/bin Rscript
suppressPackageStartupMessages({
    library(magrittr)
    library(DESeq2)
    library(optparse)
    library(tibble)
    library(ggplot2) 
    library(rlang)
})

# define command-line options
option_list <- OptionParser(
    option_list = list(
        make_option(opt_str = c("-c", "--counts"), 
            type = "character", 
            default = NULL, 
            help = "path to merged count matrix CSV", 
            metavar = "FILE"), 
        make_option(opt_str = c("-m", "--metadata"), 
            type = "character", 
            default = NULL, 
            help = "path to sample metadata CSV", 
            metavar = "FILE"), 
        make_option(opt_str = c("-g", "--group"), 
            type = "character", 
            default = "condition", 
            help = "metadata column name for contrast [default: %default]", 
            metavar = "STRING"), 
        make_option(opt_str = c("-t", "--test"), 
            type = "character", 
            default = NULL, 
            help = "Test / numerator group name", 
            metavar = "STRING"), 
        make_option(opt_str = c("-r", "--ref"), 
            type = "character", 
            default = NULL, 
            help = "Reference / denominator group name", 
            metavar = "STRING"), 
        make_option(opt_str = c("-o", "--out_prefix"), 
            type = "character", 
            default = "deseq2", 
            help = "output file prefix [default: %default]", 
            metavar = "STRING")
    )
)
opt <- parse_args(option_list)

# validate required arguments
required_opts <- c("counts", "metadata", "test", "ref")
ids <- sapply(required_opts, function(x){is.null(x)})
missing_opts <- required_opts[ids]

if(length(missing_opts) > 0){
    print_help(option_list)
    stop(paste("Missing required arguments: ", paste(missing_opts, collapse = "; ")), call. = FALSE)
}

# read count matrix and sample metadata
counts <- read.table(opt$counts, 
    row.names = 1, 
    check.names = FALSE, 
    header = TRUE, 
    sep = "\t")

# filtering
counts_cpm <- edgeR::cpm(counts)
ids <- apply(counts_cpm, 1, function(x){
    mean(x > 0.2) > 0.2
})
counts <- counts[ids,]

coldata <- read.csv(opt$metadata, row.names = 1)

# align sample order and set factor
counts <- counts[, rownames(coldata), drop = FALSE]
coldata[[opt$group]] <- factor(coldata[[opt$group]])

# build DESeqDataSet
dds <- DESeqDataSetFromMatrix(
    countData = counts, 
    colData = coldata, 
    design = as.formula(paste0("~", opt$group))
)
dds <- DESeq(dds)

# extract the results
tables <- results(dds, contrast = c(opt$group, opt$test, opt$ref)) %>% 
    as.data.frame() %>% 
    rownames_to_column("symbol")

normalized_counts <- counts(dds, normalized = TRUE)

# export table
write.table(
    x = tables,
    file = paste0(opt$out_prefix, '_differential_results.csv'),
    sep = ",",
    col.names = TRUE,
    row.names = FALSE,
    quote = FALSE
)

write.table(
    x = normalized_counts, 
    file = "normalized_counts.csv", 
    sep = ",",
    col.names = TRUE, 
    row.names = TRUE, 
    quote = FALSE
)

# Resolve helper paths from this script, independent of the task working directory.
# script_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
# cat(script_arg)
# if (length(script_arg) != 1L) {
#     stop("Unable to determine the directory containing run_deseq2.R")
# }
# script_dir <- dirname(normalizePath(sub("^--file=", "", script_arg)))

helper_path <- Sys.which("volcano.R")
if (helper_path == "") {
    # Fallback if running locally outside Nextflow without bin/ in $PATH
    script_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
    script_dir <- dirname(normalizePath(sub("^--file=", "", script_arg)))
    helper_path <- file.path(script_dir, "volcano.R")
}


# volcano
source(helper_path)
p <- volcano(tbl = tables, y_threshold = 0.5)
ggsave(plot = p, file = "volcano.pdf", width = 7, height = 7)

# heatmap
source(file.path(dirname(helper_path), "heatmap.R"))
top30 <- c(
    tables %>% 
        dplyr::filter(log2FoldChange > 0) %>% 
        dplyr::arrange(pvalue) %>% 
        dplyr::slice_head(n = 15) %>% 
        dplyr::pull(symbol), 
    tables %>% 
        dplyr::filter(log2FoldChange < 0) %>% 
        dplyr::arrange(pvalue) %>% 
        dplyr::slice_head(n = 15) %>% 
        dplyr::pull(symbol)
)
top30 <- intersect(top30, rownames(normalized_counts))
if (!length(top30)) {
    gene_variances <- apply(log2(normalized_counts + 1), 1, var)
    top30 <- names(sort(gene_variances, decreasing = TRUE))[
        seq_len(min(30, length(gene_variances)))
    ]
}

pdf(file = "heatmap.pdf", width = 7, height = 7)
heatmap(x = normalized_counts[top30, , drop = FALSE], 
    scale = "row", 
    annotation_col = data.frame(group = coldata[[opt$group]], 
                                row.names = rownames(coldata)))
dev.off()


# PCA
vsd <- tryCatch(
    vst(dds, blind = FALSE),
    error = function(e) {
        message("vst() subsampling threshold not met; falling back to varianceStabilizingTransformation()")
        varianceStabilizingTransformation(dds, blind = FALSE)
    }
)
mat <- assay(vsd)

# select top 500 most variable genes
rv <- rowVars(mat)
selected <- order(rv, decreasing = TRUE)[seq_len(min(500, length(rv)))]
mat <- mat[selected, ]

pcas <- prcomp(x = t(mat))
percentVars <- (pcas$sdev^2 / sum(pcas$sdev^2)) * 100

df <- data.frame(
    pc1 = pcas$x[, 1], 
    pc2 = pcas$x[, 2], 
    sample = rownames(pcas$x)
)

meta <- coldata %>% tibble::rownames_to_column("sample")
df <- dplyr::left_join(df, meta, by = "sample")

p <- df %>% 
    ggplot(aes(pc1, pc2)) +
    geom_point(aes(color = !!sym(opt$group)), 
        size = 2) +
    labs(x = paste0("PC1: ", round(percentVars[1], 1), "%"),
        y = paste0("PC2: ", round(percentVars[2], 1), "%")) +
    theme(panel.background = element_blank(), 
        panel.border = element_rect(fill = NA),
        axis.line = element_blank())
ggsave(plot = p, 
    file = "PCA.pdf", 
    width = 5.5, 
    height = 5)

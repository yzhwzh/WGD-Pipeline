#!/usr/bin/env Rscript
# scarHRD — 直接移植旧版流程（已验证）
# 用法: Rscript scarHRD.R <segments.txt> <out_prefix> <tool> [genome]
#   genome: hg19（默认）| hg38

library(scarHRD)
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 3) stop("Usage: scarHRD.R <segments.txt> <out_prefix> <tool> [genome]")

seg_file   <- args[1]
out_prefix <- args[2]
tool       <- args[3]
genome     <- if(length(args) >= 4) args[4] else "hg19"
sample_id  <- basename(out_prefix)

# 选择对应基因组版本的染色体信息
chrominfo <- if(genome == "hg38") scarHRD:::chrominfo_grch38 else scarHRD:::chrominfo_grch37

seg <- read.table(seg_file, header = TRUE, check.names = FALSE,
                  stringsAsFactors = FALSE, sep = "\t")

seg <- switch(tool,
  ascat = {
    seg$Sample <- sample_id
    seg <- seg[, c("Sample", "chr", "startpos", "endpos", "nMajor", "nMinor")]
    colnames(seg) <- c("Sample", "Chromosome", "Start_position", "End_position", "A_cn", "B_cn")
    seg$total_cn <- seg$A_cn + seg$B_cn
    if (!grepl("^chr", seg$Chromosome[1])) seg$Chromosome <- paste0("chr", seg$Chromosome)
    seg[, c("Sample", "Chromosome", "Start_position", "End_position", "total_cn", "A_cn", "B_cn")]
  },
  facets = {
    seg$Sample <- sample_id
    seg[, c("Sample", "Chromosome", "Start_position", "End_position", "total_cn", "A_cn", "B_cn")]
  },
  sequenza = {
    seg$Sample <- sample_id
    seg <- seg[, c("Sample", "chromosome", "start.pos", "end.pos", "CNt", "A", "B")]
    colnames(seg) <- c("Sample", "Chromosome", "Start_position", "End_position", "total_cn", "A_cn", "B_cn")
    if (!grepl("^chr", seg$Chromosome[1])) seg$Chromosome <- paste0("chr", seg$Chromosome)
    seg[, c("Sample", "Chromosome", "Start_position", "End_position", "total_cn", "A_cn", "B_cn")]
  },
  stop("Unknown tool: ", tool)
)

seg <- seg[seg$Chromosome != "chrX", ]
seg$ploidy <- "A"
seg[, 9] <- seg[, 8]
seg[, 8] <- seg[, 7]
seg[, 7] <- seg[, 6]
seg[, 10] <- rep(1, nrow(seg))

seg <- scarHRD:::preprocess.hrd(seg)

safe_calc <- function(x) ifelse(is.null(x) || length(x) == 0, 0, as.numeric(x))
res_loh <- safe_calc(scarHRD:::calc.hrd(seg, sizelimit1 = 15e6))
res_tai <- safe_calc(scarHRD:::calc.ai_new(seg, chrominfo)[1, "Telomeric AI"])
res_lst <- safe_calc(scarHRD:::calc.lst(seg, chrominfo))
hrd_sum <- res_loh + res_tai + res_lst

hrd_df <- data.frame(LOH = res_loh, TAI = res_tai, LST = res_lst, HRD = hrd_sum, row.names = sample_id)
out_file <- paste0(out_prefix, "_HRD.txt")
data.table::fwrite(hrd_df, out_file, sep = "\t", row.names = TRUE, quote = FALSE)
cat(sprintf("HRD = %.0f (LOH: %.0f + TAI: %.0f + LST: %.0f) -> %s\n", hrd_sum, res_loh, res_tai, res_lst, out_file))

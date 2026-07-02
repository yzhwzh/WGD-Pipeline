#!/usr/bin/env Rscript
#
# ASCAT wrapper
# 用法: Rscript ascat.R <tumor_bam> <normal_bam> <sample_id> <ref_dir> <bed>
#                      <outdir> <ref_fasta> <gender> <gc> <rt> <prefix>
#                      <threads> <gamma> <penalty> <genome> <minCounts>
#                      <min_base_qual> <min_map_qual> <alleleCounter>

library(ASCAT)
args <- commandArgs(trailingOnly = TRUE)

tumour_bam  <- args[1];  normal_bam <- args[2];  sample_id <- args[3]
alleles_dir <- args[4];  bed_file   <- args[5];  outdir    <- args[6]
ref_fasta   <- args[7];  gender     <- args[8];  gc_file   <- args[9]
rt_file     <- args[10]; prefix    <- args[11]
nthreads    <- if(length(args)>=12) as.integer(args[12]) else 8L
gamma       <- if(length(args)>=13) as.numeric(args[13]) else 1
penalty     <- if(length(args)>=14) as.numeric(args[14]) else 70
gv          <- if(length(args)>=15) args[15] else "hg19"
min_cnt     <- if(length(args)>=16) as.integer(args[16]) else 10L
min_bq      <- if(length(args)>=17) as.integer(args[17]) else 20L
min_mq      <- if(length(args)>=18) as.integer(args[18]) else 35L
ac_exe      <- if(length(args)>=19) args[19] else "/data/yuanwuzhou/Software/alleleCount/c/bin/alleleCounter"
has_bed     <- nchar(bed_file) > 0 && bed_file != "NONE"

# ASCAT 3.1.0 内部自动去 chr 前缀（readAlleleCountFiles 中 gsub("^chr", "")）
# chrom_names 始终用数值 1:22，不管 BAM 是 chr1 还是 1 都一致
chrom_names <- as.character(1:22)
loci_prefix   <- paste0(alleles_dir, "/G1000_loci_", gv, "_chr")
alleles_prefix <- paste0(alleles_dir, "/G1000_alleles_", gv, "_chr")

dir.create(outdir, FALSE, TRUE)

cat("=== prepareHTS ===\n")
ascat.prepareHTS(
  tumourseqfile = tumour_bam, normalseqfile = normal_bam,
  tumourname = prefix, normalname = paste0(prefix, "_N"),
  allelecounter_exe = ac_exe,
  alleles.prefix = alleles_prefix,
  loci.prefix   = loci_prefix,
  gender = gender, genomeVersion = gv, nthreads = nthreads,
  tumourLogR_file = file.path(outdir, "T_LogR.txt"),
  tumourBAF_file  = file.path(outdir, "T_BAF.txt"),
  normalLogR_file = file.path(outdir, "N_LogR.txt"),
  normalBAF_file  = file.path(outdir, "N_BAF.txt"),
  BED_file = if(has_bed) bed_file else NA,
  chrom_names = chrom_names, ref.fasta = ref_fasta,
  minCounts = min_cnt, min_base_qual = min_bq, min_map_qual = min_mq
)

invisible(system(paste0("rm -f ", getwd(), "/*alleleFrequencies_chr*.txt")))

cat("=== loadData ===\n")
ascat.bc <- ascat.loadData(
  Tumor_LogR_file = file.path(outdir, "T_LogR.txt"),
  Tumor_BAF_file  = file.path(outdir, "T_BAF.txt"),
  Germline_LogR_file = file.path(outdir, "N_LogR.txt"),
  Germline_BAF_file  = file.path(outdir, "N_BAF.txt"),
  chrs = chrom_names, gender = gender,
  genomeVersion = gv, isTargetedSeq = has_bed
)

cat("=== correctLogR ===\n")
if (nchar(gc_file) > 0 && file.exists(gc_file)) {
  ascat.bc <- ascat.correctLogR(ascat.bc,
    GCcontentfile = gc_file, replictimingfile = rt_file)
} else {
  cat("GC file not found, skipping correction:", gc_file, "\n")
}

cat("=== aspcf ===\n")
ascat.bc <- ascat.aspcf(ascat.bc,
  penalty = penalty, out.dir = outdir, out.prefix = "")

cat("=== runAscat ===\n")
ascat.output <- ascat.runAscat(ascat.bc,
  gamma = gamma, pdfPlot = TRUE, y_limit = 5,
  min_ploidy = 1.5, max_ploidy = 5.5,
  min_purity = 0.1, max_purity = 1.05,
  img.dir = outdir, img.prefix = "", write_segments = TRUE)

purity_file <- file.path(outdir, paste0(prefix, "_purity.txt"))
purity_df <- data.frame(
  sample = prefix, purity = ascat.output$purity,
  ploidy = ascat.output$ploidy,
  goodnessOfFit = ascat.output$goodnessOfFit,
  warnings = if(is.null(ascat.output$error) || is.na(ascat.output$error)) NA
             else as.character(ascat.output$error),
  stringsAsFactors = FALSE
)
write.table(purity_df, purity_file, sep = "\t", quote = FALSE, row.names = FALSE)
cat("Purity:", purity_file, "\n")

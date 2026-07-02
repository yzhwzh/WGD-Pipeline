#!/usr/bin/env Rscript
#
# collect_results.R — 汇总 ASCAT/FACETS/Sequenza → 纯度/倍性/HRD/MCN/WGD
# 用法: Rscript collect_results.R <sample> [outdir] [wgd_ploidy=2.5] [mcn=2]

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 1)
sid <- args[1]
bd  <- if(length(args)>=2) args[2] else getwd()
wgd_p <- if(length(args)>=3) as.numeric(args[3]) else 2.5
mcn_t <- if(length(args)>=4) as.numeric(args[4]) else 2
mcn_t2 <- mcn_t + 1

rt <- function(p, rn=FALSE) {
  if(file.exists(p)) tryCatch(read.table(p, header=TRUE,
    stringsAsFactors=FALSE, sep="\t", row.names=if(rn) 1 else NULL),
    error=function(e) NULL) else NULL
}
ep <- function(f, pc="purity", plc="ploidy") {
  d <- rt(f, rn=TRUE); if(is.null(d)) return(c(NA_real_,NA_real_)); c(d[[pc]][1],d[[plc]][1])
}
calc_mcn <- function(d, chr, st, en, maj, th=2) {
  if(is.null(d)||nrow(d)==0) return(NA_real_)
  d <- d[gsub("^chr","",d[[chr]]) %in% as.character(1:22), , drop=FALSE]
  if(nrow(d)==0) return(NA_real_)
  len <- pmax(d[[en]] - d[[st]] + 1, 0); tl <- sum(len, na.rm=TRUE)
  if(tl==0) return(NA_real_)
  sum(len[d[[maj]] >= th], na.rm=TRUE) / tl
}
wgd <- function(m, p) if(is.na(m)||is.na(p)) NA_integer_ else
  as.integer(m>=0.5 && p>=wgd_p)

# 安全提取 purity/ploidy，文件缺失时返回 NA
ep <- function(f, pc="purity", plc="ploidy") {
  d <- rt(f); if(is.null(d)) return(c(NA_real_,NA_real_)); c(d[[pc]][1],d[[plc]][1])
}
eh <- function(f) { d <- rt(f); if(is.null(d)) NA_real_ else d$HRD[1] }

ad <- file.path(bd,"ASCAT",sid)
ap <- ep(file.path(ad,paste0(sid,"_purity.txt")))
a <- list(purity=ap[1], ploidy=ap[2], hrd=eh(file.path(ad,paste0(sid,"_HRD.txt"))))
s <- rt(file.path(ad,paste0(sid,".segments.txt")))
a$mcn <- calc_mcn(s,"chr","startpos","endpos","nMajor",mcn_t)
a$mcn2 <- calc_mcn(s,"chr","startpos","endpos","nMajor",mcn_t2)
a$wgd <- wgd(a$mcn,a$ploidy)

fd <- file.path(bd,"FACETS")
fp <- ep(file.path(fd,paste0(sid,"_purity.txt")))
f <- list(purity=fp[1], ploidy=fp[2], hrd=eh(file.path(fd,paste0(sid,"_HRD.txt"))))
s2 <- rt(file.path(fd,paste0(sid,"_segment.txt")))
f$mcn <- calc_mcn(s2,"Chromosome","Start_position","End_position","A_cn",mcn_t)
f$mcn2 <- calc_mcn(s2,"Chromosome","Start_position","End_position","A_cn",mcn_t2)
f$wgd <- wgd(f$mcn,f$ploidy)

sd <- file.path(bd,"Sequenza",sid)
sp <- ep(file.path(sd,paste0(sid,"_alternative_solutions.txt")),"cellularity","ploidy")
sq <- list(purity=sp[1], ploidy=sp[2], hrd=eh(file.path(sd,paste0(sid,"_HRD.txt"))))
s3 <- rt(file.path(sd,paste0(sid,"_segments.txt")))
sq$mcn <- calc_mcn(s3,"chromosome","start.pos","end.pos","A",mcn_t)
sq$mcn2 <- calc_mcn(s3,"chromosome","start.pos","end.pos","A",mcn_t2)
sq$wgd <- wgd(sq$mcn,sq$ploidy)

res <- data.frame(sample=sid,
  ASCAT_purity=a$purity, ASCAT_ploidy=a$ploidy, ASCAT_HRD=a$hrd,
  ASCAT_MCN=a$mcn, ASCAT_MCN_high=a$mcn2, ASCAT_WGD=a$wgd,
  FACETS_purity=f$purity, FACETS_ploidy=f$ploidy, FACETS_HRD=f$hrd,
  FACETS_MCN=f$mcn, FACETS_MCN_high=f$mcn2, FACETS_WGD=f$wgd,
  Sequenza_purity=sq$purity, Sequenza_ploidy=sq$ploidy, Sequenza_HRD=sq$hrd,
  Sequenza_MCN=sq$mcn, Sequenza_MCN_high=sq$mcn2, Sequenza_WGD=sq$wgd)
write.table(res, file.path(bd,paste0(sid,"_summary.txt")), sep="\t",
  quote=FALSE, row.names=FALSE)
cat("Summary:", file.path(bd,paste0(sid,"_summary.txt")), "\n")
elapsed <- proc.time() - .GlobalEnv$.StartTime
cat(sprintf("Elapsed: %.1f min\n", elapsed[3]/60))

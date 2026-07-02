#!/usr/bin/env Rscript
# 用法: Rscript sequenza.R <seqz_bin> <out_dir> <gamma> [kmin] [prior_vals]
#   prior_vals: 逗号分隔8值, CN=0..7, 默认 "1,2,10,2,1,1,1,1"
#   深度过滤在 bam2seqz 阶段通过 -N 参数实现，不在 R 中重复过滤

library(sequenza)
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 3)
f <- args[1]; od <- args[2]; g <- as.numeric(args[3])
k <- if(length(args)>=4) as.integer(args[4]) else 15
pr <- if(length(args)>=5 && nchar(args[5])>0) as.numeric(strsplit(args[5],",")[[1]]) else NULL
sid <- basename(od)
dir.create(od, FALSE, TRUE)
cat(sprintf("=== extract gamma=%g kmin=%d ===\n", g, k))
test <- sequenza.extract(f, verbose=TRUE, kmin=k, gamma=g, parallel=0)
cat("=== fit ===\n")
cp <- if(is.null(pr)) sequenza.fit(test) else sequenza.fit(test, priors.table=data.frame(CN=0:7, value=pr))
cat("=== results ===\n")
sequenza.results(test, cp, sid, od)
cat("Done:", od, "\n")

#!/bin/bash
# setup_ref.sh — 下载未就绪的参考文件
set -euo pipefail
REF_DIR="$(cd "$(dirname "$0")/../ref" && pwd)"
PROXY="http://10.230.68.120:3128"

check() {
  if [ -f "$1" ]; then echo "  ✓ $1 ($(du -h "$1" | cut -f1))"
  else echo "  ✗ $1 — 缺失"; return 1; fi
}

echo "=== 完整性检查 ==="
for f in hg19/genome.fa hg19/sequenza.gc50Base.wig.gz hg19/dbsnp.vcf.gz \
         hg19/ascat/GC.txt hg19/wes/ascat/G1000_alleles_hg19_chr1.txt \
         hg38/genome_chr.fa hg38/hg38.gc50Base.wig.gz hg38/dbsnp_hg38.vcf.gz \
         hg38/ascat/G1000_loci_hg38_chr1.txt hg38/ascat/G1000_alleles_hg38_chr1.txt; do
  check "$REF_DIR/$f"
done

echo "=== 下载缺失: hg38 GC/RT ==="
cd "$REF_DIR/hg38/ascat"
for f in "GC_G1000_WGS_hg38.zip" "RT_G1000_WGS_hg38.zip"; do
  tag="${f%_WGS_hg38.zip}"
  if [ ! -f "${tag}_hg38.txt" ]; then
    echo "Downloading $f ..."
    export http_proxy=$PROXY; export https_proxy=$PROXY
    wget -q --timeout=600 "https://zenodo.org/api/records/14008443/files/$f/content" -O "$f"
    unzip -o "$f" && rm -f "$f"
  fi
done
echo "Done."

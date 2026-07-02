# WGD_Pipeline

肿瘤-正常配对 BAM 的 CNV/HRD/WGD 分析流程，同时运行 **ASCAT**、**FACETS**、**Sequenza** 三个独立工具，汇总纯度、倍性、HRD 评分（LOH+TAI+LST）和 WGD 状态。

## 支持的测序模式

| 模式 | 说明 | 目标数据 |
|------|------|---------|
| `mode=targeted` | 靶向Panel | 定制靶向 Panel（需专有 BED） |
| `mode=wgs` | 全基因组 | WGS 30X 数据 |
| `mode=wes` | 全外显子组 | WES 数据（需捕获 BED） |

## 快速开始

```bash
# 单样本运行（靶向Panel）
snakemake --cores 8 --config mode=targeted genome=hg19 \
  sample=RS25051
  sample_sheet=config/samples.tsv outdir=results

# WGS（hg38）
snakemake --cores 8 --config mode=wgs genome=hg38 \
  sample=HCC1395_WGS_1 \
  sample_sheet=config/samples.tsv outdir=results

# 批量处理全部样本（从 sample_sheet 读取）
snakemake --cores 24 --config mode=wgs genome=hg38 \
  sample_sheet=config/samples.tsv outdir=results
```

## 流程架构

```
                           ┌─────────────────┐
                           │  Tumor BAM  +   │
                           │  Normal BAM     │
                           └───────┬─────────┘
                                   │
                     ┌─────────────┼─────────────┐
                     ▼             ▼             ▼
               ┌───────────┐ ┌───────────┐ ┌───────────┐
               │  ASCAT    │ │  FACETS   │ │  Sequenza │
               │  3.1.0    │ │  0.6.2    │ │  3.2.0    │
               └─────┬─────┘ └─────┬─────┘ └─────┬─────┘
                     │             │             │
                     ▼             ▼             ▼
               ┌───────────┐ ┌───────────┐ ┌───────────┐
               │  scarHRD  │ │  scarHRD  │ │  scarHRD  │
               └─────┬─────┘ └─────┬─────┘ └─────┬─────┘
                     │             │             │
                     └─────────────┼─────────────┘
                                   ▼
                           ┌───────────────┐
                           │ collect_results│
                           │ Purity/Ploidy  │
                           │ HRD/WGD/MCN    │
                           └───────────────┘
```

三个工具并行运行，一个失败不影响其他工具。

## 输出说明

每个样本的输出结构：

```
results/
├── ASCAT/{sample}/       purity + ploidy + segments + CNV plots
├── FACETS/{sample}/      purity + ploidy + segments + CNV plots
├── Sequenza/{sample}/    purity + ploidy + segments + CNV plots
├── logs/                 运行日志
└── {sample}_summary.txt  汇总表
```

**汇总表字段**：Purity, Ploidy, HRD (LOH+TAI+LST), MCN, WGD — 每个工具各一份。

## 数据准备

### 参考文件

参考文件不直接包含在 Git 仓库中，需按以下方式准备：

| 基因组 | 文件 | 来源 |
|--------|------|------|
| **hg19** | `genome.fa` | [UCSC hg19](https://hgdownload.soe.ucsc.edu/goldenPath/hg19/bigZips/hg19.fa.gz) |
| | `dbsnp.vcf.gz` | [NCBI dbSNP b151 GRCh37](https://ftp.ncbi.nlm.nih.gov/snp/organisms/human_9606_b150_GRCh37p13/VCF/00-common_all.vcf.gz) |
| | `sequenza.gc50Base.wig.gz` | `sequenza-utils gc_wiggle -f genome.fa -w 50` |
| | ASCAT G1000 位点 | [VanLoo-lab/ascat ReferenceFiles/WGS](https://github.com/VanLoo-lab/ascat/tree/master/ReferenceFiles/WGS) |
| | **Target Panel BED** | ⚠️ CRO 专有，请联系合作方获取 |
| **hg38** | `genome.chr.fa` | [UCSC GRCh38](https://hgdownload.soe.ucsc.edu/goldenPath/hg38/bigZips/hg38.fa.gz) |
| | `dbsnp_hg38.vcf.gz` | [NCBI dbSNP b155 GRCh38](https://ftp.ncbi.nlm.nih.gov/snp/organisms/human_9606_b155_GRCh38p7/VCF/00-common_all.vcf.gz) |
| | `hg38.gc50Base.wig.gz` | `sequenza-utils gc_wiggle -f genome.chr.fa -w 50` |
| | ASCAT G1000 位点 (hg38) | [Zenodo 14008443](https://zenodo.org/records/14008443) |
| | WES Target BED | [UCSC bigBed S07604624](https://hgdownload.cse.ucsc.edu/gbdb/hg38/exomeProbesets/S07604624_Regions.bb) → `bigBedToBed` |

### 测试数据（HCC1395 SEQC-II）

HCC1395 SEQC-II 是国际参考样本，共 21 对 WGS 数据，覆盖 7 个测序中心。
数据来自 [SEQC-II 项目](https://www.nature.com/articles/s41597-024-XXXXX)，需联系数据源获取。

详细样本清单和下载方式见 `docs/test_data.md`。

## 环境要求

- **R** ≥ 4.0 + ASCAT 3.1.0 / FACETS 0.6.2 / Sequenza 3.2.0 / scarHRD
- **Python** 3.9 + Snakemake
- **samtools**, **tabix**, **bgzip**, **alleleCounter**

详细环境配置见 `workflow/envs/`。

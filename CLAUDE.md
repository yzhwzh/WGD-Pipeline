# WGD_Pipeline 开发规范

## 项目概述

基于 **Snakemake** 的 CNV/HRD/WGD 分析流程，并行运行 ASCAT / FACETS / Sequenza，计算纯度、倍性、HRD 评分（LOH+TAI+LST）和 WGD 状态。

## 架构

```bash
snakemake --cores 8 --use-conda --config sample=样本ID mode=targeted
```

| 模式 | 适用数据 | Sequenza | FACETS | BED |
|------|---------|----------|--------|-----|
| **targeted** | 靶向Panel | 窗口50bp, gamma=40 | depth=200-5000, cval=25-150 | 靶向 SNP BED |
| **wgs** | 全基因组 30X | 窗口200bp, gamma=80 | depth=10-4000, cval=25-400 | 无 |
| **wes** | 全外显子组 | 窗口50bp, gamma=60 | depth=50-1000, cval=25-75 | WES捕获BED |

## 目录规范（Snakemake 标准）

```
WGD_Pipeline/
├── workflow/                     # 流程代码
│   ├── Snakefile                 # 入口（Snakemake 自动发现）
│   ├── rules/                    # 模块化规则（.smk）
│   │   ├── ascat.smk
│   │   ├── facets.smk
│   │   ├── sequenza.smk
│   │   ├── scarHRD.smk
│   │   └── report.smk
│   ├── scripts/                  # R/Python 脚本
│   │   ├── ascat.R
│   │   ├── sequenza.R
│   │   ├── scarHRD.R
│   │   └── collect_results.R
│   ├── envs/                     # Conda 环境定义
│   │   ├── ascat.yml
│   │   ├── facets.yml
│   │   ├── sequenza.yml
│   │   └── scarHRD.yml
│   └── schemas/                  # 配置 schema（可选）
├── config/
│   ├── config.yaml               # 所有参数集中管理
│   └── samples.tsv               # 批量样本表
├── resources/                    # 参考文件（gitignored）
├── results/                      # 分析结果（gitignored）
├── logs/                         # 运行日志（gitignored）
├── tests/                        # 测试
├── docs/                         # 文档
├── CLAUDE.md / README.md / CHANGELOG.md
└── .gitignore
```

## 开发流程

### 环境搭建
```bash
# 安装 Snakemake
conda install -c conda-forge -c bioconda snakemake>=7.0

# 流程本身不需要额外安装环境（Snakemake --use-conda 自动管理）
```

### 配置
```bash
# 1. 编辑 config/config.yaml 设置参考文件路径
# 2. 编辑 config/samples.tsv 添加样本
# 3. 按需修改 workflow/envs/*.yml 中的版本号
```

### 运行
```bash
# 单样本（指定样本 ID）
snakemake --cores 8 --use-conda --config sample=RS25051 mode=targeted

# 批量（从 samples.tsv 读取）
snakemake --cores 8 --use-conda --config mode=wgs

# 指定配置文件
snakemake --cores 8 --use-conda --configfile config/config.yaml

# 预览执行计划
snakemake --cores 8 --use-conda --config sample=TEST -n

# 生成 DAG 图
snakemake --config sample=TEST --dag | dot -Tsvg > workflow/dag.svg
```

### 规则图
```
all (summary.txt)
├── collect_results
│   ├── run_ascat ──→ scarHRD_ascat
│   ├── run_facets ──→ scarHRD_facets
│   └── bam2seqz ──→ seqz_binning ──→ run_sequenza ──→ scarHRD_sequenza
```

## 关键设计原则

### 1. 版本锁定（conda YAML）
每个工具一个环境文件，精确锁定版本号：
```yaml
# workflow/envs/ascat.yml
dependencies:
  - bioconductor-ascat=3.1.2
  - r-base=4.2.3
```

### 2. 参数集中管理（config.yaml）
所有工具参数集中在 `config/config.yaml`，按 mode 自动选择默认值。修改参数不改代码。

### 3. 专有数据保护
靶向 Panel 的 SNP BED/VCF 文件（合作方专有设计）不提交 Git，通过符号链接引用原始文件。

### 4. 染色体格式自动检测
Snakemake 自动从 BAM header 检测染色体格式（chr1 vs 1），将正确参数传递给各工具。

### 5. R 脚本零硬编码
所有 R 脚本（ascat.R, sequenza.R, scarHRD.R, collect_results.R）的参数全部通过命令行传入，无硬编码路径/版本。

## R 脚本参数说明

| 脚本 | 参数 | 说明 |
|------|------|------|
| ascat.R | tumor normal sample ref_dir bed outdir fasta gender gc rt name threads gamma penalty chrom_flag | ref_dir 为 ASCAT 参考文件目录; chrom_flag="chr"或"" |
| sequenza.R | seqz_bin out_dir gamma [kmin] | gamma/kmin 按 mode 自动选择 |
| scarHRD.R | segments out_prefix tool [loh_size] | tool=ascat/facets/sequenza |
| collect_results.R | sample [outdir] [wgd_ploidy] [mcn] | WGD/HRD 阈值可配 |

## 外部依赖

| 工具 | 版本 | 安装 |
|------|------|------|
| Snakemake | ≥7.0 | conda install -c bioconda snakemake |
| ASCAT | 3.x | workflow/envs/ascat.yml |
| FACETS | 2.x | workflow/envs/facets.yml |
| Sequenza | 3.x | workflow/envs/sequenza.yml |
| scarHRD | 0.x | workflow/envs/scarHRD.yml |
| alleleCounter | 4.x | GitHub (需在 PATH 中)

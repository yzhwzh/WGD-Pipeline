# WGD Pipeline 性能测试报告

## 测试环境
- 机器: 1007GB RAM, Linux 6.8.0
- CPU: 8 cores
- BAM 数据: HCC1395 (SEQC-II 参考样本)
  - WGS: 60GB BAM, 30X coverage
  - Targeted Panel: 燃石靶向Panel
- 软件: ASCAT 3.1.0, FACETS 0.6.2 (cnv_facets 0.16.1), Sequenza 3.2.0, scarHRD

## hg19 Targeted (靶向Panel)

| 阶段 | 起止时间 | 耗时 |
|------|:--------:|:----:|
| FACETS snp-pileup + 分析 | 14:31 → 14:34 | ~3 min |
| ASCAT 计数 + 分析 | 14:31 → 14:45 | ~14 min |
| Sequenza bam2seqz + 分析 | 14:34 → 14:49 | ~15 min |
| scarHRD + 结果汇总 | 14:49 → 14:49 | <1 min |
| **总耗时（并行）** | **14:31 → 14:49** | **~17 min** |

### 结果

| 指标 | ASCAT | FACETS | Sequenza |
|------|:-----:|:------:|:--------:|
| Purity | 0.52 | 0.53 | 0.52 |
| Ploidy | 3.56 | 3.62 | 3.80 |
| HRD | 83 | 82 | 79 |
| WGD | 1 | 1 | 1 |

## hg38 WGS (全基因组)

| 阶段 | 起止时间 | 耗时 |
|------|:--------:|:----:|
| FACETS snp-pileup + 分析 | 15:04 → 15:33 | ~29 min |
| ASCAT 计数 + 分析 | 19:32 → 19:54 | ~22 min |
| Sequenza bam2seqz + 分析 | 19:32 → 20:32 | ~45 min |
| scarHRD + 结果汇总 | 20:32 → 20:32 | <1 min |
| **总耗时（并行）** | **19:32 → 20:32** | **~50 min** |

### 结果

| 指标 | ASCAT | FACETS | Sequenza |
|------|:-----:|:------:|:--------:|
| Purity | 1.00 | 0.88 | 1.00 |
| Ploidy | 3.10 | 5.43 | 3.30 |
| HRD | 76 | 93 | 82 |
| WGD | 1 | 1 | 1 |

## 瓶颈分析

- **WGS 耗时瓶颈**: Sequenza bam2seqz (samtools mpileup on 60GB BAM, ~45 min)
- **Targeted 耗时瓶颈**: ASCAT (panel 有 2.2M SNPs，串行计数需 ~14 min)
- 三个工具可并行运行，wall-time 由最慢工具决定
- 增加 CPU 核心数可加速 FACETS snp-pileup（按染色体并行）和 Sequenza bam2seqz（按染色体并行）

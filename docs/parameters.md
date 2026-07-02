# 参数对照表

## ASCAT

| 参数 | R 包默认 | targeted | wgs | wes |
|------|:--------:|:--------:|:---:|:---:|
| penalty | 70 | 70 | 70 | 70 |
| gamma | 0.55 | **1** | **1** | **1** |
| minCounts | 10 | **50** | **1** | 10 |
| min_base_qual | 20 | 20 | 20 | 20 |
| min_map_qual | 35 | 35 | 35 | 35 |

**gamma=1**: "For HTS data (WGS, WES and TS), gamma must be set to 1 in ascat.runASCAT"
— [VanLoo-lab/ascat README](https://github.com/VanLoo-lab/ascat)

**penalty=70**: "Default penalty for both ASPCF and ASmultiPCF is now 70 (was 25). It is suitable for SNP arrays, as well as WES and WGS data."
— [VanLoo-lab/ascat README, Changes since v2.5.3](https://github.com/VanLoo-lab/ascat)

---

## FACETS

| 参数 | 软件默认 | targeted | wgs | wes |
|------|:--------:|:--------:|:---:|:---:|
| depth | 25 4000 | **200 50000** | **10 5000** | **20 1000** |
| cval | 25 150 | 25 150 | **25 400** | 25 150 |
| snp_nbhd | 250 | **150** | **500** | 250 |
| proc_min_nhet | 15 | 15 | 15 | 15 |
| emcncf_min_nhet | 15 | 15 | 15 | 15 |
| afhet | 0.25 | 0.25 | 0.25 | 0.25 |

**cval**: "Critical values for segmentation. Larger values reduce segmentation. [25 150] is facets default based on exome data. For whole genome consider increasing to [25 400] and for targeted sequencing consider reducing them."
— [dariober/cnv_facets README](https://github.com/dariober/cnv_facets)

**snp_nbhd**: "250 is facets default based on exome data. This value should be similar to the median insert size of the libraries. For whole genome consider increasing to 500 and for target sequencing decrease to 150."
— [dariober/cnv_facets README](https://github.com/dariober/cnv_facets)

**depth**: 无软件默认值，按测序深度设定。targeted(高深度 panel) > wes > wgs

---

## Sequenza

| 参数 | R 包默认 | targeted | wgs | wes |
|------|:--------:|:--------:|:---:|:---:|
| gamma | 80 | 80 | 80 | 80 |
| kmin | 10 | 10 | 10 | 10 |
| prior | CN=2,value=2 | 默认 | 默认 | 默认 |
| window (seqz_binning) | 50 | 50 | **200** | 50 |
| min_depth (bam2seqz -N) | 无 | **200** | **10** | **20** |

**window**: sequenza-utils seqz_binning 参数，非 R 包参数。默认 50。WGS 数据密可用 200。
**min_depth**: sequenza-utils bam2seqz -N 参数，按测序深度设定。

**purity/ploidy 输出**: Sequenza 不输出独立 purity 文件。
`sequenza.fit()` 直接估计 cellularity(=purity) 和 ploidy，
结果写入 `_alternative_solutions.txt`（取最大后验概率的解），
由 `collect_results.R` 读取。

---

## 配置方法

编辑 `config/config.yaml`，按 `基因组 → 测序方法 → 软件 → 参数` 修改。

```yaml
hg19:
  targeted:
    ascat:
      minCounts: 50
    facets:
      depth: "200 50000"
    sequenza:
      min_depth: 200
      prior: ""                         # 默认 prior
      # prior: "1,2,10,2,1,1,1,1"       # 自定义格式: 8值对应 CN=0..7
```

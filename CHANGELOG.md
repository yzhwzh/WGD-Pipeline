# Changelog

## v1.0.0 (2026-06-29)

### 新增
- 初始版本，从 103.WGD_HRD 迁移重构
- 支持三种模式：targeted（靶向Panel）、wgs（全基因组）、wes（全外显子组）
- 并行运行 ASCAT、FACETS、Sequenza
- HRD 评分（LOH+TAI+LST）+ WGD 判定
- 参数文件独立暴露，无需修改代码
- conda 环境 YAML 锁定版本
- 配置文件与代码分离架构

### 变更
- 移除废弃的 ranshi（燃石）模式
- 移除 wgs38 模式，统一为 wgs + 参考文件区分
- 所有工具参数从 pipeline 代码拆分到独立参数文件
- 目录结构按 Snakemake/nf-core 标准重组

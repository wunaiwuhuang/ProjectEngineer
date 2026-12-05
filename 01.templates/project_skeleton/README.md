# project_skeleton

> 状态：骨架已建立（2026-12-05）；00.rawdata 待填，01 起待实现。
> 遵循：ProjectEngineer v3.1（2026-12-05）
> 根目录：/storage3/kwonschullab/Brian/ProjectEngineer/99.temp/_skeleton_build

## 顶层结构

| 目录 | 用途 |
|---|---|
| 00.topInfo/ | 配置、活动文档、历史 |
| 01.src/ | 代码、日志、环境清单 |
| 02.envs/ | 运行时环境 |
| 03.tools/ | 工具本体 |
| 04.RAWDATA/ | 原始数据 |
| 05.results/ | 结果 |
| 99.temp/ | 临时文件 |
| instruction/ | 可选：参考材料 |

## 总原则

1. 脊柱统一，插槽自由。
2. 编号即执行顺序；下游依赖上游。
3. 原始数据只增不改。
4. 失败要响。
5. 每个 stage 有 README + AUDIT。

## 文档地图

| 内容 | 位置 |
|---|---|
| 当前流程 | 00.topInfo/02.activedoc/CURRENT.md |
| 进度 | 00.topInfo/02.activedoc/PROGRESS.md |
| 决策 | 00.topInfo/02.activedoc/DECISIONS.md |
| 环境 | 01.src/envlists/ |
| 代码审计 | 01.src/script/AUDIT.md |
| 数据索引 | 04.RAWDATA/00.manifest/README.md |
| run 入口 | 01.src/script/lib/run_wrapper.sh |

## 当前阶段

- 00.rawdata：待填写来源与校验。
- 01.analysis_example：示例阶段，待替换为真实分析。

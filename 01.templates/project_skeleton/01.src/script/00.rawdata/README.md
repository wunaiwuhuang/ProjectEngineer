# 00.rawdata

流程版本：v1（2026-11-20_workflow_v1.md）

## 目的

获取、转换、校验、登记原始数据。

## 输入

- 外部来源：TODO（URL / 上游路径 / release id）
- 手工拷贝：TODO（谁、何时、怎么校验）

## 输出

- 数据本体 → 04.RAWDATA/<dataset>/
- run / 校验报告 → 05.results/00.rawdata/
- 数据索引 → 04.RAWDATA/00.manifest/README.md

## 主机

hpc02

## 完成标准

- 每个数据集在 manifest 有来源、日期、md5、行数。
- 文件齐全、校验通过、下游能直接读。
- 过 ProjectEngineer 的 `02.checklists/02.rawdata_acceptance.md`。

## 脚本

| 脚本 | 作用 | 状态 |
|---|---|---|
| （待实现） | — | — |

说明：即使没有代码、数据全靠手工，也必须保留本 README 与 AUDIT。

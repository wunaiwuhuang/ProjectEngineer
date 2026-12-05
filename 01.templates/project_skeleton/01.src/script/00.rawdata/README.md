# 00.rawdata

流程版本：v1（2026-12-05）
详细方法：00.topInfo/02.activedoc/2026-12-05_workflow_v1.md 第 4.1 节

## 目的

获取、转换、校验、登记原始数据。

## 输入

外部来源与手工拷贝：TODO（URL / 上游路径 / release id / 谁放的 / 如何校验）

## 输出

数据本体 → 04.RAWDATA/<dataset>/；run 与校验报告 → 05.results/00.rawdata/；索引 → 04.RAWDATA/00.manifest/README.md

## 主机

hpc02

## 完成标准

每个数据集在 manifest 有来源、日期、md5、行数；文件齐全、校验通过、下游能直接读。

## 脚本

| 脚本 | 作用 | 状态 |
|---|---|---|
| （待实现） | — | 待实现 |

## 当前状态（2026-12-05）

待实现。

## 约定

- 路径从 00.topInfo/01.config/ 读取，不写死。
- 唯一入口：`bash 01.src/script/lib/run_wrapper.sh 00.rawdata <script> [args...]`；
  不在本目录复制 wrapper。
- 日志写 01.src/logs/YYYYMMDD_HHMMSS-00.rawdata-<script>.log。
- 每次执行生成 run 目录，不覆盖历史；run 结构见 General 08。
- 每个源码文件只解决一个独立问题；目标 400 行以内，硬上限 800 行（G-COD-18）。
- 函数保持小；`main()` 只做编排，目标 80 行、硬上限 150 行（G-COD-19）。
- 公开接口写 docstring；注释解释 Why，不逐行翻译代码（G-COD-17、G-COD-21）。
- 生产校验抛项目异常，不用裸 `assert`（G-COD-22）。
- 期望基数、panel、生物 ID 只存一份配置/资产（G-COD-05）。
- 生成文档/manifest 用模板或 marker，单一写入（G-DOC-15）。
- 新增或修改脚本时同步更新本目录 AUDIT.md 与 01.src/script/AUDIT.md。

# 01.analysis_example

流程版本：v1（2026-12-03）
详细方法：00.topInfo/02.activedoc/2026-12-03_workflow_v1.md 第 4.2 节

## 目的

TODO

## 输入

TODO

## 输出

TODO

## 主机

hpc02

## 完成标准

TODO

## 脚本

| 脚本 | 作用 | 状态 |
|---|---|---|
| （待实现） | — | 待实现 |

## 当前状态（2026-12-03）

待实现。

## 约定

- 路径从 00.topInfo/01.config/ 读取，不写死。
- 唯一入口：`bash 01.src/script/lib/run_wrapper.sh 01.analysis_example <script> [args...]`；
  不在本目录复制 wrapper。
- 日志写 01.src/logs/YYYYMMDD_HHMMSS-01.analysis_example-<script>.log。
- 每次执行生成 run 目录，不覆盖历史；run 结构见 General 08。
- 新增或修改脚本时同步更新本目录 AUDIT.md 与 01.src/script/AUDIT.md。

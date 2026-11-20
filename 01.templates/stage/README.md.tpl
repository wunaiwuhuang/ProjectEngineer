# {{STAGE}}

流程版本：{{WORKFLOW_VERSION}}（{{DATE}}）
详细方法：00.topInfo/02.activedoc/{{WORKFLOW_FILE}} 第 {{SECTION}} 节

## 目的

{{PURPOSE}}

## 输入

{{INPUTS}}

## 输出

{{OUTPUTS}}

## 主机

{{HOST}}

## 完成标准

{{DONE_CRITERIA}}

## 脚本

| 脚本 | 作用 | 状态 |
|---|---|---|
| {{SCRIPT}} | {{SCRIPT_PURPOSE}} | 待实现 |

## 当前状态（{{DATE}}）

待实现。

## 约定

- 路径从 00.topInfo/01.config/ 读取，不写死。
- 唯一入口：`bash 01.src/script/lib/run_wrapper.sh {{STAGE}} <script> [args...]`；
  不在本目录复制 wrapper。
- 日志写 01.src/logs/YYYYMMDD_HHMMSS-{{STAGE}}-<script>.log。
- 每次执行生成 run 目录，不覆盖历史；run 结构见 General 08。
- 新增或修改脚本时同步更新本目录 AUDIT.md 与 01.src/script/AUDIT.md。

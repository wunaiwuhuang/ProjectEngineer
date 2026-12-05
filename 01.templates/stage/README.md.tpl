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
- 每个源码文件只解决一个独立问题；目标 400 行以内，硬上限 800 行（G-COD-18）。
- 函数保持小；`main()` 只做编排，目标 80 行、硬上限 150 行（G-COD-19）。
- 公开接口写 docstring；注释解释 Why，不逐行翻译代码（G-COD-17、G-COD-21）。
- 生产校验抛项目异常，不用裸 `assert`（G-COD-22）。
- 期望基数、panel、生物 ID 只存一份配置/资产（G-COD-05）。
- 生成文档/manifest 用模板或 marker，单一写入（G-DOC-15）。
- 新增或修改脚本时同步更新本目录 AUDIT.md 与 01.src/script/AUDIT.md。

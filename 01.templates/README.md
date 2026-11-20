# 01.templates

可直接复制的模板。占位符统一写成 `{{...}}`，复制后搜索 `{{` 全文替换。

| 文件 | 用途 |
|---|---|
| `stage/README.md.tpl` | 每个阶段 README 的七项契约 |
| `stage/AUDIT.md.tpl` | 每个阶段 AUDIT 的脚本/核对/问题 |
| `config/paths.yaml.tpl` | 每台主机的路径注册表 |
| `config/pipeline.yaml.tpl` | 方法参数 |
| `run/run_wrapper.sh.tpl` | 标准 run 目录 + 日志 + status |
| `docs/CURRENT.md.tpl` | 当前流程指针 |
| `docs/PROGRESS.md.tpl` | 进度日志 |
| `docs/DECISIONS.md.tpl` | 决策日志 |
| `docs/workflow.md.tpl` | 流程正文骨架 |

## 用法

1. 新项目先跑 `03.scripts/bootstrap_project.sh`，它会生成完整骨架（含 00.rawdata 与 lib/）。
2. 单个 stage 用 `stage/README.md.tpl` 与 `stage/AUDIT.md.tpl` 复制后替换。
3. 配置从 `config/*.tpl` 复制，按主机填值。
4. 长任务用 `run/run_wrapper.sh.tpl` 启动，保证 run 目录六件套。

## 占位符

| 占位符 | 含义 |
|---|---|
| `{{PROJECT_NAME}}` | 项目短名 |
| `{{PROJECT_ROOT}}` | 项目绝对根路径 |
| `{{HOST}}` | 主机名（hpc01/hpc02/hpc03） |
| `{{WORKFLOW_FILE}}` | 当前 workflow 文件名 |
| `{{WORKFLOW_VERSION}}` | workflow 版本（v1、v2…） |
| `{{DATE}}` | 日期 `YYYY-MM-DD` |
| `{{STAGE}}` | 阶段目录名（如 `01.hla_panel`） |
| `{{SCRIPT}}` | 脚本名 |
| `{{PURPOSE}}` / `{{INPUTS}}` / `{{OUTPUTS}}` / `{{HOST}}` / `{{DONE_CRITERIA}}` | stage README 七项 |
| `{{EXPECTED_INPUTS}}` / `{{EXPECTED_ROWS}}` | AUDIT 核对项 |
| `{{VERSION}}` / `{{PREVIOUS}}` | CURRENT 字段 |
| `{{SUMMARY}}` / `{{BACKGROUND}}` / `{{DECISION}}` / `{{RATIONALE}}` / `{{IMPACT}}` | DECISIONS 字段 |
| `{{SECTION}}` / `{{SCRIPT_PURPOSE}}` | 阶段 README 的节号与脚本用途 |
| `{{SHARED_FS}}` / `{{FS_OWNER_HOST}}` | 共享盘路径 / 其宿主主机（无则空） |
| `{{IO_HOST}}` / `{{CPU_HOST}}` / `{{GPU_HOST}}` | I/O、CPU、GPU 三类任务的主机名 |
| `{{SOURCE}}` / `{{HOSTS}}` | workflow 的依据与适用范围（首版写“无”） |
| `{{GOAL}}` / `{{NOT_DOING}}` | 目标 / 明确不做 |
| `{{DELIVERABLE}}` / `{{DELIVERABLE_PATH}}` / `{{FORMAT}}` | 交付物、路径、形式 |
| `{{TASK}}` / `{{OUTPUT}}` / `{{METHOD}}` / `{{DONE}}` | 阶段任务、产出、方法、完成标准 |
| `{{OLD}}` / `{{NEW}}` / `{{REASON}}` | 偏差表：旧做法、本版、原因 |
| `{{LIMITATION}}` | 已知局限 |
| `{{TERM}}` / `{{DEFINITION}}` | 术语与定义 |
| `{{ITEM}}` / `{{CONCLUSION}}` / `{{NEXT}}` / `{{BLOCKER}}` | PROGRESS 的已完成项、结论、下一步、阻塞 |
| `{{TITLE}}` / `{{OPTION_A}}` / `{{OPTION_B}}` / `{{STAGES}}` | DECISIONS 的标题、选项、影响阶段 |

以上是模板中使用的全部占位符；复制后搜索 `{{` 确认无遗漏。

## 注意

- 模板本身不参与运行，不要在这里写业务逻辑。
- 模板更新后，同步更新 `03.scripts/bootstrap_project.sh` 里对应的 heredoc。
- 模板的 stage README 引用 General 08 的 run 规范；如果 General 版本变了，这里也要改。

# 01.templates

**本目录是项目骨架的唯一渲染源。** `03.scripts/bootstrap_project.sh` 只做三件事：
复制模板、替换 `{{...}}`、补几个纯结构文件（各类 README、`lib/`、归档目录）。

改这里的文件等于改以后所有新项目。改完必须跑：

```bash
bash 03.scripts/refresh_skeleton.sh   # 重建 project_skeleton/ 快照
bash 03.scripts/tests/golden.sh       # bootstrap -> validate -> wrapper 冒烟
```

`project_skeleton/` 是 bootstrap 的输出快照，**不要手改**；它只用于浏览和回归比对。

## 文件与生成位置

| 模板 | 生成到 | 用途 |
|---|---|---|
| `config/paths.yaml.tpl` | `00.topInfo/01.config/paths_<host>.yaml` | 每台主机的路径注册表 |
| `config/pipeline.yaml.tpl` | `00.topInfo/01.config/pipeline.yaml` | 方法参数 |
| `docs/CURRENT.md.tpl` | `00.topInfo/02.activedoc/CURRENT.md` | 当前流程指针 |
| `docs/PROGRESS.md.tpl` | `00.topInfo/02.activedoc/PROGRESS.md` | 进度日志 |
| `docs/DECISIONS.md.tpl` | `00.topInfo/02.activedoc/DECISIONS.md` | 决策日志 |
| `docs/workflow.md.tpl` | `00.topInfo/02.activedoc/<date>_workflow_v1.md` | 流程正文 |
| `stage/README.md.tpl` | `01.src/script/<stage>/README.md` | 阶段七项契约 |
| `stage/AUDIT.md.tpl` | `01.src/script/<stage>/AUDIT.md` | 阶段实现审计 |
| `run/run_wrapper.sh.tpl` | `01.src/script/lib/run_wrapper.sh` | run 六件套的唯一入口 |

## 占位符

占位符统一写成 `{{...}}`，复制后搜索 `{{` 全文替换；bootstrap 结束时也会检查是否有残留。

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
| `{{SHARED_FS}}` / `{{FS_OWNER_HOST}}` | 共享盘路径 / 其宿主主机（无则 `""`） |
| `{{IO_HOST}}` / `{{CPU_HOST}}` / `{{GPU_HOST}}` | I/O、CPU、GPU 三类任务的主机名（无则 `""`） |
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
- `run/run_wrapper.sh.tpl` 不含占位符：它靠向上查找 `00.topInfo` + `05.results` 定位项目根，
  放在 `lib/` 里、从任何目录调用都成立，因此**不需要按项目改写**。
- 模板的 stage README 引用 General 08 的 run 规范；如果 General 版本变了，这里也要改。
- 新增模板时同步更新本表、`bootstrap_project.sh` 的渲染清单，以及 golden test 的断言。

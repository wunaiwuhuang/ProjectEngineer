#!/bin/bash
# ============================================================================
# File     : bootstrap_project.sh
# Purpose  : Create a ProjectEngineer-compliant project skeleton.
# Usage    : bash bootstrap_project.sh <project_root> <project_name> [host]
# Example  : bash bootstrap_project.sh /path/to/new_project new_project hpc02
# Rules    : G-LAY-01..13, G-DOC-01..14, G-DAT-02, G-RUN-02
# ============================================================================
set -euo pipefail

if [ $# -lt 2 ]; then
    echo "Usage: $0 <project_root> <project_name> [host]" >&2
    exit 2
fi

TARGET="${1%/}"
NAME="$2"
HOST="${3:-hpc02}"
DATE="$(date +%F)"
WF="${DATE}_workflow_v1.md"

if [ -e "$TARGET" ] && [ -n "$(ls -A "$TARGET" 2>/dev/null || true)" ]; then
    echo "ERROR: target exists and is not empty: $TARGET" >&2
    exit 1
fi

mkdir -p "$TARGET"
cd "$TARGET"

write() {
    local path="$1"
    mkdir -p "$(dirname "$path")"
    cat > "$path"
}

# ---------------------------------------------------------------- root
write "README.md" <<'EOF'
# @NAME@

> 状态：骨架已建立（@DATE@）；00.rawdata 待填，01 起待实现。
> 遵循：ProjectEngineer v2026-11-20
> 根目录：@ROOT@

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

## 当前阶段

- 00.rawdata：待填写来源与校验。
- 01.analysis_example：示例阶段，待替换为真实分析。
EOF

# ---------------------------------------------------------------- 00.topInfo
write "00.topInfo/README.md" <<'EOF'
# 00.topInfo

| 子目录 | 用途 |
|---|---|
| 01.config/ | 路径、参数、冻结表 |
| 02.activedoc/ | 当前流程、进度、决策 |
| 99.history/ | 旧版文档 |

原则：配置是唯一参数源；活动文档保持最新；历史只增不改。
EOF

write "00.topInfo/01.config/README.md" <<'EOF'
# 01.config

| 文件 | 作用 | 状态 |
|---|---|---|
| paths_@HOST@.yaml | 路径注册表 | active |
| pipeline.yaml | 方法参数 | active |

规则：路径只从这里读；改参数记 DECISIONS；改方法出新 workflow 版本。
EOF

write "00.topInfo/01.config/paths_@HOST@.yaml" <<'EOF'
# Path registry for @NAME@ on @HOST@.
project:
  name: @NAME@
  root: @ROOT@
  host: @HOST@
  shared_fs: ""
  fs_owner_host: ""
  workflow: 00.topInfo/02.activedoc/@WF@

execution:
  io_bound_host: ""
  cpu_bound_host: ""
  gpu_host: ""
  measured: {}

dirs:
  topinfo: 00.topInfo
  config: 00.topInfo/01.config
  activedoc: 00.topInfo/02.activedoc
  history: 00.topInfo/99.history
  src: 01.src
  lib: 01.src/script/lib
  scripts: 01.src/script
  logs: 01.src/logs
  envlists: 01.src/envlists
  envs: 02.envs
  tools: 03.tools
  rawdata: 04.RAWDATA
  results: 05.results
  temp: 99.temp

config:
  pipeline: 00.topInfo/01.config/pipeline.yaml

stages:
  "00": 00.rawdata
  "01": 01.analysis_example

envs: {}
tools: {}
data:
  rawdata_manifest: 04.RAWDATA/00.manifest/README.md

# Optional: add this section only when the project consumes an external
# read-only release; record the release id and resolved paths here.
upstream: {}
EOF

write "00.topInfo/01.config/pipeline.yaml" <<'EOF'
# Method parameters for @NAME@. No absolute paths here.
project:
  name: @NAME@
  workflow: @WF@
  seed: 20260101

reference: {}
candidate_filters: {}
peptides: {}
panel: {}
tools:
  mhci: []
  mhcii: []
scoring:
  external_thresholds: none
ranking:
  provisional: true
structure: {}
design: {}
EOF

write "00.topInfo/02.activedoc/README.md" <<'EOF'
# 02.activedoc

核心（不得改名）：
- CURRENT.md
- PROGRESS.md
- DECISIONS.md
- YYYY-MM-DD_workflow_vN.md

扩展（带前缀）：MEETING_ / HANDOVER_ / CROSS_SERVER_ / MAINT_ / NOTE_。
EOF

write "00.topInfo/02.activedoc/CURRENT.md" <<'EOF'
# CURRENT

当前生效流程：**`@WF@`**

| 项 | 值 |
|---|---|
| 版本 | v1 |
| 生效日期 | @DATE@ |
| 上一版 | 无 |
| 状态 | active |
| 下一版触发条件 | 见 workflow 第 8 节 |
EOF

write "00.topInfo/02.activedoc/PROGRESS.md" <<'EOF'
# PROGRESS

按日期追加，只记事实。

---

## @DATE@

**已完成**

- 项目骨架建立。

**下一步**

- 填写 00.rawdata 的来源与校验。

**阻塞**

- 无。
EOF

write "00.topInfo/02.activedoc/DECISIONS.md" <<'EOF'
# DECISIONS

| ID | 日期 | 决策 | 影响阶段 |
|---|---|---|---|
| D001 | @DATE@ | 采用 ProjectEngineer 规范 | 全部 |

---

## D001 · 采用 ProjectEngineer 规范

- **背景**：新项目启动，需要统一的目录、文档、配置、运行规范。
- **决定**：遵循 ProjectEngineer v2026-11-20。
- **影响**：目录、文档、run、审计按 General 执行。
EOF

write "00.topInfo/02.activedoc/@DATE@_workflow_v1.md" <<'EOF'
# @NAME@ · 流程 v1

| 项 | 值 |
|---|---|
| 文档 | workflow |
| 版本 | v1 |
| 日期 | @DATE@ |
| 状态 | active |
| 取代 | 无 |
| 依据 | 无（首版） |
| 适用范围 | @HOST@ |

## 0. 文档控制

- 按版本冻结；旧版进 99.history；CURRENT 指向当前版。

## 1. 目标与范围

- 目标：TODO
- 不做：TODO

## 2. 阶段

| # | 阶段 | 任务 | 产出 | 主机 |
|---|---|---|---|---|
| 00 | 00.rawdata | 数据获取/整理/登记 | 04.RAWDATA + manifest | @HOST@ |
| 01 | 01.analysis_example | TODO | TODO | @HOST@ |

## 3. 全局约定

遵循 ProjectEngineer `00.general/`。

## 4. 阶段详述

### 4.1 00.rawdata

- 目的：TODO
- 输入：TODO
- 输出：TODO
- 完成标准：TODO

### 4.2 01.analysis_example

- 目的：TODO
- 输入：TODO
- 输出：TODO
- 完成标准：TODO

## 5. 偏差

无。

## 6. 已知局限

无。

## 7. 交付物

TODO。

## 8. 变更触发条件

1. 数据来源改变；
2. 工具或版本升级；
3. 方法/参数改变；
4. 输出 schema 改变。
EOF

write "00.topInfo/99.history/README.md" <<'EOF'
# 99.history

旧版 workflow、旧技术文档、历史审计。只增不改。
EOF

# ---------------------------------------------------------------- 01.src
write "01.src/README.md" <<'EOF'
# 01.src

| 子目录 | 用途 |
|---|---|
| script/ | 代码，按执行顺序编号 |
| logs/ | 日志 |
| envlists/ | 环境与版本清单 |

原则：代码只从这里运行；日志必须落盘；环境清单必须可复现。
EOF

write "01.src/script/README.md" <<'EOF'
# 01.src/script

| 目录 | 任务 |
|---|---|
| lib/ | 公共库（不编号） |
| 00.rawdata/ | 数据获取/整理/登记（强制） |
| 01.analysis_example/ | 示例分析阶段 |

规则：
1. 分析从 01 开始；00 只给 rawdata。
2. 代码与 05.results 同名同号。
3. 每个 stage 有 README + AUDIT。
4. 下游依赖上游。
EOF

write "01.src/script/AUDIT.md" <<'EOF'
# 代码审计汇总

| 阶段 | 目录 | 脚本数 | 状态 |
|---|---|---|---|
| — | lib/ | 1 | 骨架 |
| 00 | 00.rawdata/ | 0 | 待实现 |
| 01 | 01.analysis_example/ | 0 | 待实现 |

| 脚本 | 用途 | 最近审计 | 备注 |
|---|---|---|---|
| lib/__init__.py | 包声明 | @DATE@ | — |
EOF

write "01.src/script/lib/README.md" <<'EOF'
# lib

公共库：io / logging / run / peptide / cache / stats / validate。
不编号、不产生 05.results/lib/。
业务脚本用 `from lib import ...`。
EOF

write "01.src/script/lib/__init__.py" <<'EOF'
"""Shared utilities for this project.

Keep reusable infrastructure here; stage scripts should not duplicate it.
"""

__version__ = "0.1.0"
EOF

write "01.src/script/00.rawdata/README.md" <<'EOF'
# 00.rawdata

流程版本：v1（@WF@）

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

@HOST@

## 完成标准

- 每个数据集在 manifest 有来源、日期、md5、行数。
- 文件齐全、校验通过、下游能直接读。
- 过 ProjectEngineer 的 `02.checklists/02.rawdata_acceptance.md`。

## 脚本

| 脚本 | 作用 | 状态 |
|---|---|---|
| （待实现） | — | — |

说明：即使没有代码、数据全靠手工，也必须保留本 README 与 AUDIT。
EOF

write "01.src/script/00.rawdata/AUDIT.md" <<'EOF'
# 00.rawdata · AUDIT

- 流程版本：v1（@DATE@）
- 状态：待实现
- 最近审计：@DATE@

## 脚本

| 脚本 | 用途 | 最近 run | 状态 |
|---|---|---|---|
| — | — | — | — |

## 输入/输出核对

| 数据集 | 来源 | md5 | 行数 | 结论 |
|---|---|---|---|---|
| — | — | — | — | — |

## 已知问题

- 待填写。

## 下游注意

- 01 阶段只读 04.RAWDATA，不得写入。
EOF

write "01.src/script/01.analysis_example/README.md" <<'EOF'
# 01.analysis_example

流程版本：v1（@DATE@）
详细方法：00.topInfo/02.activedoc/@WF@ 第 4.2 节

## 目的

TODO

## 输入

TODO

## 输出

TODO

## 主机

@HOST@

## 完成标准

TODO

## 脚本

| 脚本 | 作用 | 状态 |
|---|---|---|
| （待实现） | — | — |

## 当前状态（@DATE@）

待实现。

## 约定

- 路径从 00.topInfo/01.config/ 读取。
- 日志写 01.src/logs/YYYYMMDD_HHMMSS-01.analysis_example-<script>.log。
- 每次执行生成 run 目录，不覆盖历史。
EOF

write "01.src/script/01.analysis_example/AUDIT.md" <<'EOF'
# 01.analysis_example · AUDIT

- 流程版本：v1（@DATE@）
- 状态：待实现
- 最近审计：@DATE@

## 脚本

| 脚本 | 用途 | 最近 run | 状态 |
|---|---|---|---|
| — | — | — | — |

## 输入/输出核对

| 项 | 期望 | 实际 | 结论 |
|---|---|---|---|
| 输出行数 | — | — | — |
| 缺失/空值 | 0 | — | — |

## 已知问题

- 待实现。

## 下游注意

- 无。
EOF

write "01.src/logs/README.md" <<'EOF'
# logs

命名：YYYYMMDD_HHMMSS-<stage>-<script>.log
每次执行一个文件；失败也保留。
EOF

write "01.src/envlists/README.md" <<'EOF'
# envlists

记录每个环境的版本、来源、安装命令、校验和。按 General `G-ENV-03` 执行。
EOF

# ---------------------------------------------------------------- 02/03
write "02.envs/README.md" <<'EOF'
# 02.envs

运行时环境。一个用途一个环境；共享优先，冲突才隔离。
详细版本记录到 01.src/envlists/。
EOF

write "03.tools/README.md" <<'EOF'
# 03.tools

工具本体。一个工具一个目录，附 PROJECT_NOTES.md；
vendor 自带 README 保留不动。
EOF

# ---------------------------------------------------------------- 04.RAWDATA
write "04.RAWDATA/README.md" <<'EOF'
# 04.RAWDATA

原始数据，只增不改。
每个数据集登记来源、日期、md5、行数；
派生数据写 05.results，不写这里。
EOF

write "04.RAWDATA/00.manifest/README.md" <<'EOF'
# 00.manifest · 数据索引

| 数据 | 来源 | 日期 | 位置 | md5 |
|---|---|---|---|---|
| TODO | TODO | @DATE@ | TODO | TODO |

规则：新增数据追加一行；删除要留痕。
EOF

# ---------------------------------------------------------------- 05.results
write "05.results/README.md" <<'EOF'
# 05.results

| 目录 | 内容 |
|---|---|
| 00.rawdata/ | rawdata 的 run / 校验报告 |
| 01.analysis_example/ | 示例阶段结果 |
| 99.archive/ | 归档 |

规则：与 01.src/script 同名同号；不覆盖历史。
EOF

write "05.results/00.rawdata/README.md" <<'EOF'
# 00.rawdata（结果）

对应 01.src/script/00.rawdata/。
存放 run 目录、校验报告、manifest 副本；数据本体在 04.RAWDATA/。
EOF

write "05.results/01.analysis_example/README.md" <<'EOF'
# 01.analysis_example（结果）

对应 01.src/script/01.analysis_example/。
存放该阶段的输出与 runs/。
EOF

write "05.results/99.archive/README.md" <<'EOF'
# 99.archive

归档旧结果。只增不改。
EOF

write "99.temp/README.md" <<'EOF'
# 99.temp

临时文件。可随时清空；不可再生的东西不得只存在这里。
EOF

# ---------------------------------------------------------------- placeholders
find "$TARGET" -type f \( -name '*.md' -o -name '*.yaml' -o -name '*.py' \) -print0 \
    | xargs -0 sed -i \
        -e "s|@NAME@|$NAME|g" \
        -e "s|@ROOT@|$TARGET|g" \
        -e "s|@HOST@|$HOST|g" \
        -e "s|@DATE@|$DATE|g" \
        -e "s|@WF@|$WF|g"

# Rename files whose names contain placeholders (e.g. paths_@HOST@.yaml).
while IFS= read -r -d '' file; do
    base="$(basename "$file")"
    new="$base"
    new="${new//@NAME@/$NAME}"
    new="${new//@HOST@/$HOST}"
    new="${new//@DATE@/$DATE}"
    new="${new//@WF@/$WF}"
    if [ "$new" != "$base" ]; then
        mv "$file" "$(dirname "$file")/$new"
    fi
done < <(find "$TARGET" -type f -print0)

if grep -rIl '@[A-Z_]*@' "$TARGET" >/dev/null 2>&1; then
    echo "ERROR: unresolved placeholders remain under $TARGET" >&2
    exit 1
fi

echo "Project skeleton created: $TARGET"
echo "Next: fill 00.rawdata/README.md, then run validate_project.py"

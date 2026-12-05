#!/bin/bash
# ============================================================================
# File     : bootstrap_project.sh
# Purpose  : Create a ProjectEngineer-compliant project skeleton.
# Inputs   : <project_root> <project_name> [host]
# Outputs  : the 7 fixed top-level dirs, 00.rawdata, lib/run_wrapper.sh,
#            three archive dirs, docs, config, and 05.results mirrors.
# Host     : hpc01/hpc02 (needs 01.templates/ next to this script)
# Usage    : bash bootstrap_project.sh /path/to/new_project new_project hpc02
# Rules    : G-LAY-01..13, G-DOC-01..14, G-DAT-02, G-RUN-02, G-COD-03
# Notes    : 01.templates/ is the single rendering source; this script only
#            copies, substitutes and adds the short structural READMEs.
#            Override the template root with PROJECTENGINEER_TEMPLATES.
#            On a full /tmp: mkdir -p <project>/99.temp/tmp and set TMPDIR.
# ============================================================================
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TPL="${PROJECTENGINEER_TEMPLATES:-$HERE/../01.templates}"
RENDER="$HERE/render_tpl.py"
PYTHON="${PYTHON:-python3}"

if [ $# -lt 2 ]; then
    echo "Usage: $0 <project_root> <project_name> [host]" >&2
    exit 2
fi

TARGET="${1%/}"
NAME="$2"
HOST="${3:-hpc02}"
DATE="$(date +%F)"
WF="${DATE}_workflow_v1.md"

[ -d "$TPL" ] || { echo "ERROR: templates not found: $TPL" >&2; exit 1; }
[ -f "$RENDER" ] || { echo "ERROR: missing $RENDER" >&2; exit 1; }
command -v "$PYTHON" >/dev/null 2>&1 || { echo "ERROR: $PYTHON not found" >&2; exit 1; }

if [ -e "$TARGET" ] && [ -n "$(ls -A "$TARGET" 2>/dev/null || true)" ]; then
    echo "ERROR: target exists and is not empty: $TARGET" >&2
    exit 1
fi

mkdir -p "$TARGET"

MAP="$(mktemp "${TMPDIR:-/tmp}/pe-map.XXXXXX")"
cleanup() { rm -f "$MAP"; }
trap cleanup EXIT

write() {
    local path="$TARGET/$1"
    mkdir -p "$(dirname "$path")"
    cat > "$path"
}

copy_tpl() {
    local src="$TPL/$1"
    local dest="$TARGET/$2"
    mkdir -p "$(dirname "$dest")"
    cp "$src" "$dest"
}

render_one() {
    local src="$TPL/$1"
    local dest="$TARGET/$2"
    shift 2
    "$PYTHON" "$RENDER" "$src" "$dest" --map "$MAP" "$@"
}

# ---------------------------------------------------------------- placeholder map
cat > "$MAP" <<EOF
PROJECT_NAME=$NAME
PROJECT_ROOT=$TARGET
DATE=$DATE
HOST=$HOST
WORKFLOW_FILE=$WF
WORKFLOW_VERSION=v1
VERSION=v1
PREVIOUS=无
SOURCE=无（首版）
HOSTS=$HOST
GOAL=TODO
NOT_DOING=TODO
DELIVERABLE=TODO
DELIVERABLE_PATH=TODO
FORMAT=TODO
TASK=TODO
OUTPUT=TODO
PURPOSE=TODO
INPUTS=TODO
OUTPUTS=TODO
METHOD=TODO
DONE=TODO
OLD=无
NEW=无
REASON=无
LIMITATION=无
TERM=TODO
DEFINITION=TODO
ITEM=项目骨架建立。
CONCLUSION=无。
NEXT=填写 00.rawdata 的来源与校验。
BLOCKER=无。
SUMMARY=采用 ProjectEngineer 规范
TITLE=采用 ProjectEngineer 规范
BACKGROUND=新项目启动，需要统一的目录、文档、配置、运行规范。
OPTION_A=从零自建目录
OPTION_B=遵循 ProjectEngineer（选定）
DECISION=遵循 ProjectEngineer v3.1（2026-12-05）
RATIONALE=统一结构，便于交接与复现
IMPACT=目录、文档、run、审计按 General 执行
STAGES=全部
SHARED_FS=""
FS_OWNER_HOST=""
IO_HOST=""
CPU_HOST=""
GPU_HOST=""
STAGE=analysis_example
EOF

# ---------------------------------------------------------------- template-backed files
copy_tpl config/paths.yaml.tpl "00.topInfo/01.config/paths_$HOST.yaml"
copy_tpl config/pipeline.yaml.tpl "00.topInfo/01.config/pipeline.yaml"
copy_tpl docs/CURRENT.md.tpl "00.topInfo/02.activedoc/CURRENT.md"
copy_tpl docs/PROGRESS.md.tpl "00.topInfo/02.activedoc/PROGRESS.md"
copy_tpl docs/DECISIONS.md.tpl "00.topInfo/02.activedoc/DECISIONS.md"
copy_tpl docs/workflow.md.tpl "00.topInfo/02.activedoc/$WF"
copy_tpl run/run_wrapper.sh.tpl "01.src/script/lib/run_wrapper.sh"

# ---------------------------------------------------------------- root
write "README.md" <<'EOF'
# {{PROJECT_NAME}}

> 状态：骨架已建立（{{DATE}}）；00.rawdata 待填，01 起待实现。
> 遵循：ProjectEngineer v3.1（2026-12-05）
> 根目录：{{PROJECT_ROOT}}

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
| paths_{{HOST}}.yaml | 路径注册表 | active |
| pipeline.yaml | 方法参数 | active |

规则：路径只从这里读；改参数记 DECISIONS；改方法出新 workflow 版本。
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
| lib/ | 公共库（不编号）+ run_wrapper.sh |
| 00.rawdata/ | 数据获取/整理/登记（强制） |
| 01.analysis_example/ | 示例分析阶段 |
| 99.archive/ | 归档旧脚本（只增不改） |

规则：
1. 分析从 01 开始；00 只给 rawdata。
2. 代码与 05.results 同名同号。
3. 每个 stage 有 README + AUDIT。
4. 下游依赖上游。
5. 阶段目录只用两位数字，字母后缀只用于脚本名。
6. 每个源码文件只解决一个独立问题；目标 400 行以内，硬上限 800 行。
7. 公开接口写 docstring；注释解释 Why，不逐行翻译代码。
8. 函数保持小；main() 只做编排，硬上限 150 行。
9. 生产校验抛项目异常，不用裸 assert。
10. 生成文档/manifest 用模板或 marker，单一写入；期望基数/ID 只存一份。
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
| lib/__init__.py | 包声明 | {{DATE}} | — |
| lib/run_wrapper.sh | run 六件套入口 | {{DATE}} | 所有阶段共用 |
EOF

write "01.src/script/lib/README.md" <<'EOF'
# lib

公共库：io / logging / run / peptide / cache / stats / validate。
不编号、不产生 05.results/lib/。
业务脚本用 `from lib import ...`。

`run_wrapper.sh` 是 run 目录、日志、status 的唯一入口，所有阶段共用一份：

```bash
bash 01.src/script/lib/run_wrapper.sh <stage> <script> [args...]
```
EOF

write "01.src/script/lib/__init__.py" <<'EOF'
"""Shared utilities for this project.

Keep reusable infrastructure here; stage scripts should not duplicate it.
"""

__version__ = "0.1.0"
EOF

write "01.src/script/99.archive/README.md" <<'EOF'
# 99.archive（代码）

归档旧脚本。只增不改；被归档的编号不复用。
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
| TODO | TODO | {{DATE}} | TODO | TODO |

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
# 99.archive（结果）

归档旧结果。只增不改。
EOF

write "99.temp/README.md" <<'EOF'
# 99.temp

临时文件。可随时清空；不可再生的东西不得只存在这里。
EOF

# ---------------------------------------------------------------- stage docs
render_one stage/README.md.tpl "01.src/script/00.rawdata/README.md" \
    STAGE=00.rawdata SECTION=4.1 \
    PURPOSE='获取、转换、校验、登记原始数据。' \
    INPUTS='外部来源与手工拷贝：TODO（URL / 上游路径 / release id / 谁放的 / 如何校验）' \
    OUTPUTS='数据本体 → 04.RAWDATA/<dataset>/；run 与校验报告 → 05.results/00.rawdata/；索引 → 04.RAWDATA/00.manifest/README.md' \
    DONE_CRITERIA='每个数据集在 manifest 有来源、日期、md5、行数；文件齐全、校验通过、下游能直接读。' \
    SCRIPT='（待实现）' SCRIPT_PURPOSE='—'

render_one stage/AUDIT.md.tpl "01.src/script/00.rawdata/AUDIT.md" \
    STAGE=00.rawdata EXPECTED_INPUTS='—' EXPECTED_ROWS='—' \
    SCRIPT='—' SCRIPT_PURPOSE='—'

render_one stage/README.md.tpl "01.src/script/01.analysis_example/README.md" \
    STAGE=01.analysis_example SECTION=4.2 \
    PURPOSE=TODO INPUTS=TODO OUTPUTS=TODO DONE_CRITERIA=TODO \
    SCRIPT='（待实现）' SCRIPT_PURPOSE='—'

render_one stage/AUDIT.md.tpl "01.src/script/01.analysis_example/AUDIT.md" \
    STAGE=01.analysis_example EXPECTED_INPUTS='—' EXPECTED_ROWS='—' \
    SCRIPT='—' SCRIPT_PURPOSE='—'

# ---------------------------------------------------------------- substitute everything else
"$PYTHON" "$RENDER" --tree "$TARGET" --map "$MAP"

# ---------------------------------------------------------------- permissions
find "$TARGET" -type f \( -name '*.md' -o -name '*.yaml' -o -name '*.py' \) -exec chmod 644 {} +
chmod 755 "$TARGET/01.src/script/lib/run_wrapper.sh"

# ---------------------------------------------------------------- verify
if grep -rIl '{{[A-Z0-9_]*}}' "$TARGET" >/dev/null 2>&1; then
    echo "ERROR: unresolved placeholders remain under $TARGET" >&2
    grep -rIl '{{[A-Z0-9_]*}}' "$TARGET" >&2
    exit 1
fi

echo "Project skeleton created: $TARGET"
echo "Next: fill 00.rawdata/README.md, then run validate_project.py"

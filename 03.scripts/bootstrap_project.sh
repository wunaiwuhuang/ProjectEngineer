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
PREVIOUS=none
SOURCE=none (first version)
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
OLD=none
NEW=none
REASON=none
LIMITATION=none
TERM=TODO
DEFINITION=TODO
ITEM=Project skeleton created.
CONCLUSION=None.
NEXT=Fill in the source and verification for 00.rawdata.
BLOCKER=None.
SUMMARY=Adopt the ProjectEngineer specification
TITLE=Adopt the ProjectEngineer specification
BACKGROUND=A new project starts and needs uniform directory, documentation, configuration, and run conventions.
OPTION_A=Build directories from scratch
OPTION_B=Follow ProjectEngineer (selected)
DECISION=Follow ProjectEngineer v3.1 (2026-12-05)
RATIONALE=Uniform structure for easier handover and reproducibility
IMPACT=Directories, documents, runs, and audits follow General
STAGES=All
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

> Status: skeleton created ({{DATE}}); 00.rawdata to be filled, 01 onward to be implemented.
> Follows: ProjectEngineer v3.1 (2026-12-05)
> Root: {{PROJECT_ROOT}}

## Top-level structure

| Directory | Purpose |
|---|---|
| 00.topInfo/ | Configuration, active documents, history |
| 01.src/ | Code, logs, environment lists |
| 02.envs/ | Runtime environments |
| 03.tools/ | Tool binaries |
| 04.RAWDATA/ | Raw data |
| 05.results/ | Results |
| 99.temp/ | Temporary files |
| instruction/ | Optional: reference material |

## Overall principles

1. One spine, free slots.
2. Numbering is execution order; downstream depends on upstream.
3. Raw data is append-only.
4. Fail loudly.
5. Every stage has README + AUDIT.

## Document map

| Content | Location |
|---|---|
| Current workflow | 00.topInfo/02.activedoc/CURRENT.md |
| Progress | 00.topInfo/02.activedoc/PROGRESS.md |
| Decisions | 00.topInfo/02.activedoc/DECISIONS.md |
| Environment | 01.src/envlists/ |
| Code audit | 01.src/script/AUDIT.md |
| Data index | 04.RAWDATA/00.manifest/README.md |
| Run entry point | 01.src/script/lib/run_wrapper.sh |

## Current stages

- 00.rawdata: source and verification to be filled.
- 01.analysis_example: example stage; replace with the real analysis.
EOF

# ---------------------------------------------------------------- 00.topInfo
write "00.topInfo/README.md" <<'EOF'
# 00.topInfo

| Subdirectory | Purpose |
|---|---|
| 01.config/ | Paths, parameters, frozen tables |
| 02.activedoc/ | Current workflow, progress, decisions |
| 99.history/ | Old document versions |

Principle: configuration is the single source of parameters; active documents stay current; history is append-only.
EOF

write "00.topInfo/01.config/README.md" <<'EOF'
# 01.config

| File | Purpose | Status |
|---|---|---|
| paths_{{HOST}}.yaml | Path registry | active |
| pipeline.yaml | Method parameters | active |

Rules: read paths only from here; record parameter changes in DECISIONS; create a new workflow version for method changes.
EOF

write "00.topInfo/02.activedoc/README.md" <<'EOF'
# 02.activedoc

Core files (must not be renamed):
- CURRENT.md
- PROGRESS.md
- DECISIONS.md
- YYYY-MM-DD_workflow_vN.md

Extensions (use a prefix): MEETING_ / HANDOVER_ / CROSS_SERVER_ / MAINT_ / NOTE_.
EOF

write "00.topInfo/99.history/README.md" <<'EOF'
# 99.history

Old workflow versions, old technical documents, historical audits. Append-only.
EOF

# ---------------------------------------------------------------- 01.src
write "01.src/README.md" <<'EOF'
# 01.src

| Subdirectory | Purpose |
|---|---|
| script/ | Code, numbered by execution order |
| logs/ | Logs |
| envlists/ | Environment and version lists |

Principles: run code only from here; logs must be written to disk; environment lists must be reproducible.
EOF

write "01.src/script/README.md" <<'EOF'
# 01.src/script

| Directory | Task |
|---|---|
| lib/ | Shared library (unnumbered) + run_wrapper.sh |
| 00.rawdata/ | Data acquisition/organization/registration (mandatory) |
| 01.analysis_example/ | Example analysis stage |
| 99.archive/ | Archived old scripts (append-only) |

Rules:
1. Analysis starts at 01; 00 is reserved for rawdata.
2. Code and 05.results use the same name and number.
3. Every stage has README + AUDIT.
4. Downstream depends on upstream.
5. Stage directories use two digits only; letter suffixes are for script names only.
6. Each source file solves one independent problem; aim for 400 lines or fewer and a hard maximum of 800 lines.
7. Public interfaces have docstrings; comments explain why, not what.
8. Keep functions small; main() only orchestrates, hard maximum 150 lines.
9. Production validation raises project exceptions; no bare assert.
10. Generated docs/manifests use templates or markers with a single writer; expected counts/IDs live in one source.
EOF

write "01.src/script/AUDIT.md" <<'EOF'
# Code audit summary

| Stage | Directory | Script count | Status |
|---|---|---|---|
| — | lib/ | 1 | Skeleton |
| 00 | 00.rawdata/ | 0 | To be implemented |
| 01 | 01.analysis_example/ | 0 | To be implemented |

| Script | Purpose | Last audit | Notes |
|---|---|---|---|
| lib/__init__.py | Package declaration | {{DATE}} | — |
| lib/run_wrapper.sh | Entry point for the six-file run record | {{DATE}} | Shared by all stages |
EOF

write "01.src/script/lib/README.md" <<'EOF'
# lib

Shared library: io / logging / run / peptide / cache / stats / validate.
Unnumbered; does not produce 05.results/lib/.
Business scripts use `from lib import ...`.

`run_wrapper.sh` is the single entry point for run directories, logs, and status; all stages share one copy:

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
# 99.archive (code)

Archive old scripts. Append-only; archived numbers are not reused.
EOF

write "01.src/logs/README.md" <<'EOF'
# logs

Naming: YYYYMMDD_HHMMSS-<stage>-<script>.log
One file per execution; keep failures too.
EOF

write "01.src/envlists/README.md" <<'EOF'
# envlists

Record each environment's version, source, install command, and checksum. Follow General `G-ENV-03`.
EOF

# ---------------------------------------------------------------- 02/03
write "02.envs/README.md" <<'EOF'
# 02.envs

Runtime environments. One environment per purpose; prefer shared environments and isolate only on conflict.
Record detailed versions in 01.src/envlists/.
EOF

write "03.tools/README.md" <<'EOF'
# 03.tools

Tool binaries. One directory per tool with PROJECT_NOTES.md;
keep the vendor's own README untouched.
EOF

# ---------------------------------------------------------------- 04.RAWDATA
write "04.RAWDATA/README.md" <<'EOF'
# 04.RAWDATA

Raw data; append-only.
Register each dataset's source, date, md5, and row count;
write derived data to 05.results, not here.
EOF

write "04.RAWDATA/00.manifest/README.md" <<'EOF'
# 00.manifest · Data index

| Data | Source | Date | Location | md5 |
|---|---|---|---|---|
| TODO | TODO | {{DATE}} | TODO | TODO |

Rule: append one row per new dataset; deletions must leave a trace.
EOF

# ---------------------------------------------------------------- 05.results
write "05.results/README.md" <<'EOF'
# 05.results

| Directory | Content |
|---|---|
| 00.rawdata/ | rawdata runs / validation reports |
| 01.analysis_example/ | Example stage results |
| 99.archive/ | Archive |

Rules: same name and number as 01.src/script; never overwrite history.
EOF

write "05.results/00.rawdata/README.md" <<'EOF'
# 00.rawdata (results)

Corresponds to 01.src/script/00.rawdata/.
Holds run directories, validation reports, and manifest copies; the data itself is in 04.RAWDATA/.
EOF

write "05.results/01.analysis_example/README.md" <<'EOF'
# 01.analysis_example (results)

Corresponds to 01.src/script/01.analysis_example/.
Holds the stage's outputs and runs/.
EOF

write "05.results/99.archive/README.md" <<'EOF'
# 99.archive (results)

Archive old results. Append-only.
EOF

write "99.temp/README.md" <<'EOF'
# 99.temp

Temporary files. May be cleared at any time; nothing that cannot be regenerated may exist only here.
EOF

# ---------------------------------------------------------------- stage docs
render_one stage/README.md.tpl "01.src/script/00.rawdata/README.md" \
    STAGE=00.rawdata SECTION=4.1 \
    PURPOSE='Acquire, convert, verify, and register raw data.' \
    INPUTS='External sources and manual copies: TODO (URL / upstream path / release id / who placed it / how to verify)' \
    OUTPUTS='Data itself -> 04.RAWDATA/<dataset>/; runs and validation reports -> 05.results/00.rawdata/; index -> 04.RAWDATA/00.manifest/README.md' \
    DONE_CRITERIA='Every dataset has source, date, md5, and row count in the manifest; files are complete, verification passes, and downstream can read them directly.' \
    SCRIPT='(to be implemented)' SCRIPT_PURPOSE='—'

render_one stage/AUDIT.md.tpl "01.src/script/00.rawdata/AUDIT.md" \
    STAGE=00.rawdata EXPECTED_INPUTS='—' EXPECTED_ROWS='—' \
    SCRIPT='—' SCRIPT_PURPOSE='—'

render_one stage/README.md.tpl "01.src/script/01.analysis_example/README.md" \
    STAGE=01.analysis_example SECTION=4.2 \
    PURPOSE=TODO INPUTS=TODO OUTPUTS=TODO DONE_CRITERIA=TODO \
    SCRIPT='(to be implemented)' SCRIPT_PURPOSE='—'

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

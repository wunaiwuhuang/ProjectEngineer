#!/bin/bash
# ============================================================================
# File     : run_wrapper.sh.tpl
# Purpose  : Standard run wrapper: create run dir, meta, status, exit_code,
#            log, and execute one stage script.
# Usage    : bash run_wrapper.sh <stage_dir> <script_name> [args...]
# ============================================================================
set -u

# The wrapper is expected to live in 01.src/script/<stage>/.
# Derive the project root from its own location; do not hardcode it.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
STAGE="$1"
SCRIPT="$2"
shift 2 || true
PYTHON="${PYTHON:-python3}"
BASE="${SCRIPT%.*}"

TS="$(date +%Y%m%d_%H%M%S)"
RUN="$ROOT/05.results/$STAGE/runs/$TS-$BASE"
SUFFIX=""
if [ -e "$RUN" ]; then
    N=2
    while [ -e "$RUN-$N" ]; do
        N=$((N + 1))
    done
    RUN="$RUN-$N"
    SUFFIX="-$N"
fi
LOG="$ROOT/01.src/logs/$TS-$STAGE-$BASE$SUFFIX.log"

mkdir -p "$RUN"
printf 'artifact\tpath\tmd5\tbytes\trows\n' > "$RUN/manifest.tsv"
printf '# notes\n\n' > "$RUN/notes.md"
{
    echo "script=$SCRIPT"
    echo "stage=$STAGE"
    echo "host=$(hostname)"
    echo "start=$(date -Iseconds)"
    echo "command=$PYTHON $SCRIPT $*"
    echo "log=$LOG"
    echo "workdir=$ROOT/01.src/script/$STAGE"
    if [ -f "$ROOT/00.topInfo/01.config/pipeline.yaml" ]; then
        echo "config_md5=$(md5sum "$ROOT/00.topInfo/01.config/pipeline.yaml" | cut -d' ' -f1)"
    fi
} > "$RUN/meta.txt"
echo "$$" > "$RUN/pid"
echo "running" > "$RUN/status"

cd "$ROOT/01.src/script/$STAGE" || exit 1
"$PYTHON" "$SCRIPT" "$@" > "$LOG" 2>&1
CODE=$?

echo "$CODE" > "$RUN/exit_code"
if [ "$CODE" -eq 0 ]; then
    echo "finished" > "$RUN/status"
else
    echo "failed" > "$RUN/status"
    {
        echo "- exit_code=$CODE"
        echo "- log=$LOG"
    } >> "$RUN/notes.md"
fi
echo "end=$(date -Iseconds)" >> "$RUN/meta.txt"
exit "$CODE"

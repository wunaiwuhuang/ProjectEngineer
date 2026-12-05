#!/bin/bash
# ============================================================================
# File     : tests/golden.sh
# Purpose  : End-to-end check of bootstrap + validator + run_wrapper.
# Inputs   : the repository this script lives in
# Outputs  : one line per check, GOLDEN: PASS or the failure count
# Host     : hpc01/hpc02
# Usage    : bash 03.scripts/tests/golden.sh
# Notes    : Work happens under 99.temp/golden; safe to delete afterwards.
# ============================================================================
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PE="$(cd "$HERE/../.." && pwd)"
WORK="$PE/99.temp/golden"
PYTHON="${PYTHON:-python3}"
SNAP="$PE/01.templates/project_skeleton"
BOOT="$PE/03.scripts/bootstrap_project.sh"
VALIDATE="$PE/03.scripts/validate_project.py"

FAILED=0
ok()  { echo "  ok   $*"; }
bad() { echo "  FAIL $*"; FAILED=$((FAILED + 1)); }

rm -rf "$WORK"
mkdir -p "$WORK"

echo "[1] bootstrap into a clean directory"
if bash "$BOOT" "$WORK/clean" golden_check hpc02 > "$WORK/bootstrap.log" 2>&1; then
    ok "bootstrap finished"
else
    bad "bootstrap failed"; cat "$WORK/bootstrap.log"
fi

if grep -rIq '{{[A-Z0-9_]*}}' "$WORK/clean" 2>/dev/null; then
    bad "unresolved placeholders remain"
    grep -rIl '{{[A-Z0-9_]*}}' "$WORK/clean"
else
    ok "no unresolved placeholders"
fi

echo "[2] validator"
if "$PYTHON" "$VALIDATE" "$WORK/clean" > "$WORK/validate.log" 2>&1; then
    ok "validator exit 0"
else
    bad "validator exit non-zero"; cat "$WORK/validate.log"
fi
if grep -q "Result: PASS" "$WORK/validate.log"; then
    ok "validator says PASS"
else
    bad "validator did not say PASS"; cat "$WORK/validate.log"
fi

echo "[2b] file-size rule"
cp -a "$WORK/clean" "$WORK/big"
mkdir -p "$WORK/big/01.src/script/01.analysis_example"
for _ in $(seq 1 801); do echo "x = 1"; done > "$WORK/big/01.src/script/01.analysis_example/99.big.py"
if "$PYTHON" "$VALIDATE" "$WORK/big" > "$WORK/validate_big.log" 2>&1; then
    bad "oversized file did not fail validation"; cat "$WORK/validate_big.log"
else
    if grep -q "G-COD-18" "$WORK/validate_big.log"; then
        ok "oversized file fails G-COD-18"
    else
        bad "G-COD-18 not reported"; cat "$WORK/validate_big.log"
    fi
fi
if "$PYTHON" "$VALIDATE" "$WORK/big" --no-code-size > "$WORK/validate_big_skip.log" 2>&1; then
    ok "--no-code-size skips the size check"
else
    bad "--no-code-size did not skip the size check"; cat "$WORK/validate_big_skip.log"
fi

echo "[2c] function/docstring/assert/format rules"
cp -a "$WORK/clean" "$WORK/quality"
mkdir -p "$WORK/quality/01.src/script/01.analysis_example"
"$PYTHON" - "$WORK/quality/01.src/script/01.analysis_example/98.quality.py" <<'PY'
import sys

path = sys.argv[1]
lines = ["import os; import sys", "def main():"]
lines += ["    x = %d" % i for i in range(155)]
lines += ["def public_no_doc():", "    assert False", "def self_check():", "    return io.count_lines(__file__)"]
with open(path, "w", encoding="utf-8") as handle:
    handle.write("\n".join(lines) + "\n")
PY
if "$PYTHON" "$VALIDATE" "$WORK/quality" > "$WORK/validate_quality.log" 2>&1; then
    bad "code-quality violations did not fail validation"; cat "$WORK/validate_quality.log"
else
    for rule in G-COD-19 G-COD-20 G-COD-21 G-COD-22; do
        if grep -q "$rule" "$WORK/validate_quality.log"; then
            ok "quality rule reported: $rule"
        else
            bad "quality rule not reported: $rule"; cat "$WORK/validate_quality.log"
        fi
    done
fi
if "$PYTHON" "$VALIDATE" "$WORK/quality" --legacy-code > "$WORK/validate_quality_skip.log" 2>&1; then
    ok "--legacy-code skips code-quality checks"
else
    bad "--legacy-code did not skip code-quality checks"; cat "$WORK/validate_quality_skip.log"
fi

echo "[3] structure matches the committed snapshot"
( cd "$WORK/clean" && find . -type f | sort ) > "$WORK/files.new"
( cd "$SNAP" && find . -type f ! -name GENERATED.md | sort ) > "$WORK/files.snap"
if diff -u "$WORK/files.snap" "$WORK/files.new" > "$WORK/files.diff"; then
    ok "same file set as project_skeleton"
else
    bad "file set differs from project_skeleton"; cat "$WORK/files.diff"
fi

echo "[4] wrapper smoke"
PROJ="$WORK/project"
if bash "$BOOT" "$PROJ" golden_smoke hpc02 > "$WORK/bootstrap2.log" 2>&1; then
    ok "second bootstrap"
else
    bad "second bootstrap failed"; cat "$WORK/bootstrap2.log"
fi

cat > "$PROJ/01.src/script/01.analysis_example/01.write_tsv.py" <<'PY'
"""Golden-test stub: write one tsv and register it as an artifact."""
import os

root = os.environ["PROJECT_ROOT"]
run = os.environ["RUN"]
rel = "05.results/01.analysis_example/smoke.tsv"
path = os.path.join(root, rel)
os.makedirs(os.path.dirname(path), exist_ok=True)
with open(path, "w", encoding="utf-8") as handle:
    handle.write("id\tvalue\n1\ta\n2\tb\n")
with open(os.path.join(run, "artifacts.txt"), "a", encoding="utf-8") as handle:
    handle.write(rel + "\n")
PY

WRAP="$PROJ/01.src/script/lib/run_wrapper.sh"
RUNS="$PROJ/05.results/01.analysis_example/runs"

if bash "$WRAP" 01.analysis_example 01.write_tsv.py > "$WORK/run1.log" 2>&1; then
    ok "wrapper run 1"
else
    bad "wrapper run 1"; cat "$WORK/run1.log"
fi
if bash "$WRAP" 01.analysis_example 01.write_tsv.py > "$WORK/run2.log" 2>&1; then
    ok "wrapper run 2"
else
    bad "wrapper run 2"; cat "$WORK/run2.log"
fi

COUNT="$(find "$RUNS" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)"
if [ "$COUNT" -eq 2 ]; then
    ok "two run dirs, no overwrite"
else
    bad "expected 2 run dirs, found $COUNT"
fi

RD="$(find "$RUNS" -mindepth 1 -maxdepth 1 -type d -name '*-01.write_tsv' | sort | head -n1)"
for name in meta.txt status exit_code pid manifest.tsv notes.md; do
    [ -f "$RD/$name" ] || bad "run dir missing $name"
done
[ -f "$RD/status" ] && [ "$(cat "$RD/status")" = "finished" ] && ok "status=finished" || bad "status is not finished"
[ -f "$RD/exit_code" ] && [ "$(cat "$RD/exit_code")" = "0" ] && ok "exit_code=0" || bad "exit_code is not 0"

MISSING=""
for key in script stage run_id host user root workdir start command interpreter \
           interpreter_version log paths_file paths_md5 pipeline_file pipeline_md5 \
           workflow_file workflow_md5 seed; do
    grep -q "^$key=" "$RD/meta.txt" 2>/dev/null || MISSING="$MISSING $key"
done
[ -z "$MISSING" ] && ok "meta has all required keys" || bad "meta missing:$MISSING"

WANT_MD5="$(md5sum "$PROJ/05.results/01.analysis_example/smoke.tsv" | cut -d' ' -f1)"
if [ "$(wc -l < "$RD/manifest.tsv")" -eq 2 ] && grep -q "$WANT_MD5" "$RD/manifest.tsv"; then
    ok "manifest has one artifact row with the right md5"
else
    bad "manifest row missing or md5 mismatch"; cat "$RD/manifest.tsv"
fi

echo "[5] RUN_INPUTS is validated before the run"
printf '04.RAWDATA/does_not_exist.tsv\n' > "$WORK/inputs_missing.txt"
if RUN_INPUTS="$WORK/inputs_missing.txt" bash "$WRAP" 01.analysis_example 01.write_tsv.py > "$WORK/run_missing.log" 2>&1; then
    bad "missing input did not fail"
else
    ok "missing input fails"
fi

echo "[6] TERM becomes interrupted"
cat > "$PROJ/01.src/script/01.analysis_example/02.sleep.py" <<'PY'
"""Golden-test stub: stay alive until the wrapper is signalled."""
import time

time.sleep(30)
PY

bash "$WRAP" 01.analysis_example 02.sleep.py > "$WORK/term.log" 2>&1 &
WPID=$!
sleep 2
kill -TERM "$WPID" 2>/dev/null
wait "$WPID" 2>/dev/null
sleep 1

TD="$(find "$RUNS" -mindepth 1 -maxdepth 1 -type d -name '*-02.sleep' | sort | tail -n1)"
if [ -n "$TD" ] && [ "$(cat "$TD/status" 2>/dev/null)" = "interrupted" ]; then
    ok "status=interrupted"
else
    bad "status is not interrupted: $(cat "$TD/status" 2>/dev/null)"
fi
if [ -n "$TD" ] && [ "$(cat "$TD/exit_code" 2>/dev/null)" = "143" ]; then
    ok "exit_code=143"
else
    bad "exit_code is not 143: $(cat "$TD/exit_code" 2>/dev/null)"
fi

echo
if [ "$FAILED" -eq 0 ]; then
    echo "GOLDEN: PASS"
    exit 0
fi
echo "GOLDEN: $FAILED failure(s)"
exit 1

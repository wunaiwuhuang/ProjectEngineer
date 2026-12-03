#!/bin/bash
# ============================================================================
# File     : refresh_skeleton.sh
# Purpose  : Rebuild 01.templates/project_skeleton/ from bootstrap_project.sh.
# Inputs   : none (uses the repo this script lives in)
# Outputs  : 01.templates/project_skeleton/ replaced whole, + GENERATED.md
# Host     : hpc01/hpc02
# Usage    : bash 03.scripts/refresh_skeleton.sh
# Notes    : The snapshot is a browsing aid and the golden test's reference.
#            Never edit it by hand; edit 01.templates/ or bootstrap instead.
# ============================================================================
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PE="$(cd "$HERE/.." && pwd)"
SNAP="$PE/01.templates/project_skeleton"
BUILD="$PE/99.temp/_skeleton_build"

rm -rf "$BUILD"
mkdir -p "$PE/99.temp"

bash "$HERE/bootstrap_project.sh" "$BUILD" project_skeleton hpc02

cat > "$BUILD/GENERATED.md" <<'EOF'
# Generated file: do not edit by hand

This directory is the output snapshot of `03.scripts/bootstrap_project.sh`,
rebuilt by `03.scripts/refresh_skeleton.sh` for browsing the target structure and for golden comparison.

To change the skeleton, edit `01.templates/` or `03.scripts/bootstrap_project.sh`, then:

```bash
bash 03.scripts/refresh_skeleton.sh
bash 03.scripts/tests/golden.sh
```
EOF

rm -rf "$SNAP"
mv "$BUILD" "$SNAP"

echo "snapshot refreshed: $SNAP"
echo "next: bash 03.scripts/tests/golden.sh"

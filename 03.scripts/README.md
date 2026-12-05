# 03.scripts

| Script | Purpose |
|---|---|
| `bootstrap_project.sh` | Generate a complete project skeleton from General (including 00.rawdata, `lib/run_wrapper.sh`, three archive directories, documents, configuration, and result directories) |
| `validate_project.py` | Check whether a project satisfies MUST rules; output PASS/FAIL/WARN |
| `render_tpl.py` | Render `{{...}}` placeholders in `01.templates/` (single file or whole tree) |
| `refresh_skeleton.sh` | Rebuild the `01.templates/project_skeleton/` snapshot with bootstrap |
| `tests/golden.sh` | End-to-end self-check: bootstrap + validator + wrapper smoke test + signal test + snapshot comparison |

## bootstrap

```bash
bash bootstrap_project.sh <project_root> <project_name> [host]
# example:
bash bootstrap_project.sh /path/to/new_project new_project hpc02
```

Behavior:

- The target directory must be empty or not exist;
- Render nine template files from `01.templates/` (no embedded heredocs);
- Generate seven fixed top-level directories plus documents, configuration, `00.rawdata`, `lib/`, `lib/run_wrapper.sh`, and three archive directories;
- Placeholders use `{{...}}`; leftovers are checked at the end;
- Never overwrite existing files.

Requires `python3` (for `render_tpl.py`) and `01.templates/` in the same repository as this script.
The template location can be overridden with `PROJECTENGINEER_TEMPLATES`.

Next step after generation: fill in the source and verification fields in `01.src/script/00.rawdata/README.md`.

## validate

```bash
python3 validate_project.py <project_root> [--no-yaml] [--no-code-size] [--legacy-code]
```

Checks:

- G-LAY-01/02: top-level and fixed subdirectories;
- G-LAY-03: `00.rawdata` is mandatory;
- G-LAY-04: analysis starts at 01;
- G-LAY-05: `lib/` exists and there is no `00.lib`;
- G-LAY-06: code/results correspond one-to-one;
- G-LAY-07: stage naming (two digits; letter suffixes belong to scripts only);
- G-LAY-11: three archive directories (`01.src/script/99.archive`, `05.results/99.archive`, `00.topInfo/99.history`);
- G-DOC-01/03/08: required documents, CURRENT pointer, stage README/AUDIT;
- G-DAT-02: 00.rawdata documents;
- G-CFG-02/03: the eight required sections in paths and whether pipeline exists;
- G-CFG-04: hard-coded paths in scripts (FAIL);
- G-COD-18: source file line counts (>400 WARN, >800 FAIL, `99.archive/` excluded);
- G-COD-19: function lengths (`main()` >150 or normal function >200 FAIL; 80–200 WARN);
- G-COD-20: semicolon-joined statements/zero blank lines WARN; production self-source checks FAIL;
- G-COD-21: missing docstrings on public top-level functions/classes WARN;
- G-COD-22: bare `assert` in non-test code FAIL;
- G-RUN-13: whether `lib/run_wrapper.sh` exists (missing is WARN only).

Exit codes: 0 = PASS; 1 = at least one FAIL; 2 = argument error.

## render

```bash
python3 render_tpl.py <src> <dest> [--map FILE] [KEY=VALUE ...]
python3 render_tpl.py --tree <root> --map FILE
python3 render_tpl.py --check <root>
```

Unresolved placeholders are never silently dropped: exit code 3, with a `file: key` list.

## refresh / golden

```bash
bash refresh_skeleton.sh     # rebuild 01.templates/project_skeleton/
bash tests/golden.sh         # end-to-end check; prints GOLDEN: PASS
```

Run both after changing `01.templates/`, bootstrap, or the validator.

## Notes

- If `/tmp` is full (the hpc01 root partition once reached 100%), `mktemp` reports
  `No space left on device`. First `mkdir -p <project>/99.temp/tmp`, then run
  `TMPDIR=<project>/99.temp/tmp bash bootstrap_project.sh ...`.
- Validation covers structural and some code-quality MUSTs; it does not check scientific correctness. Comment quality, single responsibility, generated documents, and frozen cardinalities still require manual review against G-COD-05/17/18/19/20/21/22 and G-DOC-15.
- `--no-yaml` skips the configuration key check when PyYAML is unavailable.
- `--no-code-size` lets an existing project temporarily skip the 400/800-line check while it plans a split; new projects should not use it.
- `--legacy-code` skips all code-quality checks (G-COD-18/19/20/21/22); use it only to plan a migration. Stage acceptance, audit, and handover must run without it.
- Run it before CI/commit for new projects; for existing projects, run it first and fill gaps from the output.
- `99.temp/` and `__pycache__/` are ignored by `.gitignore`; golden-test artifacts do not enter version control.

> Language: [Chinese](https://github.com/wunaiwuhuang/ProjectEngineer/blob/main/README.md) | [English](README.md)
> Download: [Chinese ZIP](https://github.com/wunaiwuhuang/ProjectEngineer/archive/refs/heads/main.zip) | [English ZIP](https://github.com/wunaiwuhuang/ProjectEngineer/archive/refs/heads/en.zip)

# ProjectEngineer · Project Engineering Specification

> Version: 2026-12-05 (v3.1)
> Status: active
> Scope: HKUSBMS computational projects

## What problem does this specification solve?

The more complex a project becomes, the more likely two kinds of problems appear:

1. **Everyone does their own thing**: every project has its own directory layout, documents, configuration, and logs, so the next person cannot find the entry point.
2. **Too much control**: in the name of uniformity, the analysis workflow itself is locked down, so different projects cannot organize code around their own scientific questions.

The principle of this specification is: **one spine, free slots**.

- **Spine**: top-level directories, required files, document lifecycle, configuration entry points, naming, runs/logs, data registration, auditing. Every project must be consistent here.
- **Slots**: number and names of stages, tools, methods, file formats, and scripts inside a stage. Projects are completely free here.

The test: if an item would have to change for a different project, it is a slot; if changing it would make others unable to find things, it is part of the spine.

## Scope

This specification is for HKUSBMS computational projects:

- **New projects**: generate a skeleton with `03.scripts/bootstrap_project.sh` and start from `02.checklists/01.new_project.md`;
- **Existing projects**: align structure with `03.scripts/validate_project.py` and record deviations in the project's own `DECISIONS.md`;
- **Handover projects**: check documents, data, and reproducibility according to `02.checklists/05.handover.md`.

The specification constrains only "how a project is organized", not "how the science is done".

## Two-layer structure

| Layer | Location | Purpose |
|---|---|---|
| **General** | `00.general/` | Rules every project must follow or avoid |
| **RealProject** | `RealProject/` | Teaching cases: they map General rule by rule and record no real project state |

One hard rule: **RealProject must not create new rules; it only instantiates General.**
If a case contains something General does not cover, add it to General first, then update the case.

## Supporting assets

| Directory | Contents |
|---|---|
| `01.templates/` | The single rendering source for the skeleton: stage / config / docs / run templates; `project_skeleton/` is a generated snapshot |
| `02.checklists/` | Checklists for new projects, rawdata, stage acceptance, audit, and handover |
| `03.scripts/` | `bootstrap_project.sh` (create skeleton), `validate_project.py` (check compliance), `render_tpl.py` (render templates), `refresh_skeleton.sh` (rebuild snapshot), `tests/golden.sh` (end-to-end self-check) |

## Layout

```
ProjectEngineer/
├── README.md                 # this file
├── 00.general/               # rules every project must follow
├── 01.templates/             # templates and skeleton
├── 02.checklists/            # checklists
├── 03.scripts/               # bootstrap and validator
└── RealProject/              # teaching cases
```

## How to read

1. New project: read `00.general/01.principles.md` first, then run `03.scripts/bootstrap_project.sh`,
   and finally go through `02.checklists/01.new_project.md`.
2. Existing project: run `03.scripts/validate_project.py` directly and fill gaps from its output;
   record deviations in the project's `DECISIONS.md`.
3. Taking over a project: read the target project's `README.md`, `00.topInfo/02.activedoc/CURRENT.md`,
   and each stage's `AUDIT.md`.
4. Changing the specification: change General first, then RealProject and templates, and finally
   sync checklists and validation scripts.

## Quick self-check

```bash
# The specification repository itself: templates / bootstrap / wrapper / validator
bash 03.scripts/tests/golden.sh

# Structural compliance of a project
python3 03.scripts/validate_project.py <project_root>
```

- Outputs one PASS / FAIL / WARN line per check plus a summary;
- Exit codes: 0 = PASS, 1 = at least one FAIL, 2 = argument error;
- Only structural MUSTs are checked; scientific correctness is not judged.

## Version rules

- The specification uses **date versions**: `YYYY-MM-DD`; the current version is `2026-12-05` (v3.1; revisions on the same day keep the date and are distinguished by version number).
- General rule numbers are stable; retired rules keep their number and are marked `DEPRECATED` with a replacement note.
- Projects do not need to use the same version as the specification; a project writes "follows ProjectEngineer vYYYY-MM-DD" in its `README.md`.
- The revision order is fixed: General -> RealProject -> templates / checklists / scripts; version history is recorded at the end of this file.

## Version history

| Version | Date | Description |
|---|---|---|
| v1 | 2026-11-20 | First release: 12 General topics, RealProject case, 9 templates, 5 checklists, bootstrap and validator. |
| v2 | 2026-11-20 | Stage numbers no longer allow letter suffixes (scripts only); archive checks completed in three places; meta field table and `interrupted` status; `run_wrapper.sh` moved into `lib/` and generated by bootstrap; templates are now the single rendering source, `project_skeleton` is generated; added `render_tpl.py`, `refresh_skeleton.sh`, and `tests/golden.sh`. |
| v3 | 2026-12-04 | Added code-comment rules `G-COD-17` and file-size/single-responsibility rules `G-COD-18`; validator now warns above 400 lines, fails above 800, and supports `--no-code-size`; synced stage templates, acceptance/audit/handover checklists, and the RealProject case. |
| v3.1 | 2026-12-05 | Added function-size `G-COD-19`, readable-formatting `G-COD-20`, public-API docstring `G-COD-21`, error-contract `G-COD-22`, and generated-document `G-DOC-15` rules; extended `G-COD-05` for frozen cardinalities/IDs; validator gained AST checks and `--legacy-code`; RealProject gained function-level code-quality examples. |

## Translation note

This is the complete English edition of ProjectEngineer v3.1 (2026-12-05), originally translated from the Chinese edition at `main@4a7fa9a` and maintained alongside it. The only normative adaptations are:

- **G-DOC-14** now requires English documentation (the Chinese edition requires Chinese documentation).
- **G-LAY-07** uses "non-ASCII characters" instead of "Chinese characters".

All other rules, rule IDs, directory names, templates, and scripts are unchanged.

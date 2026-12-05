# case01_cas13b_immune

> **Teaching case; it does not correspond to any real project.** Paths, hosts, numbers, and md5 values are placeholders or illustrative.
> Purpose: demonstrate how to apply `00.general/` to a nine-stage computational project.

## Scenario

A workflow for discovering a Cas13b-like protein and evaluating its immunogenicity:

```
rawdata freeze -> panel -> candidates -> peptides -> scoring -> annotation -> ranking -> structure -> design
```

Stage and script names are illustrative only; a real project can replace them according to its scientific question.

## Which rules are demonstrated

| Topic | Rules |
|---|---|
| Top-level directories and `00.rawdata` | G-LAY-01 / 02 / 03 / 04 |
| Shared library is unnumbered | G-LAY-05 |
| Code/results mirror | G-LAY-06 |
| Documents and CURRENT | G-DOC-01 / 02 / 03 / 07 / 08 / 09 |
| Configuration and frozen tables | G-CFG-01 / 02 / 03 / 05 / 06 |
| Code quality: comments, functions, files | G-COD-05 / 17 / 18 / 19 / 20 / 21 / 22 |
| Generated documents and manifests | G-DOC-15 |
| Raw data is append-only | G-DAT-01 / 02 / 03 / 05 |
| Six-file run record | G-RUN-01 / 02 / 04 / 05 / 06 |
| Execution location | G-EXE-01 / 02 |
| Audit | G-QA-01 / 03 / 07 |

## How to read

1. Read `00.general/01.principles.md` and `00.general/02.layout.md` first.
2. Inspect the skeleton according to `01.layout.md`.
3. Read documents and configuration according to `02.documents.md` and `03.config.md`.
4. Read execution contracts according to `04.stages.md` and `05.data_runs.md`.
5. Finish with `06.lessons.md` and `07.validation.md`.

## Files

| File | Content |
|---|---|
| `01.layout.md` | Directory tree and rule-by-rule mapping |
| `02.documents.md` | How to write CURRENT / PROGRESS / DECISIONS / workflow |
| `03.config.md` | Fields and design rationale for paths / pipeline |
| `04.stages.md` | Nine-stage contracts and script examples |
| `05.data_runs.md` | Data layers, manifest, and the six-file run record |
| `06.lessons.md` | Common lessons and anti-patterns |
| `07.validation.md` | How to validate a new project |

## Boundaries

- Cases do not create new rules; when a new rule is needed, change `00.general/` first.
- Cases do not record any real project's state, runs, results, decisions, or deviations.
- A real project's ledger lives in its own `DECISIONS.md`, `AUDIT.md`, and `STATUS.md`.

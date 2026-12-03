# 00.general

Rules that every project must follow or avoid. This directory covers structural matters only; how to carry out the analysis itself is out of scope.

## Rule format

`G-` / `A-` rules use the fixed fields below; `P-` principles use "Requirement / Cost of violation" because principles are not checked directly against files.

The format is:

```
### G-XXX-01 · Title

- Level: MUST / SHOULD / MAY
- Requirement: one sentence that states exactly what must be done.
- Check: how to tell whether it was done (command, file, checklist).
- Counterexample: a common mistake.
```

## Level definitions

| Level | Meaning | Consequence of violation |
|---|---|---|
| **MUST** | Mandatory | The project is non-compliant; machine-checkable items are reported as FAIL by `validate_project.py`, the rest are checked manually against "Check"; a new project must not start |
| **SHOULD** | Recommended | May deviate, but the reason must be recorded in the project's `DECISIONS.md` |
| **MAY** | Optional | Does not affect compliance; adopt as needed |

## Numbering

| Prefix | Topic |
|---|---|
| `P-` | Principles |
| `G-LAY-` | Layout and numbering |
| `G-DOC-` | Documentation |
| `G-CFG-` | Configuration |
| `G-COD-` | Code |
| `G-ENV-` | Environments and tools |
| `G-DAT-` | Data |
| `G-RUN-` | Runs and logs |
| `G-EXE-` | Execution location and resources |
| `G-QA-` | Quality and audit |
| `G-HND-` | Handover and archiving |
| `A-` | Anti-patterns |

A rule number is never reused after publication; when a rule is retired, mark it `DEPRECATED` and keep the number.

## Compliance

A project is "compliant" when:

1. `validate_project.py <project_root>` reports no MUST-level errors;
2. any SHOULD-level deviation has a corresponding entry in `DECISIONS.md`;
3. each stage's README/AUDIT matches the implementation;
4. raw data has a manifest and results have run records.

## Relationship to RealProject (teaching cases)

`RealProject/` contains teaching cases, not a project ledger. Each section should cite the rule IDs from this directory, for example:

> The example project's `04.RAWDATA/00.manifest/README.md` satisfies `G-DAT-03`.

If a case needs a rule that General does not cover, the correct order is:

1. add the rule to General first;
2. then update templates and validation scripts;
3. finally update the case.

Do not write "this project is special" only in a case; exceptions for real projects go in that project's own `DECISIONS.md`.

## Contents

| File | Topic |
|---|---|
| `01.principles.md` | 12 principles |
| `02.layout.md` | Top-level layout, stage numbering, naming |
| `03.documents.md` | README, workflow, PROGRESS, DECISIONS |
| `04.config.md` | paths, pipeline, frozen tables |
| `05.code.md` | Scripts, lib, exceptions, patches |
| `06.env_tools.md` | Conda environments, tool directories, licenses |
| `07.data.md` | 00.rawdata, manifest, append-only |
| `08.run_log.md` | Run directories, logs, status, manifest |
| `09.execution.md` | Host roles, transfers, concurrency |
| `10.quality.md` | Smoke tests, audits, failure handling |
| `11.handover.md` | Handover, archiving, document map |
| `12.anti_patterns.md` | Mistakes learned from real projects |

# {{PROJECT_NAME}} · Workflow v1

| Item | Value |
|---|---|
| Document | workflow |
| Version | v1 |
| Date | {{DATE}} |
| Status | active |
| Supersedes | none (first version) |
| Basis | {{SOURCE}} |
| Scope | {{HOSTS}} |

---

## 0. Document control

### 0.1 Version rules

1. This document is frozen by version; the filename is always `YYYY-MM-DD_workflow_vN.md`.
2. Any change to methods, parameters, stages, or schema creates a new version; never overwrite an old file.
3. Move the old version to `00.topInfo/99.history/`; `CURRENT.md` points to the current version.
4. Write progress in `PROGRESS.md`; write decisions in `DECISIONS.md`.

### 0.2 Change table

| Version | Date | Change summary | Affected stages |
|---|---|---|---|
| v1 | {{DATE}} | First version | All |

### 0.3 Relationship to other documents

This document defines "what to do"; `00.topInfo/01.config/` defines "with which parameters";
`01.src/script/` defines "how to do it"; the versions of all three can be traced to each other.

---

## 1. Goals and scope

### 1.1 Goals

- {{GOAL}}

### 1.2 Explicitly out of scope

- {{NOT_DOING}}

### 1.3 Final deliverables

| Deliverable | Location |
|---|---|
| {{DELIVERABLE}} | {{DELIVERABLE_PATH}} |

---

## 2. Overview

### 2.1 Stages

| # | Stage directory | Task | Main output | Host |
|---|---|---|---|---|
| 00 | `00.rawdata` | Data acquisition/organization/registration | `04.RAWDATA/` + manifest | {{HOST}} |
| 01 | `01.{{STAGE}}` | {{TASK}} | {{OUTPUT}} | {{HOST}} |

### 2.2 Dependency graph

```
00.rawdata -> 01.{{STAGE}} -> ...
```

---

## 3. Global conventions

- Layout and numbering: see ProjectEngineer `G-LAY-*`.
- Documentation: see `G-DOC-*`.
- Configuration: see `G-CFG-*`.
- Code: see `G-COD-*`.
- Environments and tools: see `G-ENV-*`.
- Data: see `G-DAT-*`.
- Runs and logs: see `G-RUN-*`.
- Execution location: see `G-EXE-*`.
- Quality: see `G-QA-*`.

---

## 4. Stage details

### 4.1 00.rawdata

**Purpose**: {{PURPOSE}}

**Inputs**: {{INPUTS}}

**Outputs**: {{OUTPUTS}}

**Method**: {{METHOD}}

**Done criteria**: {{DONE}}

### 4.2 01.{{STAGE}}

(same structure as above)

---

## 5. Deviations from previous versions

| Old practice | This version | Reason |
|---|---|---|
| {{OLD}} | {{NEW}} | {{REASON}} |

---

## 6. Known limitations

- {{LIMITATION}}

---

## 7. Deliverables

| Deliverable | Stage | Format |
|---|---|---|
| {{DELIVERABLE}} | {{STAGE}} | {{FORMAT}} |

---

## 8. Change triggers

Create a new workflow version when any of the following occurs:

1. the panel or candidate filters change;
2. tools are added/removed or upgraded;
3. the ranking criteria change;
4. the structural reference set or metrics change;
5. a tool's output is found to be unusable.

---

## Appendix A: Configuration keys

(List the important keys in pipeline / paths.)

## Appendix B: Output schema

(List the columns of each table.)

## Appendix C: Glossary

| Term | Meaning |
|---|---|
| {{TERM}} | {{DEFINITION}} |

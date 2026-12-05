# project_skeleton

> Status: skeleton created (2026-12-05); 00.rawdata to be filled, 01 onward to be implemented.
> Follows: ProjectEngineer v3.1 (2026-12-05)
> Root: /storage3/kwonschullab/Brian/ProjectEngineer/99.temp/_skeleton_build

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

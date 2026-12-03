# 01.templates

**This directory is the single rendering source for the project skeleton.** `03.scripts/bootstrap_project.sh` does only three things:
copy templates, substitute `{{...}}`, and add a few purely structural files (READMEs, `lib/`, archive directories).

Changing a file here changes every future new project. After changing anything, run:

```bash
bash 03.scripts/refresh_skeleton.sh   # rebuild the project_skeleton/ snapshot
bash 03.scripts/tests/golden.sh       # bootstrap -> validate -> wrapper smoke test
```

`project_skeleton/` is the output snapshot of bootstrap; **do not edit it by hand**. It is only for browsing and regression comparison.

## Files and destinations

| Template | Generated at | Purpose |
|---|---|---|
| `config/paths.yaml.tpl` | `00.topInfo/01.config/paths_<host>.yaml` | Path registry for each host |
| `config/pipeline.yaml.tpl` | `00.topInfo/01.config/pipeline.yaml` | Method parameters |
| `docs/CURRENT.md.tpl` | `00.topInfo/02.activedoc/CURRENT.md` | Current workflow pointer |
| `docs/PROGRESS.md.tpl` | `00.topInfo/02.activedoc/PROGRESS.md` | Progress log |
| `docs/DECISIONS.md.tpl` | `00.topInfo/02.activedoc/DECISIONS.md` | Decision log |
| `docs/workflow.md.tpl` | `00.topInfo/02.activedoc/<date>_workflow_v1.md` | Workflow body |
| `stage/README.md.tpl` | `01.src/script/<stage>/README.md` | Seven-item stage contract |
| `stage/AUDIT.md.tpl` | `01.src/script/<stage>/AUDIT.md` | Stage implementation audit |
| `run/run_wrapper.sh.tpl` | `01.src/script/lib/run_wrapper.sh` | Single entry point for the six-file run record |

## Placeholders

Placeholders are written as `{{...}}`; after copying, search for `{{` and replace all occurrences. Bootstrap also checks for leftovers at the end.

| Placeholder | Meaning |
|---|---|
| `{{PROJECT_NAME}}` | Project short name |
| `{{PROJECT_ROOT}}` | Absolute project root path |
| `{{HOST}}` | Host name (hpc01/hpc02/hpc03) |
| `{{WORKFLOW_FILE}}` | Current workflow filename |
| `{{WORKFLOW_VERSION}}` | Workflow version (v1, v2, ...) |
| `{{DATE}}` | Date `YYYY-MM-DD` |
| `{{STAGE}}` | Stage directory name (for example `01.hla_panel`) |
| `{{SCRIPT}}` | Script name |
| `{{PURPOSE}}` / `{{INPUTS}}` / `{{OUTPUTS}}` / `{{HOST}}` / `{{DONE_CRITERIA}}` | Seven stage README items |
| `{{EXPECTED_INPUTS}}` / `{{EXPECTED_ROWS}}` | AUDIT check items |
| `{{VERSION}}` / `{{PREVIOUS}}` | CURRENT fields |
| `{{SUMMARY}}` / `{{BACKGROUND}}` / `{{DECISION}}` / `{{RATIONALE}}` / `{{IMPACT}}` | DECISIONS fields |
| `{{SECTION}}` / `{{SCRIPT_PURPOSE}}` | Stage README section number and script purpose |
| `{{SHARED_FS}}` / `{{FS_OWNER_HOST}}` | Shared filesystem path / its owning host (`""` if none) |
| `{{IO_HOST}}` / `{{CPU_HOST}}` / `{{GPU_HOST}}` | Host names for I/O, CPU, and GPU jobs (`""` if none) |
| `{{SOURCE}}` / `{{HOSTS}}` | Workflow basis and scope (write "none" for the first version) |
| `{{GOAL}}` / `{{NOT_DOING}}` | Goals / explicitly out of scope |
| `{{DELIVERABLE}}` / `{{DELIVERABLE_PATH}}` / `{{FORMAT}}` | Deliverable, path, format |
| `{{TASK}}` / `{{OUTPUT}}` / `{{METHOD}}` / `{{DONE}}` | Stage task, output, method, done criteria |
| `{{OLD}}` / `{{NEW}}` / `{{REASON}}` | Deviation table: old practice, this version, reason |
| `{{LIMITATION}}` | Known limitation |
| `{{TERM}}` / `{{DEFINITION}}` | Term and definition |
| `{{ITEM}}` / `{{CONCLUSION}}` / `{{NEXT}}` / `{{BLOCKER}}` | PROGRESS completed item, conclusion, next step, blocker |
| `{{TITLE}}` / `{{OPTION_A}}` / `{{OPTION_B}}` / `{{STAGES}}` | DECISIONS title, options, affected stages |

These are all placeholders used by the templates; after copying, search for `{{` to confirm nothing is missing.

## Notes

- Templates do not participate in execution; do not put business logic here.
- `run/run_wrapper.sh.tpl` contains no placeholders: it locates the project root by walking up to `00.topInfo` and `05.results`, so it works when placed in `lib/` and called from any directory, and **does not need per-project rewriting**.
- The stage README templates reference General 08's run rules; if the General version changes, this must change too.
- When adding a template, update this table, the rendering list in `bootstrap_project.sh`, and the assertions in the golden test.

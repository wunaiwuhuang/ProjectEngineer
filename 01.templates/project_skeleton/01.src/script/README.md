# 01.src/script

| Directory | Task |
|---|---|
| lib/ | Shared library (unnumbered) + run_wrapper.sh |
| 00.rawdata/ | Data acquisition/organization/registration (mandatory) |
| 01.analysis_example/ | Example analysis stage |
| 99.archive/ | Archived old scripts (append-only) |

Rules:
1. Analysis starts at 01; 00 is reserved for rawdata.
2. Code and 05.results use the same name and number.
3. Every stage has README + AUDIT.
4. Downstream depends on upstream.
5. Stage directories use two digits only; letter suffixes are for script names only.
6. Each source file solves one independent problem; aim for 400 lines or fewer and a hard maximum of 800 lines.
7. Public interfaces have docstrings; comments explain why, not what.
8. Keep functions small; main() only orchestrates, hard maximum 150 lines.
9. Production validation raises project exceptions; no bare assert.
10. Generated docs/manifests use templates or markers with a single writer; expected counts/IDs live in one source.

# 00.rawdata

Workflow version: v1 (2026-12-04)
Detailed method: section 4.1 of 00.topInfo/02.activedoc/2026-12-04_workflow_v1.md

## Purpose

Acquire, convert, verify, and register raw data.

## Inputs

External sources and manual copies: TODO (URL / upstream path / release id / who placed it / how to verify)

## Outputs

Data itself -> 04.RAWDATA/<dataset>/; runs and validation reports -> 05.results/00.rawdata/; index -> 04.RAWDATA/00.manifest/README.md

## Host

hpc02

## Done criteria

Every dataset has source, date, md5, and row count in the manifest; files are complete, verification passes, and downstream can read them directly.

## Scripts

| Script | Purpose | Status |
|---|---|---|
| (to be implemented) | — | To be implemented |

## Current status (2026-12-04)

To be implemented.

## Conventions

- Read paths from 00.topInfo/01.config/; do not hard-code them.
- Single entry point: `bash 01.src/script/lib/run_wrapper.sh 00.rawdata <script> [args...]`;
  do not copy the wrapper into this directory.
- Write logs to 01.src/logs/YYYYMMDD_HHMMSS-00.rawdata-<script>.log.
- Every execution creates a run directory; never overwrite history. See General 08 for the run structure.
- Each source file solves one independent problem; aim for 400 lines or fewer and a hard maximum of 800 lines (G-COD-18).
- Public interfaces have docstrings/header comments; comments explain why, not what (G-COD-17).
- When adding or modifying a script, update this directory's AUDIT.md and 01.src/script/AUDIT.md.

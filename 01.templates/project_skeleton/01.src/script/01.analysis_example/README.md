# 01.analysis_example

Workflow version: v1 (2026-12-03)
Detailed method: section 4.2 of 00.topInfo/02.activedoc/2026-12-03_workflow_v1.md

## Purpose

TODO

## Inputs

TODO

## Outputs

TODO

## Host

hpc02

## Done criteria

TODO

## Scripts

| Script | Purpose | Status |
|---|---|---|
| (to be implemented) | — | To be implemented |

## Current status (2026-12-03)

To be implemented.

## Conventions

- Read paths from 00.topInfo/01.config/; do not hard-code them.
- Single entry point: `bash 01.src/script/lib/run_wrapper.sh 01.analysis_example <script> [args...]`;
  do not copy the wrapper into this directory.
- Write logs to 01.src/logs/YYYYMMDD_HHMMSS-01.analysis_example-<script>.log.
- Every execution creates a run directory; never overwrite history. See General 08 for the run structure.
- When adding or modifying a script, update this directory's AUDIT.md and 01.src/script/AUDIT.md.

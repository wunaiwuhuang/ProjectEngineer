# {{STAGE}}

Workflow version: {{WORKFLOW_VERSION}} ({{DATE}})
Detailed method: section {{SECTION}} of 00.topInfo/02.activedoc/{{WORKFLOW_FILE}}

## Purpose

{{PURPOSE}}

## Inputs

{{INPUTS}}

## Outputs

{{OUTPUTS}}

## Host

{{HOST}}

## Done criteria

{{DONE_CRITERIA}}

## Scripts

| Script | Purpose | Status |
|---|---|---|
| {{SCRIPT}} | {{SCRIPT_PURPOSE}} | To be implemented |

## Current status ({{DATE}})

To be implemented.

## Conventions

- Read paths from 00.topInfo/01.config/; do not hard-code them.
- Single entry point: `bash 01.src/script/lib/run_wrapper.sh {{STAGE}} <script> [args...]`;
  do not copy the wrapper into this directory.
- Write logs to 01.src/logs/YYYYMMDD_HHMMSS-{{STAGE}}-<script>.log.
- Every execution creates a run directory; never overwrite history. See General 08 for the run structure.
- When adding or modifying a script, update this directory's AUDIT.md and 01.src/script/AUDIT.md.

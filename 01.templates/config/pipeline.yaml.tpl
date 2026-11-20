# Method parameters for {{PROJECT_NAME}}.
# Do not put absolute paths here; paths belong to paths_<host>.yaml.

project:
  name: {{PROJECT_NAME}}
  workflow: {{WORKFLOW_FILE}}
  seed: 20260101

reference: {}

candidate_filters: {}

peptides: {}

panel: {}

tools:
  mhci: []
  mhcii: []

scoring:
  external_thresholds: none

ranking:
  provisional: true

structure: {}

design: {}

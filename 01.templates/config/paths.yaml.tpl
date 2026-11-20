# Path registry for {{PROJECT_NAME}} on {{HOST}}.
# All code must read paths from this file; never hardcode absolute paths.

project:
  name: {{PROJECT_NAME}}
  root: {{PROJECT_ROOT}}
  host: {{HOST}}
  shared_fs: {{SHARED_FS}}
  fs_owner_host: {{FS_OWNER_HOST}}
  workflow: 00.topInfo/02.activedoc/{{WORKFLOW_FILE}}

execution:
  io_bound_host: {{IO_HOST}}
  cpu_bound_host: {{CPU_HOST}}
  gpu_host: {{GPU_HOST}}
  # G-EXE-01: measure once on first deployment, then replace null with real values.
  #   sequential write : dd if=/dev/zero of=./_w bs=1M count=1024 oflag=direct
  #   small-file write : time (for i in $(seq 1 2000); do : > ./_s/$i; done)
  #   NFS client write : repeat on the compute node and keep both numbers
  measured:
    io_host_write_mb_s: null
    cpu_host_nfs_write_mb_s: null
    io_host_small_files_per_s: null

dirs:
  topinfo: 00.topInfo
  config: 00.topInfo/01.config
  activedoc: 00.topInfo/02.activedoc
  history: 00.topInfo/99.history
  src: 01.src
  lib: 01.src/script/lib
  scripts: 01.src/script
  logs: 01.src/logs
  envlists: 01.src/envlists
  envs: 02.envs
  tools: 03.tools
  rawdata: 04.RAWDATA
  results: 05.results
  temp: 99.temp

config:
  pipeline: 00.topInfo/01.config/pipeline.yaml

stages:
  "00": 00.rawdata
  "01": 01.analysis_example

envs: {}

tools: {}

data:
  rawdata_manifest: 04.RAWDATA/00.manifest/README.md

# Optional: add this section only when the project consumes an external
# read-only release; record the release id and resolved paths here.
upstream: {}

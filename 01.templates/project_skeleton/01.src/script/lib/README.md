# lib

Shared library: io / logging / run / peptide / cache / stats / validate.
Unnumbered; does not produce 05.results/lib/.
Business scripts use `from lib import ...`.

`run_wrapper.sh` is the single entry point for run directories, logs, and status; all stages share one copy:

```bash
bash 01.src/script/lib/run_wrapper.sh <stage> <script> [args...]
```

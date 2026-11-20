# lib

公共库：io / logging / run / peptide / cache / stats / validate。
不编号、不产生 05.results/lib/。
业务脚本用 `from lib import ...`。

`run_wrapper.sh` 是 run 目录、日志、status 的唯一入口，所有阶段共用一份：

```bash
bash 01.src/script/lib/run_wrapper.sh <stage> <script> [args...]
```

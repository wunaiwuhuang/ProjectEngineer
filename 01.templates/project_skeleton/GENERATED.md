# 生成物，不要手改

本目录是 `03.scripts/bootstrap_project.sh` 的输出快照，
由 `03.scripts/refresh_skeleton.sh` 重建，用于浏览目标结构与 golden 比对。

要改骨架：改 `01.templates/` 或 `03.scripts/bootstrap_project.sh`，然后：

```bash
bash 03.scripts/refresh_skeleton.sh
bash 03.scripts/tests/golden.sh
```

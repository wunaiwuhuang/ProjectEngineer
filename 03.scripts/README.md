# 03.scripts

| 脚本 | 作用 |
|---|---|
| `bootstrap_project.sh` | 按 General 生成完整项目骨架（含 00.rawdata、`lib/run_wrapper.sh`、三处归档、文档、配置、结果目录） |
| `validate_project.py` | 检查项目是否满足 MUST 规则，输出 PASS/FAIL/WARN |
| `render_tpl.py` | 渲染 `01.templates/` 的 `{{...}}` 占位符（单文件或整树） |
| `refresh_skeleton.sh` | 用 bootstrap 重建 `01.templates/project_skeleton/` 快照 |
| `tests/golden.sh` | 端到端自检：bootstrap + validator + wrapper 冒烟 + 信号测试 + 快照比对 |

## bootstrap

```bash
bash bootstrap_project.sh <project_root> <project_name> [host]
# 例：
bash bootstrap_project.sh /path/to/new_project new_project hpc02
```

行为：

- 目标目录必须为空或不存在；
- 从 `01.templates/` 渲染 9 个模板文件（不再内嵌 heredoc）；
- 生成 7 个固定顶层目录 + 文档 + 配置 + `00.rawdata` + `lib/` + `lib/run_wrapper.sh` + 三处归档；
- 占位符统一 `{{...}}`，结束时检查残留；
- 不覆盖已有文件。

依赖 `python3`（`render_tpl.py`），并要求 `01.templates/` 与本脚本同仓。
模板位置可用 `PROJECTENGINEER_TEMPLATES` 覆盖。

生成后下一步：填写 `01.src/script/00.rawdata/README.md` 的来源与校验。

## validate

```bash
python3 validate_project.py <project_root> [--no-yaml] [--no-code-size] [--legacy-code]
```

检查项：

- G-LAY-01/02：顶层与固定子目录；
- G-LAY-03：`00.rawdata` 强制存在；
- G-LAY-04：分析从 01 开始；
- G-LAY-05：`lib/` 存在、无 `00.lib`；
- G-LAY-06：代码/结果一一对应；
- G-LAY-07：阶段命名（两位数字；字母后缀只属于脚本）；
- G-LAY-11：三处归档（`01.src/script/99.archive`、`05.results/99.archive`、`00.topInfo/99.history`）；
- G-DOC-01/03/08：必备文档、CURRENT 指针、stage README/AUDIT；
- G-DAT-02：00.rawdata 文档；
- G-CFG-02/03：paths 的八段必需键、pipeline 是否存在；
- G-CFG-04：脚本里的硬编码路径（FAIL）；
- G-COD-18：源码文件行数（>400 WARN，>800 FAIL，`99.archive/` 除外）；
- G-COD-19：函数长度（`main()` >150 行或普通函数 >200 行 FAIL，80–200 行 WARN）；
- G-COD-20：分号多语句/零空行 WARN，生产代码自读源码 FAIL；
- G-COD-21：公开顶层函数/类 docstring 缺失 WARN；
- G-COD-22：非测试代码裸 `assert` FAIL；
- G-RUN-13：`lib/run_wrapper.sh` 是否存在（缺失只报 WARN）。

退出码：0 = PASS；1 = 有 FAIL；2 = 参数错误。

## render

```bash
python3 render_tpl.py <src> <dest> [--map FILE] [KEY=VALUE ...]
python3 render_tpl.py --tree <root> --map FILE
python3 render_tpl.py --check <root>
```

未解析的占位符不会被静默丢弃：退出码 3，并列出 `文件: 键`。

## refresh / golden

```bash
bash refresh_skeleton.sh     # 重建 01.templates/project_skeleton/
bash tests/golden.sh         # 端到端检查，输出 GOLDEN: PASS
```

改 `01.templates/`、bootstrap 或 validator 之后，两步都要跑。

## 注意

- 如果 `/tmp` 满（hpc01 根分区曾 100%），`mktemp` 会报 `No space left on device`。
  先 `mkdir -p <project>/99.temp/tmp`，再 `TMPDIR=<project>/99.temp/tmp bash bootstrap_project.sh ...`。
- 校验覆盖结构性与部分代码质量 MUST，不检查科学正确性；注释质量、单一职责、生成文档与冻结基数仍需人工按 G-COD-05/17/18/19/20/21/22、G-DOC-15 抽查。
- `--no-yaml` 可在没有 PyYAML 的环境跳过配置键检查。
- `--no-code-size` 供存量项目暂时跳过 400/800 行检查，便于先制定拆分计划；新项目不应使用。
- `--legacy-code` 跳过全部代码质量检查（G-COD-18/19/20/21/22），只用于存量项目制定迁移计划；阶段验收、审计、交接必须不带此参数运行。
- 新项目建议在 CI/提交前跑一次；存量项目可以先跑，按输出补缺。
- `99.temp/` 与 `__pycache__/` 已在 `.gitignore`，golden 产物不会进版本库。

> 语言：[中文](README.md) | [English](https://github.com/wunaiwuhuang/ProjectEngineer/blob/en/README.md)
> 下载：[中文版 ZIP](https://github.com/wunaiwuhuang/ProjectEngineer/archive/refs/heads/main.zip) | [English ZIP](https://github.com/wunaiwuhuang/ProjectEngineer/archive/refs/heads/en.zip)

# ProjectEngineer · 项目工程规范

> 版本：2026-12-05（v3.1）
> 状态：active
> 适用范围：HKUSBMS 计算项目

## 这套规范解决什么问题

项目越复杂，越容易出现两类问题：

1. **各写各的**：每个项目的目录、文档、配置、日志自成一套，接手的人找不到入口。
2. **管得太死**：为了统一，把分析流程也管死，导致不同项目无法按自己的科学问题组织代码。

本规范的原则是：**脊柱统一，插槽自由**。

- **脊柱**：顶层目录、必备文件、文档生命周期、配置入口、命名、run/日志、数据登记、审计。所有项目必须一致。
- **插槽**：阶段数量与名称、工具、方法、文件格式、阶段内脚本。项目可以完全自由。

判断标准：换一个项目，如果这一项必须改，它属于插槽；如果改了会让别人找不到东西，它属于脊柱。

## 适用范围

本规范面向 HKUSBMS 的计算项目：

- **新项目**：用 `03.scripts/bootstrap_project.sh` 生成骨架，按 `02.checklists/01.new_project.md` 起步；
- **存量项目**：用 `03.scripts/validate_project.py` 对齐结构，偏差记入项目自己的 `DECISIONS.md`；
- **交接项目**：按 `02.checklists/05.handover.md` 检查文档、数据与可复现性。

规范只约束“项目怎么组织”，不约束“科学问题怎么做”。

## 两层结构

| 层 | 位置 | 作用 |
|---|---|---|
| **General** | `00.general/` | 所有项目必须遵守或规避的规则 |
| **RealProject** | `RealProject/` | 教学案例：逐条映射 General，不记录任何真实项目状态 |

一条硬规则：**RealProject 不得产生新规则，只能实例化 General。**
如果案例里出现了 General 没覆盖的东西，先补 General，再写案例。

## 配套资产

| 目录 | 内容 |
|---|---|
| `01.templates/` | 骨架的唯一渲染源：stage / config / docs / run 模板；`project_skeleton/` 为生成快照 |
| `02.checklists/` | 新项目、rawdata、阶段验收、审计、交接清单 |
| `03.scripts/` | `bootstrap_project.sh`（建骨架）、`validate_project.py`（查合规）、`render_tpl.py`（渲染模板）、`refresh_skeleton.sh`（重建快照）、`tests/golden.sh`（端到端自检） |

## 目录

```
ProjectEngineer/
├── README.md                 # 本文件
├── 00.general/               # 所有项目必须遵守
├── 01.templates/             # 模板与骨架
├── 02.checklists/            # 检查清单
├── 03.scripts/               # bootstrap 与 validator
└── RealProject/              # 教学案例
```

## 怎么读

1. 新项目：先读 `00.general/01.principles.md`，再跑 `03.scripts/bootstrap_project.sh`，
   最后按 `02.checklists/01.new_project.md` 过一遍。
2. 存量项目：直接跑 `03.scripts/validate_project.py`，按输出补缺；
   偏差记入项目的 `DECISIONS.md`。
3. 接手项目：读目标项目的 `README.md`、`00.topInfo/02.activedoc/CURRENT.md`、
   各 stage 的 `AUDIT.md`。
4. 想改规范：先改 General，再改 RealProject 与模板，最后同步清单与校验脚本。

## 快速自检

```bash
# 规范仓库自身：模板 / bootstrap / wrapper / validator
bash 03.scripts/tests/golden.sh

# 某个项目的结构合规
python3 03.scripts/validate_project.py <project_root>
```

- 输出逐条 PASS / FAIL / WARN 与汇总；
- 退出码：0 = PASS，1 = 有 FAIL，2 = 参数错误；
- 只检查结构性 MUST，不判断科学正确性。

## 版本规则

- 本规范用**日期版本**：`YYYY-MM-DD`，当前为 `2026-12-05`（v3.1；同日修订不换日期，用版本号区分）。
- General 的规则编号稳定；废弃规则不删号，标记 `DEPRECATED` 并说明替代项。
- 项目不必与规范同版本；项目在 `README.md` 里写“遵循 ProjectEngineer vYYYY-MM-DD”。
- 改版顺序固定：General → RealProject → 模板 / 清单 / 脚本；版本历史记在本文件末尾。

## 版本历史

| 版本 | 日期 | 说明 |
|---|---|---|
| v1 | 2026-11-20 | 首版：General 12 个主题、RealProject 案例、9 个模板、5 个清单、bootstrap 与 validator。 |
| v2 | 2026-11-20 | 阶段编号禁用字母后缀（仅脚本可用）；归档检查补全为三处；meta 字段表与 `interrupted` 状态；`run_wrapper.sh` 移入 `lib/` 并由 bootstrap 生成；模板成为唯一渲染源，`project_skeleton` 改为生成物；新增 `render_tpl.py`、`refresh_skeleton.sh`、`tests/golden.sh`。 |
| v3 | 2026-12-04 | 新增代码注释规范 `G-COD-17` 与文件规模/单一职责规范 `G-COD-18`；validator 增加 400 行 WARN、800 行 FAIL 与 `--no-code-size`；阶段模板、验收/审计/交接清单与 RealProject 案例同步。 |
| v3.1 | 2026-12-05 | 新增函数规模 `G-COD-19`、可读格式 `G-COD-20`、公开接口 docstring `G-COD-21`、错误契约 `G-COD-22`、生成文档单一写入 `G-DOC-15`；扩展 `G-COD-05` 冻结基数/ID；validator 增加 AST 检查与 `--legacy-code`；RealProject 增加函数级代码质量案例。 |

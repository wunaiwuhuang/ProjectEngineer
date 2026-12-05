# case01_cas13b_immune

> **教学案例，不对应任何真实项目。** 路径、主机、数字、md5 均为占位或示意。
> 用途：演示如何把 `00.general/` 落到一个九阶段计算项目。

## 场景

一个 Cas13b 类蛋白的发现与免疫原性评估流程：

```
rawdata 冻结 -> panel -> 候选 -> 肽段 -> 打分 -> 注释 -> 排序 -> 结构 -> 设计
```

阶段名与脚本名只用于示意；真实项目可以按自己的科学问题替换。

## 演示哪些规则

| 主题 | 规则 |
|---|---|
| 顶层目录与 `00.rawdata` | G-LAY-01 / 02 / 03 / 04 |
| 公共库不编号 | G-LAY-05 |
| 代码/结果镜像 | G-LAY-06 |
| 文档与 CURRENT | G-DOC-01 / 02 / 03 / 07 / 08 / 09 |
| 配置与冻结表 | G-CFG-01 / 02 / 03 / 05 / 06 |
| 代码质量：注释、函数、文件 | G-COD-05 / 17 / 18 / 19 / 20 / 21 / 22 |
| 生成文档与 manifest | G-DOC-15 |
| 数据只增不改 | G-DAT-01 / 02 / 03 / 05 |
| run 六件套 | G-RUN-01 / 02 / 04 / 05 / 06 |
| 执行位置 | G-EXE-01 / 02 |
| 审计 | G-QA-01 / 03 / 07 |

## 怎么读

1. 先读 `00.general/01.principles.md` 与 `00.general/02.layout.md`。
2. 按 `01.layout.md` 看骨架。
3. 按 `02.documents.md`、`03.config.md` 看文档与配置。
4. 按 `04.stages.md`、`05.data_runs.md` 看执行契约。
5. 最后读 `06.lessons.md` 与 `07.validation.md`。

## 文件

| 文件 | 内容 |
|---|---|
| `01.layout.md` | 目录树与逐条对照 |
| `02.documents.md` | CURRENT / PROGRESS / DECISIONS / workflow 的写法 |
| `03.config.md` | paths / pipeline 的字段与设计理由 |
| `04.stages.md` | 九阶段契约与脚本示例 |
| `05.data_runs.md` | 数据分层、manifest 与 run 六件套 |
| `06.lessons.md` | 常见教训与反模式 |
| `07.validation.md` | 如何验证一个新项目 |

## 边界

- 案例不产生新规则；需要新规则时先改 `00.general/`。
- 案例不记录任何真实项目的状态、run、结果、决策或偏差。
- 真实项目的台账在它自己的 `DECISIONS.md`、`AUDIT.md`、`STATUS.md` 里。

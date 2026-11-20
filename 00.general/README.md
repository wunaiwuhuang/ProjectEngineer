# 00.general

所有项目都必须遵守或规避的规则。这里只写“结构性”的事情；具体分析怎么做，不在本目录。

## 规则格式

`G-` / `A-` 规则用下面的固定字段；`P-` 原则用“要求 / 违反的代价”，因为原则不直接检查文件。

格式如下：

```
### G-XXX-01 · 标题

- 级别：MUST / SHOULD / MAY
- 要求：一句话说清楚必须做什么。
- 检查：怎么判断做到了（命令、文件、清单）。
- 反例：常见错误做法。
```

## 级别定义

| 级别 | 含义 | 违反的后果 |
|---|---|---|
| **MUST** | 强制 | 项目视为不合规；机器可查项由 `validate_project.py` 报 FAIL，其余按“检查”列人工核对；新项目不得开工 |
| **SHOULD** | 推荐 | 可以偏离，但必须在项目 `DECISIONS.md` 记录原因 |
| **MAY** | 可选 | 不影响合规，按需采用 |

## 编号

| 前缀 | 主题 |
|---|---|
| `P-` | 原则 |
| `G-LAY-` | 目录与编号 |
| `G-DOC-` | 文档体系 |
| `G-CFG-` | 配置 |
| `G-COD-` | 代码 |
| `G-ENV-` | 环境与工具 |
| `G-DAT-` | 数据 |
| `G-RUN-` | 运行与日志 |
| `G-EXE-` | 执行位置与资源 |
| `G-QA-` | 质量与审计 |
| `G-HND-` | 交接与归档 |
| `A-` | 反模式 |

规则编号一经发布不重复使用；废弃时标 `DEPRECATED`，不删号。

## 合规判断

一个项目“合规”指：

1. `validate_project.py <project_root>` 无 MUST 级错误；
2. 若存在 SHOULD 级偏离，`DECISIONS.md` 有对应条目；
3. 每个 stage 的 README/AUDIT 与实现一致；
4. 原始数据有 manifest，结果有 run 记录。

## 与 RealProject（教学案例）的关系

`RealProject/` 是教学案例，不是项目台账；每一节都应引用本目录的规则编号，例如：

> 示例项目的 `04.RAWDATA/00.manifest/README.md` 满足 `G-DAT-03`。

如果案例需要一条 General 没有的规则，正确顺序是：

1. 先在 General 增加规则；
2. 再改模板/校验脚本；
3. 最后更新案例。

不得只在案例里写“本项目特殊”；真实项目的例外写它自己的 `DECISIONS.md`。

## 目录

| 文件 | 主题 |
|---|---|
| `01.principles.md` | 12 条原则 |
| `02.layout.md` | 顶层目录、阶段编号、命名 |
| `03.documents.md` | README、workflow、PROGRESS、DECISIONS |
| `04.config.md` | paths、pipeline、冻结表 |
| `05.code.md` | 脚本、lib、异常、补丁 |
| `06.env_tools.md` | conda 环境、工具目录、许可证 |
| `07.data.md` | 00.rawdata、manifest、只增不改 |
| `08.run_log.md` | run 目录、日志、status、manifest |
| `09.execution.md` | 主机分工、传输、并发 |
| `10.quality.md` | 冒烟、审计、失败处理 |
| `11.handover.md` | 交接、归档、文档地图 |
| `12.anti_patterns.md` | 真实踩过的坑 |

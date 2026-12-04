# 01.src/script

| 目录 | 任务 |
|---|---|
| lib/ | 公共库（不编号）+ run_wrapper.sh |
| 00.rawdata/ | 数据获取/整理/登记（强制） |
| 01.analysis_example/ | 示例分析阶段 |
| 99.archive/ | 归档旧脚本（只增不改） |

规则：
1. 分析从 01 开始；00 只给 rawdata。
2. 代码与 05.results 同名同号。
3. 每个 stage 有 README + AUDIT。
4. 下游依赖上游。
5. 阶段目录只用两位数字，字母后缀只用于脚本名。
6. 每个源码文件只解决一个独立问题；目标 400 行以内，硬上限 800 行。
7. 公开接口写 docstring/头注释；注释解释 Why，不逐行翻译代码。

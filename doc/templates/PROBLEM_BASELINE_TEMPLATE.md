# 问题基线方法模板 (PROBLEM_BASELINE_TEMPLATE)

> **用途**:记录工程当前未决问题清单 + 证据矩阵 + 分层模型的**方法模板**。
> **使用方式**:工程首次需要"把已知问题冻结成基线、暂停盲目改动"时,把本文件复制为工程自用的
> 基线文件(如 `doc/PROBLEM_BASELINE.md`),并按各节填充**该工程的真实内容**。
> 本模板本身**不含任何工程事实**;复制它**不意味着**后面那些结论成立,一切以工程实际证据为准。

## 基线元数据

| 字段 | 内容 |
|---|---|
| Project | `<PROJECT.yaml project.name>` |
| Baseline date | `<YYYY-MM-DD>` |
| Owner | `<name>` |
| Git commit | `<commit>` |
| Branch | `<branch>` |
| RTL snapshot | `<commit / archive hash>` |
| Constraint snapshot | `<commit / file hash>` |
| Vivado | `<PROJECT.yaml toolchain.vivado>` |
| Simulator | `<PROJECT.yaml toolchain.simulator>` |
| Baseline state | `<Draft / Frozen / Superseded>` |
| Authorized exceptions | `<scope / approver / expiry, or NONE>` |

## 基线与冻结纪律

- 基线 = 某个收敛 / 验收时点的**冻结快照**;冻结期暂停 RTL / TB 修改与新增诊断代码,
  只做**分析、证据整理与问题重新定义**。
- 凡缺证据的判定一律归 **`Hypothesis`(待证假设)**,**严禁写成 Conclusion**。
- 凡需新实验验证的,记录为 **`Required Experiment`**,不允许为"文档完整"编造结论。
- 用户明文的定向改动(授权例外)可不经冻结,但须在头部登记:授权内容、范围、是否影响基线结论。

## 0. 范围与判决纪律

1. **分类枚举**:每一条目归入 `Confirmed Bug` / `Confirmed Behavior` / `Open Problem` /
   `Historical` / `Closed` / `Hypothesis` 六类之一;Hypothesis 绝不当作结论呈现。
2. **证据分级**:标注证据来源(波形 / 断言 / ILA / 串口 / 板级回采 / 代码审读 / 手册)。
3. **分层模型**(见 §1):任何"某层 OK"的结论只覆盖该层,禁止跨层推断。
4. **保留项不变**:基线冻结期内列出的保留项一律不增删不改。
5. **不受控禁区**:不写未经验证"会恢复 / 会触发"的因果语义,除非实验证实。

## 1. 分层模型 (Layer Model)

(按本工程的链路 / 子系统分层,如:物理层 → 接口层 → 数据通路层 → 端点层;
每层列出"该层健康"可依赖的证据束。原则:分层严格隔离,证据只映射到它能覆盖的层。
顶层通过 ≠ 全链路通过。)

## 2. 问题注册表 (Problem Registry)

每条含:**ID / 分类 / 症状 / 证据 / 当前结论 / 置信度 / 未知项 / 最小下一步实验**。

## 3. 重解析 (Facts Only)

只列可确认观测,不继承早前推断;先列矛盾,再给裁决与边界声明。

## 4. 证据矩阵 (Evidence Matrix)

| ID | 现象/问题 | 证据路径 | 生成命令 | Commit / 时间 | 能证明 | 不能证明 | 结论 | 状态 | 下一步 |
|---|---|---|---|---|---|---|---|---|---|

证据要求:

- 证据必须能在不依赖对话上下文的情况下定位和复现;
- 报告、日志、波形或回采数据记录生成命令、工具版本、Commit 和时间;
- 明确写出证据覆盖边界,禁止从“模块通过”推断“顶层或全链路通过”;
- 被新证据取代的记录标记 `Superseded`,保留原路径与替代原因,不得静默删除。

## 5. 结论与验收状态

- 已闭环问题 (Closed)
- 当前生产风险 (Current Production Risks)
- 未解决问题 (Open Problems)
- 未证假设 (Unverified Hypotheses)
- 必做硬件 / 仿真实验 (Required Experiments)
- 正式验收状态表:每项给出 `PASS` / `ACCEPTED` / `KNOWN RISK` / `DEFERRED` /
  `ENHANCEMENT CANDIDATE` / `HISTORICAL / NOT FULLY PROVEN` / `NONE` 之一。

## 6. 复现索引

(结论必须可复现,且不依赖对话上下文:写出复现命令、特征行、报告路径;凡无历史证据的
项目按"证据不足,不再追"记录,不为提高置信度而补推断。命令写入前必须在目标环境实际执行验证。)

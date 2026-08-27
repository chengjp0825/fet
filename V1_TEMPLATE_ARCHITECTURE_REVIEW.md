# V1 Template Architecture Review

> **历史快照**:本文记录 v1.0 在当时的只读审查结果,不代表当前模板状态。
> 当前事实与规则以 `CLAUDE.md`、`PROJECT.yaml`、`TEMPLATE_MANIFEST.md` 和 `CHANGELOG.md` 为准。

> **Phase 1 产物** —— v1.0 (`FPGA_ENGINEERING_TEMPLATE`) 只读架构审查。
> 本文件只做分析,不隐含任何修改决定;所有资产去向见 `V2_ARCHITECTURE_MATRIX.md`。
> 依据条款:本次重构任务 Phase 1。

- 审查日期:2026-08-24
- 审查对象:V1 模板全树共 **15 个文件 / 6 个目录**(不含任何隐藏文件;经 `Get-ChildItem -Force` 核对无 .git / 无配置文件)
- 审查状态:只读,未做任何修改

---

## 1. 审查范围与事实基线

### 1.1 资产清单(v1 基线)

```
FPGA_ENGINEERING_TEMPLATE/
├── README.md                          # 模板定位 / 用法 / 环境假设
├── CLAUDE.md                          # "工程骨架"(Layer 0),含[TBD]占位 + 铁律 + 编码红线
├── AGENTS.md                          # 仓库指南(独立维护规则 + 工程占位[TBD])
├── TEMPLATE_MANIFEST.md               # lineage / exclusion / initialization / known limitations
├── doc/
│   ├── README.md                      # 文档索引树(含悬空引用 doc/specs/archive/)
│   ├── DOC_MAINTENANCE.md             # 文档三层分层 + SSoT + 防腐机制(元规则)
│   ├── architecture/SPEC.md           # Vivado 综合 Verilog 编码规范(UG901,项目无关 COPY)
│   ├── guides/
│   │   ├── OPERATING_RULES.md         # Agent 协作契约(与 CLAUDE.md 大量重复)
│   │   └── pitfalls.md                # 排障字典(空白格式种子)[小写文件名]
│   └── specs/
│       ├── CHANGELOG.md               # 变更历史种子
│       ├── REVIEW_TEMPLATE.md         # 设计审查模板
│       └── PROBLEM_BASELINE_TEMPLATE.md  # 问题基线方法模板
├── scripts/README.md                  # 构建/验证/门禁脚本设计模式(无实体脚本)
└── xsim_check/cocotb/
    ├── setup_cocotb.sh                # cocotb+Verilator 环境安装脚本
    └── debug_build.sh                 # 单测调试包装脚本
```

### 1.2 ETH 污染基线

对全树执行关键词扫描(任务 §15 清单 + 扩展前缀):

| 关键词 | 命中 | 语境判定 |
|---|---|---|
| day04_eth / eth_top / eth.xdc / KSZ9031 / RGMII / MDIO / PHYAD / PHY_NO_CFG / CFG_SEL / UDP / ARP / AX7A200 / xc7a200t / fbg484 / 192.168. / 125MHz / 200MHz / 0x3DEF / 0x01EF / tMD3 | 0 | — |
| eth_ / phy_ / udp_ / arp_ / rgmii / mdio / ax7a / 以太网 / ethernet | 0 | — |
| MMCM | 2 | `scripts/README.md`、`REVIEW_TEMPLATE.md` — 均为 **Xilinx 通用原语术语**(时钟布线资源),非 ETH 业务事实;允许 |
| ETH(裸词) | 1 | `TEMPLATE_MANIFEST.md` line 9 "ETH mature FPGA project" — 属 lineage 说明,允许语境 |
| PHY / MAC / 网络协议栈等 | 若干 | 仅出现在 `TEMPLATE_MANIFEST.md` 的 **Excluded Content** 排除说明中 — 允许语境 |

**结论:v1 树已基本实现模板净化，无 ETH 业务事实残留。** 仅存命中均落在任务允许的「Manifest 迁移/排除说明」与「通用 Xilinx 术语」两类语境。v2 需保持此基线,不得引入新残留。

---

## 2. 命名分析

### 2.1 文件命名

| 文件 | 当前风格 | 判定 |
|---|---|---|
| `README.md` / `CHANGELOG.md` / `SPEC.md` | 专名保留(README/CHANGELOG 全球惯例;SPEC 全大写) | 符合保留名单 |
| `DOC_MAINTENANCE.md` / `OPERATING_RULES.md` | UPPER_SNAKE(单词全大写 + 下划线) | ✓ 符合 v2 默认规范 |
| `REVIEW_TEMPLATE.md` / `PROBLEM_BASELINE_TEMPLATE.md` | UPPER_SNAKE | ✓ 符合 |
| **`pitfalls.md`** | **小写 + 无下划线** | **✗ 违反命名统一**;v2 应为 `PITFALLS.md` |
| `setup_cocotb.sh` / `debug_build.sh` | snake_case(脚本名) | 脚本不适用文档 UPPER_SNAKE 规则;需按脚本各自惯例 |

**命名问题小结**:
1. **`pitfalls.md` 是唯一的风格脱轨文件**,与 `OPERATING_RULES.md` 同目录却不同风格。
2. 无任何 `camelCase` / `kebab-case` / 单复数混用问题(除目录见下)。

### 2.2 目录命名

| 目录 | 命名 | 问题 |
|---|---|---|
| `doc/architecture/` | 单数/不可数 | 可接受(抽象领域名词),v2 保留 |
| `doc/guides/` | 复数 ✓ | 符合 lowercase_plural |
| `doc/specs/` | 复数 ✓ | 命名符合,但**语义超载**(详见 §3) |
| `doc/specs/archive/` | — | **被引用但不存在**(悬空引用,见 §3.4) |
| `scripts/` | 复数 ✓ | 符合 |
| `xsim_check/` | 单数 + `_check` 后缀 + 工具名 | **历史残留**(见 2.3) |
| `xsim_check/cocotb/` | 单数工具名 | 内容与父目录名矛盾(XSim vs Verilator/cocotb) |
| `tools/` | — | **不存在,但被 `AGENTS.md` 明文引用**(悬空推荐) |

### 2.3 历史命名残留

1. **`xsim_check/`**:名字绑定"XSim 单一仿真器检查",实际承载 cocotb(Verilator)环境脚本。
   它是 ETH 源工程验证工作流的命名史残留;v2 验证体系已超出 XSim 单一工具,名字束缚语义。
2. **`doc/specs/`**:源自源工程"任务 Spec"体系;内容已演化为"历史 + 模板",目录名不再反映承载物。

**命名结论**:命名问题约 **4 处**(1 个脱轨文件名 + 1 个历史残留目录 + 1 个语义超载目录 + 2 个悬空引用)。

---

## 3. 目录职责分析

逐目录回答"这个目录究竟负责什么":

| 目录 | 声明的职责 | 实际承载 | 判定 |
|---|---|---|---|
| `doc/architecture/` | 架构与核心认知(Layer 3,极低频变更) | SPEC.md(编码规范) | **职责清晰**。SPEC 实为标准而非"架构设计",但作为 HDL 设计契约归入 architecture 可接受 |
| `doc/guides/` | 场景指南与 Runbook(Layer 2,中频) | OPERATING_RULES(标准/契约) + pitfalls(指南) | **职责混淆**:OPERATING_RULES 是约束性工程规则,归 guides 违背"guide=操作方法"语义,应归 `standards/` |
| `doc/specs/` | 任务级 Spec 与历史归档(Layer 1,高频) | CHANGELOG(历史) + REVIEW_TEMPLATE(模板) + PROBLEM_BASELINE_TEMPLATE(模板) | **语义超载**:一个目录装"spec+历史+模板"三种职责;"specs" 名不承载"模板"语义 |
| `doc/`(根) | 文档总索引 + 元规则 | README + DOC_MAINTENANCE | 索引职责 OK;**DOC_MAINTENANCE 的元规则层级位置与 architecture/guides/specs 并列,层级观感不统一** |
| `scripts/` | 构建/验证门禁脚本设计模式 | 一份 README(纯模式) | 职责基本清晰("自动化/编排模式");但与 `xsim_check/` 的脚本职责**边界重叠**(见下) |
| `xsim_check/` | (隐含)XSim 相关验证 | cocotb 环境安装 + 调试包装 | **名实不符 + 职责混合**:环境安装属 Tooling,调试包装属工具;验证资产(实际 0 个)与工具混装 |
| `tools/` | (被 AGENTS.md 推荐)PC 侧工具 | **目录不存在** | 悬空推荐 |

### 3.1 职责重叠清单

1. **Agent 合作契约**:`CLAUDE.md` §2 铁律 ⇔ `doc/guides/OPERATING_RULES.md` §1/§4 ⇔ `AGENTS.md` 工作流摘要 —— **三处重复同一契约**,无唯一归属。
2. **编码红线**:`CLAUDE.md` §3(编码红线摘要) ⇔ `doc/architecture/SPEC.md`(规范正文)——层级重复(一个摘要一个正文),尚无 SSoT 指针关系。
3. **ASCII 脚本铁律**:`README.md` / `doc/DOC_MAINTENANCE.md` §3.5 / `doc/guides/pitfalls.md` 头部 / `scripts/README.md` / `doc/guides/OPERATING_RULES.md` —— **5 处重复同一规则**,无一为 SSoT。
4. **门禁阶梯**:`CLAUDE.md` §2(快速门禁→硬件保真→全量) ⇔ `OPERATING_RULES.md` §1/§4 ⇔ `scripts/README.md` §4(acceptance 编排)——方法所在处不唯一。
5. **环境假设(工具链版本)**:`README.md` §环境假设 ⇔ `TEMPLATE_MANIFEST.md` §Known Limitations ⇔ `xsim_check/cocotb/setup_cocotb.sh`(版本 pin)——三处表述同一版本快照。

### 3.2 不存在但被引用的路径(悬空引用)

| 引用 | 位置 | 事实 |
|---|---|---|
| `doc/specs/archive/`(reviews/ + drafts/) | `doc/README.md` L24、`doc/DOC_MAINTENANCE.md` L30/L82 | **目录从未创建**。DOC_MAINTENANCE 规定了"临时文档归档冻结区",但本模板从未落地该机制 |
| `tools/` | `AGENTS.md` §工程结构 | 目录不存在 |

---

## 4. 文件职责分析

| 文件 | 类别 | 职责判定 |
|---|---|---|
| `README.md` | 入口 | 模板定位清晰;但"环境假设"与 Manifest 重复(见 §3.1.5) |
| `CLAUDE.md` | **Agent 运行底座** | **双重身份**:既是"模板的 Layer 0 文档",又内嵌工程事实占位([TBD])。铁律与 OPERATING_RULES 重复;编码红线与 SPEC 重复 |
| `AGENTS.md` | **仓库指南** | **越权**:独立维护工程占位 + 工作流 + 完成判定标准 + 提交约定,构成第二套 Agent 规范(详见 §6) |
| `TEMPLATE_MANIFEST.md` | 模板清单 | 内容质量高(来源/排除/初始化/已知限制);与 README 环境假设重复 |
| `doc/README.md` | 索引 | 索引结构清晰;含悬空引用 `doc/specs/archive/`;树图与 DOC_MAINTENANCE §1 重复 |
| `doc/DOC_MAINTENANCE.md` | 元规则 | 高价值文档(三层分层/SSoT/防腐);但承载了 ASCII 铁律(应归共用规范)、引用了不存在的 archive 机制 |
| `doc/architecture/SPEC.md` | 规范(架构层) | 项目无关 COPY,质量稳定;职责明确(HDL 编码契约) |
| `doc/guides/OPERATING_RULES.md` | 标准(误置 guides) | **与 CLAUDE.md 构成双 SSoT**(同一契约两处定义);应拆分:约束精华归 CLAUDE.md,细则归 standards/OPERATING_RULES.md |
| `doc/guides/pitfalls.md` | 指南种子 | 格式规范、三段式原则清晰;ASCII 铁律重复 |
| `doc/specs/CHANGELOG.md` | 变更历史 | **位置错误**:CHANGELOG 是整个 Workspace 的变更史,不应埋在 `doc/specs/` 下;应升根目录 |
| `doc/specs/REVIEW_TEMPLATE.md` | 模板(误置 specs) | 内容合格(项目无关审查模板);**位置错误**,属 `doc/templates/` |
| `doc/specs/PROBLEM_BASELINE_TEMPLATE.md` | 模板(误置 specs) | 内容合格(方法模板);**位置错误**,属 `doc/templates/` |
| `scripts/README.md` | 自动化模式 | 模式价值高;但 §2 回归/§3 lint 偏"验证自动化"而不纯属 scripts;引用了 `xsim_check/` 旧路径;ASCII 铁律重复 |
| `xsim_check/cocotb/setup_cocotb.sh` | 环境工具 | 纯 ASCII ✓,注释规范;属 **Tooling**(环境供给),当前位置 `verification` 名实不符 |
| `xsim_check/cocotb/debug_build.sh` | 测试辅助 | 薄封装(单测调试);属 **Tooling**(测试辅助),与 setup_cocotb 宜同置 |

---

## 5. SSoT 分析:未来每类事实应在哪里维护

| 事实 | v1 当前所在 | 判定 | v2 目标 SSoT |
|---|---|---|---|
| **project name** | CLAUDE.md [TBD]、AGENTS.md [TBD]（两处） | 人类可读但无机器入口,且双份 | `PROJECT.yaml → project.name` |
| **FPGA device** | CLAUDE.md [TBD] | 同上 | `PROJECT.yaml → device.family/part` |
| **board** | CLAUDE.md [TBD] | 同上 | `PROJECT.yaml → board.*` |
| **Vivado 版本** | README(2023.2 假设)、Manifest Known Limitations、脚本 pin | 三处 | `PROJECT.yaml → toolchain.vivado`(项目实例);模板假设仅 Manifest 记录 |
| **simulator** | README(xsim)、setup_cocotb.sh(verilator) | 分散 | `PROJECT.yaml → toolchain.simulator` |
| **top module** | CLAUDE.md(`<工程名>_top` 建议) | 人类可读 | `PROJECT.yaml → design.top_module` |
| **primary clock** | CLAUDE.md [TBD] | 无专用槽位 | `PROJECT.yaml → design.primary_clock_hz` |
| **verification strategy** | CLAUDE.md [TBD]、scripts/README(模式)、OPERATING_RULES(门禁阶梯) | 方法/实例混置 | `PROJECT.yaml → verification.strategy`(事实)+ 方法正文归 standards/guides |
| **build/verification 命令** | CLAUDE.md [TBD]、scripts/README(模式) | 模式与实例命令混置 | 实例脚本位于工程自己的 `scripts/`,命令记录于工程 CLAUDE.md;模板仅存"组织方法" |
| **Toolchain 版本快照(模板开发机)** | README + Manifest + setup_cocotb.sh | 3 处表达 | 归 `TEMPLATE_MANIFEST.md → Known Limitations` 一处,script pin 作为工具自身事实 |

**SSoT 结论**:
- v1 **缺少机器可读 SSoT 入口**(无 `PROJECT.yaml` 类文件);项目事实以 `[TBD]` 占位离散分布在文档正文。
- "方法正文"与"项目事实"未分离:模板级模式(scripts/README)与实例级命令(CLAUDE.md TBD)混于同层。
- 版本快照(工具链)在 3 个文件重复表达,无唯一来源。
- v2 修复方向:`PROJECT.yaml`(事实 SSoT)+ 文档内只保留模板级方法与指针 — 具体见 V2_ARCHITECTURE_MATRIX.md。

---

## 6. Agent Contract 分析(CLAUDE.md / AGENTS.md / OPERATING_RULES.md)

### 6.1 三方重复矩阵

| 规则/内容 | CLAUDE.md | AGENTS.md | OPERATING_RULES.md | DOC_MAINTENANCE.md |
|---|---|---|---|---|
| Spec→Plan→Tasks→Verify 四阶段 | §2 铁律 1 | §工作流摘要 | §1(详细展开) | §四 维护工作流 |
| 证据驱动排错 | §2 铁律 4 | §工作流摘要 | §2.3 | §三.4 |
| 多级门禁阶梯 | §2 铁律 6 | §工作流摘要 | §1.4 / §4 | §二.4 |
| CHANGELOG 留痕 | §2 铁律 8 | §工作流摘要 | §2.2 | §二.4 / §四 |
| 文档地图/索引 | §1 | §文档入口 | — | §1 树图 |
| 完成判定(确定性门禁) | §4 [TBD] | §工作流摘要 | §4 | §三.4 |
| 基线同步回填 | §2 铁律 7 | — | §4 | — |
| 修改前确认授权 | §2 铁律 5 | — | — | — |

### 6.2 结论性判定

1. **`AGENTS.md` 构成第二套 Agent 规范**:它独立维护了"工程占位 [TBD] + 工作流摘要 + 完成判定 + 提交约定 + 工程结构建议",与 `CLAUDE.md` 大面积重复。**违反"单一 Agent 工作规范"原则。**
2. **`OPERATING_RULES.md` 是第三套载体**:它以"标准"之名承载与 CLAUDE.md §2 同一组约束的详细版,二者无 SSoT→指针关系,属**隐性双 SSoT**。
3. **根因**:v1 把"Agent 约束"同时写进了"工程骨架(CLAUDE)""仓库指南(AGENTS)""协作标准(OPERATING_RULES)"三个文件,且互相引用而非收敛。

### 6.3 收敛方案(v2 设计)

```text
CLAUDE.md
    ↑ 唯一 Agent 工作规范 SSoT(binding: 地图 + 铁律 + 红线 + 命令 + 事实读取 + 门禁 + 状态)
AGENTS.md
    ↑ 纯兼容性指针("请阅读并遵循 CLAUDE.md")
standards/OPERATING_RULES.md
    ↑ 工程标准正文(工作流细则 / 影响面 Checklist / 证据分级),被 CLAUDE.md 引用,不重复定义 binding 规则
```

> **约束**:binding 规则只在 CLAUDE.md 出现一次;OPERATING_RULES 只承载"细则/Checklist/理由",标题注明"Agent 强制规则见 CLAUDE.md"。

---

## 7. Template / Project 边界分析

### 7.1 四象限划分(v1 现状)

| 类别 | v1 现状 | 判定 |
|---|---|---|
| **模板资产**(可随模板复制的项目无关内容) | README / TEMPLATE_MANIFEST / doc/README / DOC_MAINTENANCE / SPEC.md / REVIEW_TEMPLATE / PROBLEM_BASELINE_TEMPLATE / pitfalls 种子 / scripts/README / cocotb 脚本 | 大体清晰;部分文档(如 CLAUDE.md)混入项目事实占位 |
| **项目事实**(实例化后按工程填写) | CLAUDE.md [TBD] / AGENTS.md [TBD]（离散、无机器入口） | **无独立 SSoT**,事实内嵌于"模板 Layer 0 文档"正文 |
| **运行产物**(gitignore / 向来不入模板) | 已正确排除(bitstream / logs / runs / cache / xpr / xdc / RTL / TB) | ✓ 边界清晰 |
| **项目历史**(实例化后的 CHANGELOG / 基线) | CHANGELOG 种子在 doc/specs/,被当作"模板文件"而非"项目实例产物" | 概念上混淆:模板不应代表"项目历史",只应提供位置与格式 |

### 7.2 边界问题

1. **CLAUDE.md 双重身份**:模板文件却内含项目事实占位 → 实例化时"改写模板"不可避免,违背"Template 干净、Instance 填事实"分离。v2 将事实槽位移入 `PROJECT.yaml`,CLAUDE.md 保持项目无关 + 指针。
2. **CHANGELOG 位置**:模板的 CHANGELOG 种子位于 `doc/specs/`,但 CHANGELOG 应属"项目历史",模板只应提供**空结构 + 位置约定**(根目录)。
3. **模板"完整性"幻觉**:`doc/specs/archive/` 的引用暗示 v1 想提供归档机制但未落地 → 留下悬空结构,违反"不为完整创建虚假结构"。

---

## 8. 结构性问题汇总(映射 v2 十项核心目标)

| # | v2 核心目标 | v1 现实 | 严重度 |
|---|---|---|---|
| 1 | 文件命名风格统一 | `pitfalls.md` 脱轨;`xsim_check/` 历史残留 | 中 |
| 2 | 目录职责清晰 | `doc/specs/` 语义超载;`doc/guides/` 混入标准;`tools/` 缺失但有引用 | 高 |
| 3 | 文档分层清晰 | 有分层体系(L0/L1/L2/L3)但**无 templates 类别**,模板混入 specs | 高 |
| 4 | Template 与 Project 完全分离 | CLAUDE.md 内嵌项目事实;无 PROJECT.yaml | 高 |
| 5 | 项目事实独立 SSoT | 无机器可读入口,事实在 2 个文件重复 | 高 |
| 6 | Agent 规则单一 SSoT | **3 份契约载体**(CLAUDE/AGENTS/OPERATING_RULES) | 高 |
| 7 | verification 不受 xsim_check 束缚 | 验证体系超 XSim 但目录名绑定 XSim | 中 |
| 8 | 工程/验证/工具/文档职责正交 | scripts/xsim_check/验证模式边界重叠;ASCII 铁律 5 处重复 | 高 |
| 9 | 消除 ETH 历史结构痕迹 | `xsim_check/` 目录名即为源工程痕迹 | 中 |
| 10 | 不创建大量空目录 | 未创建空目录(已被引用未落地的 archive 属"虚拟空目录") | 低 |
| 11 | 允许删除无长期价值结构 | 现有结构基本均可映射为非删除操作;`doc/specs/` 目录级删除为最合理解 | 中 |
| 12 | 重构可解释可审计 | 本审查 + V2_ARCHITECTURE_MATRIX 提供完整解释链 | — |

---

## 9. 结论与 Phase 2 建议

### 9.1 总体评估

v1.0 结构**底子好**(净污染、分层思想、SSoT 意识、脚本模式均有价值),但有 **5 项必须解决的结构性缺陷**:
1. 项目事实无独立机器可读 SSoT(`PROJECT.yaml` 缺失);
2. Agent 契约三驾马车(`CLAUDE.md` / `AGENTS.md` / `OPERATING_RULES.md`)未收敛;
3. `doc/specs/` 语义超载(历史 + 模板混置),且无 `doc/templates/` 类别;
4. `xsim_check/` 命名 + `tools/` 缺失导致验证/工具/自动化职责不正交;
5. 共用规则(ASCII 铁律、环境版本)多文件重复,无唯一来源。

### 9.2 Phase 2 建议(将写入 V2_ARCHITECTURE_MATRIX)

- `doc/specs/` 整体解散:CHANGELOG→根、两模板→新 `doc/templates/`、原 spec 类资产(v1 其中并无真 spec)→不留。
- `xsim_check/` 整体解散:cocotb 脚本→`tools/cocotb/`(Tooling);验证体系按 `verification/` 语义容器重建空 README。
- `doc/guides/OPERATING_RULES.md` **SPLIT**:binding 精华进 `CLAUDE.md`,细则进 `standards/OPERATING_RULES.md`。
- `doc/DOC_MAINTENANCE.md`→`standards/`(元规则归 standards);`pitfalls.md`→`PITFALLS.md`。
- 新增 `PROJECT.yaml`(事实 SSoT)+ `verification/README.md` + `tools/README.md`,补齐正交关系。
- 收敛共享规则:ASCII 铁律 / 环境版本单 SSoT,其余引用。

> 本审查完成。按任务要求 **Phase 1 结束后暂时停止一次**,等待确认后再产出 `V2_ARCHITECTURE_MATRIX.md` 并执行重构。

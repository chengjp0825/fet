# V2 Architecture Matrix

> **历史快照**:本文记录 v1→v2 迁移设计与当时的阶段状态,正文中的“等待审阅”等措辞不代表当前进度。
> 当前事实与规则以 `CLAUDE.md`、`PROJECT.yaml`、`TEMPLATE_MANIFEST.md` 和 `CHANGELOG.md` 为准。

> **Phase 2A 产物** —— v1.0 → v2.0 全部资产的迁移矩阵与决策。
> 本文件只做**映射与决策设计**,不执行任何移动/删除/重写(Phase 2B HOLD)。
> 依据条款:本次重构任务 Phase 2A。Phase 1 结论见 `V1_TEMPLATE_ARCHITECTURE_REVIEW.md`。

- 编制日期:2026-08-24
- 覆盖范围:v1 全树 **15 个文件 / 6 个目录**(含被引用但不存在路径) + v2 新建资产
- 词汇表:
  - Action ∈ `{KEEP, RENAME, MOVE, MERGE, SPLIT, REWRITE, REMOVE, NEW}`
  - Ownership ∈ `{Project, Architecture, Standard, Guide, Template, Verification, Automation, Tooling, Agent}`
  - SSoT = 每类事实/规则在 v2 的**唯一**维护位置;发现冲突处一律给出唯一归属,不保留双 SSoT。

---

## 1. 资产迁移矩阵(v1 全量资产)

### 1.1 根目录文件

| V1 Asset | V2 Path | Action | Reason | Ownership | SSoT |
| -------- | ------- | ------ | ------ | --------- | ---- |
| `README.md` | `README.md` | REWRITE | 重新定位为 "FPGA Engineering Workspace Standard v2.0";消除与 Manifest 重复的环境版本表述;加入 SSoT 速查表(对应任务 §17 的 Q1–Q12) | Standard | 入口叙述文档,不承载竞争事实;事实/规则一律指向各自 SSoT |
| `CLAUDE.md` | `CLAUDE.md` | REWRITE (+MERGE:吸收 `OPERATING_RULES.md` §1/§2/§4 的 binding 精华 + ASCII 铁律 binding 行) | **成为唯一 Agent 工作规范 SSoT**:项目地图 + 强制铁律 + 编码门禁指针 + 命令入口 + PROJECT.yaml 读取方法 + Workspace 状态;项目事实一律改指 `PROJECT.yaml`,CLAUDE 不再内嵌 `[TBD]` 事实 | Agent | **Agent operating contract → CLAUDE.md(唯一)** |
| `AGENTS.md` | `AGENTS.md` | REWRITE | **纯兼容性指针**:只表达"Agent 工作规范统一维护于 CLAUDE.md,请先读并遵循 CLAUDE.md";删除自身规则/工作流/工程占位/从属建议 | Agent | Repository navigation → 唯一指向 CLAUDE.md;**规则不在此维护** |
| `TEMPLATE_MANIFEST.md` | `TEMPLATE_MANIFEST.md` | REWRITE | v2.0:version/schema/source lineage/**模板开发环境版本快照 SSoT**/included+excluded assets/migration notes(v1→v2)/compatibility/known limitations;内容更新为 v2 结构与解散说明 | Standard | **Template lineage & 环境快照 → TEMPLATE_MANIFEST.md(唯一)** |

### 1.2 doc/ 文件

| V1 Asset | V2 Path | Action | Reason | Ownership | SSoT |
| -------- | ------- | ------ | ------ | --------- | ---- |
| `doc/README.md` | `doc/README.md` | REWRITE | 索引升级为四类别(architecture/standards/guides/templates);**清除 `doc/specs/archive/` 悬空引用**;加入事实 SSoT 表;标注 guides 未来候选(VIVADO_TOOLCHAIN.md / DEBUG_GUIDE.md)但**不创建空文件** | Standard | 文档导航索引(无独立竞争事实) |
| `doc/DOC_MAINTENANCE.md` | `doc/standards/DOC_MAINTENANCE.md` | MOVE + REWRITE | 元规则属于 standards;树形更新为 v2;ASCII 铁律改为**引用 CLAUDE.md**(不再重复定义);`archive/` 实现细节改为"**项目实例自行决定是否设历史冻结区,模板不预设结构**" | Standard | Doc lifecycle 规则 → standards(唯一) |
| `doc/architecture/SPEC.md` | `doc/architecture/SPEC.md` | KEEP | 项目无关 HDL 编码契约(UG901 提取),稳定且零污染;不重写 | Architecture | **HDL 编码规范 → SPEC.md(唯一);CLAUDE.md 只保留"必读指针+门禁声明",不重复规则正文** |
| `doc/guides/OPERATING_RULES.md` | binding 精华 → `CLAUDE.md`;细则 → `doc/standards/OPERATING_RULES.md` | SPLIT | 解决"三驾马车":不是换目录,而是**内容拆分**——见 §4.B 拆解表 | (binder) Agent / (detail) Standard | binding → CLAUDE.md;工程标准细则 → standards(唯一),CLAUDE 引用 |
| `doc/guides/pitfalls.md` | `doc/guides/PITFALLS.md` | RENAME | 命名规范统一(UPPER_SNAKE);ASCII 引用改指向 SSoT | Guide | 排障字典 → PITFALLS.md(唯一) |
| `doc/specs/CHANGELOG.md` | `CHANGELOG.md` | MOVE + REWRITE | 项目变更历史升根目录(任务 §七);首个条目记 `v2.0 initialization / architecture refactor`;**不迁移 ETH 历史** | Project | **项目历史 → 根 CHANGELOG.md(唯一)** |
| `doc/specs/REVIEW_TEMPLATE.md` | `doc/templates/REVIEW_TEMPLATE.md` | MOVE | 模板类文档归 `doc/templates/`(类别语义修正,"可复用文档结构");内容含通用 Xilinx 术语(MMCM/GTX),属允许语境 | Template | 审查模板 → templates(唯一) |
| `doc/specs/PROBLEM_BASELINE_TEMPLATE.md` | `doc/templates/PROBLEM_BASELINE_TEMPLATE.md` | MOVE | 同上(方法模板) | Template | 基线模板 → templates(唯一) |

### 1.3 scripts/ / xsim_check/ 文件

| V1 Asset | V2 Path | Action | Reason | Ownership | SSoT |
| -------- | ------- | ------ | ------ | --------- | ---- |
| `scripts/README.md` | `scripts/README.md` | REWRITE | 升级为 **Automation Index**(类别表:Category/Purpose/Entry Point/Input/Output);cocotb 脚本路径改指 `tools/cocotb/`;ASCII 引用 CLAUDE.md | Automation | 自动化/编排模式 → scripts/README(唯一) |
| `xsim_check/cocotb/setup_cocotb.sh` | `tools/cocotb/setup_cocotb.sh` | MOVE | 看内容不看历史路径:**环境供给脚本(建 venv + pip + 装 cocotb)属 Tooling,不是验证资产**(见 §4.E 判定 | Tooling | 脚本内版本 pin 为**执行事实**,须与 Manifest 声明一致;环境声明 SSoT → Manifest |
| `xsim_check/cocotb/debug_build.sh` | `tools/cocotb/debug_build.sh` | MOVE | 单测调试包装 = **测试辅助工具**,与 setup 同置 `tools/cocotb/` | Tooling | 同上 |

### 1.4 目录级处置 & 悬空引用

| V1 Asset | V2 Path | Action | Reason | Ownership | SSoT |
| -------- | ------- | ------ | ------ | --------- | ---- |
| `doc/specs/`(目录) | — | REMOVE | 全部成员已迁出(1.2 表三行);无可迁移的独立 spec 资产;**删除比保留坏结构更正确** | — | — |
| `xsim_check/`(目录) | — | REMOVE | 成员已迁 `tools/cocotb/`;验证体系语义容器由新建 `verification/` 承接 | — | — |
| `doc/specs/archive/`(**不存在,仅被 doc/README + DOC_MAINTENANCE 引用**) | — | REMOVE(引用) | 悬空引用在 v2 一律清除;归档机制**不预设为模板结构**(见 §4.H) | — | — |
| `tools/`(被 AGENTS.md 引用但不存在) | `tools/` | NEW | 正式建立 Tooling 职责,消灭"被引用但不存在";引用的 doc 同步指向真实路径 | Tooling | 开发/测试辅助工具 → tools/(唯一) |

### 1.5 v2 新建资产

| V1 Asset | V2 Path | Action | Reason | Ownership | SSoT |
| -------- | ------- | ------ | ------ | --------- | ---- |
| — | `PROJECT.yaml` | NEW | 项目事实**机器可读 SSoT 入口**;仅 schema + 显式空值(name="", part="", primary_clock_hz=null 等),**模板不填任何工程事实**,不继承 ETH 器件/板卡/时钟 | Project | **Project facts → PROJECT.yaml(唯一)** |
| — | `verification/README.md` | NEW | 定义验证体系语义容器(`verification/ = 仿真/Lint/cocotb/模型/stub/门禁资产`);声明子目录约定(xsim/verilator/cocotb/models/stubs)但**当前无真实资产,不创建空目录**;说明与 tools/(工具)/scripts/(编排)边界 | Verification | **验证资产分类 → verification/(唯一)** |
| — | `tools/README.md` | NEW | 工具索引;归类 cocotb 环境/调试脚本;列出"重建/使用"路径 | Tooling | 工具分类 → tools/(唯一) |
| — | `V2_ARCHITECTURE_MATRIX.md` | NEW | 本次重构 Phase 2A 迁移映射;transition artifact(见 §5,不入实例传播) | Architecture | 重构迁移映射(transition-only) |
| — | `doc/standards/`(目录) | NEW(dir) | 承接 DOC_MAINTENANCE + OPERATING_RULES 迁移 | Standard | — |
| — | `doc/templates/`(目录) | NEW(dir) | 承接 REVIEW_TEMPLATE + PROBLEM_BASELINE_TEMPLATE 迁移 | Template | — |
| — | `verification/`(目录) | NEW(dir) | 语义容器,document-only | Verification | — |
| — | `tools/cocotb/`(目录) | NEW(dir) | 工具子命名空间(专有名词工具名例外) | Tooling | — |

### 1.6 保留(transition artifact)

| V1 Asset | V2 Path | Action | Reason | Ownership | SSoT |
| -------- | ------- | ------ | ------ | --------- | ---- |
| `V1_TEMPLATE_ARCHITECTURE_REVIEW.md`(Phase 1 已建) | 根目录(原样) | KEEP | 本次重构 Phase 1 审阅资产;与 V2 Matrix 一并作为**可审计重构链**;Manifest 注明"transition artifact,实例化时不传播" | Architecture | 重构审计(transition-only) |

---

## 2. Naming Policy(v2 正式命名规范)

| 规则 | 规定 | 例外/说明 |
|---|---|---|
| **特殊入口文件** | `README.md` / `CHANGELOG.md` / `CLAUDE.md` / `AGENTS.md` / `PROJECT.yaml` / `TEMPLATE_MANIFEST.md` 保持原样 | 全球惯例 / 工具强名,不套 UPPER_SNAKE |
| **Markdown 文档文件** | 默认 `UPPER_SNAKE_CASE.md`:`SPEC.md` / `SYSTEM_DESIGN.md` / `DATA_CONTRACTS.md` / `DOC_MAINTENANCE.md` / `OPERATING_RULES.md` / `VIVADO_TOOLCHAIN.md` / `DEBUG_GUIDE.md` / `PITFALLS.md` / `REVIEW_TEMPLATE.md` / `PROBLEM_BASELINE_TEMPLATE.md` | 禁止 `pitfalls.md` / `systemDesign.md` / `reviewTemplate.md` 混用 |
| **YAML 文件** | `PROJECT.yaml`(语义名词 + `.yaml` 全小写扩展);未来新增遵循 `UPPER_SNAKE.yaml` + 语义名词 | 无 |
| **目录命名** | 默认 `lowercase_plural`:`architecture/`(抽象不可数,惯例)、`standards/`、`guides/`、`templates/`、`verification/`、`scripts/`、`tools/` | 禁止 `Verification/` / `spec/` / `guide/` / `template/`,除非工具/行业强制 |
| **工具专有名词目录** | 工具名子目录保留小写单数:`tools/cocotb/`(cocotb 是专有名词,不适用普通单复数) | — |
| **大小写** | 目录全小写;除保留名单外文档 UPPER_SNAKE;脚本沿用 shell 惯例 snake_case(`setup_cocotb.sh`) | — |
| **单复数** | 目录用复数;`tools/cocotb/` 例外;`DATA_CONTRACTS` 等词组复数语义为合法文档名 | — |
| **v1 残留处置** | `pitfalls.md`→`PITFALLS.md`;`xsim_check/` 与 `specs/` 解散;禁止再产生"工具名+职责"混名目录 | — |
| **refactor transition 专名** | `V1_TEMPLATE_ARCHITECTURE_REVIEW.md` / `V2_ARCHITECTURE_MATRIX.md` 的 `V1/V2` 前缀是 lineage 语义,予以保留 | 仅限 transition artifact |

---

## 3. Ownership 归属(每资产唯一主)

| Ownership | 归其资产 |
|---|---|
| **Project** | `CHANGELOG.md`(根,历史)、`PROJECT.yaml`(事实) |
| **Architecture** | `doc/architecture/SPEC.md`、`V1_TEMPLATE_ARCHITECTURE_REVIEW.md`、`V2_ARCHITECTURE_MATRIX.md`(transition) |
| **Standard** | `README.md`(入口)、`TEMPLATE_MANIFEST.md`、`doc/README.md`、`doc/standards/DOC_MAINTENANCE.md`、`doc/standards/OPERATING_RULES.md` |
| **Guide** | `doc/guides/PITFALLS.md` |
| **Template** | `doc/templates/REVIEW_TEMPLATE.md`、`doc/templates/PROBLEM_BASELINE_TEMPLATE.md` |
| **Verification** | `verification/README.md`(语义容器;未来资产:TB/sim 配置/models/stubs 归属此) |
| **Automation** | `scripts/README.md`(编排模式) |
| **Tooling** | `tools/README.md`、`tools/cocotb/setup_cocotb.sh`、`tools/cocotb/debug_build.sh` |
| **Agent** | `CLAUDE.md`(唯一工作规范)、`AGENTS.md`(兼容性指针) |

---

## 4. 关键设计决议(Phase 1 问题 → v2 收敛)

### A. Agent 契约收敛("三驾马车"终结)

```text
CLAUDE.md    ← 唯一 Agent 工作规范 SSoT(binding:地图/铁律/正道门禁/命令/事实读取/状态)
    ↑
AGENTS.md    ← 纯兼容性指针,只指向 CLAUDE.md,零规则
standards/OPERATING_RULES.md ← 工程标准正文(细则/Checklist/理由),被 CLAUDE.md 引用,不定义 binding 规则
```

冲突处置:原三处重复的契约(Spec→Plan→Tasks→Verify / 证据驱动 / 门禁阶梯 / CHANGELOG 留痕 / 完成判定)**一律以 CLAUDE.md 为唯一 SSoT**,AGENTS.md 与 OPERATING_RULES 只提供引用,不重列条款。

### B. OPERATING_RULES.md 内容拆分(SPLIT 明细)

| 原 § | 内容 | 去向 | 去向载体 |
|---|---|---|---|
| §1 任务工作流契约(四阶段) | "Spec→Plan→Tasks→Verify" 强制流程、禁止未做影响面直接动代码 | **binding 精华 → CLAUDE.md** 铁律;流程图与"仓库级影响分析"细则 → standards | CLAUDE.md(binding) |
| §2 决策与防返工记忆 | 查 pitfalls/CHANGELOG 防重蹈覆辙;`Hypothesis` 不冒充结论;证据驱动排错 | **binding 精华 → CLAUDE.md**;证据分级表 → standards | CLAUDE.md(binding) |
| §3 硬件修改影响面 Checklist | 接口位宽/CDC/状态机回退/多环境一致性逐项清单 | → **standards/OPERATING_RULES.md**(checklist 属工程标准正文) | standards |
| §4 交付与验证闭环 | "确定性验证优先;静态 lint 0 error + 回归 `ALL PASS` 为唯一准出" = **binding 门禁** → CLAUDE.md;用例覆盖枚举(边界/背靠背/溢出/复位打断)细则 → standards | CLAUDE.md(binding) + standards(细则) | CLAUDE.md(binding) |

> 结果:`doc/guides/OPERATING_RULES.md` 消灭,`doc/standards/OPERATING_RULES.md` 为**重写后的工程标准细则**,头部注明"Agent 强制规则见 CLAUDE.md"。

### C. PROJECT.yaml(项目事实机器 SSoT)

- Template 只承载 **schema + 显式空值**:`project.name: ""`、`device.part: ""`、`board.name: ""`、`toolchain.vivado: ""`、`design.primary_clock_hz: null`、`verification.strategy: ""` …
- **规则**:空值必须显式;禁止猜测/假默认值;禁止从 ETH 继承器件/板卡/时钟;CLAUDE.md 声明"项目事实入口为 PROJECT.yaml";未来脚本可读取。
- 实例化后,文档中出现的具体工程事实须追溯回 PROJECT.yaml 或项目实际源码/约束。

### D. doc/specs/ 正式解散

| 原资产 | 去向 |
|---|---|
| `CHANGELOG.md` | 根目录 `CHANGELOG.md` |
| `REVIEW_TEMPLATE.md` | `doc/templates/` |
| `PROBLEM_BASELINE_TEMPLATE.md` | `doc/templates/` |
| `specs/` 目录 | REMOVE;无独立 spec 资产存续 `specs/` 层 |

### E. xsim_check/ 解散 + cocotb 脚本归属判定

判定原则:**看内容职责,不看历史路径。**

| 脚本 | 实际职责 | 归属 | V2 路径 |
|---|---|---|---|
| `setup_cocotb.sh` | 建 venv、引导 pip、装 cocotb(环境**供给/配置**) | **Tooling**(环境供给工具,非验证资产) | `tools/cocotb/setup_cocotb.sh` |
| `debug_build.sh` | 单测调试包装(`make TEST=<name>`) | **Tooling**(测试辅助工具) | `tools/cocotb/debug_build.sh` |

`verification/` 承载的是**验证资产**(testbench/sim 配置/models/stubs/门禁资产);这两个脚本都不是验证资产,故归 `tools/`。`verification/` 当前为 document-only 容器(只建 README,不建空子目录),未来真实资产(如 models/stubs)落位时再按 `xsim//verilator//cocotb//models//stubs/` 约定建立。

### F. tools/ 引用一致性

- 建立 `tools/`(READ ME + cocotb/ 子空间),消灭"被引用但不存在";
- 原引用方同步修正:AGENTS.md(重写为指针,不再含结构建议)、scripts/README(路径改指 `tools/cocotb/`);
- v2 全树**不允许任何悬空引用**。

### G. 共享规则 SSoT(ASCII / 工具链版本)

| 事实/规则 | v1 现况(重复处) | v2 **唯一维护位置** | 其余文件处理 |
|---|---|---|---|
| **ASCII 脚本铁律**(纯 ASCII、无 BOM、无中文) | README / DOC_MAINTENANCE §3.5 / pitfalls 头 / OPERATING_RULES / scripts/README —— **5 处** | **CLAUDE.md** §编码红线 / 命令入口(binding,Agent 每次写脚本即触发) | DOC_MAINTENANCE、PITFALLS、scripts/README 一律**引用 CLAUDE.md**,不重复条款 |
| **模板开发环境版本快照**(Vivado 2023.2 / Verilator 5.020 / cocotb 1.9.2) | README 环境假设 / Manifest Known Limitations / setup_cocotb.sh pin —— **3 处** | **TEMPLATE_MANIFEST.md** Known Limitations(模板级事实) | README 环境假设段删除或一句指向;setup_cocotb.sh 内 pin 是**执行事实**,与 Manifest 声明保持一致(脚本运营层,不对抗) |
| **项目实例工具链版本** | CLAUDE.md [TBD] | **PROJECT.yaml** `toolchain.vivado / simulator`(实例事实) | 项目 CLAUDE.md 读取 PROJECT.yaml,不另记 |
| **HDL 编码规范** | CLAUDE.md §3 红线摘要 vs SPEC 全文 | **doc/architecture/SPEC.md**(全文 SSoT) | CLAUDE.md 只保留"改 RTL 前必读 SPEC.md"门禁指针,红线摘录不重复正文 |

> 同一事实不再多文件维护不同版本。

### H. doc/specs/archive/ 悬空引用处理

- **清除**:删除 v2 树中所有对 `archive/`(reviews/ + drafts/)的存在假设;doc/README 与 standards/DOC_MAINTENANCE 不再引用。
- **不预设模板结构**:归档机制是**活跃项目实例**的需求,不是模板脚手架需求;模板不创建 archive 目录,不为其定义目录约定。
- **给实例的自由度**:standards/DOC_MAINTENANCE.md 仅以一句说明"项目实例如需要历史冻结区,可自行在实例内定义(如 `doc/archive/`),模板不强制"——是能力说明,不是模板结构。

---

## 5. SSoT 总表(v2 唯一归属)

| 事实/规则类别 | 唯一维护位置 |
|---|---|
| Project facts(project name / device / board / toolchain / top / clock / verification strategy) | `PROJECT.yaml` |
| Agent operating contract(binding 铁律/门禁/命令/状态) | `CLAUDE.md` |
| Repository navigation(内聚导航) | `AGENTS.md` **仅指向 `CLAUDE.md`** |
| Architecture facts(HDL 契约/系统设计) | `doc/architecture/` |
| Engineering standards(工程规则/生命周期/操作标准) | `doc/standards/` |
| Workflow/tool guides(排障/流程指南) | `doc/guides/` |
| Reusable document structures(模板) | `doc/templates/` |
| Project history | 根 `CHANGELOG.md` |
| Verification assets(仿真/Lint/cocotb/模型/stub 分类) | `verification/` |
| Automation entry points(编排/构建入口模式) | `scripts/` |
| Development/test utilities | `tools/` |
| Template lineage / 模板环境版本快照 | `TEMPLATE_MANIFEST.md` |
| 共享编码规则(ASCII 铁律) | `CLAUDE.md`(binding)+ 其他文件仅引用 |

冲突已全部消解,无"双 SSoT"残留。

---

## 6. 最终 V2 目录树草案

```text
FPGA_ENGINEERING_TEMPLATE/                      (v2.0)
│
├── README.md                                    [REWRITE]
├── CHANGELOG.md                                 [MOVE from doc/specs + REWRITE; v2.0 lag]
├── CLAUDE.md                                    [REWRITE] ← Agent 工作规范唯一 SSoT
├── AGENTS.md                                    [REWRITE] ← 兼容性指针
├── PROJECT.yaml                                 [NEW]     ← 项目事实机器 SSoT(空值 schema)
├── TEMPLATE_MANIFEST.md                         [REWRITE] ← v2.0 lineage + 环境快照 SSoT
├── V1_TEMPLATE_ARCHITECTURE_REVIEW.md           [KEEP, transition artifact]
├── V2_ARCHITECTURE_MATRIX.md                    [NEW, transition artifact]
│
├── doc/
│   ├── README.md                                [REWRITE]
│   ├── architecture/
│   │   └── SPEC.md                              [KEEP]
│   ├── standards/
│   │   ├── DOC_MAINTENANCE.md                   [MOVE from doc/ + REWRITE]
│   │   └── OPERATING_RULES.md                   [SPLIT 细则落位]
│   ├── guides/
│   │   └── PITFALLS.md                          [RENAME from pitfalls.md]
│   └── templates/
│       ├── REVIEW_TEMPLATE.md                   [MOVE from doc/specs/]
│       └── PROBLEM_BASELINE_TEMPLATE.md         [MOVE from doc/specs/]
│
├── verification/
│   └── README.md                                [NEW 语义容器;无空子目录]
│
├── scripts/
│   └── README.md                                [REWRITE → Automation Index]
│
└── tools/
    ├── README.md                                [NEW]
    └── cocotb/
        ├── setup_cocotb.sh                      [MOVE from xsim_check/cocotb/]
        └── debug_build.sh                       [MOVE from xsim_check/cocotb/]
```

### 6.1 Action 汇总

| Action | 次数 | 明细 |
|---|---|---|
| KEEP | 1 资产 + 5 目录 | `SPEC.md`;`doc/`、`doc/architecture/`、`doc/guides/`、`scripts/`、`V1_TEMPLATE_ARCHITECTURE_REVIEW.md` |
| RENAME | 1 | `pitfalls.md` → `PITFALLS.md` |
| MOVE | 6 | `DOC_MAINTENANCE`、`CHANGELOG`、`REVIEW_TEMPLATE`、`PROBLEM_BASELINE_TEMPLATE`、`setup_cocotb.sh`、`debug_build.sh` |
| SPLIT | 1 | `OPERATING_RULES.md`(binding→CLAUDE,细则→standards) |
| REWRITE | 6 | `README.md`、`CLAUDE.md`、`AGENTS.md`、`TEMPLATE_MANIFEST.md`、`doc/README.md`、`scripts/README.md` |
| REMOVE | 2 目录 + 1 悬空引用 | `doc/specs/`、`xsim_check/`、`archive/` 引用 |
| NEW | 4 文件 + 3 目录 | `PROJECT.yaml`、`verification/README.md`、`tools/README.md`、`V2_ARCHITECTURE_MATRIX.md`;`doc/standards/`、`doc/templates/`、`tools/cocotb/` |
| MERGE | 0 独立行(吸收式) | CLAUDE.md REWRITE 内隐含吸收 OPERATING_RULES binding 内容 |

### 6.2 相对默认目标架构(任务 §四)的偏离(均需明确理由)

| 默认条目 | v2 实际 | 理由 |
|---|---|---|
| `doc/guides/VIVADO_TOOLCHAIN.md` / `DEBUG_GUIDE.md` | **不创建** | 无真实内容;遵守"不为完整创建空文件"。列为 guides 未来候选,记于 doc/README |
| `doc/architecture/SYSTEM_DESIGN.md` / `DATA_CONTRACTS.md` | **不创建** | 同上;实例化后按需建立 |
| `verification/xsim|verilator|cocotb|models|stubs/` | **不创建空目录** | 当前无真实资产;仅作语义约定写入 verification/README |
| 根目录 `V1_*` / `V2_*` 文档 | **保留于根** | 任务 §十九 要求的可审计重构交付物;Manifest 注明 transition artifact,实例化不传播 |

---

## 7. 状态声明

- Phase 1 = APPROVED
- **Phase 2A = 本矩阵完成,等待审阅**
- Phase 2B = HOLD

> 待 Matrix 确认后,Phase 2B 将严格按本矩阵执行 v2.0 重构,并产出 `doc/V2_ARCHITECTURE_REVIEW.md` 自审计、`CHANGELOG.md` v2.0 首条、`TEMPLATE_MANIFEST.md` v2.0,以及最终 ETH 污染扫描与 Git diff 报告。

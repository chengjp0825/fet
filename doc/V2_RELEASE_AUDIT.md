# V2 Release Audit(发布审计)

> **历史快照**:本文的 `RELEASE READY` 仅代表 2026-08-24 当时审计的代码与文档状态,
> 不自动覆盖后续修改。当前事实与规则以根目录 `CLAUDE.md`、`PROJECT.yaml`、
> `TEMPLATE_MANIFEST.md` 和 `CHANGELOG.md` 为准;后续发布需重新执行对应审计。

> **Phase:Release Audit** —— 确认 v2.0 是否具备"跨 PC、跨项目实例化"的发布条件。
> 只读检查为主;仅修复必要的文档 / 引用 / 路径一致性问题;不改变 v2.0 目录架构。
> 审计日期:2026-08-24
> 依据:`README.md` / `CLAUDE.md` / `AGENTS.md` / `PROJECT.yaml` / `TEMPLATE_MANIFEST.md` /
> `doc/**` / `scripts/README.md` / `tools/**` / `verification/README.md`

---

## Release Status

```text
Architecture        PASS
Naming              PASS
Directory Semantics PASS
SSoT                PASS
Agent Contract      PASS
Verification Layout PASS
Template Isolation  PASS
Business Isolation  PASS
Path Portability    PASS
Document Links      PASS
```

**BLOCKER = 0** → 详见 Findings 与 Release Decision。

---

## Findings(检查项 → 证据 → 处理)

### 1. 文档链接完整性

**检查**:全树 `.md` 提取全部可点击 Markdown 链接 `](...)`,逐一对文件所在目录解析并验证存在。

**证据**:
- 可点击链接 **11 个,全部解析成功**(`doc/README.md` 的 8 个相对链接、`AGENTS.md → CLAUDE.md` 等)。
- 全树无指向不存在文件的真实链接;无 `doc/specs/`、`xsim_check/`、`archive/` 链接残留。
- backtick 内联引用(如 `doc/standards/OPERATING_RULES.md`)均为仓库根相对路径的**文本指称**,非可点击链接;被指文件全部存在。
- `scripts/README.md` Automation Index 中的 `run_acceptance.sh` 等为**实例重建入口模式名**(非模板实体文件、非链接),符合 v1/v2 设计意图。

**处理**:修复 `V1_TEMPLATE_ARCHITECTURE_REVIEW.md` 表格中 2 处 `[TBD](中文短语)` 意外触发的假链接渲染(改为全角括号)。NOTE 级,已修。

### 2. SSoT 一致性

**检查**:逐文件核对类别定义是否互相冲突。

**证据**:
- `PROJECT.yaml`:明确定义为 **Project Metadata / Engineering Context 的机器可读 SSoT**,头部注释 + CLAUDE.md §2 声明"不复制设计事实"(RTL 参数 / XDC / 时钟 / MMCM-PLL / IP 配置 / 模块接口 / 时序约束以工程资产为真相)。**未**被表述为"整个设计唯一 SSoT"。✓
- `CLAUDE.md`:唯一 Agent 工作规范 SSoT(binding 铁律 10 条 / 编码门禁 / 命令 / 状态)。✓
- `AGENTS.md`:仅 5 行兼容性指针,无独立规则。✓
- `doc/architecture/` = 架构与设计事实;`doc/standards/` = 规范细则;`doc/guides/` = 工具 / 流程 / 操作方法;`doc/templates/` = 可复用结构(不含项目事实)。四类定义无重叠冲突。✓
- `CHANGELOG.md` = 工程变更历史;`TEMPLATE_MANIFEST.md` = version / lineage / compatibility / included+excluded / governance。✓

**处理**:无冲突,无修改。

### 3. Template 不依赖 ETH

**检查**:全树扫描 ETH 业务词与专属路径。

**证据**:`day04_eth` / `eth_top` / `eth.xdc` 等**零业务命中**。允许滑的保留语境仅:
- `CHANGELOG.md` v2.0 条目中的"未修改 `day04_eth/`"——**约束遵守声明**(迁移说明);
- `V1_TEMPLATE_ARCHITECTURE_REVIEW.md` 的污染扫描表——**审计记录本身**;
- `TEMPLATE_MANIFEST.md` lineage 一句话("ETH mature FPGA project")——来源说明;
- `MMCM` / `GTX`——通用 Xilinx 术语。

**处理**:以上均属 `TEMPLATE_MANIFEST.md` 允许的 lineage / exclusion 说明语境;不构成 ETH 依赖,无修改。

### 4. Template 不依赖当前 PC 绝对路径

**检查**:扫描 `D:\` / `C:\` / `E:\` / `/home/` / `/tools/` / `/tmp/` 及固定路径 `FPGA_ENGINEERING_TEMPLATE`。

**证据**:
- 无硬编码绝对路径依赖。仅有:
  - `TEMPLATE_MANIFEST.md` 初始化步骤中的 `D:\FW\<新工程名>\`——**示例路径**说明(任务 §四.3 允许"示例路径",非执行依赖);
  - 各治理文档中的 `FPGA_ENGINEERING_TEMPLATE` —— 目录名自指(name-in-tree),非路径依赖。
- `tools/cocotb/setup_cocotb.sh` 使用 `$HOME` / `python3` / `/tmp`;`debug_build.sh` 使用 `$(dirname "$0")` + `$HOME`——**可移植引用**。

**处理**:无执行依赖;`D:\FW\` 仅作示例,允许保留。

### 5. Template 可复制到另一台 PC 独立成立

**检查**:全树自包含性 + 外部依赖声明。

**证据**:
- 全树文件自包含:21 个文件全部存在于仓库目录,无对仓库外路径 / 已删除 v1 路径的引用(§1 已证)。
- 唯一外部依赖为**环境绑定**,且在文档中**显式声明为模板环境前提**:Vivado 2023.2、Linux + Verilator 5.020、cocotb 1.9.2(`TEMPLATE_MANIFEST.md` Known Limitations = 环境版本 SSoT;`README.md` 环境假设);cocotb venv 供给脚本不假定用户目录以外的固定路径。
- 脚本无需任何"统一路径包装"(v2 仅少量 tooling script,符合任务 §四.4 不凭空增码要求)。

**处理**:无 BLOCKER,无修改。

### 6. Template / Project Instance 边界

**检查**:全树是否存在具体器件 / 板卡 / 时钟 / top / pin / IP / 协议 / timing / 业务。

**证据**:
- `PROJECT.yaml` 为**显式空值 schema**(`name:""`、`part:""`、`primary_clock_hz:null` 等),零工程事实。
- 活动文档无任何具体器件型号、板卡、频率数值、引脚、IP、协议、时序数值。
- 模板 = 工程方法 + 结构 + 规则 + scaffolding;实例 = 具体 device / board / design / constraints / verification facts。边界符合定义。

**处理**:无违反,无修改。

### 7. 命名一致性

**检查**:Markdown 默认 `UPPER_SNAKE_CASE.md`;特殊入口保留;目录 `lowercase_plural`。

**证据**:全树无 `pitfalls.md`、`spec/`、`guide/`、`template/`、`Verification/` 等 v1 遗留命名;全部命名符合 v2 Naming Policy(见 `V2_ARCHITECTURE_MATRIX.md` §2)。

**处理**:无违规,无修改。

### 8. Template Governance 边界

**检查**:`V1_TEMPLATE_ARCHITECTURE_REVIEW.md` / `V2_ARCHITECTURE_MATRIX.md` / `doc/V2_ARCHITECTURE_REVIEW.md` / `TEMPLATE_MANIFEST.md` / `CHANGELOG.md` 是否明确属模板治理,且不成为实例 payload。

**证据**:治理文件清单此前在 `CLAUDE.md` §7 与 `TEMPLATE_MANIFEST.md` Template Governance 中**未显式列入 `doc/` 下两台 v2 审计文档**,存在清单不完整(一致性缺口)。

**处理**:已在 `CLAUDE.md` §7 与 `TEMPLATE_MANIFEST.md` 治理清单中**补列** `doc/V2_ARCHITECTURE_REVIEW.md` / `doc/V2_RELEASE_AUDIT.md`(本文件同样自声为治理档案,不进入实例 payload)。未创建 `meta/`,未设计实例化脚本。WARNING 级一致性缺口,已修。

### 9. AGENTS.md / 第二套规则

**证据**:`AGENTS.md` 现状仅含兼容性指针(→ `CLAUDE.md`),零独立规则;全树无第二套 Agent 规范载体。

**处理**:无问题。

---

## 严重度汇总

| 严重度 | 数量 | 明细 |
|---|---|---|
| BLOCKER | **0** | — |
| WARNING | 1 | Governance 清单未含 doc/ 下两台 v2 审计文档 → **已修复** |
| NOTE | 2 | ① `D:\FW\` 示例路径(允许)② `V1_..._REVIEW.md` 表格假链接渲染 → **已修复(②)** |

---

## Release Decision

> **FPGA Engineering Template v2.0 = RELEASE READY**

确认以下发布条件全部满足:
1. 文档内部链接完整(11/11 可点击链接有效,无失效引用);
2. SSoT 表述完全一致(每类事实 / 规则唯一归属,无既有人冲突);
3. Template 不依赖 ETH(零业务事实,Ethnic 术语仅存于允许的治理语境);
4. Template 不依赖当前 PC 绝对路径(仅示例路径,脚本全部可移植);
5. Template 可复制到另一台 PC 后独立成立(自包含 + 环境前提文档化)。

下一阶段:将 v2.0 复制到目标 PC,按 `PROJECT.yaml` + `CLAUDE.md` 作为第一个真实 FPGA Project Instance 初始化。

# CLAUDE.md - FPGA Engineering Workspace Standard v2.0(Agent 工作规范 SSoT)

> 本文件是 Agent 工作的**唯一规范 SSoT**(Agent Operating Contract)。
> `AGENTS.md` 仅为兼容性入口,指向本文件;`doc/standards/OPERATING_RULES.md` 为工程标准细则,不重复 binding 条款。
> 模板自身不含任何工程事实;实例化项目后在 `PROJECT.yaml` 填写事实,并同步刷新 §8 状态。

## 0. 读取顺序(每次会话)

1. 本文件(地图 + 铁律 + 命令 / 门禁)。
2. 涉 RTL / 约束:先读 `doc/architecture/SPEC.md`;涉 Vivado 流程 / TCL:读
   `doc/guides/VIVADO_GUIDE.md` / `doc/guides/TCL_COMMANDS.md`;涉 testbench:读
   `doc/guides/TESTBENCH_GUIDE.md`;涉 cocotb / Verilator:分别读 `doc/guides/COCOTB_GUIDE.md` /
   `doc/guides/VERILATOR_GUIDE.md`;涉排障:读 `doc/guides/PITFALLS.md`。
3. 涉文档维护:读 `doc/standards/DOC_MAINTENANCE.md`。
4. 获取项目事实:读根目录 `PROJECT.yaml`(见 §2)。

## 1. Workspace 地图(v2.0)

```text
<root>/
├── README.md                     # 模板总览 / SSoT 速查
├── CHANGELOG.md                  # 项目变更历史(根目录;本文件中"模板演进"条目属治理档案,见 §7)
├── PROJECT.yaml                  # 项目事实入口(机器可读,唯一 SSoT)
├── PROJECT.schema.json           # PROJECT.yaml 结构与状态条件约束
├── .gitattributes                # Git 文本、LF 与二进制属性
├── .gitignore                    # 工具链与本地生成物排除
├── CLAUDE.md                     # 本文件:唯一 Agent 工作规范
├── AGENTS.md                     # 兼容性指针
├── CONTRIBUTING.md               # 通用贡献边界与验证入口
├── TEMPLATE_MANIFEST.md          # 模板来源 / 版本 / 环境快照 / 排除项
├── governance/                   # 模板治理与历史审计,不属实例工作文档
├── doc/
│   ├── README.md                 # 文档索引
│   ├── architecture/SPEC.md      # HDL 编码规范全文(UG901)——改 RTL 前必读
│   ├── standards/DOC_MAINTENANCE.md    # 文档生命周期 / SSoT / 防腐(元规则)
│   ├── standards/OPERATING_RULES.md    # 工程标准细则(Impact Checklist / 验证闭环)
│   ├── guides/VIVADO_GUIDE.md    # Vivado 工程流程与准出边界
│   ├── guides/TCL_COMMANDS.md    # Vivado TCL 命令速查与安全约定
│   ├── guides/TESTBENCH_GUIDE.md # Verilog/cocotb TB 编写与门禁指南
│   ├── guides/COCOTB_GUIDE.md  # cocotb 1.9.2 API/Makefile/协作速查
│   ├── guides/VERILATOR_GUIDE.md # Verilator 5.020 lint/仿真/性能速查
│   ├── guides/PITFALLS.md        # 排障字典(Negative Memory,四段式)
│   └── templates/                # 复用文档结构:REVIEW_TEMPLATE / PROBLEM_BASELINE_TEMPLATE
├── verification/                 # 项目验证资产容器(仿真/lint/cocotb/model/stub;当前为空容器)
├── template_tests/               # 模板自身正向/负向 Verilog+cocotb fixture
├── scripts/                      # 模板自检实体 + 项目自动化 Automation Index
└── tools/                        # 辅助工具(cocotb 依赖 / 环境 / 调试)
```

内聚纪律:本文件只保存**当前真相**(地图 + 铁律 + 命令 / 门禁 + 状态);规范细则与历史不在此展开。

## 2. 项目事实入口:PROJECT.yaml(唯一 SSoT)

- **读取**:项目事实一律先从根目录 `PROJECT.yaml` 读取(机器可读)。
- **范围定义**:`PROJECT.yaml` 是**项目元数据 / 工程上下文**的机器可读 SSoT:
  project name / type / device / board / toolchain / top-level 设计元数据 / 主时钟(machine-facing) /
  verification strategy 等**项目级上下文**。
  它**不复制设计事实**,以下仍以实际工程资产为真相:
  RTL 参数 → RTL 源码;引脚分配 → XDC;时钟 / MMCM-PLL → 约束与 IP 配置;
  IP 配置 → IP 文件;模块接口 → RTL 源码;时序约束 → XDC。
- **空值纪律**:`""` / `null` 为显式未知。**禁止猜测、禁止填假默认值。**
- **模板状态**:`PROJECT.yaml` 的具体项目事实均为显式空值;仅 RTL 语言契约预设为
  Verilog / IEEE 1364-2001。模板自身不携带器件、板卡、顶层、时钟或业务事实。
- **实例化后**:文档 / 脚本引用 `PROJECT.yaml` 或项目实际资产,不在文档散落第二份事实。

## 3. 工程方法铁律(binding,唯一此处定义)

1. **Spec → Plan → Tasks → Verify**:复杂 / 多文件任务按阶段推进,禁止不做影响面分析直接动代码。
2. **先读后改**:改 RTL / 约束前必读 `doc/architecture/SPEC.md` 与 `doc/guides/PITFALLS.md`。
3. **只读审计**:默认 "zero RTL modification" 姿态;结论需行号证据;缺证据归 `Hypothesis`,绝不冒充结论。
4. **证据驱动**:只依据波形 / 断言 / 日志 / ILA 等确定性证据;禁止凭直觉改代码;已证伪假设须标注,不静默删除。
5. **修改前确认**:涉及硬件 / 时序 / 根基的改动,先与用户确认授权边界;不擅改已验证部分。
6. **修改后验证**:按"快速门禁 → 硬件保真仿真 → 全量回归"阶梯验证;禁止只跑单模块仿真即宣告完工。
7. **基线同步**:问题基线 / CDC 基线在结论或计数变化后回填,防止重复修改已验证部分。
8. **CHANGELOG 留痕**:每轮记录"何时 / 改了什么 / 为什么";废弃结论留证,不静默删除。
9. **SSoT**:参数 / 常量唯一真相在 RTL 顶层 Parameter 或常量包;项目级上下文的机器唯一真相在 `PROJECT.yaml`;
   文档只解释意图,不整段贴易变源码、不复制设计参数。
10. **禁止无边界扫描**:收口即止;已定稿项不重复验证;不为"文档完整"补推断。

## 4. 编码红线与门禁指针

- **HDL 编码规范**:全文唯一维护于 `doc/architecture/SPEC.md`(SSoT)。改 RTL 前必读;本条不重复正文。
  - 命名约定:低有效复位 `_n` 后缀;寄存器 / 状态信号 `_reg`;模块例化 `u_` 前缀;顶层为纯集成壳且唯一可带工程前缀。
- **脚本铁律(binding,唯一 SSoT = 本文件)**:`.ps1` / `.tcl` / `.sh` / `.bat` / `Makefile` 一律
  **纯 ASCII、无 BOM、无中文**(Windows PowerShell 5.1 会把无 BOM 的 UTF-8 按 GBK 解析,中文注释可能吞掉下一行代码)。
  其余文档如需说明此规则,只引用本文件,不得另立表述。
- **验证门禁(binding)**:静态 lint 必须同时满足进程退出码 0、**0 error** 与 `GATE: PASS`;
  回归必须同时满足本轮进程退出码 0、本轮日志存在最终 **`ALL PASS`**、且按大小写敏感表达式
  `(^|[^A-Za-z0-9_])FAIL(ED|URE)?([ :]|$)|Fatal|TIMEOUT` 不含真实失败标记。该表达式有意排除
  cocotb 成功统计中的 `FAIL=0`。任一条件不满足即失败;禁止使用陈旧日志判门。JUnit 结果还必须
  不含 `<failure` / `<error`。不接受"理论上没问题"。门禁编排模式见 `scripts/README.md`。
- **确定性验证优先**:写入文档的所有执行命令须经实际终端执行验证,严禁写入未验证的推测性指令。

## 5. 文档 / 资产类别(职责 SSoT 表)

| 类别 | 唯一位置 | 负责 |
|---|---|---|
| 项目事实(元数据 / 上下文) | `PROJECT.yaml` | name / device / board / toolchain / top / clock(machine) / strategy |
| 项目元数据结构约束 | `PROJECT.schema.json` | 字段、类型、枚举、active 状态必填条件 |
| Agent 工作规范 | 本文件 `CLAUDE.md` | 地图 / 铁律 / 门禁 / 命令 / 状态 |
| Agent 兼容入口 | `AGENTS.md` | 仅指向本文件 |
| 架构事实 | `doc/architecture/` | HDL 契约等稳定基石 |
| 工程规范 | `doc/standards/` | 文档生命周期 / 操作标准细则 |
| 指南 | `doc/guides/` | 排障等流程指南 |
| 可复用文档结构 | `doc/templates/` | 审查 / 问题基线模板 |
| 项目变更历史 | 根 `CHANGELOG.md` | 逐轮"何时 / 改了什么 / 为什么" |
| 验证资产 | `verification/` | 仿真 / lint / cocotb / model / stub 容器 |
| 自动化入口 | `scripts/` | 构建 / 回归 / 门禁编排模式 |
| 模板自测试 | `template_tests/` | 受控 Verilog-2001+cocotb 正向/负向 fixture |
| 辅助工具 | `tools/` | 环境供给 / 测试辅助 |
| 模板来源 / 版本 / 环境快照 | `TEMPLATE_MANIFEST.md` | lineage / exclusion / known limitations |
| 模板治理与历史审计 | `governance/` | v1/v2 重构、迁移与发布审计快照 |

## 6. 常用命令与验证门禁

模板当前不携带任何**项目** RTL / XDC / TB / 构建脚本;只携带项目元数据校验、模板自检脚本与
受控正向/负向 fixture。命令与门禁入口:

- **模板统一自检**:`bash scripts/check_template.sh`(元数据 / 静态资产 / Verilog lint / cocotb 正反例)。
- **项目元数据校验**:`python3 scripts/validate_project.py`(需 PyYAML + jsonschema;推荐使用 cocotb venv)。
- **编排模式**:构建出 bit / 持续验收 / 全量回归 / 静态 lint / 一次性诊断的门禁四件套、双重判门、GATE 单点、
  cocotb 超时与 JUnit 判门等 → `scripts/README.md`(Automation Index)。
- **cocotb 环境供给与单测调试**:`tools/cocotb/setup_cocotb.sh`、`tools/cocotb/debug_build.sh`。
- **验证资产容器与分类**:`verification/README.md`。
- **Vivado 流程与 TCL 参考**:`doc/guides/VIVADO_GUIDE.md`、`doc/guides/TCL_COMMANDS.md`。
- **Testbench 编写指南**:`doc/guides/TESTBENCH_GUIDE.md`。
- **仿真工具速查**:`doc/guides/COCOTB_GUIDE.md`、`doc/guides/VERILATOR_GUIDE.md`。

实例化后:工程自己的构建 / 验证命令记录于本文件 §6,并与实例 `scripts/` 中的实体脚本保持一致。

## 7. Template Governance 边界(模板治理档案 ≠ 项目实例 payload)

以下文件属于 Template 自身的**治理 / 演进档案(governance / meta)**,用于记录模板来源、架构演进与版本历史:

- `governance/` 内全部历史审阅、迁移矩阵与发布审计;
- `TEMPLATE_MANIFEST.md`(来源 / 版本 / 排除 / 环境快照);
- 根 `CHANGELOG.md` 中属于"模板演进"的条目(v2.0 起)。

**规则**:

1. 这些档案是模板治理的一部分,**不是项目实例的工作文档(payload)**。
2. 从模板初始化具体 FPGA 项目时,不得把上述档案直接作为项目工作文档传播 / 继承 / 继续维护;
   可将它们作为 lineage 参考,或从实例目录中移除。
3. 项目自身的历史从实例化后的 `CHANGELOG.md` 起记;项目格式可沿用本模板格式,但条目归属项目。

## 8. 当前 Workspace 状态

- Template:**FPGA Engineering Workspace Standard v2.0**(结构 / 版本见 `TEMPLATE_MANIFEST.md`)。
- 项目事实:**无**(`PROJECT.yaml` 的具体项目字段为空;仅预设 Verilog / IEEE 1364-2001 语言契约)。
  不存在任何模块 / 时钟 / 引脚 / 协议事实。
- 项目验证体系:`verification/` 待实例化落位;模板自身已有 `template_tests/` fixture 与
  `scripts/check_template.sh`,但它们不构成具体项目验证。
- 尚未实例化为任何具体 FPGA 项目。

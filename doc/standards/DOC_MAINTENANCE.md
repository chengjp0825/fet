# 文档维护与持久化规范(DOC_MAINTENANCE.md)—— v2.0

> **核心理念**:将文档视为与 RTL、XDC、TB 具有同等生命周期的工程资产。
> 通过"**类别解耦、单一真相源(SSoT)、Agent 闭环协同**",根除"代码改了文档没改"与"调试草稿塞满上下文"的工程顽疾。
>
> 模板版本:无任何工程事实,示例均为通用占位。
> Agent(强制规则见 `CLAUDE.md`):本文档为**文档层面的工程标准**,不定义 Agent binding 规则。

## 一、文档类别与职责(v2.0)

按**内容语义**分四类 + 两个底座,每类只对自己负责的领域是 SSoT:

```text
<root>/
├── CLAUDE.md                # [Agent 底座] 唯一 Agent 工作规范:地图/铁律/门禁/命令
├── AGENTS.md                # [兼容入口] 仅指向 CLAUDE.md
├── CONTRIBUTING.md          # [贡献入口] 变更边界与完整验证入口
├── governance/              # [模板治理] 历史重构与审计,不属实例工作文档
│
└── doc/
    ├── README.md            # [总索引] 全部文档导航总表
    ├── architecture/        # [架构事实] 稳定基石,极低频变更
    │   └── SPEC.md          # HDL 编码规范(全文 SSoT,UG901)
    ├── standards/           # [工程规范] 规则 / 元规则
    │   ├── DOC_MAINTENANCE.md    # 本文档:文档生命周期与防腐
    │   └── OPERATING_RULES.md    # 工程标准细则(Impact Checklist / 验证闭环)
    ├── guides/              # [指南] 操作 / 排障,中频变更
    │   ├── VIVADO_GUIDE.md  # Vivado 工程流程与准出边界
    │   ├── TCL_COMMANDS.md  # Vivado TCL 命令速查与安全约定
    │   ├── TESTBENCH_GUIDE.md # Verilog/cocotb TB 编写与门禁指南
    │   ├── COCOTB_GUIDE.md   # cocotb 1.9.2 API/Makefile/协作速查
    │   ├── VERILATOR_GUIDE.md # Verilator 5.020 lint/仿真/性能速查
    │   └── PITFALLS.md      # 排障字典(Negative Memory,四段式)
    └── templates/           # [复用结构] 项目无关文档骨架
        ├── REVIEW_TEMPLATE.md
        └── PROBLEM_BASELINE_TEMPLATE.md
```

### 类别职责与访问契约

| 类别 | 涵盖 | 变更频率 | 内容边界与规则 | 目标读者 |
| --- | --- | --- | --- | --- |
| **Agent 底座** | `CLAUDE.md` | 极低 | 仅保留当前仓库真相:架构树、铁律、门禁、命令、状态;**严禁历史叙事** | Agent 每次必读 |
| **架构事实** | `doc/architecture/*` | 极低 | 记录不可破坏的硬件契约(时钟 / 复位 / 接口 / 协议 / 编码规范) | 架构 / Plan 必读 |
| **工程规范** | `doc/standards/*` | 低 | 工程规则、元规则、操作标准与 Checklist | 维护 / Review |
| **指南** | `doc/guides/*` | 中频 | 固化确定性 SOP 与命令;亲手复现的暗坑沉淀至 `PITFALLS.md` | 调试 / 排障必查 |
| **复用结构** | `doc/templates/*` | 极低 | 可复用文档骨架,**不含任何项目事实** | 实例化 / Review 时复制采用 |

> 历史归档机制是**项目实例自由度**:实例如确需"历史冻结区",可自行在实例内定义(如 `doc/archive/`);
> 模板不预设此类结构,也不为不存在目录留下引用。

## 二、对抗文档腐化的四大工程机制

### 1. 文档即代码(Docs as Code)& 同周期提交

- **禁止外部离散 Wiki**:引脚约束、接口映射、时序说明必须随 Git 仓库提交。
- **改 RTL 必查文档**:一次 Commit / PR 若改变——
  * 模块命名 / 端口定义;时钟 / 复位拓扑;门禁脚本或测试套件数量——
  **同步更新对应类别文档是代码合入的硬性条件**。

### 2. 单一真相源(Single Source of Truth,SSoT)

- **解释意图而非机械复制代码**:Verilog 端口与参数已有代码定义,文档只解释硬件约束与设计意图,
  严禁在文档里整段贴易变的源码。
- **参数来源归一**:仿真超时拍数、FIFO 深度、多项式常量等在 RTL 顶层 Parameter 或常量包唯一定义,文档仅做指针引用。
- **项目级上下文机器 SSoT**:`PROJECT.yaml` 保存项目元数据 / 工程上下文;文档中的具体工程事实
  应追溯回 `PROJECT.yaml` 或项目实际资产,**文档不复制设计参数**。
- **分类单一归属**:每类事实 / 规则只有一个类别目录维护(见 `CLAUDE.md` §5);发现多源即收敛,不保留双 SSoT。

### 3. 排障经验 Skill 化(PITFALLS.md 维护标准)

遇到非预期 Bug(工具链缺陷 / 仿真器特异性 / 硬件特性…),验证通过后按**四段式**沉淀至 `doc/guides/PITFALLS.md`:

```markdown
### [模块/工具链] 故障简述
- **故障现象(Symptom)**: 终端报错 / 波形异常 / 上板打印。
- **根本原因(Root Cause)**: 为什么会发生(工具链缺陷 / 硬件原理图不符 / 时序违例,附已被证伪的错误假设)。
- **修复方案(Fix)**: 核心修改点与规避方法。
- **验证命令(Verification)**: 确定性的回归命令。
```

### 4. 临时文档"实施即清理"

针对重构 / Debug 的临时方案,功能实现并验证闭环后:
1. 核心设计决策(Why & What)提炼追加至根 `CHANGELOG.md`;
2. 排坑细节追加至 `doc/guides/PITFALLS.md`;
3. 源草稿归档至实例自设的历史冻结区,或从仓库物理删除,**禁止在活跃区保留过时中间态**。

## 三、Agent 协同维护契约(引用 CLAUDE.md binding)

1. **偏差自愈**:分析 RTL 与文档时发现不一致,先确认代码是否为最新验证过的真实实现;
   确认后在本任务闭环时同步修正过时文档。
2. **架构同步更新**:新增子系统模块、改顶层端口、调整时钟 / 复位树或 CDC 策略,
   必须同步更新 `CLAUDE.md` 与 `doc/architecture/`。
3. **排障资产沉淀(Negative Memory)**:跨多个交互轮次的隐蔽 Bug,必须在 `PITFALLS.md` 追加四段式记录。
4. **确定性验证优先**:写入文档的所有执行命令经实际终端执行验证,严禁写入未验证的推测性指令。
5. **脚本编码**:脚本铁律(纯 ASCII、无 BOM、无中文)single SSoT 为 `CLAUDE.md` §编码红线;
   本文档不重复条款,仅引用。

## 四、极简维护工作流(Day-to-Day Workflow)

```
[任务输入: 修改 RTL / 修复硬件 Bug]
       │
【1. Specify & Plan】──► 读 doc/architecture/ 与 doc/guides/PITFALLS.md(核对约束与避坑)
       │
【2. 实现与闭环验证】──► 快速门禁 → 硬件保真仿真 → 全量回归
       ├─► 踩到新坑? ──► 四段式沉淀到 doc/guides/PITFALLS.md
       ├─► 改变模块结构/命令? ──► 同步刷新 CLAUDE.md(保持极简)与 doc/architecture/
       └─► 交付完成 ──► 决策提炼进根 CHANGELOG.md,删除临时草稿
```

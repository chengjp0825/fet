# FPGA Engineering Workspace Standard v2.0

跨 FPGA 项目复用的**工程 Workspace 标准**:文档体系、Agent 协作契约、验证 / 构建 / 工具的职责正交与单一真相源(SSoT)。

> 本模板自 v1.0(源自一个成熟 FPGA 工程的工程基础设施提炼)重构而来。
> 来源与边界见 `TEMPLATE_MANIFEST.md`;重构审阅与迁移映射见 `V2_ARCHITECTURE_MATRIX.md`。

## 这不是什么

- 不是 Vivado 工程:不含 `.xpr` / `.srcs` / `.runs` / `.cache` / `.Xil` / `.gen` / `.ip_user_files`;
- 不是 RTL / 约束 / IP / testbench;
- 不是任何项目的历史证据、审计结论、基线数据或变更记录;
- 不包含任何项目专属的器件、板卡、接口、协议、引脚或时钟事实(全部已剥离,`PROJECT.yaml` 为显式空值);
- **不是 Template Governance 之外的"项目实例仿真器"**:模板自身不模拟任何具体 FPGA 项目行为。

## 这是什么

一组**项目无关的工程资产**,职责正交:

| 类别 | 位置 | 负责 |
|---|---|---|
| 项目事实(元数据 / 工程上下文,机器可读) | `PROJECT.yaml` | 项目名 / 器件 / 板卡 / 工具链 / 顶层 / 主时钟 / 验证策略 |
| Agent 工作规范(唯一 SSoT) | `CLAUDE.md` | 地图 / 铁律 / 门禁 / 命令 / Workspace 状态 |
| Agent 兼容入口 | `AGENTS.md` | 仅指向 `CLAUDE.md` |
| 架构事实 | `doc/architecture/` | HDL 契约等稳定基石 |
| 工程规范 | `doc/standards/` | 文档生命周期 / 操作标准 |
| 指南 | `doc/guides/` | 排障等流程指南 |
| 可复用文档结构 | `doc/templates/` | 审查 / 问题基线模板 |
| 项目变更历史 | `CHANGELOG.md`(根) | 逐轮"何时 / 改了什么 / 为什么" |
| 验证资产 | `verification/` | 仿真 / Lint / cocotb / model / stub 容器 |
| 自动化入口 | `scripts/` | 构建 / 回归 / 门禁编排模式 |
| 辅助工具 | `tools/` | 环境供给 / 测试辅助 |
| 模板来源 / 版本 / 环境快照 | `TEMPLATE_MANIFEST.md` | lineage / exclusion / 已知限制 |

## SSoT 速查

| 问题 | 答案 |
|---|---|
| 全新 FPGA 项目的工程事实从哪里填写? | `PROJECT.yaml`(仅元数据 / 上下文;RTL 参数 / XDC / 时序 / IP 以工程资产为真相) |
| Agent 的唯一工作规范在哪里? | `CLAUDE.md` |
| `AGENTS.md` 做什么? | 仅兼容性入口,指向 `CLAUDE.md` |
| 架构事实 / 工程规范 / 指南 / 复用模板在哪? | `doc/architecture/` / `doc/standards/` / `doc/guides/` / `doc/templates/` |
| 验证资产 / 自动化脚本 / 辅助工具在哪? | `verification/` / `scripts/` / `tools/` |
| 项目变更历史在哪? | 根 `CHANGELOG.md` |
| 模板来源、版本、边界在哪? | `TEMPLATE_MANIFEST.md` |

> SSoT 冲突即结构缺陷;每类事实 / 规则只有一个维护位置(详见 `CLAUDE.md` §5)。

## 用本模板初始化一个新工程

1. 把本目录整体复制到目标工程目录,不要逐文件挑选。
2. 先读 `CLAUDE.md`(唯一工作规范)与 `TEMPLATE_MANIFEST.md`。
3. 填写 `PROJECT.yaml` 项目事实。**空值未填前,不得臆测器件、板卡、协议或业务。**
4. 按 `scripts/README.md` 的 Automation Index 在工程内重建构建 / 回归 / 门禁脚本(脚本与实例强绑定,不随模板携带)。
5. 按 `verification/README.md` 在工程内落位验证资产;按 `doc/README.md` 推进实例文档树。
6. 首个干净 build 之后回填工程自己的 CDC 基线(格式见 Automation Index)。
7. Template Governance 档案(见 `CLAUDE.md` §7)不属于项目实例 payload,实例化时不得作为项目工作文档传播。

## 环境假设

- 模板开发机快照:AMD **Vivado 2023.2**(Windows)、WSL Ubuntu + **Verilator 5.020**、**cocotb 1.9.2**。
  这是模板环境快照,唯一维护于 `TEMPLATE_MANIFEST.md` → Known Limitations;**使用前须按新机器核对**。
- 脚本铁律(纯 ASCII、无 BOM、无中文)唯一维护于 `CLAUDE.md` §编码红线;其余文档只引用不重述。
# FPGA Engineering Workspace Standard v2.0

跨 FPGA 项目复用的**工程 Workspace 标准**:文档体系、Agent 协作契约、验证 / 构建 / 工具的职责正交与单一真相源(SSoT)。

> 本模板自 v1.0(源自一个成熟 FPGA 工程的工程基础设施提炼)重构而来。
> 来源与边界见 `TEMPLATE_MANIFEST.md`;重构审阅与迁移映射见 `V2_ARCHITECTURE_MATRIX.md`。

## 这不是什么

- 不是 Vivado 工程:不含 `.xpr` / `.srcs` / `.runs` / `.cache` / `.Xil` / `.gen` / `.ip_user_files`;
- 不是具体项目的 RTL / 约束 / IP / testbench;仓库内仅有用于证明模板门禁的受控 Verilog fixture;
- 不是任何项目的历史证据、审计结论、基线数据或变更记录;
- 不包含任何项目专属的器件、板卡、接口、协议、引脚或时钟事实(相关字段均为显式空值;
  仅 RTL 语言契约预设为 Verilog / IEEE 1364-2001);
- **不是 Template Governance 之外的"项目实例仿真器"**:模板自身不模拟任何具体 FPGA 项目行为。

## 这是什么

一组**项目无关的工程资产**,职责正交:

| 类别 | 位置 | 负责 |
|---|---|---|
| 项目事实(元数据 / 工程上下文,机器可读) | `PROJECT.yaml` | 项目名 / 器件 / 板卡 / 工具链 / 顶层 / 主时钟 / 验证策略 |
| 项目元数据结构约束 | `PROJECT.schema.json` | 字段类型、枚举与 active 状态必填条件 |
| Agent 工作规范(唯一 SSoT) | `CLAUDE.md` | 地图 / 铁律 / 门禁 / 命令 / Workspace 状态 |
| Agent 兼容入口 | `AGENTS.md` | 仅指向 `CLAUDE.md` |
| 架构事实 | `doc/architecture/` | HDL 契约等稳定基石 |
| 工程规范 | `doc/standards/` | 文档生命周期 / 操作标准 |
| 指南 | `doc/guides/` | 排障等流程指南 |
| 可复用文档结构 | `doc/templates/` | 审查 / 问题基线模板 |
| 项目变更历史 | `CHANGELOG.md`(根) | 逐轮"何时 / 改了什么 / 为什么" |
| 验证资产 | `verification/` | 仿真 / Lint / cocotb / model / stub 容器 |
| 自动化入口 | `scripts/` | 构建 / 回归 / 门禁编排模式 |
| 模板自测试 | `template_tests/` | Verilog-2001 + cocotb 正向/负向 fixture |
| 辅助工具 | `tools/` | 环境供给 / 测试辅助 |
| 模板来源 / 版本 / 环境快照 | `TEMPLATE_MANIFEST.md` | lineage / exclusion / 已知限制 |

## SSoT 速查

| 问题 | 答案 |
|---|---|
| 全新 FPGA 项目的工程事实从哪里填写? | `PROJECT.yaml`(仅元数据 / 上下文;RTL 参数 / XDC / 时序 / IP 以工程资产为真相) |
| Agent 的唯一工作规范在哪里? | `CLAUDE.md` |
| `AGENTS.md` 做什么? | 仅兼容性入口,指向 `CLAUDE.md` |
| 架构事实 / 工程规范 / 指南 / 复用模板在哪? | `doc/architecture/` / `doc/standards/` / `doc/guides/` / `doc/templates/` |
| 验证资产 / 模板自测试 / 自动化脚本 / 辅助工具在哪? | `verification/` / `template_tests/` / `scripts/` / `tools/` |
| 项目变更历史在哪? | 根 `CHANGELOG.md` |
| 模板来源、版本、边界在哪? | `TEMPLATE_MANIFEST.md` |

> SSoT 冲突即结构缺陷;每类事实 / 规则只有一个维护位置(详见 `CLAUDE.md` §5)。

## 用本模板初始化一个新工程

1. 把本目录整体复制到目标工程目录,不要逐文件挑选。
2. 先读 `CLAUDE.md`(唯一工作规范)与 `TEMPLATE_MANIFEST.md`。
3. 填写 `PROJECT.yaml` 项目事实。**空值未填前,不得臆测器件、板卡、协议或业务。**
   使用 `PROJECT.schema.json` 与 `scripts/validate_project.py` 检查结构和 active 状态必填项。
4. 按 `scripts/README.md` 的 Automation Index 在工程内重建构建 / 回归 / 门禁脚本(脚本与实例强绑定,不随模板携带)。
5. 按 `verification/README.md` 在工程内落位验证资产;按 `doc/README.md` 推进实例文档树。
6. 首个干净 build 之后回填工程自己的 CDC 基线(格式见 Automation Index)。
7. Template Governance 档案(见 `CLAUDE.md` §7)不属于项目实例 payload,实例化时不得作为项目工作文档传播。

## 快速开始(实例化后的第一轮)

### 前置条件

- 已确认目标 FPGA 器件、板卡版本和 Vivado 版本;未知项继续在 `PROJECT.yaml` 保持空值。
- RTL 固定使用 Verilog / IEEE 1364-2001 与 `.v`;验证控制层允许使用 Python / cocotb。
- 已决定仿真器与 lint 工具版本,并核对 `TEMPLATE_MANIFEST.md` 的环境快照是否适用于当前机器。
- 已明确工程目录是新实例,不会把 Template Governance 档案当作项目结论继续维护。

### 建议落位顺序

1. **填写上下文**:在 `PROJECT.yaml` 填写已确认的项目名、器件、板卡、工具链、顶层、主时钟与验证策略;
   不把 RTL 参数、引脚或时序约束复制进 YAML。
2. **放置工程资产**:加入 `.v` RTL、XDC、IP 配置与 Vivado 工程文件;实际资产分别成为设计、引脚、时钟与 IP 的真相源。
3. **建立验证资产**:在 `verification/` 中按实际需要创建 cocotb、xsim、verilator、models 或 stubs 子目录,
   不预建无内容目录。
4. **重建自动化**:根据 `scripts/README.md` 建立 lint、快速回归、全量回归与 Vivado build 入口,
   并统一退出码、日志和门禁标记。
5. **执行首次闭环**:先运行静态 lint,再运行快速功能回归、硬件保真仿真和全量回归;
   最后执行综合、实现、时序、DRC 与 CDC 检查。
6. **冻结基线**:首个干净 build 后审查并入库 CDC 基线;需要问题冻结时复制
   `doc/templates/PROBLEM_BASELINE_TEMPLATE.md`。
7. **更新当前状态**:把实例自己的确定性命令和 Workspace 状态写入 `CLAUDE.md`,并在项目 `CHANGELOG.md` 留痕。

### 推荐实例目录(有真实资产时创建)

```text
<project>/
├── rtl/                  # Verilog-2001 production RTL (*.v)
├── constraints/          # XDC
├── ip/                   # IP configuration / generated ownership boundary
├── verification/         # TB / cocotb / models / stubs / simulator assets
├── scripts/              # build / lint / regression / programming entry points
├── PROJECT.yaml
└── CLAUDE.md
```

目录名称可按项目约束调整,但职责边界不得混淆;已存在的 Vivado 工程结构以实际资产为准。

### 实例化完成判定

只有同时满足以下条件,模板才算完成实例化:

- `PROJECT.yaml` 中所有当前必需的项目上下文均已由证据确认,不存在伪造默认值;
- RTL 源文件清单只按 Verilog-2001 解析,无未授权 `.sv` 或 SystemVerilog 语法;
- lint、回归和 Vivado build 均有实际可执行入口与真实退出码;
- 静态 lint 和回归满足 `CLAUDE.md` §4 门禁;
- 时序、DRC 与 CDC 已审查,首版 CDC 基线已入库;
- 文档中的命令均在当前环境实际执行验证;
- Template Governance 档案已与项目工作文档隔离。

> 当前仓库仍是模板,不含项目 RTL、XDC、TB 或 Vivado build 入口,因此不能直接产出 bitstream 或宣告项目门禁通过。
> `template_tests/` 与 `scripts/check_template.sh` 只证明模板基础设施能接受正例并拒绝受控负例。

## 环境假设

- 模板开发机快照:AMD **Vivado 2023.2**(Windows)、Linux + **Verilator 5.020**、**cocotb 1.9.2**。
  这是模板环境快照,唯一维护于 `TEMPLATE_MANIFEST.md` → Known Limitations;**使用前须按新机器核对**。
- 脚本铁律(纯 ASCII、无 BOM、无中文)唯一维护于 `CLAUDE.md` §编码红线;其余文档只引用不重述。

## 本机环境配置与复核

本模板采用用户级工具链,不依赖 `sudo`:Verilator 安装于
`$HOME/.local/verilator-5.020`,其命令由 `$HOME/.local/bin` 暴露;cocotb 与元数据校验依赖安装于
`$HOME/cocotb_venv`。版本事实仍以 `TEMPLATE_MANIFEST.md` → Known Limitations 为唯一 SSoT。

登录 shell 会由 `$HOME/.profile` 把 `$HOME/.local/bin` 加入 `PATH`;已有终端可执行:

```bash
source "$HOME/.profile"
```

安装或重建 Python/cocotb 环境、随后执行模板完整自检:

```bash
bash tools/cocotb/setup_cocotb.sh
bash scripts/check_template.sh
```

也可显式指定 PyPI 镜像或 venv 路径,详见 `tools/README.md`。`setup_cocotb.sh` 会验证外部
Verilator,但不会替用户安装它。以上配置均位于用户目录,本机无需 root 权限;若新终端仍找不到
`verilator`,先执行 `source "$HOME/.profile"`,再用 `verilator --version` 复核。

### 原生 Linux 运行契约

模板自检和 cocotb 工具只依赖 Linux / POSIX shell 环境,不依赖跨系统命令、特殊挂载路径或
宿主系统的可执行文件。必需命令为 `bash`、`python3`、`make`、GNU `timeout`、`curl` 和
Verilator;Python 包由独立 venv 供给。仓库路径可任意移动,脚本均从自身位置推导仓库根目录。

当前开发机已在原生 Ubuntu 22.04、Linux 6.8 内核上执行完整正向/负向门禁并通过。其他原生
Linux 发行版只要提供上述命令及匹配版本工具链,即可使用相同入口,无需 Windows 组件。

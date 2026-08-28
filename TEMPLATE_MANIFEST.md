# TEMPLATE_MANIFEST

**FPGA Engineering Workspace Standard v2.0**(FPGA Engineering Template v2.0)

## Template Version

- **Template version: 2.0**
- Structure / schema version: 2.0
- Previous version: 1.0
- Reconstructed at: 2026-08-24

## Source Lineage

- **v2.0** 由本模板 **v1.0** 按 `governance/V2_ARCHITECTURE_MATRIX.md` 系统重构而来
  (v1 只读审查见 `governance/V1_TEMPLATE_ARCHITECTURE_REVIEW.md`)。
- **v1.0** 源:ETH mature FPGA project 的工程基础设施提炼(infrastructure / methodology only)。
  "ETH" 仅出现在本文件的 lifespan / exclusion 说明语境中,任何 ETH 业务事实从未进入模板。
- 模板只继承"工程基础设施与工作方法",**不是任何项目的副本,也不是任何工程的历史证据**。

## Included Assets(v2.0)

| Path | Origin(v1 → v2) | 说明 |
|---|---|---|
| `README.md` | REWRITE | 模板总览 / SSoT 速查 |
| `CLAUDE.md` | REWRITE(+MERGE) | 唯一 Agent 工作规范 SSoT;吸收 v1 OPERATING_RULES binding 精华与 ASCII 铁律 single SSoT |
| `AGENTS.md` | REWRITE | 兼容性指针,仅指向 CLAUDE.md |
| `PROJECT.yaml` | NEW | 项目元数据 / 工程上下文机器 SSoT(项目事实显式空值;预设 Verilog-2001 契约) |
| `PROJECT.schema.json` | NEW | PROJECT.yaml Draft 2020-12 schema(active 状态条件校验) |
| `CHANGELOG.md` | MOVE + REWRITE(自 doc/specs/) | 项目变更历史(根目录);含模板演进条目(治理档案) |
| `TEMPLATE_MANIFEST.md` | REWRITE | 本文档(v2.0) |
| `.gitignore` / `.gitattributes` | NEW | 生成物排除与 Git 文本/二进制属性 |
| `CONTRIBUTING.md` | NEW | 通用贡献边界与验证入口 |
| `governance/` | MOVE + CONSOLIDATE | v1/v2 重构、迁移、自审计与发布审计快照 |
| `doc/README.md` | REWRITE | 文档索引(四类别) |
| `doc/architecture/SPEC.md` | KEEP | HDL 编码规范全文(UG901,项目无关) |
| `doc/standards/DOC_MAINTENANCE.md` | MOVE + REWRITE(自 doc/) | 文档生命周期 / SSoT / 防腐(元规则) |
| `doc/standards/OPERATING_RULES.md` | SPLIT(自 doc/guides/) | 工程标准细则(Impact Checklist / 验证闭环);binding 部分归 CLAUDE.md |
| `doc/guides/PITFALLS.md` | RENAME(自 pitfalls.md) | 四段式排障字典;含模板通用条目与实例追加区 |
| `doc/guides/VIVADO_GUIDE.md` | NEW | 通用 Vivado Project/Non-Project 工程流程与准出边界 |
| `doc/guides/TCL_COMMANDS.md` | NEW | Vivado TCL 命令分类、安全约定与最小模式 |
| `doc/guides/TESTBENCH_GUIDE.md` | NEW | Verilog/cocotb TB 结构、检查器、超时、分层与负向验证指南 |
| `doc/guides/COCOTB_GUIDE.md` | NEW | cocotb 1.9.2 API、Makefile、版本边界与协作速查 |
| `doc/guides/VERILATOR_GUIDE.md` | NEW | Verilator 5.020 lint、HDL TB、cocotb 与性能速查 |
| `doc/templates/REVIEW_TEMPLATE.md` | MOVE(自 doc/specs/) | 设计审查模板(项目无关) |
| `doc/templates/PROBLEM_BASELINE_TEMPLATE.md` | MOVE(自 doc/specs/) | 问题基线方法模板 |
| `verification/README.md` | NEW | 验证资产容器语义与分类约定(document-only) |
| `scripts/README.md` | REWRITE | 项目 Automation Index + 模板自检入口说明(无项目绑定实体脚本) |
| `scripts/validate_project.py` / `check_template_files.py` / `check_template.sh` | NEW | 元数据校验、静态不变量与模板统一自检 |
| `template_tests/` | NEW | 受控 Verilog-2001+cocotb 正向/负向门禁 fixture |
| `tools/README.md` | NEW | 辅助工具索引 |
| `tools/cocotb/setup_cocotb.sh` | MOVE(自 xsim_check/cocotb/) | Python/cocotb/元数据校验依赖环境供给;验证外部 Verilator |
| `tools/cocotb/requirements.txt` | NEW | cocotb、PyYAML 与 jsonschema 版本 pin SSoT |
| `tools/cocotb/debug_build.sh` | MOVE(自 xsim_check/cocotb/) | 单测调试包装工具 |

**REMOVE(v1 → 无)**:`doc/specs/`(目录,成员已迁移)、`xsim_check/`(目录,成员已迁 `tools/cocotb/`)、
`doc/specs/archive/`(被引用但从未存在的悬空引用,已清除)。详细映射见
`governance/V2_ARCHITECTURE_MATRIX.md`。

## Template Governance(重要边界)

> **Template Governance / Meta 不属于 Project Instance Payload。**

以下文件是模板自身的治理 / 演进档案,记录模板的来源、架构演进与版本历史:

- `governance/` 内全部文件
- `TEMPLATE_MANIFEST.md`(本文档)
- `CHANGELOG.md` 中属于"模板演进"的条目

**从模板初始化具体 FPGA 项目时,不得把上述档案直接作为项目工作文档传播;**
可作为 lineage 参考或从实例目录移除。详见 `CLAUDE.md` §7。

## Excluded Content

本模板 **deliberately excludes** 所有项目专属实现与证据:

- 具体项目 RTL 源码、约束(.xdc)、Vivado 工程文件(.xpr)、IP、testbench
  (仅 `template_tests/` 内模板自测试 fixture 例外);
- `.srcs` / `.runs` / `.cache` / `.Xil` / `.gen` / `.ip_user_files` / `.hw` / `.sim`;
- bitstream、日志(*.log / *.jou / *.wdb / *.pb / xsim.dir)、测试结果、构建产物;
- 全部历史审计报告、问题基线数据、CDC 基线数据、模板 CHANGELOG 中项目历史、诊断结论、编号;
- 全部项目专属器件型号与封装、板卡资料、引脚分配、时钟频率数值、时序数值(如 WNS/WHS)、
  历史问题编号 / 时间戳;
- 项目专属接口与协议实现、PHY 及其寄存器语义、PHY 地址、慢速管理接口时序、IO 编解码规则、
  网络协议栈、默认地址 / MAC / 端口等;
- 工具运行产物(会话日志、缓存等)。

> 此排除是有意为之:Template 是工程脚手架与工作方法标准,不是项目克隆。
> 更新模板时,若需在 Manifest 中说明排除来源,仅允许在本文件上述语境出现业务名词。

## Initialization Principles

1. Template 是工程脚手架 / 工作方法标准,**不是项目克隆**。
2. 空无一物比错内容更安全:占位未填前不得臆测器件、板卡、协议或业务。
3. 初始化步骤:
   a. 把本目录整体复制到目标工程目录(`D:\FW\<新工程名>\`);
   b. 先读 `CLAUDE.md`;在 `PROJECT.yaml` 填写项目事实(元数据 / 上下文,不复制设计参数);
   c. 按 `scripts/README.md`(Automation Index)重建工程脚本、回填 CDC 基线;
   d. 按 `verification/README.md` 落位验证资产;按 `doc/README.md` 推进实例文档树;
   e. 首次冻结基线时,把 `PROBLEM_BASELINE_TEMPLATE.md` 复制为工程自用文件名再填写;
   f. 模板治理档案(见上)不作为项目工作文档传播。

## Compatibility Notes(v1 → v2 路径变化)

| v1 路径 | v2 路径 | 变更 |
|---|---|---|
| `doc/specs/CHANGELOG.md` | `CHANGELOG.md`(根) | MOVE |
| `doc/specs/REVIEW_TEMPLATE.md` | `doc/templates/REVIEW_TEMPLATE.md` | MOVE |
| `doc/specs/PROBLEM_BASELINE_TEMPLATE.md` | `doc/templates/PROBLEM_BASELINE_TEMPLATE.md` | MOVE |
| `doc/DOC_MAINTENANCE.md` | `doc/standards/DOC_MAINTENANCE.md` | MOVE |
| `doc/guides/OPERATING_RULES.md` | binding → `CLAUDE.md`;细则 → `doc/standards/OPERATING_RULES.md` | SPLIT |
| `doc/guides/pitfalls.md` | `doc/guides/PITFALLS.md` | RENAME |
| `xsim_check/cocotb/*.sh` | `tools/cocotb/*.sh` | MOVE |
| `doc/specs/`、`xsim_check/`、`doc/specs/archive/` | — | REMOVE |

兼容性说明:cocotb 环境脚本路径已变更(`tools/cocotb/`),引用此路径的 v1 文档已在 v2 同步更新;v2 无遗留悬空引用。

## Known Limitations

- **Environment snapshot(SSoT,模板开发机)**:Vivado 2023.2(Windows);Linux + Verilator 5.020;
  cocotb 1.9.2、PyYAML 6.0.2、jsonschema 4.23.0。**新机器使用前须核对**;
  cocotb 与 Verilator 版本须匹配(升级需两者同步)。
  Python 包版本由 `tools/cocotb/requirements.txt` 固定,须与本文件声明一致。
- **当前 Linux 用户级落位**:Verilator 位于 `$HOME/.local/verilator-5.020`,命令由
  `$HOME/.local/bin` 暴露;Python 环境位于 `$HOME/cocotb_venv`;`$HOME/.profile` 负责新登录
  shell 的 PATH。该落位不需要 root 权限,仅是本机环境配置,不是项目路径契约。
- **原生 Linux 验证**:Ubuntu 22.04、Linux 6.8 内核上已完成 metadata、静态不变量、
  Verilator lint 与 cocotb 正向/负向门禁;运行入口不依赖跨系统命令或特殊挂载路径。
- **无 Vivado 工程文件(.xpr)**:由实例按 Vivado GUI / TCL 新建。
- **无板级约束(.xdc)、无项目 RTL / IP / testbench**:`template_tests/` 仅验证模板门禁,不含项目事实。
- **无项目构建 / 回归 / lint 脚本实体**:模板只含自身校验入口;项目脚本与工程实例强绑定,须重建。
- **无 CDC 基线数据**:实例首个干净 build 后生成首版基线。
- **无模板级 / 项目级问题基线**:`PROBLEM_BASELINE_TEMPLATE.md` 为方法模板,实例首次冻结时采用。
- **`doc/templates/REVIEW_TEMPLATE.md` 中的 "GTX/MGT" 指 Xilinx 高速收发器通用术语**,与任何新工程命名无关。

## Verification(pollution audit)

### 2026-08-27 executable template audit

- `PROJECT.yaml` 通过 Draft 2020-12 schema;受控 `active` 缺字段样本返回 1。
- Shell syntax、Python compile、JSON parse、Markdown 本地链接、ASCII/BOM、`.sv` 禁令均通过。
- Verilator 5.020 对正向与负向 `.v` fixture 执行 IEEE 1364-2001 lint,均为 0 error。
- cocotb 1.9.2 正向 fixture 通过并产生成功 JUnit;负向错误 RTL 产生 JUnit failure,
  即使底层 make 返回 0 仍被联合门禁拒绝。
- `scripts/check_template.sh` 最终输出 `GATE: PASS` 与 `ALL PASS`,退出码 0。
- 缺少 Verilator 的环境供给负向检查返回 2,未被 EXIT cleanup trap 覆盖。

该审计只证明模板基础设施,不证明任何具体 FPGA 项目的综合、实现、时序、DRC、CDC 或板级功能。

### v2.0 pollution audit

v2.0 全树执行关键词扫描(工程名、顶层模块名、器件型号、板卡、PHY、协议、引脚、时钟数值、
时序数值、问题编号、时间戳等):**零业务命中**。允许的命中语境仅为:
本文件的 lineage / exclusion 说明(如 "ETH" 裸词)、`scripts/README.md` 与 `REVIEW_TEMPLATE.md`
中的通用 Xilinx 术语(如 MMCM / GTX/MGT)。细化自审计见
`governance/V2_ARCHITECTURE_REVIEW.md`。

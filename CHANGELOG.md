# 变更日志(CHANGELOG)

逐轮变更历史(最新在前)。工程当前行为要点见 `CLAUDE.md`;
本文件只记录"何时、改了什么、为什么"。历史方案草稿实施后并入对应轮次条目,不再单独存档。

> **边界说明**:本文件的"模板演进"条目(自 v2.0 起)属于 **Template Governance**,不属于项目实例 payload
> (见 `CLAUDE.md` §7)。实例化后,项目自身的历史从实例的 `CHANGELOG.md` 起记,不回流本文件。

## 2026-08-27 - platform-neutral Linux environment documentation

动机:移除特定 Linux 承载方式及跨系统路径桥接假设,使环境说明只依赖 Linux / POSIX shell
与用户级路径契约。

改动:
- README、Manifest 与 tools 索引统一使用 Linux / POSIX shell 平台描述;
- lint 示例入口收敛为原生 `run_verilator_lint.sh`;
- acceptance 与 full regression 示例入口收敛为 `run_acceptance.sh` / `run_all_sim.sh`;
- 删除跨系统路径转换和终端错误包装的专属处理逻辑;
- 同步治理审计快照,确保全仓不再包含对应平台词或隐含 `/mnt/...` 路径规则。

验证:原生 Ubuntu 22.04、Linux 6.8 内核执行完整模板门禁为 `ALL PASS`;活动运行入口不依赖
PowerShell、宿主系统命令或特殊挂载路径。

## 2026-08-27 - persistent user toolchain + documentation convergence

动机:把临时自检环境固化为本机可重复使用的用户级环境,并统一活动 Markdown 对环境职责、
安装位置、复核命令和权限要求的描述。

改动:
- Verilator 5.020 采用 `$HOME/.local/verilator-5.020` 用户级前缀,
  通过 `$HOME/.local/bin` 暴露;Python/cocotb 环境采用 `$HOME/cocotb_venv`;
- README 增加本机环境配置、当前 shell 刷新、环境重建与完整自检命令;
- `tools/README.md` 与 Manifest 明确 setup 脚本只供给 Python 依赖并验证外部 Verilator,
  不再误述为 Verilator 安装工具;
- 活动文档统一引用 Manifest 的环境版本 SSoT;历史审查文档继续保留为带快照声明的治理证据。

权限:全部落位于当前用户目录,不需要 root 或 `sudo`。

验证:
- 新登录 shell 可从 `$HOME/.local/bin/verilator` 解析 Verilator 5.020;
- `$HOME/cocotb_venv` 实测为 cocotb 1.9.2、PyYAML 6.0.2、jsonschema 4.23.0;
- 持久环境执行 `scripts/check_template.sh` 输出 `GATE: PASS` / `ALL PASS`,退出码 0;
- `git diff --check`、模板静态文件不变量和 Shell syntax 全部通过,仓库内无测试生成物。

## 2026-08-27 - executable schema + template self-test gate

动机:把模板从文档化方法升级为可执行自证基础设施,用正向与受控负向 Verilog-2001 fixture
证明元数据、lint、仿真和日志/JUnit 联合门禁不会假通过。

改动:
- 新增 `PROJECT.schema.json`(Draft 2020-12):限制字段、类型与枚举;固定 Verilog / 1364-2001;
  `active` 状态要求项目名、fpga 类型、器件、工具链、顶层、主时钟与验证策略非空;
- 新增 `scripts/validate_project.py`:使用 PyYAML + jsonschema 输出确定性错误路径与 0/1/2 退出码;
- 新增 `scripts/check_template_files.py`:检查 ASCII/BOM、Markdown 本地链接、JSON 可解析性和 `.sv` 禁令;
- 新增 `template_tests/cocotb/`:正确计数器、故障计数器、共用 cocotb 测试和 Verilog-2001 Makefile;
- 新增 `scripts/check_template.sh`:统一执行 metadata、静态不变量、Shell syntax、Verilator lint、
  cocotb 正例与负例,使用独立临时目录和有界 timeout;
- 加固 `tools/cocotb/setup_cocotb.sh`:可配置 venv、`mktemp` + cleanup、ensurepip 优先、
  HTTPS/TLS/重试 fallback、固定 Python 包版本、工具预检和 Verilator 验证;
- setup/debug/self-check 统一支持 `COCOTB_VENV`;更新 Workspace 地图、README、Automation Index、
  verification/tools 边界与 Manifest 当前审计证据。

实证修复:
- 首轮自检发现 EXIT cleanup trap 会把内部失败状态覆盖成 0;两个带 cleanup 的脚本现均保存并返回原状态;
- 实测 cocotb 1.9.2 负向断言失败时 GNU Make 仍返回 0,故负例按 JUnit failure 正确拒绝;
- cocotb 成功统计包含 `FAIL=0`;失败表达式收敛为
  `(^|[^A-Za-z0-9_])FAIL(ED|URE)?([ :]|$)|Fatal|TIMEOUT`,避免误杀成功统计;
- 通用工具链行为已沉淀至 `doc/guides/PITFALLS.md`。

验证:
- 环境:Verilator 5.020、cocotb 1.9.2、PyYAML 6.0.2、jsonschema 4.23.0;
- 原始模板 metadata PASS;受控缺字段 `active` metadata 返回 1;
- 缺少 Verilator 的 setup 负向检查返回 2;
- 两个 fixture 的 Verilator lint 均 0 error;正向 cocotb PASS;负向 JUnit 被正确拒绝;
- `scripts/check_template.sh` 最终 `GATE: PASS` / `ALL PASS`,退出码 0;
- `git diff --check` 与静态文件不变量检查通过。

## 2026-08-27 - verification correctness + Verilog-2001 contract

动机:修复 cocotb 单测包装工具吞掉 `make` 失败退出码的问题,消除项目元数据与门禁说明冲突,
并按模板语言决策确立 Verilog-2001 契约。

改动:
- `tools/cocotb/debug_build.sh`:增加参数与测试名校验;默认定位 `verification/cocotb/`,支持显式工作目录;
  检查 Makefile;日志写入本轮工作目录;保存并返回真实 `make` 退出码;
- `PROJECT.yaml`:将 `project.type` / `project.status` 恢复为显式未知,清除不存在的 `PROJECT.md` 引用;
  新增固定 `verilog` / `1364-2001` 语言契约;
- `CLAUDE.md` / `scripts/README.md` / `verification/README.md` / `doc/standards/OPERATING_RULES.md`:
  门禁统一为退出码、lint `GATE: PASS`、本轮 `ALL PASS`、`FAIL|Fatal|TIMEOUT` 与 JUnit 联合判定;
- `doc/architecture/SPEC.md`:明确模板及其实例固定使用 Verilog / IEEE 1364-2001 与 `.v`,
  禁止 `.sv` 和 SystemVerilog 专属语法;
- 同步 `README.md` / `TEMPLATE_MANIFEST.md` / `tools/README.md` 的当前事实与使用说明。

验证:
- `bash -n tools/cocotb/debug_build.sh tools/cocotb/setup_cocotb.sh` 通过;
- 临时 Makefile 正反例:成功路径返回 0;失败路径由 GNU Make 返回 2,包装脚本原样返回 2;
  无参数与非法测试名均返回 2;
- `PROJECT.yaml` 可解析且 type/status 为空、语言契约为 `verilog` / `1364-2001`;
- 全部 `.sh` 为 ASCII 且无 BOM;活动文档无 `PROJECT.md`、旧失败表达式或“全空值”残留。

文档完善:
- `doc/templates/REVIEW_TEMPLATE.md`:重写为证据驱动的正式审查模板,覆盖元数据、范围、
  Verilog-2001、模块/FSM/数据通路、时钟/复位/CDC、约束/时序、验证、Finding 分级与发布判定;
- `doc/architecture/SPEC.md`:补充文件/module、时序与组合逻辑、位宽/算术、FSM、CDC、厂商原语边界,
  并纠正“厂商原语”与“开关级原语”的概念边界;
- `README.md`:增加实例化前置条件、首轮落位顺序、推荐实例目录和完成判定;
- `scripts/README.md`:增加统一脚本输入/输出/退出码/新鲜度/超时接口契约和正反例要求;
- `doc/standards/OPERATING_RULES.md`:增加 Verilog-2001 修改影响面 Checklist;
- `doc/templates/PROBLEM_BASELINE_TEMPLATE.md`:增加基线身份、Commit/工具版本和证据可复现字段;
- `tools/README.md`:说明 `debug_build.sh` 的参数、日志、退出码及其不属于正式 acceptance gate 的边界;
- 四份 v1/v2 治理审查/迁移文档仅增加“历史快照”提示,保留当时结论不重写。

## 2026-08-24 - v2.0 release audit(修复治理清单一致性 + 假链接渲染)

动机:发布前对 v2.0 做最终 Release Audit,确认跨 PC / 跨实例发布条件。

改动:
- `CLAUDE.md` §7 与 `TEMPLATE_MANIFEST.md` Template Governance 清单:补列
  `doc/V2_ARCHITECTURE_REVIEW.md` 与 `doc/V2_RELEASE_AUDIT.md`(治理档案清单完整化);
- `V1_TEMPLATE_ARCHITECTURE_REVIEW.md` 表格:`[TBD](中文短语)` 假链接渲染改为全角括号(2 处)。

验证:
- 新增 `doc/V2_RELEASE_AUDIT.md`:10 项 Release Status 全 PASS,BLOCKER = 0,Release Decision = RELEASE READY;
- 可点击 Markdown 链接 11/11 有效;路径移植 / ETH / SSoT / 命名审核全通过;
- 未改变 v2.0 目录架构,未新增能力。

---

## 2026-08-24 - v2.0 initialization / architecture refactor

动机:v1.0(源自 ETH mature project 的工程基础设施)存在结构性缺陷——项目事实无机器可读 SSoT、
Agent 契约三驾马车(CLAUDE/AGENTS/OPERATING_RULES)未收敛、`doc/specs/` 语义超载、
`xsim_check/` 以单一工具命名验证体系、共享规则(ASCII 铁律 / 环境版本)多处重复。
本次将模板重构为通用的 *FPGA Engineering Workspace Standard v2.0*。

改动:
- 迁移:`doc/specs/CHANGELOG.md` → 根 `CHANGELOG.md`;两模板 → `doc/templates/`;
  `DOC_MAINTENANCE.md` → `doc/standards/`;`OPERATING_RULES.md` SPLIT(binding → `CLAUDE.md`,
  细则 → `doc/standards/`);`pitfalls.md` → `doc/guides/PITFALLS.md`;
  `xsim_check/cocotb/*.sh` → `tools/cocotb/`。删除 `doc/specs/`、`xsim_check/` 及悬空 `archive/` 引用。
- 新建:`PROJECT.yaml`(项目事实机器 SSoT,显式空值)、`verification/README.md`(验证容器语义)、
  `tools/README.md`、`doc/V2_ARCHITECTURE_REVIEW.md`(自审计)、`V2_ARCHITECTURE_MATRIX.md`(迁移映射)。
- 收敛:`CLAUDE.md` 成为唯一 Agent 工作规范 SSoT;`AGENTS.md` 降为兼容性指针;
  ASCII 脚本铁律唯一 SSoT 于 `CLAUDE.md`(原 5 处重复);模板环境版本快照唯一 SSoT 于 `TEMPLATE_MANIFEST.md`(原 3 处);
  HDL 编码规范全文唯一于 `doc/architecture/SPEC.md`。
- 边界:明确 Template Governance(治理档案)≠ Project Instance payload。

约束遵守:
- 未修改 `day04_eth/` 与其他工程文件;
- 未创建 GTX 项目 / RTL / XDC / Vivado `.xpr` / 具体 IP / bitstream / 构建产物;
- 未引入任何具体 FPGA / 板卡 / 协议事实;`PROJECT.yaml` 全为显式空值;
- 未创建无真实用途的空目录(verification 仅 document-only 容器)。

验证:
- v2 自审计(见 `doc/V2_ARCHITECTURE_REVIEW.md`):Architecture / Naming / Directory Semantics /
  SSoT / Agent Contract / Verification Layout / Template Isolation / ETH Contamination 八项 PASS;
- ETH 业务词全树扫描零命中(仅 Manifest lineage 语境允许词保留)。

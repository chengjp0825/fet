# 变更日志(CHANGELOG)

逐轮变更历史(最新在前)。工程当前行为要点见 `CLAUDE.md`;
本文件只记录"何时、改了什么、为什么"。历史方案草稿实施后并入对应轮次条目,不再单独存档。

> **边界说明**:本文件的"模板演进"条目(自 v2.0 起)属于 **Template Governance**,不属于项目实例 payload
> (见 `CLAUDE.md` §7)。实例化后,项目自身的历史从实例的 `CHANGELOG.md` 起记,不回流本文件。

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
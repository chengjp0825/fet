# V2 Architecture Review(自审计)

> **历史快照**:本文记录 2026-08-24 的 v2.0 重构自审计,不代表后续版本的当前状态或门禁结果。
> 当前事实与规则以根目录 `CLAUDE.md`、`PROJECT.yaml`、`TEMPLATE_MANIFEST.md` 和 `CHANGELOG.md` 为准。

> **Phase 2B 产物** —— v2.0 重构完成后的自审计。
> 本次重构基于 `V1_TEMPLATE_ARCHITECTURE_REVIEW.md`(v1 只读审查)与
> `V2_ARCHITECTURE_MATRIX.md`(迁移映射)执行。三者构成可审计重构链。
> 审计日期:2026-08-24

---

## 0. 结论速览

| 检查项 | 结果 |
|---|---|
| Architecture | **PASS** |
| Naming | **PASS** |
| Directory Semantics | **PASS** |
| SSoT | **PASS** |
| Agent Contract | **PASS** |
| Verification Layout | **PASS** |
| Template Isolation | **PASS** |
| ETH Contamination | **PASS** |

---

## 1. v2 解决的 v1 问题

| v1 问题(见 V1 Review §8) | v2 处置 |
|---|---|
| 项目事实无机器可读 SSoT,`[TBD]` 离散于多文档 | 新建 `PROJECT.yaml`(元数据 / 上下文机器 SSoT,显式空值);CLAUDE.md 不再内嵌事实占位 |
| Agent 契约三驾马车(CLAUDE / AGENTS / OPERATING_RULES) | 收敛为 CLAUDE.md 唯一 SSoT;AGENTS.md 纯指针;OPERATING_RULES 拆分为标准细则(SPLIT) |
| `doc/specs/` 语义超载(spec+历史+模板) | 正式解散:CHANGELOG→根、两模板→`doc/templates/`,目录 REMOVE |
| `xsim_check/` 以单一工具命名验证体系 | 解散,验证体系升格 `verification/` 语义容器;cocotb 脚本按职责归 `tools/cocotb/` |
| `tools/` 被引用但不存在 | 正式建立 `tools/`(README + cocotb 工具) |
| ASCII 铁律 5 处重复 / 环境版本 3 处重复 | 收敛 single SSoT:ASCII→CLAUDE.md;环境快照→TEMPLATE_MANIFEST.md |
| `doc/specs/archive/` 悬空引用 | 全部清除;归档机制改为实例自由度说明,不预设结构 |
| `pitfalls.md` 命名脱轨 | RENAME 为 `PITFALLS.md`(UPPER_SNAKE) |
| 文档无"模板"类别 | 新增 `doc/templates/` 类别,模板与规范 / 指南分离 |

## 2. 命名规范变化

- 文档文件统一 `UPPER_SNAKE_CASE.md`;`PITFALLS.md` 修正了唯一下划线 / 小写脱轨。
- 目录统一 `lowercase_plural`,`doc/templates/`(复数)纠正了模板类目缺失;`verification/` 取代 `xsim_check/`。
- 保留特殊入口:`README.md` / `CHANGELOG.md` / `CLAUDE.md` / `AGENTS.md` / `PROJECT.yaml` / `TEMPLATE_MANIFEST.md`。
- 工具专有名词子目录例外:`tools/cocotb/`(cocotb 为专有名词,保留小写单数)。
- 正式命名规范已写入 `V2_ARCHITECTURE_MATRIX.md` §2(Naming Policy)。

## 3. 目录职责变化

| 目录 | v1 | v2 | 职责 |
|---|---|---|---|
| `doc/architecture/` | 架构/规范 | 保留 | 架构事实与 HDL 契约(稳定基石) |
| `doc/specs/` | 超载 | **REMOVE** | — |
| `doc/standards/` | — | **NEW** | 工程规范(文档生命周期 + 操作标准细则) |
| `doc/guides/` | guides+标准混置 | 收敛 | 指南与排障 |
| `doc/templates/` | — | **NEW** | 可复用文档结构(不含项目事实) |
| `verification/` | —(**xsim_check**) | **NEW 容器** | 验证资产与验证环境 |
| `scripts/` | 模式 | 保留(REWRITE) | 自动化编排入口(Automation Index) |
| `tools/` | 引用不存在 | **NEW** | 开发 / 测试辅助工具 |
| `xsim_check/` | 名实不符 | **REMOVE** | — |

职责边界清晰:资产→verification;编排→scripts;工具→tools;事实→PROJECT.yaml;历史→根 CHANGELOG。

## 4. SSoT(单一真相源)

| 事实 / 规则类别 | 唯一维护位置 |
|---|---|
| 项目元数据 / 工程上下文(机器) | `PROJECT.yaml` |
| Agent 工作规范(binding) | `CLAUDE.md` |
| 仓库导航 | `AGENTS.md` → 仅指向 CLAUDE.md |
| 架构事实 / HDL 规范全文 | `doc/architecture/SPEC.md` |
| 工程规范细则 | `doc/standards/OPERATING_RULES.md`、`DOC_MAINTENANCE.md` |
| 排障字典 | `doc/guides/PITFALLS.md` |
| 复用文档结构 | `doc/templates/REVIEW_TEMPLATE.md`、`PROBLEM_BASELINE_TEMPLATE.md` |
| 项目历史 | 根 `CHANGELOG.md` |
| 验证资产分类 | `verification/README.md` |
| 自动化模式 | `scripts/README.md` |
| 工具 / 环境供给 | `tools/README.md` + `tools/cocotb/` |
| 模板 lineage / 环境版本快照 | `TEMPLATE_MANIFEST.md` |
| 脚本编码规则(ASCII 铁律) | `CLAUDE.md` §编码红线(single SSoT) |

无"双 SSoT"残留:之前 3 处契约、5 处 ASCII、3 处环境版本均收敛为单点。

## 5. Template / Project 边界

- **模板资产**(项目无关):文档体系、标准、指南、模板、编排模式、工具脚本 —— 词汇表与全树映射见 Matrix §1。
- **项目事实**:仅 `PROJECT.yaml`(机器,空值)+ 实例自身源码 / 约束 / 脚本;模板正文零事实。
- **运行产物 / 项目历史**:模板不含;实例历史起于实例的根 CHANGELOG。
- **Governance 档案**(V1_/V2_ 文档、Manifest、CHANGELOG 模板演进条目):明确为**模板治理,非项目 payload**
  (CLAUDE.md §7 与 Manifest "Template Governance" 双声明)。

## 6. Agent 文件职责

- `CLAUDE.md` = **唯一 Agent 工作规范 SSoT**:读取顺序 / 地图 / 项目事实读取方法 / 10 条 binding 铁律 /
  编码红线与门禁 / 类别 SSoT 表 / 命令与验证入口 / Governance 边界 / Workspace 状态。
- `AGENTS.md` = **兼容性指针**,只表达"请先阅读并遵循 CLAUDE.md",无独立规则。
- `doc/standards/OPERATING_RULES.md` = 标准细则(Checklist / 闭环 / 决策记忆),头部声明"binding 见 CLAUDE.md"。

## 7. Verification 结构

- `verification/` 取代 `xsim_check/`,定义"所有仿真 / Lint / Cocotb / 模型 / Stub 与验证门禁资产"语义。
- 分类约定(xsim / verilator / cocotb / models / stubs)以**真实资产存在才创建子目录**为准;当前 document-only。
- 门禁口径(binding):lint 0 error + `ALL PASS`;编排模式在 `scripts/README.md`。
- cocotb 脚本判定为 **Tooling**(环境供给 / 单测调试)→ `tools/cocotb/`,不与验证资产混置。

## 8. 删除 / 合并内容

- **REMOVE**:`doc/specs/`、`xsim_check/` 目录;`doc/specs/archive/` 悬空引用;AGENTS.md 独立规则;
  OPERATING_RULES 中与 CLAUDE 重复的 binding 条款;README / DOC_MAINTENANCE / PITFALLS / scripts 中重复的 ASCII 表述。
- **MERGE(吸收)**:OPERATING_RULES §1/§2/§4 binding 精华 → CLAUDE.md 铁律 + 门禁。
- **MOVE**:CHANGELOG 升根;两模板→templates;DOC_MAINTENANCE→standards;两脚本→tools/cocotb。
- **未创建空结构**:guides 工具篇(VIVADO_TOOLCHAIN / DEBUG_GUIDE)、architecture 系统设计 / 数据契约、
  verification 空子目录均不创建,列作"未来候选"。

## 9. 仍存在的限制

- 无 Vivado `.xpr` / `.xdc` / RTL / IP / TB / 构建脚本实体(模板设计使然,实例须自建)。
- 无 CDC 基线数据(实例首个干净 build 后生成)。
- 环境版本快照(Vivado 2023.2 / Verilator 5.020 / cocotb 1.9.2)为模板开发机事实,新机器使用前须核对本机版本。
- 未设计实例化脚本 / 复制流程自动化(v2 范围外,属下一步考虑)。

## 10. 下一版本候选(v2.x / v3.0)

- **实例化工具**:提供复制 → 裁剪 Template Governance 档案 → 初始化 PROJECT.yaml 的命令行 / 脚本流程。
- **guides 落地**:VIVADO_TOOLCHAIN.md / DEBUG_GUIDE.md(有真实内容后建立)。
- **architecture 扩展**:实例化后按需建立 SYSTEM_DESIGN.md / DATA_CONTRACTS.md。
- **verification 子目录**:实例拥有真实验证资产后按约定落位 xsim / verilator / cocotb / models / stubs。
- **CI 模板**:基于 Automation Index 的持续集成编排示例。
- **PROJECT.yaml 演进**:按实例反馈扩展字段(接口清单、时钟域清单等)——始终保持"元数据 / 上下文",不吞设计参数。

---

## 附录 A:最终目录树(v2.0)

```text
FPGA_ENGINEERING_TEMPLATE/(v2.0)
├── README.md
├── CHANGELOG.md
├── CLAUDE.md
├── AGENTS.md
├── PROJECT.yaml
├── TEMPLATE_MANIFEST.md
├── V1_TEMPLATE_ARCHITECTURE_REVIEW.md   [governance]
├── V2_ARCHITECTURE_MATRIX.md            [governance]
├── doc/
│   ├── README.md
│   ├── architecture/SPEC.md
│   ├── standards/{DOC_MAINTENANCE.md,OPERATING_RULES.md}
│   ├── guides/PITFALLS.md
│   └── templates/{REVIEW_TEMPLATE.md,PROBLEM_BASELINE_TEMPLATE.md}
├── verification/README.md
├── scripts/README.md
└── tools/
    ├── README.md
    └── cocotb/{setup_cocotb.sh,debug_build.sh}
```

## 附录 B:验收问题确认(任务 §十七 Q1–Q12)

| Q | 答案 | 唯一性 |
|---|---|---|
| 全新项目工程事实填哪里 | `PROJECT.yaml` | ✓ |
| Agent 唯一工作规范 | `CLAUDE.md` | ✓ |
| AGENTS.md 做什么 | 兼容性指针指向 CLAUDE.md | ✓ |
| 架构事实 | `doc/architecture/` | ✓ |
| 工程规范 | `doc/standards/` | ✓ |
| 工具与流程指南 | `doc/guides/` | ✓ |
| 可复用文档模板 | `doc/templates/` | ✓ |
| 仿真/Lint/cocotb/模型 | `verification/` | ✓ |
| 自动化脚本 | `scripts/` | ✓ |
| 开发测试辅助工具 | `tools/` | ✓ |
| 项目变更历史 | 根 `CHANGELOG.md` | ✓ |
| 模板来源/版本/边界 | `TEMPLATE_MANIFEST.md` | ✓ |

每类事实 / 规则仅一个维护位置,无多答案。

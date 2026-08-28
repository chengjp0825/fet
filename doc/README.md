# 文档索引(doc/) - FPGA Engineering Workspace v2.0

> 模板版索引。初始化新工程时,按 `TEMPLATE_MANIFEST.md` 推进为工程自己的文档树;
> 工程化后 `CLAUDE.md` 的文档地图需与本表保持一致。

## 文档类别(职责 SSoT,详见 DOC_MAINTENANCE.md)

```text
<root>/
├── CLAUDE.md                # [Agent 运行底座] 唯一 Agent 工作规范(地图/铁律/门禁)
│
└── doc/
    ├── README.md            # [索引] 本文档:导航总表
    ├── architecture/        # 架构事实:稳定基石(极低频变更)
    │   └── SPEC.md          # HDL 编码规范全文(UG901)——实例可补充 SYSTEM_DESIGN / DATA_CONTRACTS
    ├── standards/           # 工程规范:规则 / 元规则(低频变更)
    │   ├── DOC_MAINTENANCE.md    # 文档生命周期 / SSoT / 防腐(元规则)
    │   └── OPERATING_RULES.md    # 工程标准细则(Impact Checklist / 验证闭环)
    ├── guides/              # 指南:操作 / 排障(中频变更)
    │   ├── VIVADO_GUIDE.md  # Vivado 端到端工程流程与准出边界
    │   ├── TCL_COMMANDS.md  # Vivado TCL 命令级速查与安全约定
    │   ├── TESTBENCH_GUIDE.md # Verilog/cocotb TB 编写与门禁指南
    │   ├── COCOTB_GUIDE.md   # cocotb 1.9.2 API/Makefile/协作速查
    │   ├── VERILATOR_GUIDE.md # Verilator 5.020 lint/仿真/性能速查
    │   └── PITFALLS.md      # 排障字典(Negative Memory,四段式)
    └── templates/           # 可复用文档结构(实例按需复制采用,模板本身不含项目事实)
        ├── REVIEW_TEMPLATE.md            # 设计与代码审查模板
        └── PROBLEM_BASELINE_TEMPLATE.md  # 问题基线方法模板
```

> 类别原则:架构事实 → `architecture/`;工程规则 → `standards/`;操作与排障 → `guides/`;
> 可复用文档骨架 → `templates/`。具体工程事实 → 工程自身资产 / `PROJECT.yaml`,**模板不含事实**。

## 文档速查表

| 文档 | 用途 | 状态 |
|---|---|---|
| [architecture/SPEC.md](architecture/SPEC.md) | Vivado 综合 Verilog 编码规范(全文 SSoT) | 常驻 |
| [standards/DOC_MAINTENANCE.md](standards/DOC_MAINTENANCE.md) | 文档分层 / SSoT / 防腐规范 | 常驻 |
| [standards/OPERATING_RULES.md](standards/OPERATING_RULES.md) | 工程标准细则(Agent binding 见 CLAUDE.md) | 常驻 |
| [guides/PITFALLS.md](guides/PITFALLS.md) | 四段式排障字典;含模板通用条目和实例追加区 | 持续沉淀 |
| [guides/VIVADO_GUIDE.md](guides/VIVADO_GUIDE.md) | Vivado Project/Non-Project 流程、报告与准出 | 通用资产 |
| [guides/TCL_COMMANDS.md](guides/TCL_COMMANDS.md) | Vivado TCL 命令分类、安全边界与最小模式 | 通用资产 |
| [guides/TESTBENCH_GUIDE.md](guides/TESTBENCH_GUIDE.md) | Verilog/cocotb TB 结构、检查器、超时与分层 | 通用资产 |
| [guides/COCOTB_GUIDE.md](guides/COCOTB_GUIDE.md) | cocotb 1.9.2 API、Makefile 与并行隔离速查 | 通用资产 |
| [guides/VERILATOR_GUIDE.md](guides/VERILATOR_GUIDE.md) | Verilator 5.020 lint、TB、cocotb 与性能速查 | 通用资产 |
| [templates/REVIEW_TEMPLATE.md](templates/REVIEW_TEMPLATE.md) | 证据化 FPGA / RTL / CDC / 时序 / 验证审查模板 | 通用资产 |
| [templates/PROBLEM_BASELINE_TEMPLATE.md](templates/PROBLEM_BASELINE_TEMPLATE.md) | 含快照身份与证据矩阵的问题基线模板 | 首次冻结基线时采用 |
| [README.md](../README.md) | 根级总览与 SSoT 速查 | 常驻 |
| [CLAUDE.md](../CLAUDE.md) | 唯一 Agent 工作规范 | 常驻 |
| [CONTRIBUTING.md](../CONTRIBUTING.md) | 贡献边界与完整验证入口 | 常驻 |

模板历史审阅与迁移审计统一位于 `governance/`,不属于项目实例工作文档。

## 快速导航

- 改 RTL 前 → `architecture/SPEC.md`
- 文档维护规范 / SSoT → `standards/DOC_MAINTENANCE.md`
- 影响面 Checklist / 验证闭环标准 → `standards/OPERATING_RULES.md`
- 排障 → `guides/PITFALLS.md`
- Vivado 工程流程 → `guides/VIVADO_GUIDE.md`;命令速查 → `guides/TCL_COMMANDS.md`
- Testbench 编写与门禁 → `guides/TESTBENCH_GUIDE.md`
- cocotb / Verilator 具体写法 → `guides/COCOTB_GUIDE.md` / `guides/VERILATOR_GUIDE.md`
- 设计审查 → `templates/REVIEW_TEMPLATE.md`;问题基线 → `templates/PROBLEM_BASELINE_TEMPLATE.md`
- 自动化编排模式 → `scripts/README.md`(根外);验证容器 → `verification/README.md`;工具 → `tools/README.md`

## 未来候选(当前不创建;无真实内容前保持空位)

- `guides/DEBUG_GUIDE.md`(通用调试流程指南)
- `architecture/SYSTEM_DESIGN.md` / `architecture/DATA_CONTRACTS.md`(实例系统设计与接口契约)

> 原则:不为"文档完整"创建空文件;实例确有内容时按命名规范建立。

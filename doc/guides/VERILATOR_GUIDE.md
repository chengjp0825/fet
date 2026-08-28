# Verilator 5.020 高效协作速查

本文给出 Verilog-2001 项目使用 Verilator lint、执行 HDL TB 和驱动 cocotb 的稳定命令。兼容基线为
Verilator 5.020;环境快照唯一维护于 [`TEMPLATE_MANIFEST.md`](../../TEMPLATE_MANIFEST.md)。

官方依据:[Verilator User's Guide](https://verilator.org/guide/latest/)、
[5.020 release history](https://verilator.org/guide/latest/changes.html#verilator-5-020-2024-01-01) 和
[input languages](https://verilator.org/guide/latest/languages.html)。latest 文档可能描述新版本功能,本指南只采用
已在 5.020 本机验证的选项。

## 1. 版本与 RTL lint

```bash
verilator --version
verilator --lint-only --language 1364-2001 -Wall \
  --top-module counter \
  rtl/counter.v
```

多文件项目使用受控 filelist:

```bash
verilator --lint-only --language 1364-2001 -Wall \
  --top-module project_top \
  -f verification/verilator/rtl.f
```

`rtl.f` 每行一个稳定的相对路径或必要选项,由代码评审确认顺序。不要用 `find` / `*.v` 临时拼接生产
源清单,否则文件顺序和纳入范围不可复现。

warning 策略:

- 默认保留 warning fatal 行为;warning 必须修复或给出窄范围、可解释的 waiver。
- 不使用 `-Wno-fatal`、`-Wno-lint` 或 `-Wno-style` 让全局问题静默通过。
- 第三方模型确需 waiver 时,使用独立 control file,不要污染生产 RTL。
- lint 通过必须同时满足退出码 0、0 error 和门禁输出 `GATE: PASS`。

## 2. 编译并运行 Verilog-2001 TB

```bash
verilator --binary --timing --language 1364-2001 -Wall \
  --top-module counter_tb \
  --Mdir /tmp/project-counter-obj \
  rtl/counter.v verification/tb/counter_tb.v

/tmp/project-counter-obj/Vcounter_tb
```

- HDL TB 含 `#delay`、`wait` 或事件控制时使用 `--timing`;不得以 `--no-timing` 忽略验证语义。
- 用 `--top-module` 消除多顶层歧义,用 `--Mdir` 隔离生成物。
- `--binary` 适合自包含 HDL TB,无需维护只负责时钟推进的 C++ wrapper。
- RTL 和 TB 的 `timescale` 应一致;严格 warning 门禁会暴露缺失或不一致。
- 正式运行仍需外层 timeout、当前日志和 PASS/FAIL 扫描,不能只看可执行文件退出码。

## 3. 与 cocotb 配合

cocotb 1.9.2 Makefile 中只传递当前版本已验证的 Verilator 参数:

```make
SIM := verilator
TOPLEVEL_LANG := verilog
COMPILE_ARGS += --language 1364-2001
SIM_BUILD ?= $(CURDIR)/build/default
```

常用运行方式:

```bash
# Fast regression
make -C verification/cocotb SIM=verilator

# One diagnostic run with waveform
make -C verification/cocotb SIM=verilator WAVES=1
```

不要把调试波形、临时 warning suppression 或本机绝对路径固化到共享默认值。需要并行运行时,由上层脚本
为每个 test / seed 分配唯一的 `SIM_BUILD` 和结果文件。

## 4. 性能优化顺序

1. 快速回归默认关闭 waveform、coverage 和 `--stats`。
2. 只编译 manifest 中当前测试需要的 RTL,但不得绕过真实依赖。
3. 保持稳定 `SIM_BUILD` 可利用增量构建;并行任务则必须使用不同目录。
4. 大型设计再评估编译并行度;不在仓库硬编码 CPU 数或共享机器的全核设置。
5. 只有定位问题时开启 trace / coverage;证据生成后恢复轻量默认路径。

Verilator 5.020 已默认启用 output splitting。不要复制针对其他版本的 output-split 调优参数,除非当前项目
有可重复的编译时间和内存数据证明收益。

## 5. 能力边界

- Verilator 适合 RTL lint、高速功能回归和 cocotb 单元 / 子系统测试。
- 加密厂商 IP、完整 Xilinx primitive、SDF、`specify` timing check 和实现后时序不由该快速路径证明。
- 上述硬件保真场景使用 Vivado Simulator 与官方模型,并按 [VIVADO_GUIDE.md](VIVADO_GUIDE.md) 准出。
- Verilator 通过不等于 Vivado 综合、实现、DRC、CDC 或 timing 通过。

## 6. Review checklist

- [ ] 命令在 Verilator 5.020 实测,未引用后续版本专属选项。
- [ ] 显式使用 `--language 1364-2001`、顶层和受控源清单。
- [ ] lint 未用全局 suppression 掩盖 warning。
- [ ] timing TB 使用 `--timing`,输出目录按运行隔离。
- [ ] 默认回归关闭高成本诊断功能。
- [ ] 厂商模型和实现后时序验证由 Vivado 流程覆盖。

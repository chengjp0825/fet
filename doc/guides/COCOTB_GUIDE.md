# cocotb 1.9.2 高效协作速查

本文给出本模板验证环境中可直接复用的 cocotb 写法。兼容基线是 `cocotb==1.9.2`,版本 pin 的
唯一来源为 [`tools/cocotb/requirements.txt`](../../tools/cocotb/requirements.txt)。TB 设计原则和
联合门禁见 [TESTBENCH_GUIDE.md](TESTBENCH_GUIDE.md)。

官方依据:[cocotb 1.9.2 documentation](https://docs.cocotb.org/en/v1.9.2/)、
[build options](https://docs.cocotb.org/en/v1.9.2/building.html) 和
[release notes](https://docs.cocotb.org/en/v1.9.2/release_notes.html)。

## 1. 最小测试结构

```python
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge


@cocotb.test(timeout_time=100, timeout_unit="us")
async def counter_increments(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())

    dut.enable.value = 0
    dut.rst_n.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1

    dut.enable.value = 1
    for expected in range(1, 4):
        await RisingEdge(dut.clk)
        await ReadOnly()
        actual = int(dut.count.value)
        assert actual == expected, (
            f"count mismatch: expected={expected} actual={actual}"
        )

    dut._log.info("ALL PASS")
```

协作约定:

- 测试函数只负责一个可命名行为;名称说明条件和期望结果。
- 所有 DUT 输入在时间 0 赋确定值;激励尽量在非采样边沿改变。
- 时钟使用 `cocotb.start_soon()`,并保留返回的 Task 仅当需要取消或等待它。
- 在时钟边沿后用 `ReadOnly()` 读取稳定结果,不要用任意 `Timer` 猜测 delta-cycle。
- 使用 `assert ... , context` 产生可定位失败;使用 `dut._log` / `logging`,不用 `print()`。
- `ALL PASS` 只由完整 testcase 的最终成功路径输出。

## 2. 可复用 helper

```python
from cocotb.triggers import FallingEdge, RisingEdge, with_timeout


async def reset_active_low(dut, cycles=2):
    dut.rst_n.value = 0
    for _ in range(cycles):
        await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1


async def wait_ready(dut, timeout_us=10):
    await with_timeout(RisingEdge(dut.ready), timeout_us, "us")
```

Helper 应只表达协议动作,不隐藏 testcase 的期望值。整个测试用装饰器 timeout 防死锁,局部握手用
`with_timeout()` 给出更准确的失败位置。

## 3. Makefile 最小契约

```make
TOPLEVEL_LANG := verilog
SIM ?= verilator

VERILOG_SOURCES := $(CURDIR)/../../rtl/counter.v
TOPLEVEL := counter
MODULE := test_counter

COMPILE_ARGS += --language 1364-2001
SIM_BUILD ?= $(CURDIR)/build/default
COCOTB_RESULTS_FILE ?= $(SIM_BUILD)/results.xml

include $(shell cocotb-config --makefiles)/Makefile.sim
```

运行时覆盖路径,不要改共享 Makefile:

```bash
make -C verification/cocotb \
  SIM_BUILD=/tmp/project-counter-build \
  COCOTB_RESULTS_FILE=/tmp/project-counter-results.xml
```

团队规则:

- `VERILOG_SOURCES` 顺序显式且可审查,不用递归 glob。
- 每个 testcase / seed 使用独立 `SIM_BUILD`、JUnit 和日志,禁止并行任务共享输出目录。
- Verilator 专用编译参数放 `COMPILE_ARGS`;不要滥用会同时传给编译和运行阶段的 `EXTRA_ARGS`。
- 正式入口由脚本提供外层 `timeout`,并联合检查退出码、JUnit、失败标记和 `ALL PASS`。
- 调试波形用 `WAVES=1`,默认回归关闭波形以减少 I/O 和存储。

## 4. 1.9.2 兼容边界

| 用途 | 本模板 1.9.2 | cocotb 2.x 文档常见名称 |
|---|---|---|
| HDL 顶层 | `TOPLEVEL` | `COCOTB_TOPLEVEL` |
| Python test module | `MODULE` | `COCOTB_TEST_MODULES` |
| 时间参数 | `units="ns"` | 新接口常见 `unit="ns"` |

禁止在未升级依赖、fixture 和完整门禁前混用 2.x 名称。升级时必须同时更新 requirements、Makefile、Python
API、环境快照和正反例,不得只修改版本号。

## 5. Review checklist

- [ ] Python API 与 Makefile 变量属于 cocotb 1.9.2。
- [ ] test 名称、输入初始化、复位和采样点明确。
- [ ] 每个等待均有 testcase 或局部 timeout 覆盖。
- [ ] assertion 包含 expected、actual 和必要上下文。
- [ ] 并行测试的 build、日志、JUnit 和 waveform 完全隔离。
- [ ] 正例通过且受控负例被 JUnit / 日志门禁拒绝。

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge


@cocotb.test(timeout_time=100, timeout_unit="us")
async def counter_increments_when_enabled(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())

    dut.enable.value = 0
    dut.rst_n.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1

    await RisingEdge(dut.clk)
    await ReadOnly()
    actual = int(dut.count.value)
    assert actual == 0, f"disabled count mismatch: expected=0 actual={actual}"

    await FallingEdge(dut.clk)
    dut.enable.value = 1
    for expected in range(1, 4):
        await RisingEdge(dut.clk)
        await ReadOnly()
        actual = int(dut.count.value)
        assert actual == expected, (
            f"enabled count mismatch: expected={expected} actual={actual}"
        )

    dut._log.info("ALL PASS")

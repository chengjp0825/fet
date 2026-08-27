import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge


@cocotb.test()
async def counter_increments_when_enabled(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())

    dut.enable.value = 0
    dut.rst_n.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.rst_n.value = 1

    await RisingEdge(dut.clk)
    await ReadOnly()
    assert int(dut.count.value) == 0

    await FallingEdge(dut.clk)
    dut.enable.value = 1
    for expected in range(1, 4):
        await RisingEdge(dut.clk)
        await ReadOnly()
        assert int(dut.count.value) == expected

    dut._log.info("ALL PASS")

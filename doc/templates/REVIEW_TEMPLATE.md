# FPGA Design Review Extension


## Hardware Context

分析：

- FPGA型号
- Device family
- Clock source
- IO interface
- External devices


# RTL Review


检查：

## Module Structure

- hierarchy
- module coupling
- reusable design


## FSM

检查：

- state completeness
- illegal state handling
- state transition


## Datapath

检查：

- bit width
- overflow
- latency
- pipeline


## Parameterization

检查：

- configurable parameters
- magic numbers
- scalability


---

# Clock Domain Review


检查：

- clock source
- PLL/MMCM
- clock domain数量
- CDC路径


关注：

- synchronizer
- handshake
- FIFO


---

# Reset Review


检查：

- reset type
- reset synchronization
- reset release


---

# Timing Review


检查：

- critical path
- high fanout
- enable timing
- IO timing


---

# Verification Review


检查：

- testbench
- stimulus
- assertions
- corner cases


---

# Implementation Risk


检查：

- LUT
- FF
- BRAM
- DSP
- BUFG
- GTX/MGT


---

输出：

- FPGA Architecture Review

- RTL Review

- Clock/Reset Review

- Timing Risk

- Verification Review

- Implementation Risk
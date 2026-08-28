# FPGA 设计与代码审查模板

> 用途:为 FPGA 项目提供可复制的只读审查结构。本模板不包含任何项目事实。
> 使用时复制为项目审查文件,所有结论必须附文件行号、报告、日志、波形或板级观测证据。
> 缺少确定性证据的判断必须标记为 `Hypothesis`,不得写成 `Conclusion`。

## 0. 审查元数据

| 字段 | 内容 |
|---|---|
| Project | `<PROJECT.yaml project.name>` |
| Review date | `<YYYY-MM-DD>` |
| Reviewer | `<name / agent>` |
| Git commit | `<commit>` |
| Branch | `<branch>` |
| Vivado | `<PROJECT.yaml toolchain.vivado>` |
| Simulator | `<PROJECT.yaml toolchain.simulator>` |
| RTL language | `Verilog / IEEE 1364-2001` |
| Review type | `<architecture / RTL / CDC / timing / verification / release>` |

## 1. 范围与排除项

### 审查范围

- `<directories / modules / constraints / scripts>`

### 明确排除

- `<out-of-scope assets and reason>`

### 可用证据

- `<source snapshot / lint report / simulation log / waveform / timing report / CDC report / ILA capture>`

### 证据限制

- `<missing evidence and resulting confidence limits>`

## 2. 项目上下文

仅引用 `PROJECT.yaml` 或实际工程资产,不得在本文维护第二份项目事实。

- FPGA 器件与板卡:
- 顶层模块:
- 主时钟与时钟域:
- 外部接口与器件:
- 复位策略:
- 验证策略:

## 3. Verilog-2001 合规性

- [ ] 工程 RTL 使用 `.v`,未混入 `.sv`。
- [ ] 编译 / lint 显式选择 IEEE 1364-2001。
- [ ] 未使用 SystemVerilog 专属语法。
- [ ] 端口明确使用 `wire` / `reg`,不存在方向或位宽歧义。
- [ ] 时序逻辑使用非阻塞赋值;组合逻辑使用阻塞赋值。
- [ ] 不存在隐式网络、隐式截断、无意符号扩展或零宽度表达式。
- [ ] 不存在不可综合延迟、仿真专属系统任务进入生产 RTL。

## 4. 模块与接口审查

- [ ] 顶层保持纯集成职责,业务逻辑位于可验证子模块。
- [ ] 模块边界、端口方向和位宽契约明确。
- [ ] Ready / Valid 或请求 / 应答协议无组合环路。
- [ ] 参数有合法范围,不存在无说明 magic number。
- [ ] 模块例化命名、复位命名和寄存器命名符合 `SPEC.md`。
- [ ] 修改接口后已同步顶层、TB、stub、XDC 和脚本源文件清单。

## 5. FSM 与数据通路审查

- [ ] FSM 复位状态、合法转移和非法状态回退明确。
- [ ] `case` 常量具有明确位宽;组合 FSM 对所有输出提供默认赋值。
- [ ] 计数器、长度、地址、移位和算术表达式位宽充分。
- [ ] 有符号与无符号运算经过显式检查。
- [ ] 溢出、下溢、饱和、截断、舍入和回绕行为符合设计意图。
- [ ] 流水线延迟与控制信号对齐。
- [ ] FIFO 满空、同时读写和复位打断行为有确定性定义。

## 6. 时钟、复位与 CDC 审查

### 时钟

- [ ] 所有时钟来源、频率、相位关系和生成关系可追溯到 XDC / IP 配置。
- [ ] 无 RTL 组合逻辑生成时钟;时钟门控使用合法厂商资源或时钟使能。
- [ ] PLL / MMCM / BUFG 使用方式与约束一致。

### 复位

- [ ] 复位极性和同步 / 异步策略明确。
- [ ] 异步复位释放在各时钟域内同步。
- [ ] 复位扇出、恢复 / 去除时间和跨域释放风险已检查。
- [ ] 复位过程中不会产生非法事务或孤儿数据。

### CDC

- [ ] 单 bit 电平使用正确的同步器并标注 `ASYNC_REG`。
- [ ] 脉冲跨域采用脉冲展宽、toggle 或握手,不会漏脉冲。
- [ ] 多 bit 数据采用握手、Gray 编码或异步 FIFO,不存在逐 bit 同步。
- [ ] 异步 FIFO 指针、复位和满空逻辑经过验证。
- [ ] CDC 报告与入库基线比较,所有新增路径均有审查结论。

## 7. 约束、时序与实现风险

- [ ] 所有主时钟和生成时钟均有约束。
- [ ] 输入 / 输出延迟与板级接口时序一致。
- [ ] false path、multicycle path 和 clock group 例外均有设计依据。
- [ ] 不存在未约束路径或被误覆盖的约束。
- [ ] setup、hold、pulse width 和 recovery / removal 均满足。
- [ ] 高扇出、长组合路径、跨 SLR / 区域路径和拥塞风险已检查。
- [ ] LUT、FF、BRAM、DSP、BUFG、PLL/MMCM、GTX/MGT 等资源使用合理。
- [ ] DRC Critical 和 Critical Warning 均已处理或阻断发布。

## 8. 验证覆盖

- [ ] lint 进程退出码为 0、0 error 且存在 `GATE: PASS`。
- [ ] 回归为本轮新运行,退出码为 0、存在最终 `ALL PASS`,且无失败标记。
- [ ] JUnit 不含 `failure` / `error`。
- [ ] 覆盖正常路径、边界、背靠背、溢出 / 下溢、复位打断。
- [ ] 覆盖参数边界和功能开关组合。
- [ ] 顶层硬件保真仿真使用官方原语 / IP 行为模型。
- [ ] assertion、scoreboard、参考模型和波形证据与测试目标匹配。
- [ ] 仿真模型与真实 IP 的已知差异均已记录。

## 9. Findings

严重度定义:

- `P0`:可能造成硬件损坏、安全事故或完全不可发布。
- `P1`:可导致功能错误、假通过、CDC / 时序失效或主要回归。
- `P2`:特定条件下产生错误,或显著降低可维护性与可验证性。
- `P3`:低风险一致性、可读性或文档问题。

| ID | Severity | Evidence | Finding | Impact | Recommendation | Status |
|---|---|---|---|---|---|---|
| `<ID>` | `<P0-P3>` | `<file:line / report / waveform>` | `<observed defect>` | `<consequence>` | `<bounded repair>` | `<Open / Fixed / Accepted>` |

## 10. Hypotheses 与必需实验

| ID | Hypothesis | Supporting evidence | Missing evidence | Required experiment | Expected discriminator |
|---|---|---|---|---|---|
| `<H-ID>` | `<unproven statement>` | `<evidence>` | `<gap>` | `<command / bench test>` | `<result that proves or disproves>` |

## 11. 已证伪假设

已证伪内容保留记录,不得静默删除。

| ID | Original hypothesis | Disproving evidence | Date | Consequence |
|---|---|---|---|---|

## 12. 最终结论

### 已确认结论

- `<Conclusion + evidence boundary>`

### 遗留风险

- `<risk / owner / mitigation / deadline>`

### 发布判定

选择一项:

- [ ] `PASS`:所有 binding 门禁通过,无未处置 P0/P1。
- [ ] `CONDITIONAL PASS`:门禁通过,存在已接受且有边界的风险。
- [ ] `FAIL`:存在门禁失败、P0/P1 或证据不足以支持发布。
- [ ] `NOT REVIEWED`:审查范围或证据不足,不能作发布判定。

判定依据:

- `<commands, reports, logs and approved risk acceptance>`

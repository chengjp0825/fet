# Testbench 编写指南

本文说明如何为 Verilog / IEEE 1364-2001 RTL 编写可重复、可判门的 testbench。RTL 与 Verilog TB
均使用 `.v`;复杂控制、数据模型和参数化回归可使用 Python/cocotb。

编码规则见 [SPEC.md](../architecture/SPEC.md),门禁编排见
[scripts/README.md](../../scripts/README.md),已验证的工具陷阱见 [PITFALLS.md](PITFALLS.md)。
具体 API 和命令速查见 [COCOTB_GUIDE.md](COCOTB_GUIDE.md) 与
[VERILATOR_GUIDE.md](VERILATOR_GUIDE.md)。

本文以工具官方资料为依据:

- AMD [UG900: Using Test Benches and Stimulus Files](https://docs.amd.com/r/2021.1-English/ug900-vivado-logic-simulation/Using-Test-Benches-and-Stimulus-Files);
- cocotb [Writing Testbenches](https://docs.cocotb.org/en/stable/writing_testbenches.html) 与
  [Library Reference](https://docs.cocotb.org/en/stable/library_reference.html);
- Verilator [Input Languages](https://verilator.org/guide/latest/languages.html)。

网页和官方视频用于理解工作流,具体命令仍须在本仓库支持的工具版本上实测。社交媒体或第三方视频不作为
语言语义、工具选项或门禁规则的 SSoT。

## 1. 目标

合格的 TB 必须:

- 明确 DUT、时钟、复位和接口契约;
- 产生确定性激励和期望值;
- 自动比较结果,不依赖人工看波形;
- 设置有界超时;
- 成功时仅输出最终 `ALL PASS`;
- 失败时输出可定位的上下文并返回失败证据;
- 每轮隔离日志、波形、构建目录和 JUnit;
- 提供至少一个能证明门禁会拒绝错误实现的负向用例。

波形用于诊断,不是通过依据。

## 2. 推荐资产结构

实例存在真实验证资产后再创建相应目录:

```text
verification/
├── tb/                 # Verilog-2001 testbench (*.v)
├── cocotb/             # Python tests and simulator configuration
├── models/             # Reference or behavioral models
├── stubs/              # Primitive and IP stubs
└── vectors/            # Reviewed deterministic input data
```

不要把生产 RTL 复制到验证目录。DUT 源文件清单必须来自工程脚本或受控 manifest。

## 3. Verilog-2001 TB 骨架

本仓库的 HDL 契约是 Verilog / IEEE 1364-2001。Vivado
[`create_testbench`](https://docs.amd.com/r/en-US/ug900-vivado-logic-simulation/create_testbench) 生成的是
SystemVerilog testbench,因此不得把其输出直接纳入本仓库;应手写或转换为经过 lint 的 `.v` 文件。TB 本身无需综合,
可以使用 `initial`、延迟、事件控制和系统任务等 Verilog-2001 仿真结构,但不得因此引入 SystemVerilog
语法。

```verilog
`timescale 1ns/1ps

module counter_tb;

    reg clk;
    reg rst_n;
    wire [3:0] count;

    integer error_count;
    integer cycle_count;

    counter dut (
        .clk   (clk),
        .rst_n (rst_n),
        .count (count)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n = 1'b0;
        error_count = 0;
        cycle_count = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        repeat (4) begin
            @(posedge clk);
            #1;
            cycle_count = cycle_count + 1;
            if (count !== cycle_count[3:0]) begin
                $display("FAIL: cycle=%0d expected=%0d actual=%0d",
                         cycle_count, cycle_count[3:0], count);
                error_count = error_count + 1;
            end
        end

        if (error_count != 0) begin
            $display("FAIL: errors=%0d", error_count);
            $finish;
        end else begin
            $display("ALL PASS");
            $finish;
        end
    end

    initial begin
        #1000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
```

该骨架只演示结构。端口、复位语义、延迟和期望模型必须来自实际 DUT 契约。

## 4. 时钟与复位

- 每个 TB 时钟只由一个进程驱动。
- 时钟周期用 `timescale` 和明确延迟定义,不要依赖模拟器默认单位。
- 同一仿真源集合的时间单位必须一致;严格 warning 门禁下,有模块缺少 `timescale` 也可能使编译失败。
- 复位初值必须确定,并保持满足 DUT 要求的周期数。
- 释放异步复位时应避开采样边沿或按设计契约同步释放。
- 多时钟 TB 分别生成各时钟,并用真实频率关系或明确的受控比例。
- 不使用 `force` 掩盖复位、CDC 或初始化缺陷。

必须区分两类启动语义:

- RTL 行为仿真按 DUT 的真实复位契约施加和释放复位,不要无依据固定等待 100 ns;
- Vivado 综合网表 / 实现后时序仿真存在自动 GSR,AMD UG900 指出其在最初 100 ns 保持寄存器复位。
  这类仿真应先启动时钟,再在 GSR 释放后施加有效激励。

GSR 规则不能从网表仿真机械复制到所有 RTL 单元测试。

## 5. 激励与采样

- 在 DUT 采样边沿前稳定输入;在信号完成更新后比较输出。
- 同步逻辑通常在 `@(posedge clk)` 后增加小的采样延迟,避免同一时间槽竞争。
- 使用 `===` / `!==` 检查包含 X/Z 的结果;不要让未知值被二态比较掩盖。
- 激励按 reset、nominal、boundary、backpressure、error recovery 分组。
- 随机激励必须记录 seed;发布门禁还应保留确定性回归集合。
- 不用大段固定延迟代替协议握手或事件同步。

## 6. 期望模型与检查器

简单状态可由 TB 中独立变量维护;复杂算法应使用与 RTL 实现方式不同的参考模型。检查器至少输出:

- testcase 或 transaction 标识;
- 仿真时间和周期;
- 输入上下文;
- expected 与 actual;
- 累计错误数。

避免逐字复制 RTL 算法,否则相同错误可能同时存在于 DUT 和模型中。

## 7. PASS、FAIL 与超时

正式回归不能只依赖 `$finish` 或模拟器退出码。通过条件必须联合满足:

1. 模拟器进程退出码为 0;
2. 本轮日志存在最终 `ALL PASS`;
3. 本轮日志不含 `CLAUDE.md` §4 定义的失败标记;
4. 若使用 cocotb,本轮 JUnit 不含 `<failure` 或 `<error`;
5. 未触发外层进程 timeout。

TB 内部超时用于产生可读诊断;外层脚本 timeout 用于终止无法继续执行的模拟器。两者都需要。

示例中的失败路径使用 Verilog-2001 `$finish`,其进程退出码可能仍为 0;因此失败标记扫描不是退出码检查的
替代品,而是必须同时满足的独立证据。

## 8. cocotb 适用边界

优先使用 cocotb 的场景:

- 协议 transaction、复杂数据结构或参考算法;
- 参数化、多 seed 或多 fixture 回归;
- 需要 Python 库生成向量或解析结果;
- 需要统一 JUnit 输出。

仍应使用 Verilog TB 或 HDL assertion/checker 的场景:

- 与仿真时间槽、门级时序或厂商原语紧密相关;
- 必须与 XSim 等硬件保真模型共同运行;
- 检查逻辑需要贴近时钟和信号语义。

cocotb 测试应显式启动时钟、施加复位、等待稳定点、比较期望值并设置 timeout。官方语义是:测试协程
无异常结束即通过,`assert` 失败或其他未预期异常即失败。使用 `cocotb.log` 或 Python `logging`,不要使用
可能被缓冲而乱序的 `print()`。推荐为每个测试提供死锁上限:

```python
import cocotb

@cocotb.test(timeout_time=100, timeout_unit="us")
async def test_counter(dut):
    # Drive, synchronize, and assert here.
    cocotb.log.info("counter test started")
```

装饰器 timeout 约束整个 testcase;单个可能阻塞的操作使用 `cocotb.triggers.with_timeout()`。模板当前固定的
cocotb 1.9.x 支持这两个接口。即使 cocotb 已判定测试通过,模板门禁仍联合检查本轮退出码、JUnit、日志
失败标记和最终 `ALL PASS`,避免包装脚本或结果采集错误造成误报。

## 9. 模拟器边界

- Verilator 执行含 `#delay`、`wait` 或非顶层事件控制的 HDL TB 时必须显式使用 `--timing`。不得用
  `--no-timing` 静默忽略 TB 时序语义。
- 以 `--language 1364-2001` lint / 编译 Verilog 文件,让误用 SystemVerilog 尽早失败。
- Verilator 适合快速 RTL lint 和回归,但不能读取加密厂商模型,且忽略 `specify` timing check;涉及 Xilinx
  原语、IP、SDF 或实现后时序时使用 Vivado Simulator 与官方模型。
- cocotb 通过 VPI 驱动 Verilator 时,输入更新需经过求值阶段才传播。激励应在采样边沿前设置,不要依赖
  同一 delta-cycle 内“写入后立即生效”的假设。

## 10. 测试分层

| 层级 | 目标 | 典型依赖 | 运行频率 |
|---|---|---|---|
| 单元 | 单模块边界、状态与异常 | RTL + 轻量模型 | 每次修改 |
| 子系统 | 模块连接、流控、CDC 接口 | 多模块 + stub/model | 高频回归 |
| 顶层 | 时钟/复位、原语、IP 与约束相关行为 | 官方模型/XSim | 发布前 |
| 板级 | 真实 IO、时序与外设交互 | bitstream + 硬件证据 | 里程碑 |

低层测试通过不能替代高层验证;高层测试也不能替代单元级故障定位。

## 11. 负向验证

每个门禁至少证明一次它能拒绝错误结果。可控负例包括:

- 故意错误的期望值;
- 受控错误 RTL fixture;
- 缺少 `ALL PASS`;
- 日志包含真实 `FAIL` 或 `TIMEOUT`;
- JUnit 包含 failure/error;
- 模拟器超时或编译失败。

负例必须与生产 RTL 隔离,并在名称和文档中明确标为 fixture。模板示例见 `template_tests/cocotb/`。

## 12. Review checklist

- [ ] TB 和 DUT 语言、顶层及源清单明确。
- [ ] `.v` 文件通过 IEEE 1364-2001 模式检查,未混入 SystemVerilog。
- [ ] 时钟、复位和采样时序符合接口契约。
- [ ] 激励覆盖正常、边界和恢复路径。
- [ ] 期望模型独立于 RTL 实现细节。
- [ ] X/Z 未被普通相等比较掩盖。
- [ ] 内外两层 timeout 均存在。
- [ ] 日志只在真正成功时输出最终 `ALL PASS`。
- [ ] JUnit、失败标记和退出码由上层联合判定。
- [ ] 构建和结果目录按测试隔离。
- [ ] 正例通过,受控负例被拒绝。
- [ ] 波形、日志和结果来自当前 commit 与本轮运行。
- [ ] 网表 / 实现后仿真单独处理 GSR、厂商模型与 timing 语义。

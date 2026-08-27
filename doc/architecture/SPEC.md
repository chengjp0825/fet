这是一份专门为 Claude Code 等 AI 编码代理（Agent）设计的 **AMD Vivado 综合（Synthesis）Verilog 编码规范说明书 (Spec)**。此规范基于 Vivado Design Suite User Guide: Synthesis (UG901) 提取，旨在指导 Agent 生成符合 Vivado 综合器要求、高效且可综合的 Verilog 代码。

## 语言契约（binding）

- 本模板默认 RTL 语言为 **Verilog**，标准为 **IEEE 1364-2001**，源码扩展名为 `.v`。
- 模板及其项目实例不得引入 `.sv` 文件或依赖 SystemVerilog 语法。
- 禁止使用 `logic`、`always_ff`、`always_comb`、`typedef`、`enum`、`interface`、
  `package`、SVA 等 SystemVerilog 专属结构。
- 时序过程使用 `always @(posedge clk ...)` 与非阻塞赋值；组合过程使用 `always @(*)` 与阻塞赋值。
- 工具调用必须显式选择 Verilog-2001（例如 Verilator 使用 `--language 1364-2001`），不得只依赖文件扩展名猜测语言。

### 文件与模块

- 生产 RTL 使用 `.v`;一个文件原则上只承载一个主要 module,文件名与主要 module 名一致。
- 采用 Verilog-2001 ANSI 端口声明;输入与纯连线输出使用 `wire`,在过程块赋值的输出使用 `reg`。
- 建议文件入口使用 `` `default_nettype none`` 阻断拼写错误产生的隐式网络,文件末尾恢复
  `` `default_nettype wire`` 以免污染第三方源码。
- 禁止同名 module、悬空必要输入、未说明的未连接输出和同一 net / reg 的多驱动。

### 时序逻辑

- 同一寄存器只能由一个时序 `always` 块驱动,并统一使用非阻塞赋值 `<=`。
- 低有效复位统一使用 `_n` 后缀。采用异步复位时必须保证各时钟域内同步释放。
- 不使用数据逻辑生成或门控时钟;优先使用 clock enable。必须门控时钟时使用器件专用资源并补齐约束。
- 复位值、保持条件和使能优先级必须明确;不得依赖仿真初值替代协议要求的运行时复位。

### 组合逻辑

- 组合过程使用 `always @(*)` 和阻塞赋值 `=`;所有输出与中间变量在所有路径均须赋值。
- 在分支前给出安全默认值,并为 `case` 提供覆盖非法输入的 `default`,避免推断 latch。
- 禁止组合反馈;Ready / Valid 等握手路径不得形成跨模块组合环路。
- `casex` 会把未知值视为 don't-care,生产 RTL 禁止使用;`casez` 仅在掩码语义明确且经过验证时使用。

### 位宽、常量与算术

- 常量必须按意图显式给出位宽和进制;禁止用无位宽常量参与位宽敏感的比较、拼接或算术。
- 端口连接、赋值、加减乘除、移位和比较必须检查截断、扩展与结果宽度。
- 有符号与无符号数据不得隐式混算;需要符号运算时显式声明 `signed` 并统一操作数语义。
- 参数必须具有合法范围;参数表达式不得产生负宽度、零宽度、负移位或越界选择。
- 计数器终值、FIFO 深度和地址宽度必须从同一 Parameter / 常量函数推导,不得维护重复 magic number。

### FSM

- Verilog-2001 FSM 使用 `localparam` 定义有明确位宽的状态编码,不使用 SystemVerilog `enum`。
- 状态寄存器、下一状态组合逻辑和输出逻辑的职责必须明确;非法状态必须回到已定义安全状态。
- 状态寄存器只在单一时钟域更新;跨域事件先完成 CDC 处理再参与状态转移。

### CDC 与异步接口

- 单 bit 稳态电平可使用 2-FF 或更多级同步器;同步寄存器按器件要求标注 `ASYNC_REG`。
- 窄脉冲不得直接送入 2-FF 同步器;使用脉冲展宽、toggle 或请求 / 应答握手。
- 多 bit 数据不得逐 bit 独立同步;使用数据保持 + 握手、Gray 编码计数器或异步 FIFO。
- 异步 FIFO 必须验证 Gray 指针、满空判定、两侧复位和复位时正在传输的行为。
- CDC 结构不能替代 XDC;所有时钟关系、异步组和经过审查的例外必须与实际结构一致。

### 厂商原语与仿真模型

- IBUFDS、BUFG、IDDR、ODDR、PLL/MMCM 等 AMD/Xilinx 原语允许在器件相关封装层例化,
  但端口、参数、仿真模型和约束必须可追溯到目标器件文档。
- 模块级通用逻辑避免直接依赖厂商原语;通过薄封装隔离器件相关实现。
- lint 空壳 stub 只证明端口可解析,不能证明原语或 IP 的真实行为;顶层验证必须使用官方行为模型。

## 速查表（写代码前过一遍）

| 类别 | ✅ 必须 | ❌ 禁止 | 说明 |
|---|---|---|---|
| 赋值 | 同一信号统一用阻塞或非阻塞 | 同一信号混用 `=` / `<=` | 混用综合不报错但仿真错 |
| case 整数 | 显式位宽,如 `3'd4` | 裸写 `4` | 未指定位宽结果不可预测 |
| 延迟/时序 | — | `#` 延迟 | 综合忽略 |
| 初始化 | 声明时赋初值(`reg x = 1'b0`) | 依赖 `initial` 复位 | `initial` 仅限变量初始化/`$readmem*` |
| 开关级原语 | — | `pulldown`/`pullup`/`tran`/`cmos` 等 | 不适用于 FPGA 可综合 RTL;厂商原语见上文 |
| 系统任务 | — | `$fclose`/`$fgets`/`$random`/`$time` 等 | `$display`/`$monitor` 有限支持(忽略) |
| 过程赋值 | — | `assign`/`deassign`、`forever`、`release` | 不可综合 |
| 参数化 | `generate-for`、常量函数(`function`) | — | 可扩展/可复用;常量编译期计算 |
| 数组 | 二维以内 | 多维数组传系统任务/函数 | — |

## Vivado 综合 Verilog 编码规范 (Agent 参考指南)

### 1. 核心综合规则与限制 (Core Synthesis Rules & Restrictions)

在生成 Verilog 代码时，必须严格遵守以下 Vivado 综合器的行为准则：

- **标准支持**：Vivado 综合支持 IEEE 1364 标准的 Verilog（包括 Verilog-2001 特性）。  

- **大小写敏感**：不要仅仅依靠大小写来区分对象名称（例如模块、实例和信号），这会在混合语言项目中导致问题 。  

- **阻塞与非阻塞赋值**：**绝对禁止**对同一信号的不同位混合使用阻塞（`=`）和非阻塞（`<=`）赋值 。虽然综合可能不会报错，但这会导致仿真错误 。  

- **Case 语句中的整数处理**：在 `case` 语句中，必须为整数指定明确的位宽。使用未指定位宽的整数（例如直接使用 `4` 而不是 `3'd4`）会导致不可预测的逻辑结果 。  

- **延迟与初始块**：用于时间控制的 `#`（延迟）在综合时会被忽略 。`initial` 块在某些情况（如变量声明时的初始化、结合 `$readmemb`）受支持，但综合主要关注 `always` 块 。  

- **多维数组**：最多支持二维的多维数组类型 。注意，多维数组不能传递给系统任务或常规任务/函数 。  

### 2. 不支持与被忽略的结构 (Unsupported / Ignored Constructs)

Agent 在编写可综合代码时，**不得使用**以下特性：

- **开关级原语 (Switch-Level Primitives)**：生产 RTL 不使用 `pulldown`, `pullup`, `tran`,
  `tranif0`, `tranif1`, `cmos` 等开关级原语。此限制不包含有明确器件文档和仿真模型的 AMD/Xilinx 原语。

- **系统任务 (System Tasks)**：不支持 `$fclose`, `$fgets`, `$random`, `$time` 等任务 。忽略 `$display`, `$monitor`（有限支持/忽略）。  

- **Procedural Assignments**：不支持 `release`, `forever` 语句 。不支持综合 `assign` 和 `deassign` 语句 。  

### 3. 优秀代码范例与最佳实践 (Recommended Patterns & Examples)

综合器对某些编码风格具有更好的优化。以下是推荐的结构及其优点：

#### 3.1 使用 `generate-for` 构建可扩展/参数化结构

**优点**：允许创建参数化、可重用且易于维护的代码 。`generate` 语句可以在阐述（elaboration）期间解析，并有条件地实例化设计中的重复结构 。  

**参考代码示例**（带参数的移位寄存器）：

```Verilog
module parameter_generate_for_1 (clk, si, so);
    parameter SIZE = 8;
    input clk;
    input si;
    output so;
    reg [0:SIZE-1] s;

    assign so = s[SIZE-1];

    always @ (posedge clk)
        s[0] <= si;

    genvar i;
    generate
        for (i = 1; i < SIZE; i = i+1)
        begin : shreg
            always @ (posedge clk)
            begin
                s[i] <= s[i-1];
            end
        end
    endgenerate
endmodule
```


#### 3.2 使用常量函数 (Constant Functions) 进行编译时计算

**优点**：Vivado 综合支持通过函数调用来计算常量值 。这使得代码能够根据输入参数动态计算自身内部维度（如地址位宽与深度的关系），极大地增强了代码的灵活性和模块化。  

**参考代码示例**（根据地址宽度计算 RAM 大小）：

```Verilog
module functions_constant (clk, we, a, di, do);
    parameter ADDRWIDTH = 8;
    parameter DATAWIDTH = 4;
    input clk;
    input we;
    input [ADDRWIDTH-1:0] a;
    input [DATAWIDTH-1:0] di;
    output [DATAWIDTH-1:0] do;

    function integer getSize;
        input addrwidth;
        begin
            getSize = 2 ** addrwidth;
        end
    endfunction

    reg [DATAWIDTH-1:0] ram [getSize(ADDRWIDTH)-1:0];

    always @(posedge clk) begin
        if (we)
            ram[a] <= di;
    end

    assign do = ram[a];
endmodule
```

### 4. 存储器与寄存器初始化

- 在声明寄存器时可以直接赋予初始值（如 `reg arb_onebit = 1'b0;`），Vivado 会将该值作为全局复位或上电时的寄存器输出值 。  
- 使用 `$readmemb`（二进制）和 `$readmemh`（十六进制）系统任务来初始化块级内存 (Block RAMs) 。例如：`$readmemb("rams_20c.data", ram, 0, 7);` 。  

**Agent 指令总结**：

作为 Agent，在编写底层驱动、接口控制或数据通路时，应优先采用**模块化**和**参数化 (Parameters/Gen-For)** 的设计思维。切勿引入未指定位宽的常数进行条件判断，并避免使用任何不可综合的延迟语法。

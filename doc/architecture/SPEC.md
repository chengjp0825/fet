这是一份专门为 Claude Code 等 AI 编码代理（Agent）设计的 **AMD Vivado 综合（Synthesis）Verilog 编码规范说明书 (Spec)**。此规范基于 Vivado Design Suite User Guide: Synthesis (UG901) 提取，旨在指导 Agent 生成符合 Vivado 综合器要求、高效且可综合的 Verilog 代码。

## 速查表（写代码前过一遍）

| 类别 | ✅ 必须 | ❌ 禁止 | 说明 |
|---|---|---|---|
| 赋值 | 同一信号统一用阻塞或非阻塞 | 同一信号混用 `=` / `<=` | 混用综合不报错但仿真错 |
| case 整数 | 显式位宽,如 `3'd4` | 裸写 `4` | 未指定位宽结果不可预测 |
| 延迟/时序 | — | `#` 延迟 | 综合忽略 |
| 初始化 | 声明时赋初值(`reg x = 1'b0`) | 依赖 `initial` 复位 | `initial` 仅限变量初始化/`$readmem*` |
| 门级原语 | — | `pulldown`/`pullup`/`tran`/`cmos` 等 | 开关级不可综合 |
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

- **门级原语 (Gate-Level Primitives)**：不支持 `pulldown`, `pullup`, `tran`, `tranif0`, `tranif1`, `cmos` 等开关级原语 。  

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
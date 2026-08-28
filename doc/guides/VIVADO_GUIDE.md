# Vivado 工程流程指南

本文描述从项目上下文确认到构建准出的通用 Vivado 工作流。它不携带器件、板卡、引脚、时钟、
PS/BD 参数或项目路径;这些事实必须来自实例的 `PROJECT.yaml` 与实际 RTL、XDC、IP 配置。

命令级速查见 [TCL_COMMANDS.md](TCL_COMMANDS.md);Verilog 编码规则见
[SPEC.md](../architecture/SPEC.md);自动化门禁模式见 [scripts/README.md](../../scripts/README.md)。

## 1. 使用边界

- RTL 固定为 Verilog / IEEE 1364-2001,源文件使用 `.v`。
- Project Mode 适合 GUI 协作、IP Integrator、增量运行与工程状态检查。
- Non-Project Mode 适合源清单明确、完全脚本化的可重复构建。
- SoC/MPSoC/Versal 的处理器配置和 Block Design 属于项目事实,不得由模板按器件前缀猜测。
- GUI 操作一旦成为可重复流程,应固化为项目 `scripts/` 中的 ASCII TCL,并记录确定性入口。
- 示例中的 `<...>` 是必须替换的占位符,不是可直接运行的默认值。

## 2. 开始前的证据

在创建或修改工程前确认:

| 事实 | 唯一来源 |
|---|---|
| 器件、板卡、Vivado 版本、顶层、验证策略 | `PROJECT.yaml` |
| RTL 模块、接口、参数 | 实际 `.v` 文件 |
| 引脚、电气标准、时钟与时序例外 | 实际 XDC |
| IP/BD 配置 | `.xci` / `.bd` / 生成脚本 |
| 构建输入、输出和门禁 | 项目 `scripts/` 与 `CLAUDE.md` |

未知值保持为空并停止相关步骤;不要用示例器件、频率、地址或引脚填充。

## 3. 推荐工程闭环

```text
确认上下文
  -> 创建或打开工程
  -> 显式加入 RTL/XDC/IP
  -> 设置顶层与编译顺序
  -> elaboration/lint
  -> synthesis
  -> implementation
  -> timing/DRC/CDC 审查
  -> bitstream
  -> 归档本轮证据
```

阶段之间采用 fail-fast:输入不存在、run 未完成、报告未生成或门禁失败时立即返回非零,不得继续用
旧产物生成 bitstream。

## 4. 工程创建与源文件管理

工程脚本应从脚本自身位置推导仓库根,显式读取 `PROJECT.yaml` 已确认的 project name、part 与 top。
不要递归扫描整个仓库或依赖调用者当前目录。

最小 Project Mode 骨架:

```tcl
set script_dir [file dirname [file normalize [info script]]]
set repo_root [file normalize [file join $script_dir ..]]

set project_name <project_name>
set project_dir  [file join $repo_root build vivado]
set part_number  <part_number>

create_project $project_name $project_dir -part $part_number
set_property target_language Verilog [current_project]
set_property default_lib xil_defaultlib [current_project]
```

源文件必须使用显式、有边界的清单:

```tcl
set rtl_files [list \
    [file join $repo_root rtl module_a.v] \
    [file join $repo_root rtl top.v]]

foreach source_file $rtl_files {
    if {![file exists $source_file]} {
        error "Missing RTL source: $source_file"
    }
}

add_files -norecurse -fileset sources_1 $rtl_files
set_property file_type {Verilog} [get_files $rtl_files]
set_property top <top_module> [get_filesets sources_1]
update_compile_order -fileset sources_1
```

禁止把 `.sv` 或 SystemVerilog 专属语法混入源清单。仿真源应加入 `sim_1`,不要进入综合 fileset。

## 5. XDC 与时钟

XDC 必须在综合前加入 `constrs_1`,并保持引脚、时钟、generated clock 与时序例外的责任边界清晰。

```tcl
set xdc_file [file join $repo_root constraints design.xdc]
if {![file exists $xdc_file]} {
    error "Missing constraints: $xdc_file"
}
add_files -norecurse -fileset constrs_1 $xdc_file
```

约束审查至少回答:

- 所有主时钟是否由真实输入端口或合法源定义;
- generated clock 是否由实际分频、PLL/MMCM 或时钟路径推导;
- 输入/输出延迟是否有板级与接口证据;
- false path / multicycle path 是否有结构性依据和审查记录;
- 异步 CDC 是否有同步结构、约束和基线,而不是仅靠 `set_clock_groups` 隐藏。

不要把降低时钟、添加 multicycle 或 false path 当作普通的时序修复手段;它们会改变接口或时序契约,
必须先证明功能语义允许。

## 6. IP 与 Block Design

只有项目确实需要时才创建 IP 或 BD。处理器、CIPS、AXI 地址、时钟、复位和中断配置均为项目事实。

推荐顺序:

1. 设置并刷新受控 IP repository;
2. 创建或读取 `.bd`;
3. 创建 IP cell 并按已审查参数配置;
4. 连接 interface、clock、reset 和 interrupt;
5. 显式审查地址映射;
6. 执行 `validate_bd_design`;
7. 保存 BD、生成目标并建立 wrapper;
8. 将 wrapper 设置为顶层后重新检查编译顺序。

不要把模板素材中的 IP VLNV、PS 参数、MIO、AXI 地址或时钟数值当成通用默认值。自动地址分配完成后也必须
审查 address segment,不能把“命令成功”视为地址设计正确。

## 7. 综合、实现与 bitstream

Project Mode 的 run 控制可采用:

```tcl
launch_runs synth_1 -jobs <job_count>
wait_on_run synth_1

set synth_status [get_property STATUS [get_runs synth_1]]
set synth_progress [get_property PROGRESS [get_runs synth_1]]
if {$synth_progress ne "100%" || ![string match "synth_design Complete*" $synth_status]} {
    error "Synthesis did not complete: $synth_status ($synth_progress)"
}

launch_runs impl_1 -to_step write_bitstream -jobs <job_count>
wait_on_run impl_1
```

`PROGRESS=100%` 不能单独证明成功;必须联合检查 run status、进程退出码、当前日志与报告。策略名称可能随
Vivado 版本变化,实例应先查询当前版本可用策略,再将选定值写入脚本,不要把高强度策略当作默认修复。

## 8. 报告与准出

实现完成后打开本轮 run 并生成独立报告:

```tcl
open_run impl_1
file mkdir [file join $repo_root reports]

report_timing_summary -delay_type min_max -report_unconstrained \
    -file [file join $repo_root reports timing_summary.rpt]
report_utilization -hierarchical \
    -file [file join $repo_root reports utilization.rpt]
report_drc -file [file join $repo_root reports drc.rpt]
report_cdc -file [file join $repo_root reports cdc.rpt]
```

准出至少要求:

- 综合与实现进程退出码为 0,run status 明确完成;
- 当前日志无阻断级 error / critical warning;
- setup 与 hold 均满足项目门槛,且无未约束关键路径;
- DRC 无阻断级违例;
- CDC 相对已审查基线无新增或计数增长;
- 报告与 bitstream 均来自当前 commit 和本轮输出目录。

WNS/TNS/WHS 是报告指标,不是孤立的设计目标。出现违例时先定位路径类型、约束正确性和逻辑结构;
流水化、架构调整或约束变更必须经过影响面分析和功能回归。

## 9. Non-Project Mode

Non-Project Mode 必须显式读取全部输入、指定 part/top,并按顺序执行综合、优化、布局、布线和报告。
每个阶段保存 checkpoint 可提高诊断可追溯性,但 checkpoint 不应作为源码替代品入库。

适用条件:

- RTL、XDC、IP 和库的清单完全可脚本化;
- 不依赖未脚本化 GUI 状态;
- 输出目录每轮隔离或从零重建;
- Project Mode 与 Non-Project Mode 不混用同一缓存判门。

## 10. 可移植性与版本纪律

- 使用 `file normalize` / `file join`,不写用户目录、盘符或固定工程绝对路径。
- 不依赖 shell 当前目录;TCL 从 `[info script]` 定位自身。
- jobs 数量由参数或环境能力提供,不硬编码为模板事实。
- Vivado 版本快照只维护在 `TEMPLATE_MANIFEST.md`;升级后重新验证命令、策略、IP VLNV 和报告解析。
- `.xpr`、`.runs`、`.cache`、`.Xil`、`.gen`、日志和 bitstream 属于实例生成资产,按项目策略管理。

## 11. 常见失败定位

| 现象 | 优先检查 |
|---|---|
| 找不到源文件 | 脚本根目录推导、显式清单、大小写 |
| top 未解析 | fileset、top 属性、模块名、编译顺序 |
| IP/BD cell 不存在 | IP repository、catalog、Vivado/IP 版本 |
| run 显示完成但门禁失败 | status、当前日志、报告新鲜度、失败标记 |
| timing 看似通过 | unconstrained paths、generated clocks、时序例外 |
| CDC 数量变化 | 新时钟域、同步结构、约束或基线是否变化 |
| bitstream 陈旧 | 输出隔离、commit 身份、run 时间与报告路径 |

已确认根因和修复闭环后,按四段式写入 [PITFALLS.md](PITFALLS.md)。

# Vivado TCL 命令速查

本文是命令级参考,不替代 [VIVADO_GUIDE.md](VIVADO_GUIDE.md) 的流程与门禁。命令是否适用于具体工程,
取决于当前 Vivado 版本、设计模式、器件、已打开对象和项目事实。

## 1. 安全约定

- 查询类命令通常只读:`get_*`、`list_property`、`get_property`、`report_*`。
- 修改类命令会改变内存中的工程或设计:`set_property`、`add_files`、`connect_*`。
- 生成类命令会写文件或启动 run:`create_project`、`generate_target`、`launch_runs`、`write_*`。
- `-force` 可能覆盖已有文件或工程;模板不把它设为默认。确需使用时先确认目标路径和恢复方式。
- 对 `get_*` 结果操作前检查对象数量,避免空集合静默跳过或宽泛匹配误改多个对象。

## 2. 路径与脚本上下文

| 命令 | 用途 |
|---|---|
| `info script` | 取得当前 TCL 脚本路径 |
| `file normalize PATH` | 规范化路径 |
| `file dirname PATH` | 取得父目录 |
| `file join A B ...` | 按平台安全拼接路径 |
| `file exists PATH` | 检查输入是否存在 |
| `file mkdir PATH` | 创建输出目录 |

```tcl
set script_dir [file dirname [file normalize [info script]]]
set repo_root [file normalize [file join $script_dir ..]]
```

## 3. 工程与 fileset

| 命令 | 前置状态 | 作用或输出 |
|---|---|---|
| `create_project NAME DIR -part PART` | 无打开工程 | 创建并打开 Project Mode 工程 |
| `open_project FILE.xpr` | 工程未打开 | 打开已有工程 |
| `current_project` | 工程已打开 | 返回当前 project 对象 |
| `current_fileset` | 工程已打开 | 返回当前 fileset |
| `get_filesets NAME` | 工程已打开 | 查询 fileset |
| `close_project` | 工程已打开 | 关闭当前工程 |

```tcl
set_property target_language Verilog [current_project]
set_property top <top_module> [get_filesets sources_1]
```

## 4. 源文件与约束

| 命令 | 用途 |
|---|---|
| `add_files -norecurse -fileset sources_1 FILES` | 加入综合源 |
| `add_files -norecurse -fileset sim_1 FILES` | 加入仿真源 |
| `add_files -norecurse -fileset constrs_1 FILES` | 加入 XDC |
| `get_files FILTER` | 查询已加入文件 |
| `remove_files FILES` | 从工程移除文件引用 |
| `update_compile_order -fileset NAME` | 更新编译顺序 |
| `read_verilog FILES` | Non-Project Mode 读取 Verilog |
| `read_xdc FILE` | Non-Project Mode 读取 XDC |

```tcl
set source_obj [get_files -quiet <source_path>]
if {[llength $source_obj] != 1} {
    error "Expected exactly one source object"
}
set_property file_type {Verilog} $source_obj
```

本模板不使用 `read_verilog -sv`,不加入 `.sv`,也不依赖语言自动探测。

## 5. 对象查询与属性

| 命令 | 查询对象 |
|---|---|
| `get_ports` | 顶层端口 |
| `get_cells` | cell/instance |
| `get_pins` | cell pin |
| `get_nets` | net |
| `get_clocks` | 时钟 |
| `get_runs` | synthesis/implementation run |
| `get_ips` | IP 对象 |
| `get_bd_cells` / `get_bd_pins` / `get_bd_ports` | BD 对象 |

常用选项:

- `-quiet`:无匹配时不打印普通诊断,但调用者仍须检查数量;
- `-hierarchical`:层次查询;
- `-filter {PROPERTY OP VALUE}`:按属性过滤;
- `-of_objects OBJECTS`:查询关联对象。

```tcl
set objects [get_cells -quiet -hierarchical -filter {NAME =~ *pattern*}]
if {[llength $objects] == 0} {
    error "No matching cells"
}

list_property [lindex $objects 0]
get_property NAME $objects
set_property <property_name> <value> $objects
```

## 6. IP 与 Block Design

| 命令 | 用途 |
|---|---|
| `set_property ip_repo_paths PATHS [current_project]` | 设置受控 IP repository |
| `update_ip_catalog` | 刷新 IP catalog |
| `get_ipdefs` | 查询可用 IP definition |
| `create_bd_design NAME` | 创建 BD |
| `open_bd_design FILE.bd` | 打开 BD |
| `create_bd_cell -type ip -vlnv VLNV NAME` | 创建 IP cell |
| `connect_bd_net` | 连接普通 BD net |
| `connect_bd_intf_net` | 连接 BD interface |
| `disconnect_bd_net` | 断开指定 BD net 与对象;修改前先确认精确对象集合 |
| `create_bd_port` | 创建 BD 外部端口 |
| `make_bd_pins_external` | 为选定 pin 创建并连接外部端口 |
| `delete_bd_objs` | 删除选定 BD 对象;属于破坏性操作 |
| `apply_bd_automation` | 应用指定自动化规则;执行后必须审查新增对象与连接 |
| `assign_bd_address` | 分配未映射地址段 |
| `get_bd_addr_segs` | 查询 BD address segment |
| `validate_bd_design` | 验证 BD 结构 |
| `save_bd_design` | 保存 BD |
| `generate_target all OBJECTS` | 生成 IP/BD target |
| `make_wrapper -files FILE.bd -top` | 生成顶层 wrapper |
| `export_ip_user_files -of_objects OBJECTS` | 导出选定 IP/BD 的用户文件 |

VLNV、参数、地址、时钟、复位和中断连接必须来自项目设计,不能从模板示例推断。

## 7. Project Mode run

| 命令 | 用途 |
|---|---|
| `reset_run NAME` | 清理指定 run 的生成状态 |
| `launch_runs NAME` | 启动 run |
| `wait_on_run NAME` | 等待 run 结束 |
| `open_run NAME` | 打开 run 的设计状态 |
| `get_runs NAME` | 查询 run 对象 |

```tcl
launch_runs synth_1 -jobs <job_count>
wait_on_run synth_1

set run_obj [get_runs synth_1]
puts [get_property STATUS $run_obj]
puts [get_property PROGRESS $run_obj]
```

脚本必须检查退出码、`STATUS`、`PROGRESS`、当前日志与报告;不要只判断其中一项。

## 8. Non-Project Mode 实现阶段

| 命令 | 阶段 |
|---|---|
| `synth_design -top TOP -part PART` | 综合 |
| `opt_design` | 逻辑优化 |
| `power_opt_design` | 可选功耗优化;采用前评估 QoR 与运行时间 |
| `place_design` | 布局 |
| `phys_opt_design` | 可选物理优化 |
| `route_design` | 布线 |
| `write_checkpoint FILE.dcp` | 保存当前设计 checkpoint |
| `open_checkpoint FILE.dcp` | 打开 checkpoint 进行检查或后续阶段 |
| `write_bitstream FILE.bit` | 写 bitstream |

不要在未检查前序阶段和门禁时直接调用 `write_bitstream`。

## 9. 报告

| 命令 | 主要用途 |
|---|---|
| `report_timing_summary` | setup/hold、unconstrained path 与总体时序 |
| `report_timing` | 具体路径分析 |
| `report_utilization` | 资源利用率 |
| `report_power` | 功耗估算 |
| `report_clock_utilization` | 时钟资源 |
| `report_clock_interaction` | 时钟域交互概览 |
| `report_drc` | DRC |
| `report_cdc` | CDC |
| `report_methodology` | 方法学检查 |
| `report_route_status` | 布线状态与未布线资源 |
| `report_io` | IO 配置与端口信息 |

```tcl
set report_dir [file join $repo_root reports]
file mkdir $report_dir
report_timing_summary -delay_type min_max -report_unconstrained \
    -file [file join $report_dir timing_summary.rpt]
report_drc -file [file join $report_dir drc.rpt]
report_cdc -file [file join $report_dir cdc.rpt]
```

报告命令成功不代表设计通过;项目门禁必须解析本轮报告并按 `CLAUDE.md` 和 `scripts/README.md` 判定。

## 10. 导出与硬件平台

| 命令 | 用途 |
|---|---|
| `write_bitstream` | 生成 FPGA 配置文件 |
| `write_hw_platform` | 导出硬件平台 |
| `write_checkpoint` | 保存设计 checkpoint |
| `export_simulation` | 为指定仿真器导出仿真资产 |
| `write_device_image` | 为适用器件生成 device image;非通用 PL 默认步骤 |

硬件平台导出只适用于确有软件/处理器交付需求的项目,不是纯 PL 工程的默认步骤。输出文件必须进入
实例指定的生成目录并与 commit、Vivado 版本和本轮报告关联。

## 11. 调试核

| 命令 | 用途 |
|---|---|
| `create_debug_core` | 创建指定类型的调试核 |
| `connect_debug_port` | 将已确认的设计 net 连接到调试端口 |
| `implement_debug_core` | 将调试核落实到设计中 |
| `write_debug_probes` | 导出与 bitstream 匹配的 probes 文件 |

调试插桩会改变资源、布局布线与时序,必须作为独立构建配置验证并将 probes 文件与对应 bitstream
绑定归档;不能把诊断构建结果冒充生产构建结果。

## 12. 错误处理与诊断

```tcl
if {![file exists $required_file]} {
    error "Required input is missing: $required_file"
}

set result [catch {
    <operation>
} message options]

if {$result != 0} {
    puts stderr $message
    return -options $options $message
}
```

| 命令 | 用途 |
|---|---|
| `error MESSAGE` | 产生 TCL error |
| `catch SCRIPT MESSAGE OPTIONS` | 捕获并保留错误上下文 |
| `puts stderr MESSAGE` | 输出诊断到 stderr |
| `exit CODE` | 为 batch 入口返回明确退出码 |
| `report_property OBJECTS` | 报告对象的可见属性和值 |

顶层 batch 脚本负责把失败转成非零退出码;库式 TCL procedure 应保留原始错误上下文而不是静默吞掉。

## 13. 版本核对

```tcl
version -short
help <command>
```

新增命令进入项目脚本前,在项目指定的 Vivado 版本中确认命令存在、查看 `help`,再用最小正例和负例
验证其输入、输出、副作用与退出码。策略和 IP VLNV 尤其不能跨版本盲用。

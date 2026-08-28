# verification/ - 验证资产容器

> `verification/` 承载所有仿真、lint、cocotb、模型、stub 与验证门禁资产。
> 本目录当前为 **document-only 容器**(无项目验证资产);实例化后在此落位真实资产。

模板基础设施自己的受控正向/负向 fixture 位于根目录 `template_tests/`,不属于项目验证资产,
不得复制后冒充实例项目功能验证。

TB 方法见 `doc/guides/TESTBENCH_GUIDE.md`;工具写法见 `doc/guides/COCOTB_GUIDE.md` 与
`doc/guides/VERILATOR_GUIDE.md`。

## 语义定义

> `verification/` = 验证资产与验证环境:testbench、仿真配置、cocotb 测试、行为模型(model)、
> 原语 / IP stub(静态 lint 桩)、以及验证门禁所需资产。

## 分类约定(有真实资产时才创建子目录)

| 子目录 | 内容示例 |
|---|---|
| `verification/xsim/` | XSim 工程仿真脚本 / 日志配置相关资产 |
| `verification/verilator/` | Verilator lint / 编译相关配置、`.vlt` 豁免、原语 / IP 桩 |
| `verification/cocotb/` | cocotb 测试与 testbench(模型若独立则归 models/) |
| `verification/models/` | 行为模型(model),如 IP 官方行为模型、cocotb Python model |
| `verification/stubs/` | 静态 lint 用的空壳 stub 声明(xilinx 原语 / 加密 IP) |

> 原则:不为"完整"创建空子目录;确实存在真实资产时按上表落位。

## 与 scripts / tools 的边界(三者正交)

- `verification/` = **资产**:testbench / 模型 / 桩 / 仿真配置(验证"内容")。
- `scripts/` = **自动化**:构建 / 回归 / 门禁的**编排入口**与模式(`scripts/README.md`,Automation Index)。
- `tools/` = **工具**:开发 / 测试辅助(如 cocotb 环境供给 `tools/cocotb/setup_cocotb.sh`、单测调试包装 `tools/cocotb/debug_build.sh`)。

归类原则:**看内容职责,不看历史路径**。资产 → verification;编排 → scripts;工具 → tools。

## 门禁口径

唯一准出条件以 `CLAUDE.md` §4 验证门禁为 binding SSoT(退出码、lint `GATE: PASS`、
本轮 `ALL PASS`、失败标记与 JUnit 联合判定)。实例重建编排见 `scripts/README.md`。

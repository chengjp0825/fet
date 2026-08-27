# scripts —— Automation Index(自动化入口)

> `scripts/` 承载**工程自动化与构建 / 验证 / 门禁编排**的入口与模式。模板包含自身元数据校验与
> 自检实体,但不包含任何具体项目的 Vivado build / lint / 回归脚本。
> 实体脚本(构建 TCL / 回归 PS / lint)与工程名、RTL 清单、TB、IP、顶层模块强绑定,由各工程按本文件**重建**,不随模板拷贝。
> **脚本编码**:脚本铁律(纯 ASCII、无 BOM、无中文)single SSoT 为 `CLAUDE.md` §编码红线;本文件仅引用。
> cocotb 环境供给与单测调试位于 `tools/cocotb/`;验证资产容器见 `verification/README.md`。

---

## Automation Index

| Category | Purpose | Entry Point | Input | Output |
|---|---|---|---|---|
| Build(出 bit) | 综合 + 实现 + 出 bit + 门禁 | `<build>.tcl`(`vivado -mode batch -source ...`) | RTL 清单 / XDC / 顶层 | bitstream;`GATE: PASS/FAIL` |
| Acceptance(持续验收) | 快速门禁汇总(lint + 功能回归 [+ 可选硬件保真]) | `run_acceptance.sh` | RTL / TB 清单 | 汇总判定;exit 0/1 |
| Full Regression(全量回归) | 逐 TB 仿真 + 双重判门 + 汇总退出码 | `run_all_sim.sh` | 各 TB / 仿真配置 | `ALL PASS`;exit 0/1 |
| Static Lint | Verilator lint 0-error 门禁 | `run_verilator_lint.sh` | RTL + `.vlt` + 桩 | `GATE: PASS/FAIL`(`TOTAL:` 行) |
| Diagnostic(一次性) | 临时改参出诊断产物再还原 | 一次性 TCL(按 §5 模式) | 生产源码(需还原) | 诊断产物 + 归档 |
| Template Check | 元数据 + 静态资产 + lint + cocotb 正反例 | `check_template.sh` | 模板与 fixture | `GATE: PASS`;`ALL PASS`;exit 0/非0 |

各脚本退出码 **0 = 通过,非 0 = 未通过**;上层编排只认退出码与明确的 `GATE` / `ALL PASS` 标记。

模板自检依赖由 `tools/cocotb/setup_cocotb.sh` 供给。`validate_project.py` 使用
`PROJECT.schema.json` 验证 YAML;`check_template_files.py` 检查脚本/fixture ASCII、BOM、Markdown 本地链接、
JSON 可解析性与 `.sv` 禁令;`check_template.sh` 在此基础上运行 Verilator lint 和 cocotb 正反例。

## 统一脚本接口契约

实例脚本名称可按工程调整,但必须在工程 `CLAUDE.md` 记录确定性命令,并统一以下行为:

| 项目 | 要求 |
|---|---|
| Working directory | 从脚本自身位置推导工程根,不得依赖调用者当前目录 |
| Input | 显式源文件清单、顶层、约束和配置;禁止无边界通配扫描 |
| Output | 每轮独立或从零重建的输出目录;日志、报告和产物路径固定且可追溯 |
| Exit code | `0` 仅表示本入口全部门禁通过;任一步失败必须非 0 |
| Success marker | lint 使用唯一 `GATE: PASS`;回归汇总使用最终 `ALL PASS` |
| Failure marker | 按 `CLAUDE.md` §4 匹配;标记与退出码必须联合判定 |
| Freshness | 判门前清理或隔离旧输出;只读取本轮生成的日志与 JUnit |
| Timeout | 所有可能挂起的仿真、工具等待与硬件交互均设置有界超时 |
| Summary | 输出实际执行项、跳过项、失败项和最终状态;跳过不得伪装通过 |

推荐退出码分类(实例可扩展,但须在脚本与文档中一致):

| Exit code | 语义 |
|---|---|
| `0` | 本入口全部门禁通过 |
| `1` | 构建、lint、仿真或门禁失败 |
| `2` | 参数、路径、配置或环境错误 |
| `3` | 超时 |

每个实体脚本至少在头部 ASCII 注释中写明 Usage、输入、输出和退出码。任何可选阶段必须在汇总中明确打印
`SKIPPED` 及原因,且上层仅对用户明确允许跳过的阶段接受 `SKIPPED`。

---

## 1. 构建脚本设计模式(出 bit 门禁,参考 TCL)

- **工程定位**:用脚本自身位置推导工程文件(`file dirname [info script]`),保证目录可整体挪动。
- **门禁四件套**(全部通过才 `exit 0`):
  1. **流程门禁**:`launch_runs ...` + `wait_on_run ...`,`PROGRESS != 100%` 即 `exit 1`。
  2. **CRITICAL 扫描**:解析对应 `runme.log`,出现 `CRITICAL WARNING` 即失败
     (约束被静默丢弃会让时序"假满足",属假门禁陷阱,必须拦截)。
  3. **时序门禁**:`report_timing_summary` 输出扫描未满足项(`*not met*`)即 `exit 1`;
     批处理 `wait_on_run` 后需 `open_run` 才能重新出报告。
  4. **DRC / CDC 门禁**:
     - **DRC**:`report_drc` 输出中 **Critical 级**违例即失败;良性 Warning 仅记录不判失败。
     - **CDC**:对入库的**基线文件做回归比对**(出现新行或任何计数增长即失败)。
       被 `report_cdc` 判为 Critical 的 `set_clock_groups -asynchronous` 行是**设计使然**,
       不以"绝对零"判门,而以"相对基线无回归"判门。
- **exit code 纪律**:脚本内自行 `exit 0/1`,批处理模式从命令行能拿到真实退出码。
- **CDC 基线文件格式**(工程首个干净 build 后生成并入库):
  ```
  # Format: "<Severity>|<src clk>-><dst clk>|<type> <Endpoints> <Safe> <Unsafe> <Unknown> <NoASYNC_REG>"
  # '#' 开头为注释;改变 RTL 导致计数变化时,先 review 新报告确认良性,再 re-baseline。
  # 禁止直接改基线遮掩回归;每次 re-baseline 需在注释里留痕原因。
  ```

## 2. 回归脚本设计模式(仿真门禁,参考 POSIX shell)

- **静态陷阱**:xsim 批处理**吞退出码**(`$finish` / `$fatal` / `exit 1` 都可能返回 0),
  因此每个 TB 的判门必须同时满足 `CLAUDE.md` §4 的 binding 条件:
  1. TB 进程退出码 == 0(排除内核级崩溃 / 语法错误);
  2. 本轮日志包含最终 `ALL PASS`;
  3. 本轮日志按 `CLAUDE.md` §4 的大小写敏感表达式不含真实失败标记;`FAIL=0` 统计不误判。
- **顶层 vs 模块级分层**:顶层硬件保真 TB(需原语库 + 官方行为模型)与模块级 TB 分两组,
  提供 `-TopOnly` 快速门禁与全量两种模式;汇总只对本次实际运行的 TB 判门,避免陈旧日志污染结论。
- **输出目录从零重建**:清除上次残留(`xvlog.pb` 增量库 / `xsim.dir`),防止 xvlog 启动卡死;
  保留最近的日志即可,需要历史时用参数固定输出目录。

## 3. 静态 lint 脚本设计模式(lint 门禁)

- **语言门禁**:项目 RTL 固定按 Verilog / IEEE 1364-2001 解析,文件使用 `.v`,不得引入 `.sv`
  或 SystemVerilog 语法;Verilator 显式传入 `--language 1364-2001`,不得依赖扩展名自动猜测语言。
- **多 pass**:默认配置 + 覆盖开关(如 `-D<feature>=1`)各跑一遍;汇总输出
  `TOTAL: %Error=… %Warning=…` 与 **`GATE: PASS / FAIL`** 判定行。
- **GATE 单点**:上层持续验收**只认汇总文件里的 `GATE:` 行**,判定标准收敛在一处,不重复实现。
- **豁免纪律 `.vlt`**:每条 `lint_off` 必须**写理由注释**并**带 `-match`**
  (缺 `-match` 的规则会被工具静默忽略);不使用无理由的 `-Wno-*`。
- **原语 / IP 桩**:Xilinx 原语(如 IBUFDS / BUFG / IDDR / ODDR / MMCM…)与加密 IP 用
  空壳 stub 声明(只声明端口,内部无逻辑),供 `--lint-only` 正常例化;新增原语时补声明。
  - 注意:stub 文件注释中避免出现工具的 meta-comment 关键词,防止被误解析。

## 4. 持续验收编排(acceptance 汇总)

- 阶段编排:静态 lint(0 error)→ 快速功能回归(cocotb / Verilator)→ 可选硬件保真仿真。
- 任一步失败即汇总失败 `exit 1`;全部通过 `exit 0` 并打印 `ALL PASS` 字样;不得读取本轮运行前的陈旧日志。
- cocotb 回归:每测设置 **timeout**(防挂死),判 JUnit 结果文件无 `<failure` / `<error`;
  各测试用独立构建目录,避免缓存上一个 top。
- cocotb 环境与版本:cocotb venv 供给见 `tools/cocotb/setup_cocotb.sh`(环境版本快照见
  `TEMPLATE_MANIFEST.md` → Known Limitations);cocotb 与 Verilator 版本需匹配(升级需两者同步)。

## 5. 一次性诊断构建模式(TCL,供"临时改参出诊断产物"参考)

- 需要"改顶层参数出诊断产物再还原"时:备份原文件 → 就地翻转参数 → 合成同一套门禁 →
  按需还原源码为**字节一致**。
- 任何诊断构建结束后,必须把生产源码还原为字节一致(可用校验和验证),并把产物位流、
  门禁结果、观测数据、构建脚本**一起归档**供追溯。
- 这类脚本是一次性业务脚本,**不随模板拷贝**;要用时按本模式在工程内重建。

## 6. 实例重建 checklist

- [ ] 按 §1 重建:`<build>.tcl`(全量重综合+实现+出 bit)/ reimpl(仅实现)/ gen_bit(仅出 bit)/
      program_bit(烧录);仅当用 GUI 工程需同步 RTL 清单时建 add_src。
- [ ] 按 §2 / §3 / §4 重建:`run_acceptance.sh` / `run_all_sim.sh` / `run_verilator_lint.sh`,
      以及工程自己的 `.vlt` 豁免与 `verilator_stubs.v` 原语桩(IP 桩按本工程 IP 端口写)。
- [ ] 首个干净 build 后回填 CDC 基线(见 §1)。
- [ ] 环境供给:在 Linux / POSIX shell 中按需运行 `tools/cocotb/setup_cocotb.sh`。
- [ ] 全部脚本纯 ASCII、无 BOM、无中文(single SSoT:`CLAUDE.md`);所有命令经实际终端验证后再写进文档。
- [ ] 每个脚本记录 Usage / Input / Output / Exit code,并从自身路径定位工程根。
- [ ] 正向用例证明成功返回 0;负向用例证明编译失败、日志失败、缺少成功标记和超时均返回非 0。

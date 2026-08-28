# 工具链与硬件验证踩坑备忘录(Pitfalls & Negative Memory)

> **原则**:所有条目应当亲手复现 / 验证后记录。遇到同类现象禁止盲目试错,按本字典对齐结论。
> **脚本编码**:脚本铁律(纯 ASCII、无 BOM、无中文)single SSoT 为 `CLAUDE.md` §编码红线;本文件仅引用。

## 记录格式(每条必须含四段)

```markdown
### [模块/工具链] 故障简述
- **故障现象(Symptom)**: 终端报错 / 波形异常 / 上板打印特征。
- **根本原因(Root Cause)**: 为什么会发生(工具链缺陷 / 硬件原理图不符 / 时序违例;附已被证伪的错误假设)。
- **修复方案(Fix)**: 核心修改点与规避方法。
- **验证命令(Verification)**: 确定性的回归命令。
```

## 模板级通用条目

### [cocotb 1.9.2] 断言失败但 make 仍可能返回 0

- **故障现象(Symptom)**:受控负向 cocotb fixture 触发 Python `AssertionError`,日志与 JUnit 明确失败,
  但 cocotb Makefile 顶层进程退出码仍为 0。
- **根本原因(Root Cause)**:在已验证的 cocotb 1.9.2 + Verilator 5.020 组合中,测试结果不会可靠地
  映射为 GNU Make 非零退出码。仅检查进程退出码会产生假通过。另一个已证伪假设是“日志中出现任意
  `FAIL` 都代表失败”:成功汇总会包含 `FAIL=0`,无边界字符串搜索会误杀正例。
- **修复方案(Fix)**:回归同时判定本轮退出码、最终 `ALL PASS`、排除 `FAIL=0` 的失败表达式与 JUnit
  `<failure` / `<error`;模板负向 fixture 必须产生 JUnit 失败证据,证明联合门禁能拒绝错误 RTL。
- **验证命令(Verification)**:`bash scripts/check_template.sh`(需 `tools/cocotb/setup_cocotb.sh`
  供给的 Python 环境与 PATH 中兼容的 Verilator)。

## 工程实例条目(初始为空)

<!--
本节在模板中为空;上节仅保留已验证的模板级通用条目。
工程启动后,每解决一个跨轮次的隐蔽 Bug,或踩到一个会再次出现或误导后续会话的暗坑,
即按上文四段式追加一条;同一类问题的历史假设请保留并在 Root Cause 里标注"已被证伪",不要静默删除。
-->

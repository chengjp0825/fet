# 工程操作标准(OPERATING_RULES.md)—— v2.0

> 本文件为**工程标准细则**(Impact Checklist / 验证闭环 / 决策记忆),属 `doc/standards/`。
> **Agent 强制规则(binding)统一维护于 `CLAUDE.md`(唯一 SSoT);本文件不重复 binding 条款,只承载细则与可勾选清单。**

---

## 0. 位置与引用

- binding 铁律(Spec→Plan→Tasks→Verify / 证据驱动 / 修改前确认 / 多级门禁 / 基线同步 / SSoT / 禁止无边扫描):`CLAUDE.md` §3。
- 编码门禁与脚本铁律(ASCII single SSoT):`CLAUDE.md` §编码红线。
- 排障字典:使用/沉淀见 `doc/guides/PITFALLS.md`。
- 文档维护:见 `doc/standards/DOC_MAINTENANCE.md`。

---

## 1. 硬件修改影响面与边界 Checklist(HDL Impact Checklist)

在修改任何 RTL 模块或接口时,提交前必须逐项核对:

- [ ] **接口与位宽契约**:
  - 端口位宽完全匹配,避免隐式截断(`WIDTHTRUNC`)或隐式位宽扩展(`WIDTHEXPAND`);
  - Ready / Valid 握手时序无组合逻辑死锁(Combinational Loop)。
- [ ] **跨时钟域(CDC)完整性**:
  - 跨域信号(不同频率 / 相位的时钟域之间)均正确使用异步 FIFO 或 2-FF 同步器;
  - 涉及跨域的总线数据有有效 flag / toggle 伴随同步,**严禁多 bit 异步直连**。
- [ ] **状态机与复位回退(Safe Fallback)**:
  - 状态机包含完整 `default` 分支及防挂死机制(如看门狗计数器);
  - 满溢 / 下溢或异常丢弃时,有自动 Flush / 清空孤儿数据的自愈恢复逻辑。
- [ ] **多环境 / 模型一致性**:
  - 改动同步适配静态 lint 桩、快速功能回归与硬件保真仿真(模型与真实 IP 行为一致)。

---

## 2. 验证用例覆盖与闭环标准

用例覆盖基线(验证计划由此展开):

- 常规路径(Happy Path);
- 边界填充(Padding);
- 背靠背极限(Back-to-Back);
- 下溢 / 溢出异常恢复;
- 复位打断。

判定与闭环:

- **归一准出**:静态 lint **0 error** 与回归日志 **`ALL PASS`**(且无 `FAIL|FAIL:|Fatal|TIMEOUT`)
  为唯一准出依据(binding 见 `CLAUDE.md`);
- **多级门禁次序**:静态 lint → 快速功能回归 → 硬件保真仿真 → 全量回归(自动化编排见 `scripts/README.md`);
- **行为差异处理**:模型 / 桩与真实 IP 行为不一致必须记录并消除差异,禁止"默认等价"。

---

## 3. 决策与防返工记忆(细则)

- **Negative Memory 查阅**:疑难 Bug 先查 `doc/guides/PITFALLS.md` 与根 `CHANGELOG.md`,
  核对已排除的假设;**严禁重复尝试已知失败路径**。
- **重大决策留痕**:状态机重构、CDC 跨域路径改动或仲裁逻辑调整时,在代码注释或 CHANGELOG
  明确记录"选择方案 A 放弃方案 B 的根因及硬件前提"。
- **证据分级与 Hypothesis 纪律**:
  - 证据来源须标注(波形 / 断言 / ILA / 板级回采 / 代码审读 / 手册);
  - 凡缺证据的判定一律归 `Hypothesis`(待证假设),**严禁写成 Conclusion**(binding 见 `CLAUDE.md` §3 铁律 3);
  - 已证伪假设在原文标注"已被证伪",不静默删除。

---

## 4. 排坑沉淀标准(三段式)

解决 Bug 或工具链暗坑后,按 `[故障现象] → [工具 / 环境版本 / 硬件前提] → [根本原因] →
[修复对策与验证命令]` 追加至 `doc/guides/PITFALLS.md`(格式与示例见该文件)。
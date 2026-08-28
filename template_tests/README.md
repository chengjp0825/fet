# Template Self-Test Fixtures

本目录只验证模板基础设施,不代表任何具体 FPGA 项目功能。

- `cocotb/fixtures/pass/counter.v`:符合 Verilog-2001 契约的正确计数器。
- `cocotb/fixtures/fail/counter.v`:故意保持计数值,用于证明功能回归能拒绝错误 RTL。
- `cocotb/tests/test_counter.py`:正反 fixture 共用的 cocotb 功能测试。
- `cocotb/Makefile`:固定按 Verilog / IEEE 1364-2001 编译并隔离两组 build / JUnit 输出。

负向 fixture 是模板门禁的受控测试输入,不得作为生产 RTL 复制到项目实例。
统一运行入口为根目录 `scripts/check_template.sh`;不要以负向 fixture 单独失败作为模板失败结论。

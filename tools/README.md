# tools/ - 开发与测试辅助工具

> `tools/` 承载**辅助工具**:环境供给、测试辅助、数据处理、波形 / 工具链辅助等。
> 与 `verification/`(验证资产)、`scripts/`(自动化编排)正交——看内容职责,不看历史路径。

## 工具索引

| 工具 | 路径 | 用途 | 平台 |
|---|---|---|---|
| cocotb 环境供给 | `tools/cocotb/setup_cocotb.sh` | 创建 venv + 安装固定版本 cocotb/PyYAML/jsonschema(无 sudo,可指定镜像与 venv) | Linux / POSIX shell |
| cocotb 单测调试 | `tools/cocotb/debug_build.sh` | 运行单个 cocotb 测试并输出完整日志 | Linux / POSIX shell |

> 环境版本快照唯一维护于 `TEMPLATE_MANIFEST.md` → Known Limitations;Python 包版本 pin 唯一维护于
> `tools/cocotb/requirements.txt`,安装脚本读取该文件。

## cocotb 环境供给用法

前置条件:系统或用户 `PATH` 中已有与 Manifest 环境快照匹配的 Verilator。当前开发机采用
`$HOME/.local/verilator-5.020`,并通过 `$HOME/.local/bin` 暴露命令;`setup_cocotb.sh` 只负责
Python 虚拟环境与固定版本包,不会安装 Verilator。

```bash
bash tools/cocotb/setup_cocotb.sh              # default mirror and venv
bash tools/cocotb/setup_cocotb.sh https://pypi.org/simple   # custom mirror
bash tools/cocotb/setup_cocotb.sh https://pypi.org/simple <VENV_DIR>
# 单测调试(默认 Makefile 位于 verification/cocotb/)
bash tools/cocotb/debug_build.sh <TEST_NAME>
# 或显式指定含 Makefile 的 cocotb 工作目录
bash tools/cocotb/debug_build.sh <TEST_NAME> <COCOTB_DIR>
```

### `debug_build.sh` 行为契约

- `TEST_NAME` 仅允许 ASCII 字母、数字、下划线、点和连字符;参数错误返回 `2`。
- 默认工作目录为仓库的 `verification/cocotb/`;该目录或 Makefile 不存在时返回 `2`。
- 显式 `COCOTB_DIR` 可以是绝对路径或相对调用目录的路径;包含空格时由调用者正确引用。
- 日志写入 `<COCOTB_DIR>/build_<TEST_NAME>.log`。
- 脚本返回 GNU Make 的真实退出码;不会把失败转换为成功。
- 脚本默认把 `$HOME/cocotb_venv/bin` 加入 `PATH`,并设置 `SIM=verilator`。
- 可通过 `COCOTB_VENV` 为 setup、debug 与模板自检统一指定其他 venv。
- 该脚本只是单测调试包装,**不是 acceptance gate**。它不检查日志中的 `ALL PASS`、失败标记或 JUnit;
  正式准出必须使用实例在 `scripts/` 中建立的回归 / acceptance 编排并遵循 `CLAUDE.md` §4。

### `setup_cocotb.sh` 安全边界

- 使用 `mktemp` 隔离临时下载并在退出时清理,不再使用固定 `/tmp/get-pip.py`。
- 优先使用 Python `ensurepip`;仅在不可用时通过强制 HTTPS/TLS、失败检测和有限重试下载 PyPA bootstrap。
- 按 `requirements.txt` 安装固定版本依赖,安装后打印实际版本。
- 脚本不使用 sudo、不安装 Verilator;Verilator 缺失时明确返回环境错误。
- 默认 venv 为 `$HOME/cocotb_venv`;可用第二个位置参数或 `COCOTB_VENV` 覆盖。

## 编码要求

脚本铁律(纯 ASCII、无 BOM、无中文)single SSoT 为 `CLAUDE.md` §编码红线;本目录脚本均为纯 ASCII。

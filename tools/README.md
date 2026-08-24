# tools/ —— 开发与测试辅助工具

> `tools/` 承载**辅助工具**:环境供给、测试辅助、数据处理、波形 / 工具链辅助等。
> 与 `verification/`(验证资产)、`scripts/`(自动化编排)正交——看内容职责,不看历史路径。

## 工具索引

| 工具 | 路径 | 用途 | 平台 |
|---|---|---|---|
| cocotb 环境供给 | `tools/cocotb/setup_cocotb.sh` | 创建 cocotb venv + 安装 cocotb(无 sudo,可指定 PyPI 镜像) | WSL Ubuntu |
| cocotb 单测调试 | `tools/cocotb/debug_build.sh` | 运行单个 cocotb 测试并输出完整日志(Windows 侧可读) | WSL Ubuntu |

> 环境版本快照唯一维护于 `TEMPLATE_MANIFEST.md` → Known Limitations;脚本内版本 pin 为执行事实,须与之一致。

## cocotb 环境供给用法

```bash
bash tools/cocotb/setup_cocotb.sh              # 默认 Tsinghua TUNA 镜像
bash tools/cocotb/setup_cocotb.sh https://pypi.org/simple   # 指定镜像
# 单测调试(需 cocotb venv 就绪 + Makefile 于工程内)
bash tools/cocotb/debug_build.sh <TEST_NAME>
```

## 编码要求

脚本铁律(纯 ASCII、无 BOM、无中文)single SSoT 为 `CLAUDE.md` §编码红线;本目录脚本均为纯 ASCII。
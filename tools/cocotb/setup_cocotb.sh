#!/usr/bin/env bash
# cocotb environment setup (WSL Ubuntu, no sudo required):
#   - create ~/cocotb_venv (Ubuntu slim python3 has no ensurepip; bootstrap
#     pip via get-pip.py)
#   - install cocotb==1.9.2: cocotb 2.x requires Verilator>=5.036, but this
#     box's Debian package is 5.020; 1.9.2 is compatible with 5.020
#     (when upgrading cocotb you must upgrade Verilator too)
# Usage: bash setup_cocotb.sh [PyPI mirror, default Tsinghua TUNA]
# Pure ASCII.
set -euo pipefail

MIRROR="${1:-https://pypi.tuna.tsinghua.edu.cn/simple}"
VENV="$HOME/cocotb_venv"
PY="$VENV/bin/python"

if [ ! -x "$PY" ]; then
    echo "== create venv: $VENV =="
    python3 -m venv --without-pip "$VENV"
    echo "== bootstrap pip (get-pip.py) =="
    curl -sS https://bootstrap.pypa.io/get-pip.py -o /tmp/get-pip.py
    "$PY" /tmp/get-pip.py -i "$MIRROR" --quiet
fi

echo "== install cocotb 1.9.2 (mirror: $MIRROR) =="
"$PY" -m pip install -i "$MIRROR" "cocotb==1.9.2" --quiet
"$PY" -c "import cocotb; print('cocotb', cocotb.__version__)"
echo "OK: cocotb ready"

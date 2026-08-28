#!/usr/bin/env bash
# Set up the pinned Python environment used by template validation and cocotb.
# Usage: bash setup_cocotb.sh [PYPI_INDEX] [VENV_DIR]
# Default VENV_DIR: $HOME/cocotb_venv
# The script does not install Verilator; it verifies that Verilator is present.
# Pure ASCII.
set -euo pipefail

MIRROR="${1:-https://pypi.tuna.tsinghua.edu.cn/simple}"
VENV_DIR="${2:-${COCOTB_VENV:-$HOME/cocotb_venv}}"
PYTHON_BIN="$VENV_DIR/bin/python"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REQUIREMENTS_FILE="$SCRIPT_DIR/requirements.txt"
TEMP_DIR="$(mktemp -d)"

cleanup() {
    EXIT_RC=$?
    rm -rf -- "$TEMP_DIR"
    exit "$EXIT_RC"
}
trap cleanup EXIT

for tool in python3 curl make; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: required tool not found: $tool" >&2
        exit 2
    fi
done

if [ ! -f "$REQUIREMENTS_FILE" ]; then
    echo "ERROR: requirements file not found: $REQUIREMENTS_FILE" >&2
    exit 2
fi

if [ ! -x "$PYTHON_BIN" ]; then
    echo "== create venv: $VENV_DIR =="
    python3 -m venv --without-pip "$VENV_DIR"
fi

if ! "$PYTHON_BIN" -m pip --version >/dev/null 2>&1; then
    if "$PYTHON_BIN" -m ensurepip --upgrade >/dev/null 2>&1; then
        echo "== bootstrap pip with ensurepip =="
    else
        GET_PIP_FILE="$TEMP_DIR/get-pip.py"
        echo "== bootstrap pip from pypa.io =="
        curl --fail --show-error --silent --location --retry 3 \
            --proto '=https' --tlsv1.2 \
            https://bootstrap.pypa.io/get-pip.py \
            --output "$GET_PIP_FILE"
        "$PYTHON_BIN" "$GET_PIP_FILE" -i "$MIRROR" --quiet
    fi
fi

echo "== install pinned Python packages (index: $MIRROR) =="
"$PYTHON_BIN" -m pip install --disable-pip-version-check -i "$MIRROR" \
    -r "$REQUIREMENTS_FILE" \
    --quiet

"$PYTHON_BIN" -c "from importlib.metadata import version; print('cocotb', version('cocotb')); print('jsonschema', version('jsonschema')); print('PyYAML', version('PyYAML'))"

if ! command -v verilator >/dev/null 2>&1; then
    echo "ERROR: Verilator is required but was not found in PATH." >&2
    exit 2
fi

verilator --version
echo "OK: template Python and cocotb environment ready"

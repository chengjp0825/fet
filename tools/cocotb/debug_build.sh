#!/usr/bin/env bash
# Debug helper: run one cocotb test and preserve the real make exit code.
# Usage: bash debug_build.sh <TEST_NAME> [COCOTB_DIR]
# The default COCOTB_DIR is <repository>/verification/cocotb.
# Pure ASCII.
set -euo pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    echo "Usage: $0 <TEST_NAME> [COCOTB_DIR]" >&2
    exit 2
fi

TEST_NAME="$1"
case "$TEST_NAME" in
    *[!A-Za-z0-9_.-]* | "")
        echo "ERROR: invalid test name: $TEST_NAME" >&2
        exit 2
        ;;
esac

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
COCOTB_DIR="${2:-$REPO_ROOT/verification/cocotb}"
LOG_FILE="$COCOTB_DIR/build_${TEST_NAME}.log"

if [ ! -d "$COCOTB_DIR" ]; then
    echo "ERROR: cocotb directory not found: $COCOTB_DIR" >&2
    exit 2
fi

if [ ! -f "$COCOTB_DIR/Makefile" ] && \
   [ ! -f "$COCOTB_DIR/makefile" ] && \
   [ ! -f "$COCOTB_DIR/GNUmakefile" ]; then
    echo "ERROR: Makefile not found in: $COCOTB_DIR" >&2
    exit 2
fi

VENV_DIR="${COCOTB_VENV:-$HOME/cocotb_venv}"
export PATH="$VENV_DIR/bin:$PATH"
export SIM=verilator

if make -C "$COCOTB_DIR" TEST="$TEST_NAME" > "$LOG_FILE" 2>&1; then
    MAKE_RC=0
else
    MAKE_RC=$?
fi

echo "make exit=$MAKE_RC"
echo "log: $LOG_FILE"
exit "$MAKE_RC"

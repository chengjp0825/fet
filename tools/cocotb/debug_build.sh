#!/usr/bin/env bash
# Debug helper: run a single cocotb test, full output to build_<TEST>.log
# (readable from Windows side). Pure ASCII.
set -u
cd "$(dirname "$0")"
export PATH="$HOME/cocotb_venv/bin:$PATH"
export SIM=verilator
make TEST="$1" > "build_$1.log" 2>&1
echo "make exit=$?"

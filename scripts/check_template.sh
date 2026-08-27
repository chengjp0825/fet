#!/usr/bin/env bash
# Run static checks plus positive and negative cocotb fixtures.
# Exit 0 only when every template check behaves as expected.
# Pure ASCII.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
FIXTURE_DIR="$REPO_ROOT/template_tests/cocotb"
RUN_DIR="$(mktemp -d)"
TIMEOUT_SECONDS="${TEMPLATE_TEST_TIMEOUT_SECONDS:-120}"
export PYTHONDONTWRITEBYTECODE=1

cleanup() {
    EXIT_RC=$?
    rm -rf -- "$RUN_DIR"
    exit "$EXIT_RC"
}
trap cleanup EXIT

VENV_DIR="${COCOTB_VENV:-$HOME/cocotb_venv}"
if [ -n "${TEMPLATE_PYTHON:-}" ]; then
    PYTHON_BIN="$TEMPLATE_PYTHON"
elif [ -x "$VENV_DIR/bin/python" ]; then
    PYTHON_BIN="$VENV_DIR/bin/python"
else
    PYTHON_BIN="python3"
fi

for tool in bash make timeout verilator; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: required tool not found: $tool" >&2
        exit 2
    fi
done

if [ ! -x "$PYTHON_BIN" ] && ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
    echo "ERROR: Python interpreter not found: $PYTHON_BIN" >&2
    exit 2
fi

PYTHON_DIR="$(cd "$(dirname "$(command -v "$PYTHON_BIN" 2>/dev/null || echo "$PYTHON_BIN")")" && pwd)"
export PATH="$PYTHON_DIR:$PATH"

if ! command -v cocotb-config >/dev/null 2>&1; then
    echo "ERROR: cocotb-config not found for: $PYTHON_BIN" >&2
    exit 2
fi

cd "$REPO_ROOT"

"$PYTHON_BIN" scripts/validate_project.py
"$PYTHON_BIN" scripts/check_template_files.py
bash -n scripts/check_template.sh tools/cocotb/setup_cocotb.sh tools/cocotb/debug_build.sh

verilator --lint-only --language 1364-2001 -Wall \
    template_tests/cocotb/fixtures/pass/counter.v
verilator --lint-only --language 1364-2001 -Wall \
    template_tests/cocotb/fixtures/fail/counter.v

PASS_LOG="$RUN_DIR/pass.log"
PASS_RESULTS="$RUN_DIR/pass-results.xml"
if ! timeout "$TIMEOUT_SECONDS" make -C "$FIXTURE_DIR" TEST=pass \
    SIM_BUILD="$RUN_DIR/pass-build" COCOTB_RESULTS_FILE="$PASS_RESULTS" \
    > "$PASS_LOG" 2>&1; then
    echo "ERROR: positive cocotb fixture did not pass" >&2
    sed -n '1,200p' "$PASS_LOG" >&2
    exit 1
fi

if ! grep -q "ALL PASS" "$PASS_LOG"; then
    echo "ERROR: positive fixture has no success marker" >&2
    exit 1
fi
if grep -Eq '(^|[^A-Za-z0-9_])FAIL(ED|URE)?([ :]|$)|Fatal|TIMEOUT' "$PASS_LOG"; then
    echo "ERROR: positive fixture log contains a failure marker" >&2
    exit 1
fi
if [ ! -f "$PASS_RESULTS" ] || grep -Eq '<(failure|error)([ >])' "$PASS_RESULTS"; then
    echo "ERROR: positive fixture JUnit result is missing or rejected" >&2
    exit 1
fi

NEGATIVE_LOG="$RUN_DIR/negative.log"
NEGATIVE_RESULTS="$RUN_DIR/negative-results.xml"
set +e
timeout "$TIMEOUT_SECONDS" make -C "$FIXTURE_DIR" TEST=fail \
    SIM_BUILD="$RUN_DIR/negative-build" COCOTB_RESULTS_FILE="$NEGATIVE_RESULTS" \
    > "$NEGATIVE_LOG" 2>&1
NEGATIVE_RC=$?
set -e

if [ "$NEGATIVE_RC" -eq 124 ]; then
    echo "ERROR: negative cocotb fixture timed out" >&2
    exit 1
fi
if [ ! -f "$NEGATIVE_RESULTS" ] || ! grep -Eq '<(failure|error)([ >])' "$NEGATIVE_RESULTS"; then
    echo "ERROR: negative fixture produced no failing JUnit evidence" >&2
    exit 1
fi

echo "Positive fixture: PASS"
echo "Negative fixture: rejected by JUnit gate as expected (simulator exit=$NEGATIVE_RC)"
echo "GATE: PASS"
echo "ALL PASS"

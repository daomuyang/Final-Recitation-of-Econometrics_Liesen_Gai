#!/bin/bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STATA_BIN="/Applications/Stata/StataMP.app/Contents/MacOS/stata-mp"
PYTHON_BIN="${PYTHON_BIN:-/opt/homebrew/opt/python@3.13/bin/python3.13}"

if [[ ! -x "$PYTHON_BIN" ]]; then
  PYTHON_BIN="$(command -v python3)"
fi

cd "$PROJECT_ROOT/复现代码"
"$PYTHON_BIN" unpack_original.py
"$STATA_BIN" -q -b do main_replication.do
"$STATA_BIN" -q -b do table9_group_difference.do
"$PYTHON_BIN" verify_results.py

if "$PYTHON_BIN" -c 'import pandas, matplotlib' >/dev/null 2>&1; then
  "$PYTHON_BIN" make_figures.py
else
  echo "Python plotting packages are unavailable; bundled figures will be used."
  test -f "$PROJECT_ROOT/图表/figure1_descriptive.png"
fi

cd "$PROJECT_ROOT/报告"
latexmk -norc -xelatex -interaction=nonstopmode -halt-on-error \
  -outdir=build main.tex
cp build/main.pdf main.pdf

echo "Replication completed. See 复现结果/, 图表/, and 报告/main.pdf."

#!/bin/bash
# OfficeCLI 30 秒冒烟测试：验证 CLI 可用 + 三格式核心能力
# 用法: bash smoke_test.sh [officecli路径，默认从 PATH 找]
set -e
BIN="${1:-officecli}"
command -v "$BIN" >/dev/null 2>&1 || { echo "✗ 未找到 officecli（$BIN）。安装: curl -fsSL https://d.officecli.ai/install.sh | bash"; exit 1; }
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

echo "== version =="
"$BIN" --version

echo "== pptx =="
"$BIN" create "$DIR/s.pptx" >/dev/null
"$BIN" add "$DIR/s.pptx" / --type slide --prop title="Smoke" >/dev/null
"$BIN" view "$DIR/s.pptx" outline | tail -2

echo "== docx =="
"$BIN" create "$DIR/d.docx" >/dev/null
"$BIN" add "$DIR/d.docx" /body --type paragraph --prop text="Hello office" >/dev/null
"$BIN" view "$DIR/d.docx" outline | tail -2

echo "== xlsx 公式求值 =="
"$BIN" create "$DIR/x.xlsx" >/dev/null
"$BIN" set "$DIR/x.xlsx" /Sheet1/B1 --prop value=100 >/dev/null
"$BIN" set "$DIR/x.xlsx" /Sheet1/B2 --prop value=250 >/dev/null
"$BIN" set "$DIR/x.xlsx" /Sheet1/B3 --prop value="=SUM(B1:B2)" >/dev/null
V=$("$BIN" get "$DIR/x.xlsx" /Sheet1/B3 --json | python3 -c "import json,sys; print(json.load(sys.stdin)['data']['results'][0]['format']['computedValue'])")
[ "$V" == "350" ] && echo "  =SUM(B1:B2) -> $V ✓" || { echo "  ✗ 公式求值异常: $V"; exit 1; }

echo "== dump 往返 =="
"$BIN" dump "$DIR/x.xlsx" | head -1

echo "全部通过 ✓"

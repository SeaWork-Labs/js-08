#!/bin/bash
# 检查 OfficeCLI 上游是否有更新（commit SHA + 根 SKILL.md blob SHA + 最新 release）
SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"

if ! command -v curl >/dev/null 2>&1; then
  echo "需要 curl。"; exit 1
fi

API="https://api.github.com/repos/iOfficeAI/OfficeCLI"
H1="User-Agent: officecli-suite-checker"
H2="Accept: application/vnd.github+json"

echo "== 1. 最新 commit =="
LATEST_COMMIT=$(curl -s -H "$H1" -H "$H2" "$API/commits?per_page=1" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d[0]['sha'] if isinstance(d,list) and d else '')" 2>/dev/null)
RECORDED_COMMIT=$(python3 -c "import json;print(json.load(open('$SKILL_DIR/SOURCE.json'))['source']['last_commit_sha'])")
echo "  记录: $RECORDED_COMMIT"
echo "  最新: $LATEST_COMMIT"
[ "$RECORDED_COMMIT" == "$LATEST_COMMIT" ] && echo "  ✓ commit 无变化" || echo "  ⚠ 有新提交，建议同步 official/ 目录（保持逐字保真）"

echo "== 2. 根 SKILL.md blob SHA =="
LATEST_SHA=$(curl -s -H "$H1" -H "$H2" "$API/contents/SKILL.md" | python3 -c "import json,sys; print(json.load(sys.stdin).get('sha',''))" 2>/dev/null)
RECORDED_SHA=$(python3 -c "import json;print(json.load(open('$SKILL_DIR/SOURCE.json'))['source']['root_skill_md_blob_sha'])")
echo "  记录: $RECORDED_SHA"
echo "  最新: $LATEST_SHA"
[ "$RECORDED_SHA" == "$LATEST_SHA" ] && echo "  ✓ SKILL.md 无变化" || echo "  ⚠ 根 SKILL.md 已更新，重新下载 official/SKILL.md 与 subskills/"

echo "== 3. 最新 release =="
LATEST_REL=$(curl -s -H "$H1" -H "$H2" "$API/releases/latest" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('tag_name','') if isinstance(d,dict) else '')" 2>/dev/null)
if [ -n "$LATEST_REL" ]; then
  echo "  最新: $LATEST_REL"
else
  echo "  最新: 获取失败（网络波动或 API 限流，稍后重试即可）"
fi
echo "  备注: 本包蒸馏自 v1.0.149；CLI 自带自动更新，通常无需手动升级"

echo "== 4. 二进制版本（若本机已装）=="
if command -v officecli >/dev/null 2>&1; then
  officecli --version 2>/dev/null | head -1 || true
else
  echo "  本机未安装 officecli（可选：curl -fsSL https://d.officecli.ai/install.sh | bash）"
fi

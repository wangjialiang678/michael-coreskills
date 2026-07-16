#!/usr/bin/env bash
# build.sh — 从本机 ~/.claude/skills 重新同步「公开可复用集」进本仓库 skills/，并自动脱敏。
# 仅在授权机(有源 skill 的 Mac)上跑。上游 skill 走 REFERENCES.md 链接不搬。
# 私密基建 skill(vault/deploy) 在另一个私有仓 michael-coreskills-private。
set -euo pipefail
SRC="$HOME/.claude/skills"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HERE/skills"

# —— 公开可复用集 43 个(我的原创；含 auto-dev/workbench/skill-curator，标注仅CC适配见 MANIFEST) ——
INCLUDE=(
  # 开发/工作流 6
  research auto-dev workbench skill-curator code-review codex-worker
  # 知识 2
  getnote ai-workflow-kb
  # 微信内容 5
  michael-wechat superbrain-wechat md2wechat wechat-article-router wechat-article-extractor
  # moon 内容创作 9
  moon-audio-to-wechat-article moon-content-os moon-creator-voice-guardian
  moon-dialogue-wechat-article-workflow moon-event-recap-to-wechat-md moon-human-ai-collaboration-boundary
  moon-public-profile-deep-report-workflow moon-recruitment-article-workflow moon-spoken-to-html-deck
  # 飞书 18(我为 lark-cli 写的使用规则)
  lark-shared lark-account-switcher lark-doc lark-doc-workflow lark-doc-download lark-base lark-vc lark-drive
  lark-sheets lark-wiki lark-calendar lark-task lark-minutes lark-whiteboard
  lark-openapi-explorer lark-skill-maker lark-workflow-meeting-summary lark-workflow-standup-report
  # 格式工具 2
  md-convert html-to-pdf
  # 会议 1
  tencent-meeting-mcp
)

mkdir -p "$DEST"
copied=0; missing=()
for name in "${INCLUDE[@]}"; do
  if [ -f "$SRC/$name/SKILL.md" ]; then
    rsync -a --delete \
      --exclude node_modules --exclude .venv --exclude .git \
      --exclude __pycache__ --exclude '*.pyc' --exclude '.DS_Store' \
      "$SRC/$name/" "$DEST/$name/"
    copied=$((copied+1))
  else
    missing+=("$name")
  fi
done

# —— 脱敏(公开仓必须干净) ——
find "$DEST" -name '_meta.json' -delete                       # 发布 registry 元数据含 ownerId
grep -rIl "$HOME" "$DEST" 2>/dev/null | while read -r f; do
  sed -i '' "s|$HOME|\$HOME|g" "$f"                            # 去本机绝对路径(含用户名)
done

echo "✅ 同步 $copied/${#INCLUDE[@]} 个 skill 并脱敏 -> $DEST"
[ ${#missing[@]} -gt 0 ] && echo "⚠️ 源缺失: ${missing[*]}"
echo "上游 skill(不搬,见 REFERENCES.md): pptx docx pdf xlsx frontend-design nano-banana"
echo "私密基建 skill(另一私有仓): api-vault server-vault deploy-to-web deploy-project"
echo "大小: $(du -sh "$DEST" 2>/dev/null | cut -f1)"

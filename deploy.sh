#!/usr/bin/env bash
# 一鍵部署到 GitHub Pages（需要已登入的 gh CLI）
# 用法：./deploy.sh [repo 名稱]   預設為 snowman，會建立「公開」repo
set -euo pipefail
cd "$(dirname "$0")"
REPO="${1:-snowman}"

[ -d .git ] || git init -q -b main
git add index.html trends.json README.md LICENSE deploy.sh
git diff --cached --quiet || git commit -q -m "Update snowman"

if git remote get-url origin >/dev/null 2>&1; then
  git push -u origin HEAD:main
else
  gh repo create "$REPO" --public --source=. --remote=origin --push
fi

SLUG="$(gh repo view --json nameWithOwner -q .nameWithOwner)"
if ! gh api "repos/$SLUG/pages" >/dev/null 2>&1; then
  gh api -X POST "repos/$SLUG/pages" -f 'source[branch]=main' -f 'source[path]=/' >/dev/null
fi
echo "完成，約一分鐘後可以看到：$(gh api "repos/$SLUG/pages" -q .html_url)"

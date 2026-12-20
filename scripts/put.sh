#!/usr/bin/env bash
# 追加一条想法到 entries/YYYY-MM.md 并自动 commit + push
set -euo pipefail
cd "$(dirname "$0")/.."

text="${1:-}"
if [[ -z "$text" ]]; then
  echo "用法: scripts/put.sh \"想法内容\"" >&2
  exit 1
fi

# 允许传入带「记录：」前缀的原文，自动剥离
text="${text#记录：}"
text="${text#记录:}"
text="$(echo "$text" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
if [[ -z "$text" ]]; then
  echo "内容为空，未记录" >&2
  exit 1
fi

now=$(date +"%Y-%m-%d %H:%M")
month=$(date +"%Y-%m")
day_heading="## $(date +"%Y-%m-%d %a")"
mkdir -p entries
file="entries/${month}.md"

if [[ ! -f "$file" ]]; then
  printf '# %s\n' "$month" > "$file"
fi

# 当天是否已有日期分节
if ! grep -qxF "$day_heading" "$file"; then
  printf '\n%s\n' "$day_heading" >> "$file"
fi

printf '\n- **%s** %s\n' "${now##* }" "$text" >> "$file"

git add -A
git commit -q -m "note: $(date +%m-%d) ${text:0:40}" || { echo "无变化，未提交"; exit 0; }
HTTPS_PROXY="${HTTPS_PROXY:-http://127.0.0.1:7890}" git push -q origin HEAD 2>&1 | tail -3
echo "已记录并推送：$now $text"
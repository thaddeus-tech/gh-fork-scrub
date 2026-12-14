#!/usr/bin/env bash
set -euo pipefail

MODE="${1:---dry-run}"
LIMIT=1000

if ! command -v gh >/dev/null 2>&1; then
  echo "❌ gh not installed. Run: pkg install gh"
  exit 1
fi

echo "🔍 Fetching forks..."
LIST=$(gh repo list --fork --limit "$LIMIT" --json nameWithOwner,isFork \
  --jq '.[] | select(.isFork) | .nameWithOwner')

if [ -z "$LIST" ]; then
  echo "✅ No forked repositories found."
  exit 0
fi

COUNT=$(printf '%s\n' "$LIST" | wc -l | tr -d ' ')
echo ""
echo "Forked repositories ($COUNT):"
printf '%s\n' "$LIST"
echo ""

if [ "$MODE" != "--apply" ]; then
  echo "🧪 DRY RUN — nothing deleted."
  echo "Run with --apply to delete these forks."
  exit 0
fi

read -r -p "Type YES to permanently delete $COUNT forks: " CONFIRM
[ "$CONFIRM" = "YES" ] || { echo "❎ Cancelled."; exit 0; }

printf '%s\n' "$LIST" | while IFS= read -r repo; do
  echo "🗑️  Deleting $repo ..."
  if gh repo delete "$repo" --yes >/dev/null 2>&1; then
    echo "   ✅ Deleted"
  else
    echo "   ❌ Failed (run: gh auth refresh -h github.com -s delete_repo)"
  fi
done

echo "Done."

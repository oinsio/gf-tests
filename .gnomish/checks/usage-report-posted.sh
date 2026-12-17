#!/bin/sh
# The usage-report stage's check: the task's open pull request carries the marked usage comment.
# Runs in a fresh box made from the attempt commit. A failed GitHub query exits 126, which the
# factory reads as "cannot verify", an infrastructure failure that burns no attempt.
repo=$(sed -n 's/^[[:space:]]*repo:[[:space:]]*//p' "$GNOMISH_LAW_DIR/config.yaml" | head -1)
branch=$(git branch --show-current)
marker='<!-- gnomish:usage-report -->'
if ! number=$(gh pr list --repo "$repo" --head "$branch" --base main --state open --json number --jq '.[0].number // empty' 2>&1); then
  echo "cannot verify: gh pr list failed: $number"
  exit 126
fi
[ -n "$number" ] || { echo "no open pull request from $branch into main; the deliver stage opens it"; exit 1; }
if ! found=$(gh api "repos/$repo/issues/$number/comments" --paginate \
    --jq ".[] | select(.body | startswith(\"$marker\")) | .body" 2>&1); then
  echo "cannot verify: listing the comments of pull request #$number failed: $found"
  exit 126
fi
if ! printf '%s\n' "$found" | grep -qx '## Factory usage'; then
  echo "pull request #$number has no usage report"
  exit 1
fi

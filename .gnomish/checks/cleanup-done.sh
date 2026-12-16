#!/bin/sh
# The cleanup stage's check: fails while any path that .gnomish/cleanup-paths lists is still in
# the attempt commit. It runs in a fresh box made from that commit, so it sees exactly what the
# task branch carries. Like the command, it reads the list from the law directory.
set -u

list="${GNOMISH_LAW_DIR:-.gnomish}/cleanup-paths"
[ -f "$list" ] || { echo "cleanup-done: no $list, nothing to check"; exit 0; }

left=""
while IFS= read -r line || [ -n "$line" ]; do
    path=$(printf '%s' "$line" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
    case "$path" in ''|'#'*) continue ;; esac
    if [ -e "$path" ] || [ -L "$path" ]; then
        left="$left $path"
    fi
done < "$list"

if [ -n "$left" ]; then
    echo "cleanup-done: still on the task branch:$left"
    exit 1
fi
echo "cleanup-done: no working files left on the task branch"
exit 0

#!/bin/sh
# The cleanup stage's command: deletes from the task working copy every path that
# .gnomish/cleanup-paths lists and that exists, so the factory's round commit removes it from the
# task branch and the pull request no longer carries it.
#
# It reads the list from the law directory ($GNOMISH_LAW_DIR), the read-only copy of the task's
# base, so no stage of the task can change what gets cleaned. A path that is already gone is
# fine. A path that cannot be deleted is reported and the command exits 1: the stage's check
# would fail on it anyway, and a task whose branch still carries working files should stop
# rather than reach review that way.
#
# Runs from the working copy root, in the box or on the host. POSIX sh.
set -u

list="${GNOMISH_LAW_DIR:-.gnomish}/cleanup-paths"
say() { echo "cleanup: $*"; }

if [ ! -f "$list" ]; then
    say "no $list, nothing to clean"
    exit 0
fi

status=0
removed=0
while IFS= read -r line || [ -n "$line" ]; do
    path=$(printf '%s' "$line" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
    case "$path" in
        ''|'#'*) continue ;;
        /*|*..*) say "skipping '$path': only paths inside the repository are allowed"; status=1; continue ;;
    esac
    if [ -e "$path" ] || [ -L "$path" ]; then
        if rm -rf -- "$path"; then
            say "removed $path"
            removed=$((removed + 1))
        else
            say "cannot remove $path"
            status=1
        fi
    fi
done < "$list"

say "$removed path(s) removed"
exit "$status"

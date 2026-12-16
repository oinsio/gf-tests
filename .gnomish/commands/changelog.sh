#!/bin/sh
# The changelog stage's command: records every archived OpenSpec change that CHANGELOG.md does
# not mention yet, one line each — date, change name, the first line of its proposal's Why
# section, and the task's issue.
#
# It never fails the stage. A command stage that exits non-zero is retried with the checks'
# feedback, which a command cannot read, and then parks the task; a changelog line is not worth
# stopping a task for. So every problem is a warning on stdout and the exit is 0. Running it
# twice adds nothing the second time: a change already named in the file is skipped.
#
# Runs from the working copy root, in the box or on the host. POSIX sh, no tools beyond the
# base image's.
set -u

file=CHANGELOG.md
archive=openspec/changes/archive

say() { echo "changelog: $*"; }

if [ ! -d "$archive" ]; then
    say "warning: no $archive directory, nothing to record"
    exit 0
fi

if [ ! -f "$file" ]; then
    if ! printf '%s\n\n%s\n\n' '# Changelog' \
        'One line per archived OpenSpec change, appended by the factory'"'"'s `changelog` stage.' > "$file"; then
        say "warning: cannot create $file, nothing recorded"
        exit 0
    fi
fi

issue=$(sed -n 's/.*"taskId":"[^"#]*#\([0-9][0-9]*\)".*/\1/p' .gnomish-task/task.json 2>/dev/null | head -1)

added=0
for dir in "$archive"/*/; do
    [ -d "$dir" ] || continue
    base=$(basename "$dir")
    day=$(printf '%s' "$base" | cut -c1-10)
    name=$(printf '%s' "$base" | cut -c12-)
    if [ -z "$name" ]; then
        say "warning: $base is not <date>-<name>, skipped"
        continue
    fi
    if grep -q -F -- "\`$name\`" "$file"; then
        continue
    fi
    # The first sentence of the Why section's first paragraph, its wrapped lines joined.
    why=$(awk '/^## Why/ { inside = 1; next }
               inside && /^## / { exit }
               inside && NF { para = para (para ? " " : "") $0; next }
               inside && para { exit }
               END { print para }' "$dir/proposal.md" 2>/dev/null \
        | sed 's/\([.!?]\) .*/\1/' | cut -c1-200)
    [ -n "$why" ] || why="(proposal.md has no Why section)"
    line="- $day \`$name\` — $why"
    [ -n "$issue" ] && line="$line (#$issue)"
    if ! printf '%s\n' "$line" >> "$file"; then
        say "warning: cannot append to $file, stopped after $added entries"
        exit 0
    fi
    added=$((added + 1))
    say "recorded $name"
done

say "$added entries added"
exit 0

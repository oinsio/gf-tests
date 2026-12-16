#!/bin/sh
# A verify check that always passes. For a stage whose result there is nothing to check — the
# changelog stage records a line and never fails — while this project keeps every stage with at
# least one check. The factory itself accepts a stage with no checks at all.
#
# It lives in .gnomish/, so the factory runs it from the law directory ($GNOMISH_LAW_DIR), a
# read-only copy taken from the task's base: the gnome cannot edit the copy that runs.
echo "always-pass: this stage has nothing to verify"
exit 0

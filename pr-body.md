The application keeps every greeting it saves in `greetings.txt`, and until now the only way to reset that history was to edit or delete the file by hand. This change adds a `--clear` flag. Launching the application with `--clear` removes every saved greeting from `greetings.txt`, prints how many were removed, and exits. It deletes immediately, with no confirmation prompt, because the application is also run from scripts and specs, where an interactive prompt would block the run. The flag is handled in `HelloWorld.main` before the `--stats` check, so if both flags are given, `--clear` wins. The deletion itself lives in a new `GreetingClear` class that follows the same shape as `GreetingStats`.

Before: there is no way to clear the saved history from the application; the file has to be edited or removed manually.

After: `java ... HelloWorld --clear` prints `Removed N greetings.` (or `Removed 1 greeting.` for a single entry), leaves the file empty, and exits. It shows no greeting, no history and no save prompt. If `greetings.txt` is missing or already empty, the file is not created or rewritten and the output reports zero removed. The normal greeting flow and `--stats` are unchanged.

Verification: the new Spock specification `GreetingClearSpec` (`src/test/groovy/com/example/GreetingClearSpec.groovy`) covers removing several greetings and reporting the count, the singular message for one greeting, not creating a missing file, reporting zero for an empty file. It runs as part of `./gradlew test`.

Specification: the archived OpenSpec change is at `openspec/changes/archive/2026-12-17-add-clear-flag/` (proposal, design, tasks and the `greeting-clear` spec), and the resulting capability spec is at `openspec/specs/greeting-clear/spec.md`.

Refs #70

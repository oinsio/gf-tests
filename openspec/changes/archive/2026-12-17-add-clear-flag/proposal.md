## Why

Saved greetings accumulate in `greetings.txt` with no way to reset them except editing or deleting the file by hand. Users want a one-step way to wipe the history.

## What Changes

- Launching the application with `--clear` removes every saved greeting from `greetings.txt`, prints how many were removed, and exits.
- `--clear` shows no greeting, no history and no save prompt.
- `--clear` deletes immediately, without asking for confirmation.

## Capabilities

### New Capabilities
- `greeting-clear`: the `--clear` flag that deletes the saved greeting history and reports the count.

### Modified Capabilities

## Non-goals

- No confirmation prompt, no `--force`/`--yes` flags, no backup or undo.
- No partial deletion (by name, date or count).
- No change to the normal greeting flow or to `--stats`.

## Impact

- `src/main/java/com/example/HelloWorld.java` (argument handling in `main`), possibly a small new class beside `GreetingStats`.
- New Spock spec under `src/test/groovy/com/example/`.

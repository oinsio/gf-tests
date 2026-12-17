## Context

`HelloWorld.main` already dispatches `--stats` to `GreetingStats.run(out, file)` before the normal flow. `--clear` follows the same pattern.

## Goals / Non-Goals

**Goals:**
- Add `--clear` as specified in `specs/greeting-clear/spec.md`.

**Non-Goals:**
- Confirmation, backups, partial deletion, changes to `--stats` or the normal flow.

## Decisions

### Decision: Does `--clear` ask for confirmation?
Question: should `--clear` ask the user to confirm before deleting, or delete right away?
Choice: **delete right away.** It prints the count and exits, with no prompt. The task asks for no confirmation prompt, and the application is run from scripts and Spock specs, so no new interactive prompt is added.

### Decision: Mechanics
- Add `GreetingClear.run(PrintStream out, Path file)` (same shape as `GreetingStats`) and call it from `main` before the `--stats` check, so `--clear` wins.
- Count with `Files.readAllLines(file).size()` when the file exists, otherwise 0. If the count is above 0, truncate the file with `Files.writeString(file, "")`. A missing or empty file is not touched.
- Message is `Removed 1 greeting.` for 1, otherwise `Removed N greetings.`.

## Risks / Trade-offs

- Deletion is irreversible and unconfirmed; this is accepted by the decision above.

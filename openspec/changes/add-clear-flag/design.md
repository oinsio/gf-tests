## Context

`HelloWorld.main` already dispatches `--stats` to `GreetingStats.run(PrintStream, Path)` before the normal flow. `--clear` follows the same pattern. History is read with `HelloWorld.readHistory(Path)`.

## Goals / Non-Goals

**Goals:** `--clear` empties `greetings.txt`, reports the count, exits. **Non-goals:** see proposal.

## Decisions

### Decision: delete immediately, no confirmation
- **Question:** Should `--clear` ask the user to confirm before deleting, or delete right away?
- **Choice:** Delete right away. No prompt; print the count and exit.
- **Why:** The task describes remove, exit and report a count, and asks for no prompt. The application is driven by scripts and Spock specs, so adding no new interactive prompt is preferred.

### Decision: output wording and file state
- Output is `Removed N greetings.` (`Removed 1 greeting.` for one, `Removed 0 greetings.` for none).
- Count = number of lines returned by `readHistory`.
- An existing file is truncated to empty (not deleted); a missing file is left missing.

### Decision: dispatch
Add `--clear` detection in `main` next to `--stats`, delegating to a `static void clear(PrintStream out, Path file)` (in `HelloWorld` or a small `GreetingClear` class, mirroring `GreetingStats`), then return. Simplicity over abstraction. If both `--stats` and `--clear` are given, `--stats` (checked first) wins, since existing code checks it first; this is an unspecified corner and not part of the requirements.

## Risks / Trade-offs

- Deletion is irreversible and unconfirmed; accepted per the decision above.

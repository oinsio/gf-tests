## Why

Users can accumulate saved greetings in `greetings.txt` but have no way to reset the history other than editing or deleting the file by hand. A `--clear` flag gives a one-step reset.

## What Changes

- Launching the application with `--clear` removes every saved greeting from `greetings.txt`, prints how many were removed, and exits.
- No greeting, history listing or save prompt is shown in that mode.
- Deletion happens immediately, with no confirmation prompt (see design Decisions).

## Capabilities

### New Capabilities
- `greeting-clear`: the `--clear` flag that deletes the saved greeting history and reports the count.

### Modified Capabilities

(none)

## Non-goals

- No confirmation prompt, no `--force` flag, no backup of removed greetings.
- No selective deletion (e.g. only some greetings).
- No change to `--stats` or the normal greet-and-save flow.

## Impact

- `src/main/java/com/example/HelloWorld.java` (argument dispatch in `main`), plus a small clear routine (possibly a new class beside `GreetingStats`).
- Specs: `HelloWorldSpec.groovy` and a new `GreetingClearSpec.groovy` under `src/test/groovy/com/example/`.

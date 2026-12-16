## Why

Users who only want to recall the last greeting they saved must currently run the full interactive flow (greeting, history, save prompt). A `--last` flag gives a quick, non-interactive lookup, like `--stats` does for statistics.

## What Changes

- Launching with `--last` prints the most recently saved greeting from `greetings.txt` and exits, without the usual greeting, history listing or save prompt.
- When nothing has been saved yet (file missing or empty), a message saying so is printed and the application exits.
- Whether the printed line includes the save timestamp is an implementation choice, not specified.

## Capabilities

### New Capabilities
- `last-greeting`: the `--last` flag that prints the most recently saved greeting, or reports that none exists.

### Modified Capabilities

## Non-Goals

- No changes to saving, history display or `--stats`.
- No option to select other than the latest greeting.

## Impact

- `src/main/java/com/example/HelloWorld.java` (argument handling in `main`).
- New Spock spec under `src/test/groovy/com/example/`.

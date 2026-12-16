## Context

`HelloWorld.main` already short-circuits on `--stats` by delegating to `GreetingStats.run(PrintStream, Path)`. History is read with `HelloWorld.readHistory(Path)` (empty list when the file is missing), and `greetingText(line)` strips the timestamp prefix.

## Goals / Non-Goals

**Goals:**
- Add `--last` following the `--stats` pattern, testable with an injected `PrintStream` and `Path`.

**Non-Goals:**
- No change to saving or history display.

## Decisions

- Add a package-private `static void printLast(PrintStream out, Path file)` (in `HelloWorld` or a small sibling class) and call it from `main` when args contain `--last`, then return. Reuses `readHistory`; mirrors `--stats`.
- Last greeting = last line of the file; blank trailing lines are ignored, so a file with only blank lines counts as empty.
- Timestamp display is the implementer's choice (either the raw line or `greetingText(line)` is acceptable); tests must not assert on its presence or absence, only that the greeting text appears.
- Empty message: `No greeting has been saved yet.`
- If both `--stats` and `--last` are given, existing `--stats` precedence is kept (checked first).

## Risks / Trade-offs

- [Greeting text containing a name interpreted as part of the greeting when `--last` is combined with names] → `--last` short-circuits before name handling, as `--stats` does.

## 1. Clear routine

- [x] 1.1 Add `clear(PrintStream out, Path file)` that counts lines via `HelloWorld.readHistory(Path)`, truncates an existing file to empty (never creating a missing one), and prints `Removed N greetings.` / `Removed 1 greeting.`. Verified by `src/test/groovy/com/example/GreetingClearSpec.groovy` (several, one, legacy lines, empty file, missing file).

## 2. Dispatch

- [x] 2.1 In `HelloWorld.main`, detect `--clear` in `args` and call the clear routine on `greetings.txt`, then return without greeting, history, save prompt or reading stdin. Verified by `src/test/groovy/com/example/HelloWorldSpec.groovy` (output is exactly the count line; works with empty stdin).

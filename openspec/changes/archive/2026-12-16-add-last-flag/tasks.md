## 1. Last greeting lookup

- [x] 1.1 Add `printLast(PrintStream, Path)` that prints the last saved greeting; verify in `src/test/groovy/com/example/LastGreetingSpec.groovy` with a multi-line file (output contains the last greeting, not earlier ones, file unchanged).
- [x] 1.2 Print `No greeting has been saved yet.` for a missing, empty or blank-only file and do not create the file; verify in `LastGreetingSpec.groovy`.

## 2. Wire the flag

- [x] 2.1 In `main`, handle `--last` (after `--stats`) by calling `printLast` and returning before the interactive flow; verify in `LastGreetingSpec.groovy` that output has no `Greeting history:`, `This is greeting number` or `Save greeting to file?`.
- [x] 2.2 Run `./gradlew test` and confirm all specs, including existing `HelloWorldSpec` and `GreetingStatsSpec`, pass.

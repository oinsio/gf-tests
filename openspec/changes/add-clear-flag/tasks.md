## 1. Clear behaviour

- [ ] 1.1 Add `GreetingClear.run(PrintStream, Path)` that counts lines, truncates the file when the count is above 0, and prints `Removed N greetings.` / `Removed 1 greeting.`. Verify: new `src/test/groovy/com/example/GreetingClearSpec.groovy` covers several greetings, one greeting, missing file (not created), and empty file.
- [ ] 1.2 Wire `--clear` into `HelloWorld.main` before `--stats`, so it exits without the greeting, history or save prompt and wins over `--stats`. Verify: `GreetingClearSpec.groovy` checks the output is only the removal message, and `--clear --stats` clears and prints no statistics.
- [ ] 1.3 Run `./gradlew test`. Verify: all specs, including `HelloWorldSpec.groovy` and `GreetingStatsSpec.groovy`, pass.

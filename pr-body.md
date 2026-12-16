Users who save greetings to `greetings.txt` have no way to reset that history except editing or deleting the file by hand. This change adds a `--clear` launch argument that does the reset in one step. When the application is started with `--clear`, it removes every saved greeting from `greetings.txt`, prints how many were removed, and exits. The normal greeting, history listing and save prompt are skipped, and standard input is not read. Deletion is immediate with no confirmation prompt; this was a deliberate choice, since the application is driven from scripts and specs and a new interactive prompt would get in the way. An existing file is emptied rather than deleted, and a missing file stays missing. The `--clear` dispatch sits beside the existing `--stats` check in `HelloWorld.main`, and the clearing logic reuses `readHistory` to count the greetings.

Before this change, `--clear` was not recognised: `HelloWorld.main` treated it as part of the name, so launching with `--clear` greeted `Hello, --clear!` and went on to the save prompt. After this change:

- `--clear` with 3 saved greetings prints `Removed 3 greetings.` and leaves `greetings.txt` with no greetings.
- `--clear` with 1 saved greeting prints `Removed 1 greeting.`
- `--clear` with no file, or an empty file, prints `Removed 0 greetings.`; a missing file is not created.
- No greeting, history or save prompt is shown in that mode.

Verification: the behaviour is covered by the Spock specs `src/test/groovy/com/example/GreetingClearSpec.groovy` (count and singular wording, legacy untimestamped lines, empty and missing file, no file creation) and the `--clear` case in `src/test/groovy/com/example/HelloWorldSpec.groovy` (no greeting read or printed, input not consumed). Run them with `./gradlew test`.

The reasoning and the requirements are in the archived OpenSpec change at `openspec/changes/archive/2026-12-16-add-clear-flag/` (proposal, design, and the `greeting-clear` spec).

Refs #67

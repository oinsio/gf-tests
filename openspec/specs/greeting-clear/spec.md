# greeting-clear Specification

## Purpose
Provide a `--clear` launch flag that deletes all saved greetings from `greetings.txt` without confirmation, reports how many were removed, and exits without the normal greeting flow.

## Requirements

### Requirement: Clear removes all saved greetings
When the application is launched with the `--clear` argument, it SHALL remove every saved greeting from `greetings.txt` immediately, without asking for confirmation, print how many greetings were removed, and exit. After the run `greetings.txt` SHALL contain no greetings. The count is the number of greetings (lines) that were in the file before clearing.

#### Scenario: Several saved greetings
- **WHEN** the application is launched with `--clear` and `greetings.txt` contains 3 greetings
- **THEN** the output is `Removed 3 greetings.`
- **THEN** `greetings.txt` contains no greetings

#### Scenario: Exactly one saved greeting
- **WHEN** the application is launched with `--clear` and `greetings.txt` contains 1 greeting
- **THEN** the output is `Removed 1 greeting.`
- **THEN** `greetings.txt` contains no greetings

#### Scenario: Legacy lines without timestamp
- **WHEN** the application is launched with `--clear` and `greetings.txt` contains 2 lines, one timestamped and one legacy line without a timestamp
- **THEN** the output is `Removed 2 greetings.`
- **THEN** `greetings.txt` contains no greetings

### Requirement: Clear with nothing saved
When the application is launched with `--clear` and `greetings.txt` does not exist or is empty, it SHALL print `Removed 0 greetings.` and exit. A missing file SHALL NOT be created.

#### Scenario: File does not exist
- **WHEN** the application is launched with `--clear` and `greetings.txt` does not exist
- **THEN** the output is `Removed 0 greetings.`
- **THEN** `greetings.txt` still does not exist

#### Scenario: File is empty
- **WHEN** the application is launched with `--clear` and `greetings.txt` exists and is empty
- **THEN** the output is `Removed 0 greetings.`

### Requirement: Clear skips the normal flow
When launched with `--clear`, the application SHALL NOT print a greeting, the greeting history, the greeting number, or the save prompt, and SHALL NOT read from standard input. The only output is the removed-count line.

#### Scenario: No greeting, history or prompt
- **WHEN** the application is launched with `--clear` and `greetings.txt` contains 2 greetings
- **THEN** the output is exactly `Removed 2 greetings.`
- **THEN** the output contains no `Hello`, no `Greeting history:` and no `Save greeting to file?`

#### Scenario: Clear is not confirmed interactively
- **WHEN** the application is launched with `--clear` and standard input is empty
- **THEN** the greetings are removed anyway and the removed-count line is printed

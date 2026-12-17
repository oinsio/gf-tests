# greeting-clear Specification

## Purpose
Lets users delete the whole saved greeting history from `greetings.txt` with one flag, without editing the file by hand.

## Requirements

### Requirement: Clear removes every saved greeting
When the application is launched with the `--clear` argument, it SHALL remove every saved greeting from `greetings.txt` immediately, without asking for confirmation, print how many greetings were removed, and exit. The count is the number of lines in `greetings.txt`. The file is left in place and empty. The message is `Removed N greetings.`, or `Removed 1 greeting.` when N is 1.

#### Scenario: Several saved greetings
- **WHEN** the application is launched with `--clear` and `greetings.txt` contains 3 lines
- **THEN** the output is `Removed 3 greetings.`
- **THEN** `greetings.txt` contains no greetings
- **THEN** the application exits without reading any input

#### Scenario: One saved greeting
- **WHEN** the application is launched with `--clear` and `greetings.txt` contains 1 line
- **THEN** the output is `Removed 1 greeting.`
- **THEN** `greetings.txt` contains no greetings

### Requirement: Clear with nothing saved
When `--clear` is used and `greetings.txt` does not exist or is empty, the application SHALL print `Removed 0 greetings.`, create no file, change no existing file, and exit.

#### Scenario: Missing file
- **WHEN** the application is launched with `--clear` and `greetings.txt` does not exist
- **THEN** the output is `Removed 0 greetings.`
- **THEN** `greetings.txt` still does not exist

#### Scenario: Empty file
- **WHEN** the application is launched with `--clear` and `greetings.txt` exists and is empty
- **THEN** the output is `Removed 0 greetings.`

### Requirement: Clear skips the normal greeting flow
With `--clear`, the application SHALL NOT print the greeting, the greeting history, the greeting number or the save prompt, and SHALL print nothing other than the removal message.

#### Scenario: No usual output
- **WHEN** the application is launched with `--clear` and `greetings.txt` contains saved greetings
- **THEN** the output consists only of the removal message line

### Requirement: Clear takes precedence over other flags
When `--clear` appears together with `--stats`, the application SHALL behave as for `--clear` alone and SHALL NOT print statistics.

#### Scenario: Clear combined with stats
- **WHEN** the application is launched with `--clear --stats` and `greetings.txt` contains 2 lines
- **THEN** the output is `Removed 2 greetings.`
- **THEN** `greetings.txt` contains no greetings

# last-greeting Specification

## Purpose
Lets users see the most recently saved greeting from `greetings.txt` without going through the interactive greeting flow.

## Requirements

### Requirement: Last flag prints the most recent saved greeting
When the application is launched with the `--last` argument and `greetings.txt` contains at least one saved greeting, the application SHALL print the most recently saved greeting (the last line of the file) and exit. It SHALL NOT print the usual greeting, the greeting history or the save prompt, and SHALL NOT modify `greetings.txt`. The output MAY include the time the greeting was saved; this requirement does not decide it.

#### Scenario: Several saved greetings
- **WHEN** the application is launched with `--last` and `greetings.txt` contains `Hello, World!` followed by `Hello, Alice!` as the later entry
- **THEN** the output contains `Hello, Alice!`
- **THEN** the output does not contain the earlier greeting `Hello, World!`

#### Scenario: Interactive output is suppressed
- **WHEN** the application is launched with `--last` and `greetings.txt` contains at least one greeting
- **THEN** the output does not contain `Greeting history:`, `This is greeting number` or `Save greeting to file?`
- **THEN** `greetings.txt` is unchanged

### Requirement: Last flag reports when nothing has been saved
When the application is launched with `--last` and no greeting has been saved (`greetings.txt` does not exist or is empty), the application SHALL print a message stating that no greeting has been saved yet and exit, without the usual greeting, history or save prompt.

#### Scenario: No greetings file
- **WHEN** the application is launched with `--last` and `greetings.txt` does not exist
- **THEN** the output states that no greeting has been saved yet
- **THEN** the output does not contain `Save greeting to file?`
- **THEN** no `greetings.txt` is created

#### Scenario: Empty greetings file
- **WHEN** the application is launched with `--last` and `greetings.txt` is empty
- **THEN** the output states that no greeting has been saved yet

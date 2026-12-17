# Changelog

One line per archived OpenSpec change, appended by the factory's `changelog` stage.

- 2026-09-04 `add-cli-greeting-name` — The application always prints and records `Hello, World!`, regardless of who is running it.
- 2026-09-04 `limit-greeting-history-display` — The greeting history is printed in full on every run.
- 2026-09-04 `reverse-greeting-history-display` — The greeting history is printed oldest-first, so the most recent entry — the one the user just cares about most — ends up buried at the bottom of the block.
- 2026-09-08 `add-greeting-stats` — Users who have been saving greetings to `greetings.txt` have no way to see a summary of what has accumulated there without opening the file themselves.
- 2026-09-08 `add-greeting-timestamp` — Saved greetings in `greetings.txt` currently carry no record of when they were saved, so the history is just a list of messages with no sense of when each one happened.
- 2026-12-17 `add-clear-flag` — Saved greetings accumulate in `greetings.txt` with no way to reset them except editing or deleting the file by hand. (#70)

# Changelog stage

This stage has no agent. Its executor is of type `command`: the factory runs
`.gnomish/commands/changelog.sh` over the task working copy, and nobody reads this file. It
exists only because the pipeline loader requires an `instructions` field on every stage.

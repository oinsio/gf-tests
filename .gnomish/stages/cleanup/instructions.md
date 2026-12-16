# Cleanup stage

This stage has no agent. Its executor is of type `command`: the factory runs
`.gnomish/commands/cleanup.sh` over the task working copy, and nobody reads this file. It
exists only because the pipeline loader requires an `instructions` field on every stage.

The command deletes the working files listed in `.gnomish/cleanup-paths`, the files earlier
stages needed for their own work but that must not reach main when the pull request is merged.

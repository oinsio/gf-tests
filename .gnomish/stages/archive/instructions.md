# Archive stage

This stage has no agent. Its executor is of type `command`: the factory runs the shell
command declared as `executor.command` in `stage.yaml` over the task working copy, and
nobody reads this file. It exists only because the pipeline loader still requires an
`instructions` field on every stage (see `gnomish-errors/01-command-stage-requires-instructions.md`).

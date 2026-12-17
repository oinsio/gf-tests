# Usage-report stage

This stage has no agent. Its executor is of type `command`: the factory runs
`.gnomish/commands/usage-report.sh` over the task working copy, and nobody reads this file. It
exists only because the pipeline loader requires an `instructions` field on every stage.

The command reads the usage the factory recorded for every round on the task branch and posts
it as one comment on the task's pull request: wall time, tokens and cost per stage, role and model.

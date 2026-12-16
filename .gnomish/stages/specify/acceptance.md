# Acceptance criteria for the specify stage

Under `openspec/changes/` there is exactly one non-archived change directory,
holding the artifacts the `spec-driven` schema requires: `proposal.md`, spec
deltas under `specs/`, `design.md` and `tasks.md`. A change with no behavioural
delta may set `skip_specs: true` in its `.openspec.yaml` instead of shipping a
spec delta — but only when the task genuinely changes no behaviour.

- The proposal states why the change is needed and what changes, and its
  Capabilities section matches the spec files actually written.
- The specs describe observable behaviour, not implementation steps.
- `tasks.md` covers everything the proposal promises, in an order one
  implementer can follow, each task independently verifiable and naming the
  Spock spec that proves it.
- The change is scoped to the task and nothing beyond it.
- The specs settle every behaviour a user could observe. A requirement that
  leaves an observable behaviour to the implementer ("either is acceptable",
  "implementation choice", "MAY ... this requirement does not decide it") fails
  this criterion: such a point is a question for the stage's arbiter, not a
  hand-off. When the task text says a point is open, the spec must settle it,
  and `design.md` must record the decision under Decisions.
- This stage wrote specifications only: the diff touches `openspec/` and
  nothing else — no `src/`, no build files.

Judge by reading the change directory and the diff only. Do not run the build,
the tests, or the OpenSpec CLI: `openspec validate --changes --strict` has
already been run as a separate check before you, and a passing validation is a
precondition of your review, not part of it.

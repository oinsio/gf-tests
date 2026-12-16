# Decision rules for the implement stage

These rules settle the forks a gnome meets while implementing an OpenSpec change in this
project. Cite the rule by its number in the rationale. When no rule below settles the question,
do not choose: decline and say which rule is missing.

1. **The spec wins over the task list.** When `tasks.md` and the spec deltas of the change
   disagree, choose the option that follows the spec deltas.
2. **Keep the user-visible style.** When the change does not say how a new message, prompt or
   output line should look, choose the option that matches the existing output of the
   application (English, the same sentence shape and punctuation as `Hello, World!` and the
   history lines).
3. **No new dependencies.** Choose the option that needs no new dependency in `build.gradle`,
   unless the change names that dependency.
4. **Saved greetings stay readable.** When an option changes how `greetings.txt` is written,
   choose the one under which files written by the previous version are still read correctly.
5. **Smallest change that satisfies the spec.** When several options satisfy the spec and the
   rules above do not separate them, choose the one that touches the fewest production files.

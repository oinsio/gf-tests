# Decision rules for the specify stage

These rules settle the forks a gnome meets while turning a task into an OpenSpec change for this
project: what the new behaviour is, where the task leaves it open. Cite the rule by its number in
the rationale. When no rule below settles the question, do not choose: decline and say which rule
is missing.

1. **The task's own words win.** When the task text says how something behaves, choose the option
   that follows it, even if another option looks better.
2. **Behave like the existing flags.** When the task does not say how a new flag or command
   behaves in some situation (another flag given with it, `greetings.txt` missing or empty, a bad
   argument), choose the option that matches what the requirements in `openspec/specs/` already
   say the flags already specified there (such as `--stats`) do in the same situation.
3. **Never ask the user at a prompt the task did not ask for.** The application is run from
   scripts and from Spock specs as well as by hand. Choose the option that adds no new
   interactive prompt or confirmation, unless the task asks for one.
4. **Keep existing requirements.** Choose the option under which every requirement already in
   `openspec/specs/` stays true as written.
5. **Narrowest scope.** When it is unclear whether something belongs to the task, choose the
   option that leaves it out of this change.

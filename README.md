# Gnomish Factory tests

Sandbox project for testing Java/Gradle/Spock setup for https://github.com/oinsio/gnomish-factory.

## Technologies

- Java 25 — pinned twice, and both are load-bearing: the `java {}` toolchain in
  `build.gradle` picks the JDK that compiles the sources, and
  `gradle/gradle-daemon-jvm.properties` pins the Gradle daemon itself. Without the second one,
  a machine whose default `java` is newer cannot even compile this Groovy build script (Gradle
  9.7 bundles Groovy 4.0.32, which cannot read Java 27 class files). Neither pin needs
  `JAVA_HOME`; `./gradlew -q javaToolchains` shows which JDKs Gradle can find.
- Gradle 9.7
- Spock Framework 2.4 + Groovy 4.0
- OpenSpec (spec-driven development)

## Run application

```bash
./gradlew run
```

or

```bash
./gradlew installDist -q
./build/install/gf-tests/bin/gf-tests

./build/install/gf-tests/bin/gf-tests Alice
```

Prints `Hello, World!`.

## Features

- Prints the `Hello, World!` greeting.
- Shows the history of previously saved greetings on each run.
- Reports the sequence number of the current greeting (e.g. "This is greeting number 3.").
- Prompts the user whether to save the greeting, accepting `yes`/`y`/`да` as confirmation.
- Appends confirmed greetings to `greetings.txt`, preserving prior entries.
- `HelloWorld#greet(name)` builds a personalized greeting message.

## Factory setup

The factory runs from `gnomish.jar`, built from gnomish-factory's `main`
(`./gradlew :bootstrap:bootJar`, then copy `bootstrap/build/libs/bootstrap-0.0.0-dev.jar` here as
`gnomish.jar`). `./gnomish` wraps it and adds `--dir=<this clone>`. Everything the factory keeps
on this machine lives in its home, `~/.gnomish`; nothing of it is passed on the command line.

1. The clone must be on git's reftable ref backend, and registered once:

   ```bash
   git refs migrate --ref-format=reftable      # in place; needs a clone with no worktrees
   java -jar gnomish.jar project add gf-tests --dir="$PWD"
   ```

2. The sandbox boundary — binding, image, egress allowlist, env passthrough — is read from
   `~/.gnomish/projects/gf-tests/project.yaml` and nowhere else; the command line refuses those
   keys. Append the template:

   ```bash
   sed -n '/^factory:/,$p' docker/sandbox/project.yaml.example >> ~/.gnomish/projects/gf-tests/project.yaml
   ```

3. Secrets are files named exactly like the secret, mode 600, in
   `~/.gnomish/projects/gf-tests/secrets/`:

   | File                      | Needed for                                                                 |
   |---------------------------|----------------------------------------------------------------------------|
   | `GNOMISH_GITHUB_TOKEN`    | the tracker: issue read/write + label write (the factory reads it itself)  |
   | `GH_TOKEN`                | `gh` in the `deliver` stage; optional, `./gnomish` falls back to the tracker token |
   | `CLAUDE_CODE_OAUTH_TOKEN` | the agent CLI inside the box, which has no login (`claude setup-token`)    |

   ```bash
   install -m 600 /dev/null ~/.gnomish/projects/gf-tests/secrets/GNOMISH_GITHUB_TOKEN
   # paste the token in — the whole file is the value, no KEY= prefix, no quotes
   ```

4. Build the sandbox image (again after a Gradle wrapper bump or a pinned tool version change):

   ```bash
   ./docker/sandbox/build.sh
   ```

5. Check everything at once — `doctor` changes nothing and names the fix for each `fail`:

   ```bash
   ./gnomish doctor
   ```

The log is `~/.gnomish/projects/gf-tests/logs/default.log`.

## Sandbox

The gnomes run in Docker, not on this machine: `factory.bindings.default: container` in the
project file puts every agent round, judge vote, command check and command stage in an ephemeral
box built from [`docker/sandbox/`](docker/sandbox/README.md), `FROM` the factory's sandbox base
image `ghcr.io/oinsio/gnomish-sandbox-base`. The base carries the image contract (the `gnome`
user, the root-owned control surfaces, the guard's proxy, git at the factory's floor); this
project's Dockerfile adds JDK 25, Node, the agent and OpenSpec CLIs, `gh`, and the Gradle
distribution the wrapper asks for.

Egress is default-deny through the factory's guard. The allowlist (`factory.egress.sandbox`) is
`api.anthropic.com`, `api.github.com`, `github.com`, `repo.maven.apache.org`.
`services.gradle.org` is deliberately absent — the image bakes the distribution.

**`--mode=in-place` ignores the binding.** An in-place run executes every process on this host,
as you, with no egress control, whatever the project file says; only git mode uses the sandbox
(`gnomish-errors/04-in-place-ignores-container-binding.md`). It also reads `.gnomish/` from the
working tree, so delete any `.DS_Store` there first (`gnomish-errors/03-ds-store-breaks-the-law-tree.md`).

## Pipeline

`.gnomish/pipeline.yaml` runs seven stages per task; each one's manifest, instructions and
acceptance criteria live in `.gnomish/stages/<stage>/`:

| Stage       | What it hands to the next one                                       |
|-------------|---------------------------------------------------------------------|
| `specify`   | one validated OpenSpec change under `openspec/changes/`             |
| `implement` | the code and Spock specs it calls for, with `./gradlew test` green  |
| `archive`   | that change archived, its spec deltas folded into `openspec/specs/` |
| `changelog` | one line in `CHANGELOG.md` for the archived change — a `command` stage, no agent |
| `deliver`   | the pull request for the task branch, open against `main`           |
| `cleanup`   | the task branch without the working files listed in `.gnomish/cleanup-paths` — a `command` stage, no agent |
| `usage-report` | one comment on the pull request with the task's time, tokens and cost per stage, role and model — a `command` stage, no agent |

`specify` and `implement` have an arbiter. When a gnome meets a choice its input leaves open, it
ends the round with a question and concrete options instead of guessing; a `sonnet` arbiter picks
one under the stage's named rules, and the gnome's next round is briefed with the decision. In
`specify` the question is what the new behaviour is where the task leaves it open
(`.gnomish/stages/specify/decision-rules.md`), and its judge fails a spec that hands such a point
on to the implementer; in `implement` it is a fork the change itself leaves open
(`.gnomish/stages/implement/decision-rules.md`). A question no rule settles parks the task for
you, with the arbiter's analysis. At most three consults per stage (`maxDecisions`).

`changelog` runs no agent and no model: its executor is of type `command`, and the factory runs
`.gnomish/commands/changelog.sh` from the law directory (`$GNOMISH_LAW_DIR`, the read-only copy of
`.gnomish/` at the task's base). The script appends a line for every archived change the file does
not name yet and always exits 0 — a retry could not do better, so a problem is a warning, never a
stopped task. Its one check, `.gnomish/checks/always-pass.sh`, is a stub: the factory accepts a
stage with no checks, this project keeps one on every stage.

`deliver` writes no project files. It reads the branch, the repo from
`tracker.github.repo` and the issue number from `.gnomish-task/task.json`, then opens the
pull request — or edits the one already there, so a retry never opens a second. The body it
publishes is also left in `pr-body.md`: that file is what the stage's judge reads, and a
command check fails the stage unless it matches what GitHub actually shows. The file is
committed, not git-ignored, because checks and judges run in a fresh box made from the attempt
commit and see nothing else; `cleanup` removes it again. The
body references the task with `Refs #N`, never `Closes` — closing the issue stays yours.

Both the gnome's round and that stage's checks call `gh`, which reads `GH_TOKEN`. The tracker's
own `GNOMISH_GITHUB_TOKEN` cannot serve: the factory declares it a credential, so it is scrubbed
from every child environment and refused in the passthrough allowlist. `./gnomish` therefore
exports `GH_TOKEN` from the project's `secrets/GH_TOKEN`, falling back to
`secrets/GNOMISH_GITHUB_TOKEN`, and the project file passes the name into the box with
`factory.sandbox.env-passthrough: [GH_TOKEN]`. On that fallback the gnome holds a token with the
tracker's rights — it can write issues and labels as you. The tracker token itself needs
Issues: write (and Pull requests: write); without it the factory cannot claim a task.

`cleanup` runs after `deliver` and, like `changelog`, has no agent: the factory runs
`.gnomish/commands/cleanup.sh`, which deletes every path `.gnomish/cleanup-paths` lists — the
files earlier stages need only for their own work. The factory pushes the commit to the same
branch, so the open pull request loses them at once, and merging it brings none of them into
`main`. Its check, `.gnomish/checks/cleanup-done.sh`, is a real one: it fails while a listed file
is still on the branch. The factory's own `.gnomish-task/` files are not on the list — the factory
removes them itself in its `gnomish: cleanup` commit when the task completes.

`usage-report` runs last, after `cleanup`, so every other stage's rounds are in the report; it
leaves no file on the branch, so nothing after it has to clean up. The factory runs
`.gnomish/commands/usage-report.sh` with no agent: it reads `.gnomish-task/state.json` of every
`gnomish: round` commit on the branch and creates or edits one comment, marked
`<!-- gnomish:usage-report -->`, on the open pull request — elapsed, agent and checks time, the
rounds, tokens and cost, a table per stage, the tokens and cost per model, and the tokens and cost
per stage, role and model. The cost is the factory's own price of each round's tokens (`costUsd`
in the state file); tokens it could not price make the cost a lower bound. The script is
gnomish-factory's own `usage-report` script, ported to the state layout of factory 0.2.0 (one
`attempts[].usage` entry per participant in place of `executorUsage` and `judgeUsage`) and given
the arbiter as a role of its own and the cost; it needs git, `jq` and `gh`, which `gf-tests-sandbox:3`
carries. `.gnomish/commands/usage-report.sh --print` on a task branch renders the report without
posting it. Its check, `.gnomish/checks/usage-report-posted.sh`, fails while the pull request has
no such comment. Since 0.2.0 the factory also posts the task's usage in its finish comment on the
issue, so the two can be compared.

Pipeline law freezes at the base of a task's branch, so a law change applies to tasks branched
after it reaches `main` — anything already in flight finishes on the pipeline it started with.

## Run the factory

```bash
./gnomish-up
```

Starts three things at once and stops them all on Ctrl-C:

- the dashboard renderer in the background — `logs/dashboard.html`, re-rendered every
  10 s, opened in a browser once;
- a follower on the factory log, `~/.gnomish/projects/gf-tests/logs/default.log`, streamed into the
  same terminal. The daemon's own console carries only `WARN` and above, so this is where
  the INFO narrative of a healthy run comes from; those two levels are filtered out of the
  follower to keep them from appearing twice;
- `gnomish serve` in the foreground.

Flags are passed through to `gnomish serve` (`./gnomish-up --slots=4 --drain`); `--no-open`
skips the browser and `--no-logs` the log follower.

`--demo` is for a screen recording. It keeps absolute paths off the screen twice over: in
the terminal this clone's path is rewritten to `.` and the rest of the home directory to
`~`, and the dashboard is served over http, so the address bar reads `http://localhost:8000`
instead of a `file:///Users/...` path. `--port=5500` moves the port; without it a busy port
is stepped over, so a second factory can record alongside the first. The server is python3's,
bound to loopback, and it stops with everything else on Ctrl-C. The log file on disk keeps
its absolute paths either way, so debugging after the recording is unaffected.

It also compacts every log line for a terminal a quarter of a screen wide. The ~130 columns of
prefix a line arrives with — date, thread, level, four MDC field names, an abbreviated logger —
become the clock and the context that actually changes, `10:47:41 [#34 specify/0] round
started: ...`; the tracker id shrinks to its issue number, `claude-sonnet-5` to `sonnet`, a
`TokenUsage[...]` record to `40→5293`; Spring's boot lines, the plugin inventory and stack-trace
frames are dropped, the exception line above them kept. Only recognisable log lines are touched,
so an unfamiliar line prints as it arrived. `--no-compact` turns this off and keeps the path
rewriting; the file on disk is verbatim either way.

The pieces are still available separately:

```bash
./gnomish serve --slots=1
./gnomish dashboard --watch --out=logs/dashboard.html
tail -F ~/.gnomish/projects/gf-tests/logs/default.log
```

Everything a running factory owns outside the clone lives under
`~/.gnomish/projects/gf-tests/`: the log at `logs/<instance>.log`, and the daemon's own state —
`snapshot.json` plus the daily ledgers — under `serve/<instance>/`. The instance is `default`
unless you pass `--factory.instance-name`; two daemons of one project need two names.

The instance name is also the first half of the id in the gnome's claim comments on the
tracker — `gf-tests-a1b2c3`, where the suffix is minted fresh on every start.

## Run tests

```bash
./gradlew test
```

## Project structure

```
src/
  main/java/com/example/   — source code
  test/groovy/com/example/ — Spock specs
openspec/                  — specs and workflow configuration
docker/sandbox/            — the image the gnomes run in
.gnomish/                  — factory pipeline and stage manifests
```

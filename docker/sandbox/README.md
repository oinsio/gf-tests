# Sandbox image

The Docker image the gnomes of this project run in. The project file,
`~/.gnomish/projects/gf-tests/project.yaml`, names it as `factory.sandbox.image` and binds
`container`, so every agent round, judge vote, command check and command stage of a git-mode
run executes in an ephemeral box built from this recipe — not on the host. (An in-place run
ignores the binding and runs on the host; see `gnomish-errors/04-in-place-ignores-container-binding.md`.)
The template of that file is [`project.yaml.example`](project.yaml.example).

```bash
./docker/sandbox/build.sh              # build gf-tests-sandbox:3 and verify it
./docker/sandbox/build.sh --no-verify  # build only
./docker/sandbox/build.sh my-tag:3     # another tag
```

Run it after cloning, and again whenever the Gradle wrapper version or a pinned
tool version below changes. A new tag needs the same change in the project file.

## Built on the factory's sandbox base image

The final stage is `FROM ghcr.io/oinsio/gnomish-sandbox-base:0.1` (`GNOMISH_BASE_TAG`). The base
carries the whole image contract the factory checks before every box — the `gnome` user (uid
1000) owning `/gnomish/**`, the root-owned `/etc/gnomish` and `/etc/claude-code` with an agent
policy that runs managed hooks only, the egress guard's proxy for curl-class tools, the JVM and
Maven, git at the factory's floor (2.56), and the helpers `gnomish-home-dir`, `gnomish-trust-ca`
and `gnomish-verify-image`. This recipe adds only what the project needs and ends with those
helpers, so a build that breaks the contract fails naming the violation.

The base's proxy names the guard, which exists only on a box's task network, so nothing can be
downloaded in a stage `FROM` the base. Every download happens in a stage of its own and is
grafted in with `COPY --from`.

## What is in it, and why

| Piece | Why it is there |
|---|---|
| JDK 25 (`eclipse-temurin:25-jdk-noble`) | `build.gradle` and the Gradle daemon both pin Java 25 |
| Gradle 9.7.0, baked under `/opt/gradle-home` | `./gradlew test` is a check of three stages |
| Node 24 LTS | runs the two CLIs below |
| `@anthropic-ai/claude-code` | the agent CLI the factory launches, by its plain name |
| `@fission-ai/openspec` | `openspec validate` and `openspec archive` in the specify and archive stages |
| `gh` | the deliver stage opens the pull request with it; the usage-report stage comments on it |
| `jq` | the usage-report stage reads the factory's `.gnomish-task/state.json` with it |

Pinned as `--build-arg` defaults in the Dockerfile: `GNOMISH_BASE_TAG`, `NODE_VERSION` (with its
two SHA-256 sums), `GH_VERSION`, `OPENSPEC_PACKAGE`. Bump the one you mean and rebuild.

## The Gradle layer

A fresh box would otherwise fetch ~130 MB from `services.gradle.org` on its first `./gradlew`,
and that host would have to sit in the egress allowlist. So the distribution is baked in.

`build.sh` reads `distributionUrl` out of `gradle/wrapper/gradle-wrapper.properties` and passes
it as `GRADLE_DISTRIBUTION_URL`. The wrapper finds a baked distribution only under a directory it
derives from a digest **of that URL string**, so the image and the clone must agree on it byte
for byte. Never hand the Dockerfile a URL typed by hand.

The build's verification step runs `./gradlew --version` with `--network none`. If the baked
distribution were in the wrong place the wrapper would try to download it, and that run fails
loudly.

## The CA seam

Any `*.pem` / `*.crt` in `ca/` is imported into the system and JVM trust stores by
`gnomish-trust-ca` at build time. The directory may stay empty.

## What the image cannot do

No Docker inside the box: Testcontainers-style tests cannot run there. The factory's supported
route is a CI `external` check. See the factory's `docs/guides/operator-guide-sandbox.md`.

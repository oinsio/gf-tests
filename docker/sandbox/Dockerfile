# Sandbox image for gf-tests: every gnome round, judge vote, command check and command stage
# runs in a box built from this file when a stage binds the container adapter.
#
# Built FROM the factory's sandbox base image (gnomish-factory docs/examples/sandbox-image/),
# which carries the whole image contract: the `gnome` user (uid 1000) owning /gnomish/**, the
# root-owned /etc/gnomish and /etc/claude-code, the egress guard's proxy for curl-class tools,
# JVM tools and Maven, git at the factory's floor (2.56), and the helpers gnomish-home-dir,
# gnomish-trust-ca and gnomish-verify-image. This file adds only what this project needs:
#
#   - JDK 25 (build.gradle's toolchain and gradle/gradle-daemon-jvm.properties both pin it);
#   - Node, the agent CLI and the OpenSpec CLI;
#   - `gh` for the deliver stage;
#   - `jq` for the usage-report stage, which reads the factory's state.json;
#   - the Gradle distribution the wrapper asks for, baked so no box ever downloads it.
#
# The base's proxy names the egress guard, which exists only on a box's task network, so a
# download in a stage FROM the base fails at build time. Everything downloaded here is fetched
# in a stage of its own and grafted into the final stage with COPY --from.
ARG GNOMISH_BASE_TAG=0.1

FROM eclipse-temurin:25-jdk-noble AS jdk

# Node from the official tarball, and both CLIs installed into it.
FROM ubuntu:24.04 AS node
ARG TARGETARCH
ARG NODE_VERSION=24.22.1
ARG NODE_DIST_URL=https://nodejs.org/dist
ARG NPM_REGISTRY=https://registry.npmjs.org/
ARG AGENT_CLI_PACKAGE=@anthropic-ai/claude-code
ARG OPENSPEC_PACKAGE=@fission-ai/openspec@1.13.0
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl xz-utils \
 && case "${TARGETARCH}" in \
      amd64) arch=x64 sum=6c172a9ab6718f7b801fb5a7bd486af2ee5e32758086a04b84fcce2aa77095e6 ;; \
      arm64) arch=arm64 sum=dbabf7a1cbf947e6059ffad2c27b80041db97dea1e553b62afdee7f13fca336e ;; \
      *) echo "no Node build for ${TARGETARCH}" >&2; exit 1 ;; esac \
 && curl -fsSL -o /tmp/node.tar.xz "${NODE_DIST_URL}/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${arch}.tar.xz" \
 && echo "${sum}  /tmp/node.tar.xz" | sha256sum -c - \
 && mkdir /opt/node && tar -xJf /tmp/node.tar.xz -C /opt/node --strip-components=1 --no-same-owner \
 && PATH="/opt/node/bin:${PATH}" npm install -g --registry "${NPM_REGISTRY}" "${AGENT_CLI_PACKAGE}" "${OPENSPEC_PACKAGE}"

# `gh` from its pinned release tarball; apt's GitHub repo would be an unpinned channel.
FROM ubuntu:24.04 AS gh
ARG TARGETARCH
ARG GH_VERSION=2.100.0
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
 && curl -fsSL -o /tmp/gh.tar.gz \
      "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_${TARGETARCH}.tar.gz" \
 && tar -xzf /tmp/gh.tar.gz -C /tmp \
 && install -m 0755 "/tmp/gh_${GH_VERSION}_linux_${TARGETARCH}/bin/gh" /usr/local/bin/gh

# `jq` from its pinned release binary, checked against the sums the same release publishes;
# Ubuntu's apt package would pull shared libraries the final stage does not carry.
FROM ubuntu:24.04 AS jq
ARG TARGETARCH
ARG JQ_VERSION=1.8.1
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
 && base="https://github.com/jqlang/jq/releases/download/jq-${JQ_VERSION}" \
 && curl -fsSL -o "/tmp/jq-linux-${TARGETARCH}" "${base}/jq-linux-${TARGETARCH}" \
 && curl -fsSL -o /tmp/sha256sum.txt "${base}/sha256sum.txt" \
 && (cd /tmp && grep " jq-linux-${TARGETARCH}\$" sha256sum.txt | sha256sum -c -) \
 && install -m 0755 "/tmp/jq-linux-${TARGETARCH}" /usr/local/bin/jq

# The Gradle distribution, laid out exactly where the wrapper looks for it:
# <GRADLE_USER_HOME>/wrapper/dists/<zip name without .zip>/<hash>/ plus a `<zip name>.ok`
# marker, where <hash> is Gradle's PathAssembler digest (MD5 of the URL, base 36). The URL
# must be byte-identical to gradle/wrapper/gradle-wrapper.properties; build.sh reads it there.
FROM node AS gradle
ARG GRADLE_DISTRIBUTION_URL=https://services.gradle.org/distributions/gradle-9.7.0-bin.zip
RUN apt-get update && apt-get install -y --no-install-recommends unzip \
 && zip_name="$(basename "${GRADLE_DISTRIBUTION_URL}")" \
 && hash="$(/opt/node/bin/node -e 'const c=require("crypto");process.stdout.write(BigInt("0x"+c.createHash("md5").update(process.argv[1]).digest("hex")).toString(36))' "${GRADLE_DISTRIBUTION_URL}")" \
 && dist_dir="/opt/gradle-home/wrapper/dists/${zip_name%.zip}/${hash}" \
 && mkdir -p "$dist_dir" \
 && curl -fsSL "${GRADLE_DISTRIBUTION_URL}" -o /tmp/gradle.zip \
 && unzip -q /tmp/gradle.zip -d "$dist_dir" \
 && touch "$dist_dir/${zip_name}.ok"

FROM ghcr.io/oinsio/gnomish-sandbox-base:${GNOMISH_BASE_TAG}
USER root
COPY --from=jdk /opt/java/openjdk /opt/java/openjdk
COPY --from=node /opt/node /opt/node
COPY --from=gh /usr/local/bin/gh /usr/local/bin/gh
COPY --from=jq /usr/local/bin/jq /usr/local/bin/jq
COPY --from=gradle --chown=gnome:gnome /opt/gradle-home /opt/gradle-home
ENV JAVA_HOME=/opt/java/openjdk \
    PATH=/opt/java/openjdk/bin:/opt/node/bin:${PATH} \
    GRADLE_USER_HOME=/opt/gradle-home \
    CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
# The CA seam: any *.pem / *.crt dropped into ca/ is imported into the system and JVM trust
# stores by gnomish-trust-ca; ca/ may stay empty.
COPY --chmod=0644 ca/ /etc/gnomish/ca/
# The gnome's home is root-owned: declare the directories the toolchain writes under it, then
# the trust stores and the verification of the whole contract, as root, after every other step.
RUN gnomish-home-dir .m2 .gradle .npm && gnomish-trust-ca && gnomish-verify-image
USER gnome
WORKDIR /gnomish/work

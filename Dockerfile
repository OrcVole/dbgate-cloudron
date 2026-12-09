FROM docker.io/dbgate/dbgate:7.3.7@sha256:098af65d331385ccb4df54b328284a12f0b8083c2594e3dd041a6b27b699875f AS upstream

# cloudron/base 6 ships no Node (base 5 carried 24.19.0 at /usr/local/node-24.19.0). The package
# brings Node itself, at a versioned path of its own.
# Official Node.js 24.24.0 (security release 2026-12-07) from nodejs.org, checked against the release's SHASUMS256.txt,
# whose signature was verified with the Node release keys (estate evidence). Same paths as the official Docker image.
FROM docker.io/cloudron/base:6.0.2@sha256:3b2c72e405f6e04abd52d22fc285e08710df9e6bdaef3c1850b0c27f00d5bc7b AS node
ARG NODE_VERSION=24.24.0
ARG NODE_SHA256=e18f625c59096773a08eabc889e41a9b44a265478ca3ad36441b66f8216dde17
RUN set -eux; curl -fsSL -o /tmp/node.tar.xz "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz"; \
    echo "${NODE_SHA256}  /tmp/node.tar.xz" | sha256sum -c -; \
    tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 --no-same-owner; rm /tmp/node.tar.xz; \
    /usr/local/bin/node --version

FROM docker.io/cloudron/base:6.0.2@sha256:3b2c72e405f6e04abd52d22fc285e08710df9e6bdaef3c1850b0c27f00d5bc7b

ARG DBGATE_VERSION=7.3.7
ENV DBGATE_VERSION=${DBGATE_VERSION}

# The upstream tree is preserved at its own expected path deliberately: DbGate's own
# platformInfo detects Docker mode by checking for /home/dbgate-docker/public, and its
# packaged-plugins resolver hardcodes /home/dbgate-docker/plugins in that mode. Relocating
# the tree would defeat both. See docs/decisions/0002-build-shape.md.
COPY --from=upstream /home/dbgate-docker /home/dbgate-docker

# Node at the path start.sh has always used. Owned by this package now, not by the base, so a
# future base bump cannot move it (field guide #291). The gate execs the exact runtime path.
COPY --from=node /usr/local/bin/node /usr/local/node-24.24.0/bin/node
RUN set -e; \
    ldd /usr/local/node-24.24.0/bin/node; \
    if ldd /usr/local/node-24.24.0/bin/node 2>&1 | grep -q 'not found'; then echo "FATAL: node links a missing library"; exit 1; fi; \
    test "$(/usr/local/node-24.24.0/bin/node --version)" = "v24.24.0"; \
    echo "BUILD GATE OK: node v24.24.0 at the runtime path"

COPY start.sh /app/code/start.sh
RUN chmod 0755 /app/code/start.sh

# Build-time gate: prove the copied tree actually boots on this base, not merely that it
# links. Native modules from the upstream image's Node build must load under the package's
# Node 24.24.0, at the path start.sh uses.
#
# gotcha #36 in reverse: the SHELL instruction is SILENTLY IGNORED under OCI image format
# ("SHELL is not supported for OCI image format... Must use docker format", observed on
# every step of a first build attempt here), so RUN executes under /bin/sh (dash), not bash.
# A first version of this gate used [[ ]], which dash does not have; the failure
# ("[[: not found") occurred INSIDE an if-condition, where a failing test is read as false
# rather than propagated by set -e, so the gate printed OK unconditionally, regardless of
# whether the app ever answered. Caught by reading the actual build log rather than trusting
# the final line (Endurain rule: a check that reports success without having done its work).
# Fixed by writing the whole gate in POSIX sh, no bash-only syntax, so it cannot silently
# degrade to a no-op under either shell.
RUN set -e; \
    cd /home/dbgate-docker; \
    export WORKSPACE_DIR=/tmp/dbgate-buildcheck HOME=/tmp/dbgate-buildcheck PORT=3000 PATH=/usr/local/node-24.24.0/bin:$PATH; \
    mkdir -p "$WORKSPACE_DIR"; \
    node bundle.js --listen-api & \
    pid=$!; \
    ok=0; \
    i=0; \
    while [ "$i" -lt 30 ]; do \
      i=$((i + 1)); \
      if curl -fsS http://127.0.0.1:3000/health >/dev/null 2>&1; then ok=1; break; fi; \
      sleep 1; \
    done; \
    kill "$pid" 2>/dev/null || true; \
    wait "$pid" 2>/dev/null || true; \
    rm -rf /tmp/dbgate-buildcheck; \
    if [ "$ok" != "1" ]; then echo "BUILD GATE FAILED: /health never returned 200"; exit 1; fi; \
    echo "BUILD GATE OK: /health answered within ${i}s"

EXPOSE 3000
CMD ["/app/code/start.sh"]

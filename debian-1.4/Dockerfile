ARG BUN_VERSION=1.4.5
FROM oven/bun:${BUN_VERSION}-slim@sha256:b780593f3e10918cbdaec3d5a08d52224b9198069a65eb47812085c2ec007643 AS upstream

# Prepare symlinks while a shell is available. The distroless runtime has none.
RUN mkdir -p /tmp/bun-links/usr/local/bin /tmp/bun-links/usr/local/bun-node-fallback-bin \
    && ln -s /usr/local/bin/bun /tmp/bun-links/usr/local/bin/bunx \
    && ln -s /usr/local/bin/bun /tmp/bun-links/usr/local/bun-node-fallback-bin/node

FROM nethost/debian:13-base@sha256:acaaabe145cc668d2224fc18a477b9fad4998e752d9870f5cf08c428ebeaf480 AS base
COPY --from=upstream /usr/local/bin/bun /usr/local/bin/bun
COPY --from=upstream /tmp/bun-links/ /

ENV BUN_RUNTIME_TRANSPILER_CACHE_PATH=0 \
    BUN_INSTALL_BIN=/usr/local/bin \
    PATH="${PATH}:/usr/local/bun-node-fallback-bin"

WORKDIR /home/bun/app
CMD ["/usr/local/bin/bun"]

FROM nethost/debian:13-slim@sha256:a9a90a1cd627c1878ba8d98638d545fd28533d1fe3301d1acd4277e7171d91ff AS slim
ARG BUN_VERSION
COPY --from=upstream /usr/local/bin/bun /usr/local/bin/bun
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

ENV BUN_RUNTIME_TRANSPILER_CACHE_PATH=0 \
    BUN_INSTALL_BIN=/usr/local/bin
ENV PATH="${PATH}:/usr/local/bun-node-fallback-bin"

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /usr/local/bun-node-fallback-bin \
    && ln -s /usr/local/bin/bun /usr/local/bun-node-fallback-bin/node \
    && ln -s /usr/local/bin/bun /usr/local/bin/bunx \
    && groupadd --gid 1000 bun \
    && useradd --uid 1000 --gid bun --create-home --shell /bin/sh bun \
    && install -d -o bun -g bun /home/bun/app /home/bun/.bun /home/bun/.bun/bin \
    && test "$(bun --version)" = "$BUN_VERSION"

WORKDIR /home/bun/app
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/docker-entrypoint.sh"]
CMD ["/usr/local/bin/bun"]

USER root

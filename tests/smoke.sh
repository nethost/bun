#!/bin/sh
# Run inside a fresh container with the expected Bun version and JS architecture.
set -eu
test "$(bun --version)" = "${1:?expected Bun version}"
test "$(node -p 'process.arch')" = "${2:?expected process.arch}"
test "$(id -u)" = 0
test "$HOME" = /root
test "$(cat /proc/1/comm)" = tini
test "$(pwd)" = /home/bun/app
test -w .
test -s /etc/ssl/certs/ca-certificates.crt
test "$(readlink "$(command -v bunx)")" = /usr/local/bin/bun

# Install and execute a local package to exercise the global store and bin permissions.
cd "$(mktemp -d)"
printf '%s\n' '{"name":"nethost-bun-smoke","version":"1.0.0","bin":{"nethost-smoke":"cli.js"}}' > package.json
printf '%s\n' '#!/usr/bin/env bun' 'console.log(42)' > cli.js
chmod +x cli.js
bun install -g "$PWD"
test "$(command -v nethost-smoke)" = /usr/local/bin/nethost-smoke
test "$(nethost-smoke)" = 42

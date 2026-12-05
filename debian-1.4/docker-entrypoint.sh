#!/bin/sh
set -eu

case "${1:-}" in
  ""|-*) set -- /usr/local/bin/bun "$@" ;;
  *)
    if ! command -v "$1" >/dev/null 2>&1 || { [ -f "$1" ] && [ ! -x "$1" ]; }; then
      set -- /usr/local/bin/bun "$@"
    fi
    ;;
esac

exec "$@"

#!/bin/sh
# Runs usage.py with a private PipeWire.
#
# usage: linux-usage.sh VAMP MOST_CPU MOST_MB [MINUTES]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
dir=$(mktemp -d /tmp/vamp.XXXXXX)
pids=
stop() {
  # shellcheck disable=SC2086
  [ -z "$pids" ] || kill $pids 2>/dev/null || true
  rm -rf "$dir"
}
trap stop EXIT
trap 'exit 1' INT TERM
# shellcheck source=test/pipewire.sh
. "$here/pipewire.sh"
python3 "$here/usage.py" "$@"

#!/bin/sh
# Plays some real stations for a moment each, spread over the list. Stations come and
# go, and some only allow their own country, so it's fine when a few don't play. When
# hardly any does, something is wrong with Vamplifier or with BitDial.
#
# usage: stations.sh VAMP [HOW_MANY]
#
# On Linux, this plays into a private PipeWire, as linux-sound.sh does.
set -eu
vamp=$1 many=${2:-8}
here=$(cd "$(dirname "$0")" && pwd)
dir=$(mktemp -d "${TMPDIR:-/tmp}/vamp.XXXXXX")
pids=
stop() {
  # shellcheck disable=SC2086
  [ -z "$pids" ] || kill $pids 2>/dev/null || true
  rm -rf "$dir"
}
trap stop EXIT
trap 'exit 1' INT TERM
# shellcheck source=test/pipewire.sh
if [ "$(uname)" = Linux ]; then . "$here/pipewire.sh"; else export HOME="$dir"; fi

"$vamp" version
"$vamp" list > "$dir/list"
total=$(wc -l < "$dir/list")
echo "$total stations"
[ "$total" -ge "$many" ]
awk -v step=$((total / many)) -v many="$many" 'NR % step == 1 || step == 1 { if (n++ < many) print }' "$dir/list" |
  sed 's/  .*//' > "$dir/some"
played=0
while read -r station; do
  "$vamp" play "$station" > "$dir/out" 2>&1 < /dev/null &
  player=$!
  sleep 8
  kill -INT $player 2>/dev/null || true
  wait $player || true
  if grep -q Playing "$dir/out"; then
    played=$((played + 1))
    echo "played: $station"
  else
    echo "didn't: $station ($(grep . "$dir/out" | tail -n 1))"
  fi
done < "$dir/some"
echo "$played of $many played"
[ $((played * 2)) -ge "$many" ]

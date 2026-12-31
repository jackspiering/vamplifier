#!/bin/sh
# Plays a test station with Vamplifier into a private PipeWire with a virtual output,
# records what comes out and checks that every sample arrived unchanged.
#
# usage: linux-sound.sh VAMP RATE BITS SECONDS
#
# Needs pipewire, wireplumber, pipewire-pulse, pulseaudio-utils and python3.
# Doesn't touch your own PipeWire, and can run several times at once.
set -eu
vamp=$1 rate=$2 bits=$3 seconds=$4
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

port=${PORT:-$((20000 + rate / 100 + bits))}
python3 "$here/station.py" $port "$dir/sent.raw" "$rate" "$bits" "$seconds" > "$dir/station.log" &
pids="$pids $!"
until grep -q air "$dir/station.log"; do sleep 0.2; done

parec -d virtual.monitor --latency-msec=50 --format=s24le --rate="$rate" --channels=2 --raw > "$dir/heard.raw" &
pids="$pids $!"
sleep 1
# The station sends four seconds ahead, so it takes less time to send it all.
timeout -s INT $((seconds + 3)) "$vamp" play "http://127.0.0.1:$port/" > "$dir/vamp.log" 2>&1 || true
sleep 1
echo "== $bits-bit / $rate Hz: $(grep Playing "$dir/vamp.log" || cat "$dir/vamp.log")"
python3 -I "$here/compare.py" "$dir/sent.raw" "$dir/heard.raw" "$rate" "$bits"
# "Clotting" is normal twice: before the sound begins, and when the station stops.
hiccups=$(grep -cE 'Clotting|Flatlined|slow' "$dir/vamp.log" || true)
[ "$hiccups" -le 2 ] || { echo "the sound stopped on the way:"; cat "$dir/vamp.log"; exit 1; }

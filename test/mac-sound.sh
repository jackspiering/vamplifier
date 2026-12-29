#!/bin/sh
# Plays a test station with Vamplifier on a Mac's default output, records what comes
# out and checks that the sound arrived unchanged and on time. The output must be a loopback
# device such as BlackHole, chosen with `mac-audio use`. Run one at a time: all runs
# share the same output and its sample rate.
#
# With OUTPUT, the loopback device has that name and isn't the default output.
# Vamplifier then gets it as the output that the user chose.
#
# usage: [OUTPUT=NAME] mac-sound.sh AUDIO_HELPER VAMP RATE BITS SECONDS START_RATE
#
# START_RATE is what the output is set to beforehand, so the player has to change
# it, and put it back afterwards.
#
# A busy Mac sometimes skips a turn of the player or the recorder, whoever plays the
# sound: Apple's own player lost as much in the same test. macOS only tells the program
# that it happened to, and writes "skipping cycle due to overload" in its log. So up to
# a tenth of the sound may be missing here. What is there has to be unchanged and in its
# place, which is all that a player can do about it. See compare.py.
set -eu
audio=$1 vamp=$2 rate=$3 bits=$4 seconds=$5 before=$6
here=$(cd "$(dirname "$0")" && pwd)
dir=$(mktemp -d "${TMPDIR:-/tmp}/vamp.XXXXXX")
rec=
stop() {
  [ -z "$rec" ] || kill "$rec" 2>/dev/null || true
  [ -z "${station-}" ] || kill "$station" 2>/dev/null || true
  rm -rf "$dir"
}
trap stop EXIT
trap 'exit 1' INT TERM

export HOME="$dir" # settings of its own
if [ -n "${OUTPUT-}" ]; then
  settings="$HOME/Library/Application Support/Vamplifier"
  mkdir -p "$settings"
  printf '{"output": "%s"}' "$("$audio" id "$OUTPUT" 2>/dev/null)" | tee "$settings/settings.json"
  echo
fi

echo "== $bits-bit / $rate Hz, output starts at $before Hz${OUTPUT:+, chosen: $OUTPUT}"
port=$((20000 + rate / 100 + bits))
python3 "$here/station.py" $port "$dir/sent.raw" "$rate" "$bits" "$seconds" > "$dir/station.log" &
station=$!
until grep -q air "$dir/station.log"; do sleep 0.2; done
"$audio" rate "$before"
"$audio" record "$dir/heard.raw" > "$dir/record.log" 2>&1 &
rec=$!
sleep 1
"$vamp" play "http://127.0.0.1:$port/" &
player=$!
sleep $((seconds + 2))
kill -INT $player
wait $player || true
kill $station 2>/dev/null || true
"$audio" rate | tee "$dir/after"
grep -q "$before" "$dir/after" || { echo "the output kept another rate"; exit 1; }
sleep 1
kill -INT "$rec"
wait "$rec" || true
rec=
cat "$dir/record.log"
cat "$HOME/Library/Logs/Vamplifier/vamplifier.log" || true # only to look at
python3 -I "$here/compare.py" "$dir/sent.raw" "$dir/heard.raw" "$rate" "$bits" $((seconds * 100))

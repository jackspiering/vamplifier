#!/bin/sh
# Plays a test station with Vamplifier on a Mac's default output, records what comes out
# and checks that every sample arrived unchanged. The output must be a loopback
# device such as BlackHole, chosen with `mac-audio use`. Run one at a time: all
# runs share the same output and its sample rate.
#
# With OUTPUT, the loopback device has that name and isn't the default output.
# Vamplifier then gets it as the output that the user chose.
#
# usage: [OUTPUT=NAME] mac-sound.sh AUDIO_HELPER VAMP RATE BITS SECONDS START_RATE
#        mac-sound.sh AUDIO_HELPER control RATE
#
# START_RATE is what the output is set to beforehand, so the player has to change
# it, and put it back afterwards. `control` plays a known sound with macOS's own
# afplay instead, which shows whether recording works at all.
#
# A busy computer can't always keep up with high rates, whoever plays the sound.
# So after a control at the same rate that lost some sound, Vamplifier may lose up
# to twice as much, because no two runs are the same. Above 48 kHz, a run in which
# macOS itself reports an overload may lose sound too, but never more than 100 ms.
# Otherwise, nothing may be lost.
#
# Exits with 75 when Vamplifier lost more than that while macOS reported an overload.
# That says nothing about Vamplifier, so try again. The control only fails when it
# loses more than half, because then the recording doesn't work.
set -eu
audio=$1
most=100
loss=${TMPDIR:-/tmp}/vamp-control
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

record() {
  "$audio" record "$dir/heard.raw" > "$dir/record.log" 2>&1 &
  rec=$!
  sleep 1
}
compare() { # RATE BITS ALLOWED_MS [LOSS_FILE]
  sleep 1
  kill -INT "$rec"
  wait "$rec" || true
  rec=
  cat "$dir/record.log"
  may=$3
  if [ "$1" -gt 48000 ] && grep -q 'reported [1-9][0-9]* overloads' "$dir/record.log"; then
    busy=75
    [ "$may" -gt $most ] || may=$most
    echo "macOS couldn't keep up, so up to $may ms is fine"
  fi
  python3 -I "$here/compare.py" "$dir/sent.raw" "$dir/heard.raw" "$1" "$2" 24 "$may" ${4:+"$4"} || exit "${busy-1}"
}

if [ "$2" = control ]; then
  echo "== control: afplay, 24-bit / $3 Hz"
  "$audio" rate "$3"
  python3 -I - "$dir" "$3" <<'PY'
import random, sys, wave
rate = int(sys.argv[2])
data = random.Random(1).randbytes(rate * 6 * 8)
data = bytes(b if i % 3 != 2 else (b // 8 - 16) & 255 for i, b in enumerate(data))  # not too loud
open(sys.argv[1] + "/sent.raw", "wb").write(data)
with wave.open(sys.argv[1] + "/sent.wav", "wb") as w:
    w.setparams((2, 3, rate, 0, "NONE", ""))
    w.writeframes(data)
PY
  record
  afplay "$dir/sent.wav"
  rm -f "$loss-$3"
  compare "$3" 24 4000 "$loss-$3"
  exit
fi

vamp=$2 rate=$3 bits=$4 seconds=$5 before=$6
echo "== $bits-bit / $rate Hz, output starts at $before Hz${OUTPUT:+, chosen: $OUTPUT}"
export HOME="$dir" # settings of its own
if [ -n "${OUTPUT-}" ]; then
  settings="$HOME/Library/Application Support/Vamplifier"
  mkdir -p "$settings"
  printf '{"output": "%s"}' "$("$audio" id "$OUTPUT" 2>/dev/null)" | tee "$settings/settings.json"
  echo
fi
port=$((20000 + rate / 100 + bits))
python3 "$here/station.py" $port "$dir/sent.raw" "$rate" "$bits" "$seconds" > "$dir/station.log" &
station=$!
until grep -q air "$dir/station.log"; do sleep 0.2; done
"$audio" rate "$before"
record
"$vamp" play "http://127.0.0.1:$port/" &
player=$!
sleep $((seconds + 2))
kill -INT $player
wait $player || true
kill $station 2>/dev/null || true
"$audio" rate | tee "$dir/after"
cat "$HOME/Library/Logs/Vamplifier/vamplifier.log" || true # only to look at
grep -q "$before" "$dir/after" || { echo "the output kept another rate"; exit 1; }
allowed=0
if [ -f "$loss-$rate" ]; then
  apple=$(cat "$loss-$rate")
  rm "$loss-$rate" # only for this run
  allowed=$((apple * 2))
  [ $allowed -le $most ] || allowed=$most
  echo "Apple's own player lost $apple ms at this rate, so $allowed ms is fine"
fi
compare "$rate" "$bits" $allowed

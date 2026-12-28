#!/bin/sh
# Plays a station on a Mac's default output, records what comes out and compares
# it with the samples that went in. The output must be a loopback device such as
# BlackHole, chosen with `mac-audio use`. Run one at a time: all runs share the
# same output and its sample rate.
#
# usage: test-mac-sound.sh AUDIO_HELPER PLAYER URL RATE BITS SECONDS START_RATE
#        test-mac-sound.sh AUDIO_HELPER control RATE
#
# START_RATE is what the output is set to beforehand, so the player has to change
# it. `control` plays a known sound with macOS's own afplay instead, which shows
# whether recording works at all.
set -eu
audio=$1
here=$(cd "$(dirname "$0")" && pwd)
dir=$(mktemp -d "${TMPDIR:-/tmp}/vamp.XXXXXX")
rec=
stop() {
  [ -z "$rec" ] || kill "$rec" 2>/dev/null || true
  rm -rf "$dir"
}
trap stop EXIT
trap 'exit 1' INT TERM

record() {
  "$audio" record "$dir/heard.raw" > "$dir/record.log" 2>&1 &
  rec=$!
  sleep 1
}
compare() { # RATE BITS
  sleep 1
  kill -INT "$rec"
  wait "$rec" || true
  rec=
  cat "$dir/record.log"
  python3 -I "$here/compare.py" "$dir/sent.raw" "$dir/heard.raw" "$1" "$2" 24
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
  compare "$3" 24
  exit
fi

player=$2 url=$3 rate=$4 bits=$5 seconds=$6 before=$7
echo "== $url, $bits-bit / $rate Hz, output starts at $before Hz${KEEP_RATE:+, and stays there}"
"$audio" rate "$before"
record
"$player" "$url" "$seconds" "$dir/sent.raw" 2>&1 | grep -vE '^(track|connected)' || true
"$audio" rate
compare "$rate" "$bits"

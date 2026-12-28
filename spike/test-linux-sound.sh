#!/bin/sh
# Plays a station into a private PipeWire with a virtual output, records what
# comes out and compares it with the samples that went in.
#
# usage: test-linux-sound.sh PLAYER URL RATE BITS SECONDS ["44100 48000 ..."]
#
# The last argument sets PipeWire's allowed sample rates. Without it, PipeWire
# keeps its default of 48000 only. Needs pipewire, wireplumber, pipewire-pulse
# and pulseaudio-utils. Doesn't touch your own PipeWire.
#
# Set OTHER_APP=48000 to have another app playing at that rate while the player
# runs alone.
set -eu
player=$1 url=$2 rate=$3 bits=$4 seconds=$5 rates=${6-}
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

export XDG_RUNTIME_DIR="$dir" XDG_CONFIG_HOME="$dir/config" XDG_STATE_HOME="$dir/state"
unset DBUS_SESSION_BUS_ADDRESS PIPEWIRE_REMOTE PULSE_SERVER || true

# Leave real sound cards and Bluetooth alone.
mkdir -p "$dir/config/wireplumber/wireplumber.conf.d" "$dir/config/pipewire/pipewire.conf.d" "$dir/state"
cat > "$dir/config/wireplumber/wireplumber.conf.d/test.conf" <<'CONF'
wireplumber.profiles = {
  main = {
    monitor.alsa = disabled
    monitor.alsa-midi = disabled
    monitor.bluez = disabled
    monitor.bluez-midi = disabled
    monitor.libcamera = disabled
    monitor.v4l2 = disabled
  }
}
CONF
if [ -n "$rates" ]; then
  echo "context.properties = { default.clock.allowed-rates = [ $rates ] }" \
    > "$dir/config/pipewire/pipewire.conf.d/rates.conf"
fi

for p in pipewire wireplumber pipewire-pulse; do
  $p > "$dir/$p.log" 2>&1 &
  pids="$pids $!"
  sleep 0.7
done
pactl load-module module-null-sink sink_name=virtual > /dev/null
pactl set-default-sink virtual

echo "== $url, $bits-bit / $rate Hz, allowed rates: ${rates:-default}"
echo "-- player alone"
other=
if [ -n "${OTHER_APP-}" ]; then
  pacat --rate="$OTHER_APP" --raw /dev/zero &
  other=$!
  pids="$pids $other"
  sleep 1
fi
(sleep 5; pw-top -b -n 3 | grep -E 'virtual|RATE|Vamplifier|pacat' | tail -4) &
top=$!
"$player" "$url" 8 2>&1 | grep -E 'ms\]|reports|done|bad|stopped|failed' || true
wait $top || true
[ -z "$other" ] || kill "$other" 2>/dev/null || true
sleep 1
echo "-- with recorder"
parec -d virtual.monitor --latency-msec=50 --format="s${bits}le" --rate="$rate" --channels=2 --raw > "$dir/heard.raw" &
rec=$!
sleep 1
"$player" "$url" "$seconds" "$dir/sent.raw" 2>&1 | grep -E 'ms\]|reports|done|bad|stopped|failed' || true
sleep 2
kill $rec 2>/dev/null || true
python3 -I "$here/compare.py" "$dir/sent.raw" "$dir/heard.raw" "$rate" "$bits"

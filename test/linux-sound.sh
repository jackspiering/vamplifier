#!/bin/sh
# Plays a test station with v1 into a private PipeWire with a virtual output,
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

export XDG_RUNTIME_DIR="$dir" XDG_CONFIG_HOME="$dir/config" XDG_STATE_HOME="$dir/state" \
  XDG_DATA_HOME="$dir/data" XDG_CACHE_HOME="$dir/cache"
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
echo "context.properties = { default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ] }" \
  > "$dir/config/pipewire/pipewire.conf.d/rates.conf"

for p in pipewire wireplumber pipewire-pulse; do
  $p > "$dir/$p.log" 2>&1 &
  pids="$pids $!"
  sleep 0.7
done
pactl load-module module-null-sink sink_name=virtual > /dev/null
pactl set-default-sink virtual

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
! grep -E 'Clotting|Flatlined|slow' "$dir/vamp.log" | tail -n +2
python3 -I "$here/compare.py" "$dir/sent.raw" "$dir/heard.raw" "$rate" "$bits" 24

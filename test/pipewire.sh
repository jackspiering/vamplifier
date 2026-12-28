# shellcheck shell=sh disable=SC2154
# Starts a private PipeWire with a virtual output called "virtual". To be sourced,
# with $dir as an empty folder. Its processes are added to $pids. Doesn't touch your
# own PipeWire.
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

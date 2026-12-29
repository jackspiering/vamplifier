#!/bin/sh
# Makes the pictures in this folder: the player, the nerd stats and the live log, each
# in dark and light. Plays real stations into a private PipeWire, so you hear nothing.
#
# usage: screenshots.sh VAMP [OUT_DIR]
#
# VAMP is the program, best from the latest release. OUT_DIR is this folder if you leave
# it out. Takes about a minute. Look at the pictures before you commit them.
#
# Only for Linux. Needs tmux and python3, and what test/pipewire.sh needs: pipewire,
# wireplumber, pipewire-pulse and pulseaudio-utils.
set -eu

# Stations come and go. When one of these is gone, choose another. The descriptions of
# the pictures in README.md name the ones in the live log.
plays="Radio Club 80 Clásicos"     # a high quality, and it sends track titles
favourites="Radio Calico,Radio Paradise Main Mix,Radio Paradise Mellow Mix"
log_plays="Radio Calico"
log_fails="Radio Prahova"          # one that Vamplifier can't play

[ $# -ge 1 ] || { echo "usage: screenshots.sh VAMP [OUT_DIR]" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
vamp=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
mkdir -p "${2:-$here}"
out=$(cd "${2:-$here}" && pwd)
version=$("$vamp" version | sed -n 's/^\(Vamplifier [0-9.]*\).*/\1/p')

dir=$(mktemp -d /tmp/vamp.XXXXXX)
pids=
export TMUX_TMPDIR="$dir"
term() { tmux -u -L pictures -f "$dir/tmux.conf" "$@"; }
stop() {
  term kill-server 2>/dev/null || true
  # shellcheck disable=SC2086
  [ -z "$pids" ] || kill $pids 2>/dev/null || true
  rm -rf "$dir"
}
trap stop EXIT
trap 'exit 1' INT TERM
# shellcheck source=test/pipewire.sh
. "$here/../../test/pipewire.sh"
pactl load-module module-null-sink sink_name=dac 'sink_properties=device.description="USB-DAC"' > /dev/null
pactl set-default-sink dac

keys() { term send-keys "$@"; sleep 0.2; }
types() { term send-keys -l "$1"; sleep 0.3; }
screen() { term capture-pane -p; }
# Waits until the screen has a line that matches.
await() {
  n=0
  until screen | grep -qE "$1"; do
    n=$((n + 1))
    if [ $n -gt 150 ]; then
      screen >&2
      echo "Waited 30 seconds for: $1" >&2
      exit 1
    fi
    sleep 0.2
  done
}
# Puts the cursor on a station in the whole list. It is on the first result, so other
# stations whose names also match have to be skipped.
find_station() {
  types /
  types "$1"
  await "^ .  $1  "
  keys Enter
  skip=$(screen | sed -n '4,$p' | grep -nE "^ .  $1  " | head -n 1 | cut -d : -f 1)
  [ "$skip" -le 1 ] || keys -N $((skip - 1)) Down
}
play() {
  find_station "$1"
  keys Enter
}
# Takes ten frames, and draws the best one.
shoot() {
  for i in 0 1 2 3 4 5 6 7 8 9; do
    term capture-pane -p -e > "$dir/frame$i"
    sleep 0.25
  done
  python3 "$here/svg.py" "$out/$1.svg" "$columns" "$rows" "$2" "$dir"/frame?
  echo "$out/$1.svg"
}
# Draws one view in dark and in light, and goes back to dark.
both() {
  shoot "$1-dark" "$version in a dark terminal, $2"
  types l
  sleep 1
  shoot "$1-light" "$version in a light terminal, $2"
  types l
}

# The real colours only come through with RGB. The player gets a home of its own, and
# not the folders of pipewire.sh, so that the live log shows the usual path.
printf '%s\n' 'set -g default-terminal tmux-256color' 'set -as terminal-features ",*:RGB"' > "$dir/tmux.conf"
mkdir "$dir/home"
columns=110 rows=32
term new-session -d -x $columns -y $rows \
  "env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_CACHE_HOME -u XDG_STATE_HOME HOME='$dir/home' COLORTERM=truecolor '$vamp'"

# At its first start, Vamplifier asks every station for its genre. That also shows which
# ones can't play.
await "^    Station  .*Genre"
n=0
until [ -s "$dir/home/.cache/vamplifier/checks.json" ] || [ $n -ge 60 ]; do
  sleep 1
  n=$((n + 1))
done

echo "$favourites" | tr , '\n' > "$dir/favourites"
while read -r name; do
  find_station "$name"
  types f
  keys Escape
done < "$dir/favourites"

# Down and up again, so that the station is near the top of the list.
play "$plays"
await "FLAC [0-9]+-bit"
keys Escape
keys -N 18 Down
keys -N 18 Up
await "^ >  $plays  "
# The title is in the line below the name of the station.
n=0
until screen | grep -A 1 "^ $plays  .*Volume" | tail -n 1 | grep -q '^ [^ ]' || [ $n -ge 100 ]; do
  sleep 0.2
  n=$((n + 1))
done
[ $n -lt 100 ] || echo "$plays doesn't send a track title now, so the pictures don't have one." >&2
sleep 3
both player "playing $plays"

columns=132 rows=46
term resize-window -x $columns -y $rows
types n
await "NERD STATS"
sleep 5
both nerd-stats "with its nerd stats, playing $plays"
types n

columns=110 rows=32
term resize-window -x $columns -y $rows
types g
await "LIVE LOG"
play "$log_fails"
await "ERROR +station +$log_fails"
keys Escape
play "$log_plays"
await "INFO +station +$log_plays: FLAC"
keys Escape
sleep 3
both live-log "with its live log, playing $log_plays"

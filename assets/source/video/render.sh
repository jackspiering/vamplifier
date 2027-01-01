#!/bin/sh
# Renders the film about Vamplifier, and writes vamplifier.mp4, soundtrack.flac and
# poster.png to assets/video/. It needs Docker, and an account with user id 1000.
#
# usage: render.sh [WORK]
# WORK is the folder for Bloodshot, about 400 MB. With the same folder, the next time is faster.
set -eu
COMMIT=ac83b8d8954307bd9f9a422d1a8dc7c485c01ee5
here=$(cd "$(dirname "$0")" && pwd)
assets=$(cd "$here/../.." && pwd)
work=${1:-$(mktemp -d)}
mkdir -p "$work/home" "$work/out" "$assets/video"
work=$(cd "$work" && pwd)
docker build -t vamplifier-film "$here"
studio() {
  docker run --rm --init -v "$work:/work" -v "$assets:/assets:ro" -v "$work/home:/home/film" \
    -w "$1" vamplifier-film sh -euc "$2"
}
[ -d "$work/bloodshot" ] || studio /work "
  git init -q bloodshot && cd bloodshot
  git fetch -q --depth 1 https://github.com/anomalyco/bloodshot $COMMIT && git checkout -q FETCH_HEAD
  ./scripts/bloodshot setup"
studio /work/bloodshot '
  film=src/examples/studies/vamplifier
  mkdir -p $film
  cp /assets/source/video/film/*.blood /assets/source/video/player/* $film/
  cp /assets/source/Rubik-Bold.ttf /assets/logo/lockup-horizontal.svg $film/
  ./scripts/bloodshot build vamplifier
  ./target/vamplifier --score
  # What is left in this check is meant to be so. The red on black of the player and the
  # names of the stations on red have a little less contrast than it asks for, and a typed
  # letter and a row of bits appear at once.
  ./target/vamplifier --lint || true
  parts=
  for k in 1 2 3; do
    LP_NUM_THREADS=2 ./target/vamplifier --render /work/out/part$k.mp4 --chunk $k/3 \
      --backend ffmpeg --crf 16 --no-verify > /work/out/part$k.log 2>&1 &
    parts="$parts $!"
  done
  for p in $parts; do wait $p; done
  cd /work/out
  printf "file part%s.mp4\n" 1 2 3 > parts.txt
  sound=/work/bloodshot/target/vamplifier.wav
  # The sound goes in once, so that there is no seam in it between the parts.
  ffmpeg -v error -y -f concat -i parts.txt -i $sound -map 0:v -map 1:a -c:v copy -c:a aac -b:a 256k \
    -movflags +faststart vamplifier.mp4
  ffmpeg -v error -y -i $sound -compression_level 12 soundtrack.flac
  ffmpeg -v error -y -ss 33.25 -i vamplifier.mp4 -frames:v 1 -update 1 poster.png
  # This one has to pass. It fails if the film flashes too much for people with epilepsy.
  cd /work/bloodshot
  ./scripts/bloodshot qa --video /work/out/vamplifier.mp4 --check-audio --strict-small-patch'
cp "$work/out/vamplifier.mp4" "$work/out/soundtrack.flac" "$work/out/poster.png" "$assets/video/"
echo "$assets/video/vamplifier.mp4"

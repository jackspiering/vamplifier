#!/usr/bin/env bash
# Makes the video with Bloodshot, from the film in film/. See README.md.
#   ./make.sh <clone of Bloodshot> <folder with the fonts> <new video.mp4>
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
shot=$(cd "$1" && pwd) fonts=$(cd "$2" && pwd)
mkdir -p "$(dirname "$3")"
out=$(cd "$(dirname "$3")" && pwd)/$(basename "$3")
jobs=${JOBS:-2} # parts rendered at the same time
parts=${PARTS:-$(mktemp -d)}
film=$shot/src/examples/studies/vamplifier
data=$film/data

mkdir -p "$data/fonts" "$parts"
cp "$here"/film/*.blood "$film/"
cp "$here"/film/data/*.txt "$here"/../logo/lockup-{stacked,horizontal}.svg "$data/"
cp "$here/../source/Rubik-Bold.ttf" "$data/fonts/rubik.ttf"
cp "$fonts/serif.ttf" "$data/fonts/"
for w in Regular Medium Bold; do cp "$fonts/JetBrainsMono-$w.ttf" "$data/fonts/mono-$w.ttf"; done
ffmpeg -v error -y -i "$here/soundtrack.flac" "$data/soundtrack.wav"

cd "$shot"
./scripts/bloodshot build vamplifier
render="$shot/target/vamplifier --no-verify --no-audio"

# The two shots with the pool of blood are traced ray by ray, so they take the longest. They are
# made once, and the film plays them.
for k in 1 2; do
  [ -s "$data/pool$k.mp4" ] || $render --set pool=$k --crf 8 -o "$data/pool$k.mp4"
done

# The rest in short parts: from, to, and how often a frame is drawn while the shutter is open.
# The average of eight pictures also gives the shapes their soft edges. Fast moves get sixteen.
time xargs -P "$jobs" -L 1 sh -c '
  '"$render"' --from "$0s" --to "$1s" --shutter-samples "$2" --shutter-kernel box --crf 8 -o "'"$parts"'/$0.mp4" > "'"$parts"'/$0.log" 2>&1 ||
    { echo "The part from $0 to $1 failed:"; tail -5 "'"$parts"'/$0.log"; exit 255; }' <<'PARTS'
00.00 01.85 8
01.85 03.70 8
03.70 05.20 16
05.20 07.10 8
07.10 09.00 8
09.00 10.90 8
10.90 11.50 16
11.50 12.80 8
12.80 14.10 8
14.10 14.80 16
14.80 16.50 8
16.50 18.25 8
18.25 18.75 16
18.75 20.25 8
20.25 21.00 16
21.00 23.50 8
23.50 24.40 16
24.40 25.25 8
25.25 26.10 16
26.10 28.20 8
28.20 30.25 8
30.25 31.00 16
31.00 32.60 8
32.60 34.25 8
34.25 35.00 16
35.00 37.25 8
37.25 37.50 16
37.50 39.80 8
39.80 42.10 8
42.10 43.40 16
43.40 45.10 8
45.10 46.85 8
46.85 48.50 8
48.50 50.40 8
50.40 52.25 8
52.25 53.50 16
53.50 55.20 8
55.20 56.90 8
56.90 58.50 8
PARTS

(cd "$parts" && printf "file '%s'\n" [0-9]*.mp4 > list.txt)
ffmpeg -v error -y -f concat -safe 0 -i "$parts/list.txt" -i "$data/soundtrack.wav" -map 0:v -map 1:a \
  -c:v libx264 -preset slow -crf "${CRF:-17}" -pix_fmt yuv420p -color_primaries bt709 -color_trc bt709 -colorspace bt709 \
  -c:a aac -b:a "${AUDIO:-256k}" -movflags +faststart -shortest "$out"
ffprobe -v error -count_packets -select_streams v -show_entries stream=nb_read_packets -of csv=p=0 "$out" |
  { read -r n; [ "$n" = 3510 ] || { echo "The video has $n frames, and not 3510."; exit 1; }; }
echo "$out"

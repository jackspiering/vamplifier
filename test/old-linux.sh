#!/bin/sh
# Does the download start on the oldest Linux systems we support? Needs Docker.
#
# usage: old-linux.sh VERSION DOWNLOAD.tar.gz
set -eu
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
tar -xzf "$2" -C "$dir"
for image in debian:12 ubuntu:22.04 almalinux:9 fedora:latest; do
  docker run --rm --network none -v "$dir:/try:ro" "$image" /try/vamplifier/vamp version > "$dir/$(echo $image | tr : -)" 2>&1 &
done
wait
failed=0
for image in debian:12 ubuntu:22.04 almalinux:9 fedora:latest; do
  echo "$image: $(cat "$dir/$(echo $image | tr : -)")"
  grep -qF "Vamplifier $1 " "$dir/$(echo $image | tr : -)" || failed=1
done
exit $failed

#!/bin/sh
# Installs the version of Blood that package.blood asks for, or VERSION, and prints
# its folder.
#
# usage: install-blood.sh [VERSION]
#
# The download has to match blood.sha256. Another VERSION has to match the checksums
# that Blood publishes.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
version=${1:-$(sed -n 's/^    toolchain: "\(.*\)"$/\1/p' "$here/../package.blood")}
platform=$(uname -sm | sed "s/Darwin /macos-/; s/Linux /linux-/; s/aarch64/arm64/")
file=blood-$version-$platform.tar.gz
from=https://github.com/anomalyco/blood/releases/download/v$version
dir=$HOME/.blood/toolchains/v$version
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

curl -fsSL --retry 3 -o "$work/$file" "$from/$file"
if [ $# -gt 0 ]; then curl -fsSL --retry 3 -o "$work/sums" "$from/SHA256SUMS.txt"; else cp "$here/blood.sha256" "$work/sums"; fi
(cd "$work" && grep -E "[ *]$file\$" sums | shasum -a 256 -c - >&2)
mkdir -p "$dir"
tar -xzf "$work/$file" -C "$dir"
echo "$dir"

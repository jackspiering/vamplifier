#!/bin/sh
# Builds Vamplifier for this computer and packs it as a download.
#
# usage: build.sh COMMIT OUT_DIR
set -eu
commit=$(echo "$1" | cut -c1-7)
mkdir -p "$2"
out=$(cd "$2" && pwd)
# The same names as `uname -m` gives, because the README's command uses that.
platform=$(uname -sm | sed "s/Darwin /macos-/; s/Linux /linux-/")
cd "$(dirname "$0")/.."
version=$(release/version.sh)
blood=$HOME/.blood/toolchains/v$(sed -n 's/^    toolchain: "\(.*\)"$/\1/p' package.blood)

work=$(mktemp -d)
cp src/app/build.blood "$work/"
trap 'cp "$work/build.blood" src/app/build.blood; rm -rf "$work"' EXIT
trap 'exit 1' INT TERM

# So the About tab can say which build this is.
stamp="$commit, $(date -u +%F)"
sed "s/^pub const BUILD: str = .*/pub const BUILD: str = \"$stamp\"/" "$work/build.blood" > src/app/build.blood

# By default, Blood makes programs for recent processors: with AVX2 on x86-64, and newer
# than a Raspberry Pi 4 on ARM. It also uses a way to start them that needs glibc 2.36.
# On a Mac, both are fine.
case $platform in linux-*) export BLOOD_CPU=generic BLOOD_NO_RELR=1 ;; esac

pack=$work/vamplifier
mkdir -p "$pack/licences"
blood build vamplifier.main --release -o "$pack/vamplifier"
"$pack/vamplifier" version | tee "$work/says"
grep -qF "Vamplifier $version ($stamp)" "$work/says"
ln -s vamplifier "$pack/vamp"
cp LICENSE README.md "$pack/"
# The program contains parts of Blood and its libraries.
mkdir "$pack/licences/blood"
cp "$blood/LICENSE" "$blood/THIRD-PARTY-NOTICES.md" "$blood/UNICODE-LICENSE.txt" "$pack/licences/blood/"
# Blood's notices don't mention this one. Goes away together with `tls.awslc`.
cp -R release/licences/aws-lc "$pack/licences/"

export COPYFILE_DISABLE=1 # no macOS extras in the archive
tar -czf "$out/vamplifier-$platform.tar.gz" -C "$work" vamplifier
tar -tzf "$out/vamplifier-$platform.tar.gz"

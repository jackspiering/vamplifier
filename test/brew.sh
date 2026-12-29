#!/bin/sh
# Installs a release with Homebrew, from a tap that only exists for this test.
#
# usage: brew.sh VERSION BASE_URL SHA256SUMS
#
# BASE_URL is where the downloads are, and can start with file://. SHA256SUMS may lack
# the ones for other systems.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
tap=vamplifier/try
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_ENV_HINTS=1
brew --version
trap 'brew uninstall --force vamplifier >/dev/null 2>&1; brew untap --force $tap >/dev/null 2>&1' EXIT
brew tap-new --no-git $tap > /dev/null
sums=$(mktemp)
cp "$3" "$sums"
for system in macos-arm64 linux-aarch64 linux-x86_64; do
  grep -q "vamplifier-$system.tar.gz" "$sums" || printf '%064d  vamplifier-%s.tar.gz\n' 0 $system >> "$sums"
done
"$here/../release/formula.sh" "$1" "$2" "$sums" > "$(brew --repository $tap)/Formula/vamplifier.rb"
brew style $tap/vamplifier
brew install --formula $tap/vamplifier
brew test $tap/vamplifier
for command in vamp vamplifier; do "$(brew --prefix)/bin/$command" version | grep -F "Vamplifier $1 "; done
ls "$(brew --prefix)/share/vamplifier/licences/blood"

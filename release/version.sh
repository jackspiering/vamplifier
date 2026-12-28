#!/bin/sh
# Prints the version, after checking that it is the same everywhere.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^    version: "\(.*\)"$/\1/p' package.blood)
grep -qxF "pub const VERSION: str = \"$version\"" src/app/words.blood || {
  echo "package.blood says $version, but src/app/words.blood has another version" >&2
  exit 1
}
grep -qxF "## $version" CHANGELOG.md || {
  echo "CHANGELOG.md has nothing about $version" >&2
  exit 1
}
echo "$version"

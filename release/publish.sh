#!/bin/sh
# Puts the downloads in DIR on GitHub as a pre-release. After this, nobody can change
# them or use the same version again. Safe to run again after a failure.
#
# usage: publish.sh VERSION COMMIT DIR    (with GH_TOKEN and GH_REPO)
set -eu
tag=v$1 commit=$2 dir=$3
here=$(cd "$(dirname "$0")" && pwd)

case $(gh release view "$tag" --json isDraft --jq .isDraft 2>/dev/null || true) in
  false) echo "$tag is there already"; exit ;;
  true) gh release delete "$tag" --yes ;; # an earlier try stopped halfway
esac
cd "$dir"
shasum -a 256 vamplifier-*.tar.gz | tee SHA256SUMS
[ "$(wc -l < SHA256SUMS)" -eq 3 ]
"$here/notes.sh" "$1" > notes.md
# First as a draft with all its files, because publishing locks it.
gh release create "$tag" --draft --prerelease --target "$commit" --title "Vamplifier $1" --notes-file notes.md vamplifier-*.tar.gz SHA256SUMS
gh release edit "$tag" --draft=false

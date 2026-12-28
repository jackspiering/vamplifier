#!/bin/sh
# Makes a pre-release the latest version, and gives it to Homebrew. Builds nothing:
# people get the files that were tried. Safe to run again after a failure.
#
# usage: promote.sh VERSION    (with GH_TOKEN, GH_REPO and TAP_KEY)
set -eu
version=$1 tag=v$1 tap=jackspiering/homebrew-tap
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

latest=$(gh release list --exclude-drafts --exclude-pre-releases --limit 100 --json tagName --jq '.[].tagName' | sort -V | tail -n 1)
if [ -n "$latest" ] && [ "$(printf '%s\n%s\n' "$latest" "$tag" | sort -V | tail -n 1)" != "$tag" ]; then
  echo "$latest is out already, and is newer than $tag" >&2
  exit 1
fi

gh release download "$tag" --pattern SHA256SUMS --dir "$work"
"$here/formula.sh" "$version" "https://github.com/$GH_REPO/releases/download/$tag" "$work/SHA256SUMS" > "$work/vamplifier.rb"
gh release edit "$tag" --prerelease=false --latest

umask 077
printf '%s\n' "$TAP_KEY" > "$work/key"
gh api meta --jq '.ssh_keys[]' | sed 's/^/github.com /' > "$work/known"
export GIT_SSH_COMMAND="ssh -i $work/key -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$work/known"
git clone -q "git@github.com:$tap.git" "$work/tap"
cd "$work/tap"
umask 022
mkdir -p Formula
cat "$work/vamplifier.rb" > Formula/vamplifier.rb
git add Formula/vamplifier.rb
if git diff --cached --quiet; then echo "Homebrew has $version already"; exit; fi
git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" commit -qm "Vamplifier $version"
git push -q origin HEAD:main

#!/bin/sh
# What still has to happen for this version? Prints one of:
#   publish    this version is new
#   approve    this commit's version is a pre-release that waits for approval
#   nothing    this version is out, or belongs to an earlier commit
#
# usage: state.sh VERSION COMMIT    (with GH_TOKEN and GH_REPO)
set -eu
tag=v$1 commit=$2
newest=$(gh release list --exclude-drafts --limit 100 --json tagName --jq '.[].tagName' | sort -V | tail -n 1)
pre=$(gh release view "$tag" --json isDraft,isPrerelease --jq 'if .isDraft then "" else .isPrerelease end' 2>/dev/null || true)
if [ -z "$pre" ]; then
  if [ -n "$newest" ] && [ "$(printf '%s\n%s\n' "$newest" "$tag" | sort -V | tail -n 1)" != "$tag" ]; then
    echo "$tag is older than $newest" >&2
    exit 1
  fi
  echo publish
elif [ "$pre" = true ] && [ "$(gh api "repos/$GH_REPO/commits/$tag" --jq .sha)" = "$commit" ]; then
  echo approve
else
  echo nothing
fi

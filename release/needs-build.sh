#!/bin/sh
# Does a change need the builds and their tests? Prints "no" if it only touches the
# pictures and the text, and "yes" for everything else, or when it can't tell.
#
# CHANGELOG.md isn't here, because the release scripts read it.
#
# usage: needs-build.sh BEFORE AFTER
set -eu
# With renames, a file that moves from src/ to docs/ would only show up in docs/.
files=$(git -c core.quotePath=false diff --name-only --no-renames "$1" "$2" --) || files=
printf '%s\n' "$files" >&2
if [ -z "$files" ] || printf '%s\n' "$files" | grep -qvE '^(assets/|docs/|README\.md$)'; then
  echo yes
else
  echo no
fi

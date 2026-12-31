#!/bin/sh
# Can VERSION of Blood do P-384 by itself? Then Vamplifier doesn't need AWS-LC any more.
# Builds a copy of Vamplifier with Blood's own TLS, tries it, and prints one of:
#   yes      it can
#   ask      not by itself, but it looks as if a program can ask for it now
#   no       not yet
#   broken   Vamplifier doesn't build with it, or says something unexpected
# Everything else goes to stderr. It fails when it couldn't try, as without a network.
#
# usage: own-encryption.sh VERSION    (with GH_TOKEN)
#
# Needs what encryption.sh needs. "Encryption" in docs/design.md says how to go back.
set -eu
version=$1 blood=anomalyco/blood
here=$(cd "$(dirname "$0")" && pwd)
dir=$(mktemp -d "${TMPDIR:-/tmp}/vamp.XXXXXX")
trap 'rm -rf "$dir"' EXIT
trap 'exit 1' INT TERM
answer() {
  echo "$2" >&2
  echo "$1"
  exit
}

PATH=$("$here/../release/install-blood.sh" "$version"):$PATH
cp -R "$here/../package.blood" "$here/../package.lock" "$here/../src" "$dir"
cd "$dir"
sed -i.bak "s/toolchain: \".*\"/toolchain: \"$version\"/; /name: \"tls\.awslc\"/d" package.blood
sed -i.bak "s/BLOOD_VERSION: str = \".*\"/BLOOD_VERSION: str = \"$version\"/" src/app/build.blood
sed -i.bak 's/tls\.awslc\.Sys, tls\.awslc\.Live/tls.Unaudited/' src/main.blood
rm package.blood.bak src/app/build.blood.bak src/main.blood.bak
# With AWS-LC still in it, the answer would always be yes.
if grep -rhv '^ *//' package.blood src | grep awslc >&2; then answer broken "AWS-LC is still in it."; fi
blood --version >&2
blood pkg update >&2
blood build vamplifier.main --release -o vamplifier >&2 || answer broken "It doesn't build."

# Only the server with P-384 counts, whatever Blood does with the one that is too old.
"$here/encryption.sh" ./vamplifier > says 2>&1 || true
cat says >&2
if grep -qx "good: only P-384" says; then answer yes "It works."; fi
if ! grep -q "^wrong: only P-384" says || ! grep -q "^vamp: this station needs a kind of encryption" says; then
  answer broken "It says something unexpected."
fi

# Blood knows P-384, but leaves it out on purpose unless a program asks for it, and in
# 0.0.28 a program couldn't. These two files said nothing about groups then.
for file in service unaudited; do
  if ! gh api "repos/$blood/contents/pkg/tls/$file.blood?ref=v$version" -H "Accept: application/vnd.github.raw" > "$file"; then
    if grep -q '"404"' "$file"; then answer broken "Blood has no pkg/tls/$file.blood any more."; fi
    exit 1
  fi
  if grep -i group "$file" >&2; then answer ask "pkg/tls/$file.blood has something about groups now."; fi
done
closed=$(gh issue view 245 --repo $blood --json closedAt --jq '.closedAt // ""')
released=$(gh release view "v$version" --repo $blood --json publishedAt --jq .publishedAt)
if [ -n "$closed" ] && [ "$(printf '%s\n%s\n' "$closed" "$released" | sort | head -n 1)" = "$closed" ]; then
  answer ask "Blood closed its issue about P-384 before this version."
fi
answer no "Not yet."

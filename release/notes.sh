#!/bin/sh
# Prints the release notes: what CHANGELOG.md says about VERSION, and how to install it.
#
# usage: notes.sh VERSION
set -eu
cd "$(dirname "$0")/.."
awk -v title="## $1" '$0 == title { on = 1; next } /^## / { on = 0 } on' CHANGELOG.md | sed '/./,$!d'
cat <<EOT

## Install

\`\`\`sh
brew install jackspiering/tap/vamplifier
\`\`\`

If you have it already, use \`brew upgrade vamplifier\`. The [README](https://github.com/jackspiering/vamplifier#install) also explains how to install it without Homebrew.

> [!WARNING]
> For \`https\` addresses, Vamplifier uses Blood's own encryption, which is early pre-alpha and unaudited. See [Security](https://github.com/jackspiering/vamplifier#security).
EOT

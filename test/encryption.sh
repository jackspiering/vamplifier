#!/bin/sh
# Can VAMP agree on an encryption with a server that only takes P-384? Some stations are
# like that. And does it say so when it can't, with a server that is too old?
#
# The server's certificate is worthless, and VAMP has to refuse it. It only gets to see
# that certificate after the two agreed, so this proves both.
#
# usage: encryption.sh VAMP
#
# Needs openssl, and the certificates that the system trusts (ca-certificates).
set -eu
vamp=$1 port=${PORT:-28443}
dir=$(mktemp -d "${TMPDIR:-/tmp}/vamp.XXXXXX")
pids=
stop() {
  # shellcheck disable=SC2086
  [ -z "$pids" ] || kill $pids 2>/dev/null || true
  rm -rf "$dir"
}
trap stop EXIT
trap 'exit 1' INT TERM
export HOME="$dir" XDG_CONFIG_HOME="$dir" XDG_STATE_HOME="$dir" XDG_DATA_HOME="$dir" XDG_CACHE_HOME="$dir"

openssl version
# By default, this makes a certificate that signs others. Those aren't for servers.
cat > "$dir/conf" <<'CONF'
[req]
distinguished_name = name
x509_extensions = server
[name]
[server]
basicConstraints = critical, CA:FALSE
subjectAltName = IP:127.0.0.1
CONF
openssl req -x509 -config "$dir/conf" -newkey rsa:2048 -nodes -days 2 -subj /CN=127.0.0.1 -keyout "$dir/key" -out "$dir/cert" 2> /dev/null

# try NAME WANT SERVER_OPTION...
failed=0
try() {
  name=$1 want=$2
  shift 2
  port=$((port + 1))
  openssl s_server -accept $port -key "$dir/key" -cert "$dir/cert" -www "$@" > "$dir/server" 2>&1 &
  server=$!
  pids="$pids $server"
  sleep 1
  kill -0 $server || { cat "$dir/server"; exit 1; }
  "$vamp" play "https://127.0.0.1:$port/" > "$dir/says" 2>&1 < /dev/null &
  player=$!
  pids="$pids $player"
  # An emulated processor needs a while.
  n=0
  until grep -qE 'encryption|secure connection|certificate' "$dir/says" || [ $n -ge 150 ]; do
    sleep 0.2
    n=$((n + 1))
  done
  kill $player 2>/dev/null || true
  if grep -qF "$want" "$dir/says"; then echo "good: $name"; else
    echo "wrong: $name. It should say \"$want\", but it says:"
    cat "$dir/says"
    failed=1
  fi
}
try "only P-384" "doesn't trust the station's security certificate" -tls1_3 -groups P-384
try "only TLS 1.2" "needs a kind of encryption that Vamplifier doesn't support yet" -tls1_2
exit $failed

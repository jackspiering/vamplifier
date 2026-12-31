#!/bin/sh
# Does VAMP still work on an old processor? Plays a test station on an emulated one:
# an Intel Core 2 from 2006 on x86-64, and a Raspberry Pi 4 on ARM. Then it has to agree
# on an encryption. Needs qemu-user, and what linux-sound.sh and encryption.sh need.
#
# usage: old-cpu.sh VAMP
set -eu
here=$(cd "$(dirname "$0")" && pwd)
vamp=$(readlink -f "$1")
case $(uname -m) in
  x86_64) emulator="qemu-x86_64 -cpu Conroe" ;;
  aarch64) emulator="qemu-aarch64 -cpu cortex-a72" ;;
esac
old=$(mktemp)
trap 'rm -f "$old"' EXIT
printf '#!/bin/sh\nexec %s "%s" "$@"\n' "$emulator" "$vamp" > "$old"
chmod +x "$old"
echo "$emulator"
"$old" version
"$here/linux-sound.sh" "$old" 48000 24 8
"$here/encryption.sh" "$old"

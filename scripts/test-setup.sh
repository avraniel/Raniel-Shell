#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
export HOME="$temp/home" XDG_CONFIG_HOME="$temp/config" XDG_DATA_HOME="$temp/user data" XDG_RUNTIME_DIR="$temp"
mkdir -p "$HOME" "$XDG_CONFIG_HOME" "$temp/bin"
export PATH="$temp/bin:$PATH"
printf '#!/bin/sh\nexit 1\n' >"$temp/bin/systemctl"
printf '#!/bin/sh\ntouch "$HOME/sudo-called"\nexit 1\n' >"$temp/bin/sudo"
chmod +x "$temp/bin/"*
setup() { bash scripts/setup.sh "$@"; }
base="$XDG_DATA_HOME/raniel-shell"
entry="$XDG_CONFIG_HOME/autostart/raniel-shell.desktop"
echo untouched > "$XDG_CONFIG_HOME/kscreenlockerrc"
setup install --no-deps
first=$(readlink "$base/current")
test -s "$base/current/modules/core/lock_wallpaper.py"
grep -Fq "$base/current/shell.qml" "$entry"
if command -v desktop-file-validate >/dev/null; then desktop-file-validate "$entry"; fi
setup disable
test ! -e "$entry"
setup install --no-deps --no-autostart
test ! -e "$entry"
[[ $(readlink "$base/current") != "$first" ]]
setup rollback
[[ $(readlink "$base/current") == "$first" ]]
echo unmanaged > "$entry"
if setup enable; then exit 1; fi
if setup uninstall; then exit 1; fi
grep -qx unmanaged "$entry"
rm "$entry"
setup enable
setup uninstall
[[ ! -e $entry && ! -L $base/current && ! -e $base/releases && ! -e $HOME/sudo-called ]]
grep -qx untouched "$XDG_CONFIG_HOME/kscreenlockerrc"
test -n "$(find "$XDG_DATA_HOME/raniel-shell-backups" -name shell.qml -print -quit)"
echo 'Setup lifecycle passed'

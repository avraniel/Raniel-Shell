#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox/data" XDG_CONFIG_HOME="$sandbox/config"
base="$XDG_DATA_HOME/raniel-shell"
if scripts/install.sh rollback 2>/dev/null; then exit 1; fi
scripts/install.sh
first=$(readlink "$base/current")
scripts/install.sh
[[ "$(readlink "$base/current")" != "$first" ]]
scripts/install.sh rollback
[[ "$(readlink "$base/current")" == "$first" ]]
cmp shell.qml "$base/current/shell.qml"
[[ ! -e "$XDG_CONFIG_HOME/autostart" && ! -e "$base/current/out.mp4" ]]
echo "Install and rollback passed"

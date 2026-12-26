#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
export HOME="$temp" XDG_RUNTIME_DIR="$temp" QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
export PATH="$temp:$PATH"
printf '#!/bin/sh\necho delivered >> "$HOME/notifications"\n' > "$temp/notify-send"
chmod +x "$temp/notify-send"
for mode in 0 1; do
    export XDG_CONFIG_HOME="$temp/config$mode" XDG_DATA_HOME="$temp/data $mode" RANIEL_REDUCED_MOTION="$mode"
    export QT_SCALE_FACTOR=1.25
    for restart in 0 1; do
        HUB_RESTART=$restart timeout 7 qs -p "$PWD/productivity-test.qml" 2>&1 | tee "$temp/log"
        grep -Eq 'Productivity passed|Restart passed' "$temp/log"
        ! grep -Eq 'TypeError|ReferenceError|Binding loop|Error: |Cannot assign' "$temp/log" || exit 1
    done
done
test "$(wc -l < "$temp/notifications")" = 2

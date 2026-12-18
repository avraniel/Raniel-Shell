#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
runtime=$(mktemp -d)
trap 'rm -rf "$runtime"' EXIT
export XDG_RUNTIME_DIR="$runtime" XDG_CONFIG_HOME="$runtime/config" QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
unset WAYLAND_DISPLAY
export DBUS_SESSION_BUS_ADDRESS=unix:path="$runtime/no-session"
check_profile() {
    RANIEL_MOTION="$1" RANIEL_THEME="$2" RANIEL_REDUCED_MOTION="$3" QT_SCALE_FACTOR="$4" \
        timeout 9 qs -p "$PWD/fusion-test.qml" >"$runtime/output" 2>&1 || { cat "$runtime/output"; exit 1; }
    if grep -E 'Error: |Binding loop|Cannot assign|Unable to assign|WARN scene|Failed to load' "$runtime/output"; then exit 1; fi
    grep 'Fusion passed' "$runtime/output" || { cat "$runtime/output"; exit 1; }
}
check_profile Fluid 'Cyberpunk Red' 0 1
check_profile Elastic Glass 0 1.25
check_profile Minimal 'Minimal Black' 0 1.5
check_profile Classic 'Cyberpunk Red' 0 1
check_profile Fluid Glass 1 1.25

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
runtime=$(mktemp -d)
trap 'rm -rf "$runtime"' EXIT
export XDG_RUNTIME_DIR="$runtime" XDG_CONFIG_HOME="$runtime/config" QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
unset WAYLAND_DISPLAY RANIEL_MOTION RANIEL_THEME RANIEL_REDUCED_MOTION
mkdir -p "$XDG_CONFIG_HOME"
python3 - "$runtime" <<'PY'
from pathlib import Path
import sys
from PIL import Image
folder = Path(sys.argv[1])
sample = folder / 'blue sample.png'
Image.new('RGB', (32,32), '#0671ff').save(sample)
(folder / 'config/plasma-org.kde.plasma.desktop-appletsrc').write_text(
    '[Containments][1][Wallpaper][org.kde.image][General]\nImage=' + sample.as_uri() + '\n')
PY
for restore in 0 1; do
    RANIEL_PREFS_TEST=1 RANIEL_RESTORE_TEST="$restore" timeout 8 qs -p "$PWD/settings-test.qml" >"$runtime/log" 2>&1 || { cat "$runtime/log"; exit 1; }
    if grep -E 'Error: |Binding loop|Cannot assign|Unable to assign|WARN scene|Failed to load' "$runtime/log"; then exit 1; fi
    grep 'Settings passed' "$runtime/log" || { cat "$runtime/log"; exit 1; }
done

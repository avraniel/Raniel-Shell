#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
runtime=$(mktemp -d)
trap 'rm -rf "$runtime"' EXIT
export XDG_RUNTIME_DIR="$runtime" XDG_CONFIG_HOME="$runtime/config" QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
unset WAYLAND_DISPLAY
# Exercise workspace delegates without touching a real Plasma session.
cat > "$runtime/qdbus6" <<'STUB'
#!/usr/bin/env bash
case "$3" in
  currentDesktop) cat "$XDG_RUNTIME_DIR/current" ;;
  *.count) echo 4 ;;
  setCurrentDesktop) echo "$4" > "$XDG_RUNTIME_DIR/current" ;;
esac
STUB
cat > "$runtime/curl" <<'STUB'
#!/usr/bin/env bash
echo fetch >> "$XDG_RUNTIME_DIR/weather.calls"
echo '{"current":{"temperature_2m":12,"weather_code":1}}'
STUB
cat > "$runtime/cava" <<'STUB'
#!/usr/bin/env bash
echo start >> "$XDG_RUNTIME_DIR/audio.calls"
printf '50;%.0s' {1..48}
echo
exec sleep 6
STUB
chmod +x "$runtime"/{qdbus6,curl,cava}
echo 2 > "$runtime/current"
export PATH="$runtime:$PATH"
timeout 5 qs -p "$PWD/codex-review-test.qml" >"$runtime/review" 2>&1 || { cat "$runtime/review"; exit 1; }
grep "Review passed" "$runtime/review" || { cat "$runtime/review"; exit 1; }
timeout 10 qs -p "$PWD/smoke.qml" 2>&1 | tee "$runtime/output"
test "$(wc -l < "$runtime/weather.calls")" -eq 1
test "$(wc -l < "$runtime/audio.calls")" -eq 1
grep -q 'Smoke passed' "$runtime/output"
if grep -E 'TypeError|ReferenceError|Binding loop|Error: |Cannot assign' "$runtime/output"; then exit 1; fi
export XDG_CONFIG_HOME="$runtime/config" XDG_DATA_HOME="$runtime/data"
mkdir -p "$XDG_DATA_HOME/wallpapers"
# Supply a local thumbnail even on machines without installed wallpaper packages.
echo 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=' | base64 -d > "$XDG_DATA_HOME/wallpapers/sample.png"
for i in 1 2 3 4 5; do
    cp "$XDG_DATA_HOME/wallpapers/sample.png" "$XDG_DATA_HOME/wallpapers/sample$i.png"
done
cat > "$runtime/plasma-apply-wallpaperimage" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" >> "$XDG_RUNTIME_DIR/applied"
STUB
chmod +x "$runtime/plasma-apply-wallpaperimage"
mkdir -p "$runtime/extra images"
cp "$XDG_DATA_HOME/wallpapers/sample.png" "$runtime/extra images/custom.png"
export RANIEL_MOCK_WALLPAPER=1
timeout 8 qs -p "$PWD/launcher-test.qml" 2>&1 | tee "$runtime/launcher"
test "$(tail -n 1 "$runtime/applied")" = "$XDG_DATA_HOME/wallpapers/sample.png"
grep -q 'Launcher passed' "$runtime/launcher"
if grep -E 'TypeError|ReferenceError|Binding loop|Error: |Cannot assign' "$runtime/launcher"; then exit 1; fi
RANIEL_RESTORE_TEST=1 timeout 4 qs -p "$PWD/launcher-test.qml" 2>&1 | tee "$runtime/restore"
grep -q 'Restored launcher' "$runtime/restore"

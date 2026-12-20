#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
pid=
cleanup() {
    if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; fi
    rm -rf "$temp"
}
trap cleanup EXIT
export XDG_CONFIG_HOME="$temp" XDG_CONFIG_DIRS="$temp" DBUS_SESSION_BUS_ADDRESS="unix:path=$temp/no-bus"
desktop="$temp/plasma-org.kde.plasma.desktop-appletsrc"
locker="$temp/kscreenlockerrc"
printf '[Daemon]\nTimeout=17\n[Greeter]\nWallpaperPlugin=org.kde.color\n' > "$locker"
touch "$temp/one photo.png" "$temp/two.jpg"
set_image() {
    cat > "$desktop.tmp" <<EOF
[Containments][9]
lastScreen=1
[Containments][9][Wallpaper][org.kde.image][General]
Image=file://$temp/two.jpg
[Containments][10]
lastScreen=0
wallpaperplugin=${2:-org.kde.image}
[Containments][10][Wallpaper][org.kde.image][General]
Image=file://$temp/$1
EOF
    mv "$desktop.tmp" "$desktop"
}
expect_image() {
    for attempt in {1..50}; do
        if grep -Fqx "Image=file://$temp/$1" "$locker"; then return; fi
        sleep 0.1
    done
    cat "$locker"
    exit 1
}
set_image one%20photo.png
python3 -B modules/core/lock_wallpaper.py --watch > "$temp/log" &
pid=$!
expect_image one%20photo.png
set_image two.jpg
expect_image two.jpg
grep -Fxq 'Timeout=17' "$locker"
grep -Fxq '[Greeter][Wallpaper][org.kde.image][General]' "$locker"
! grep -q 'WallpaperPlugin=org.kde.color' "$locker" || exit 1
set_image one%20photo.png org.kde.slideshow
[[ $(python3 -B modules/core/lock_wallpaper.py) == "No static desktop image" ]]
echo "Lock wallpaper sync passed"

kill "$pid"
wait "$pid" || true
pid=
export XDG_DATA_HOME="$temp/data" XDG_RUNTIME_DIR="$temp" QT_QPA_PLATFORM=offscreen
ffmpeg -loglevel error -f lavfi -i testsrc2=size=128x72:rate=10 -t 1 "$temp/test video.mp4"
cat > "$desktop" <<EOF
[Containments][10]
lastScreen=0
wallpaperplugin=org.skwd.wall.plasma
[Containments][10][Wallpaper][org.skwd.wall.plasma][General]
Assignments={"DP-1":{"assignment":{"source":{"path":"$temp/two.jpg"}}},"HDMI-A-2":{"assignment":{"source":{"kind":"video","path":"$temp/test video.mp4"}}}}
EOF
PYTHONPATH=modules/core python3 -B - <<'PY'
import os
from pathlib import Path
import lock_wallpaper as lock

root = Path(os.environ["XDG_CONFIG_HOME"])
locker = root / "kscreenlockerrc"
video = lock.desktop_image("HDMI-A-2")
assert video == root / "test video.mp4"
assert lock.sync("auto", video) == "Video + preview"
assert "VideoUrl=" + video.as_uri() in locker.read_text()
assert "WallpaperPlugin=org.raniel.lockvideo" in locker.read_text()
preview = root / "data/raniel-shell/lock-preview/frame.jpg"
assert preview.read_bytes().startswith(b"\xff\xd8")
assert lock.sync("static", video) == "Static preview"
assert "WallpaperPlugin=org.kde.image" in locker.read_text()
assert lock.sync("auto", lock.desktop_image("DP-1")) == "Following desktop"
assert "Image=" + (root / "two.jpg").as_uri() in locker.read_text()
print("Video, still and image transitions passed")
PY

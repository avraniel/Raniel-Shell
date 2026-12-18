# Raniel Shell

An independent, optional **Quickshell/QML desktop enhancement for KDE Plasma Wayland**. Inspired by the visual interaction concepts of Caelestia Shell and bnsplits dotfiles; not a fork or a drop-in replacement for Plasma/KWin.

![Dashboard preview with sample data](docs/dashboard.png)

![Media controls with simulated playback](docs/media.png)

*Offscreen previews with sample data.*

## Bottom launcher

Hover at the bottom center to reveal the launcher. Click the search field to type. Use Up/Down and Enter to launch an app, Tab to cycle categories, and Escape to close. Moving outside for 380 ms also closes it. A Plasma panel at the bottom may compete for the same edge.

Star an app to add it to Favorites. Recent contains the last ten distinct apps requested through this launcher. Both lists store only desktop IDs in `$XDG_CONFIG_HOME/raniel-shell/launcher.ini` (normally `~/.config/raniel-shell/launcher.ini`). Remove that file after stopping the shell to clear both lists.

Wallpapers browses images directly inside your XDG Pictures/Wallpapers folder and local and system wallpaper packages. Click a thumbnail to apply it immediately. Scroll the mouse wheel over the gallery or use Right/Down for next and Left/Up for previous. Browsing only previews images. To apply the highlighted image, click **Apply wallpaper**. Either action to apply a wallpaper runs `plasma-apply-wallpaperimage`. This changes the Plasma session wallpaper and may affect multiple displays. Closing the shell leaves that choice in place. Use Plasma desktop settings to restore the previous image.

## Quick controls

Hover over the clock or status icons near the bottom left to reveal Quick controls. Move outside the panel and trigger for 230 ms to close it. Drag the slider for default PipeWire output volume (0–100%) or click Mute. Wi-Fi and Bluetooth tiles toggle the system radios immediately, which can disconnect devices. Hovering alone changes no device settings. Unavailable services disable the corresponding controls. Requires Quickshell Networking, Bluetooth and PipeWire modules and Qt Quick Controls.

## Dashboard

Move the pointer to the top-center strip (8 logical pixels high) to reveal the dashboard. Move outside it for 220 ms to close. Click the media card to open Media. The border and shoulders are decorative. The decorative frame passes clicks through outside interactive areas. The left sidebar reserves 52 logical pixels per output while running. Only the expanded launcher enables on-demand keyboard focus. A Plasma panel at the top may overlap it.

- Click a numbered sidebar button to switch KWin desktops. The label updates every three seconds. The bottom shows local time, Wi-Fi radio state and power source. A dash means unavailable.
- Media prefers a playing MPRIS player and shows album art, previous, play/pause and next controls. The 48-bar visualizer uses CAVA with the PulseAudio output monitor (including PipeWire-Pulse) while playing on the Media tab. Reduced motion disables the visualizer.
- Performance uses Python 3 to sample CPU and RAM from /proc and CPU temperature from Linux thermal zones or hwmon. A dash indicates missing data.
- Workspaces shows numbered KWin desktops. Click a tile to switch via qdbus6.
- Dashboard displays local time, the current month, a mini-player and weather. Click the artwork to open Media. While Dashboard is open, curl requests current conditions from [Open-Meteo](https://open-meteo.com/) with London as a sample location. Edit `city` and `coordinates` in `modules/dashboard/Weather.qml` to change it. Each output caches successful results for 15 minutes. Set `weatherEnabled` to false in Dashboard.qml to disable requests.

Edit `durationMs`, `curve` (for example `Easing.InOutCubic`) and `reducedMotion` in `modules/dashboard/Dashboard.qml`. A single animated value drives the outline, dimensions and fade.

**Manual testing only.** Live KWin input routing and output changes still need validation.

## Prerequisites

- KDE Plasma 6 running on Wayland
- Quickshell and its Wayland layer-shell support installed
- Qt Quick, Shapes, Controls and Layouts. QtTest and Qt 6 qmllint are used by the tests.
- Python 3, curl, qdbus6 and plasma-apply-wallpaperimage for desktop integrations. CAVA is optional for visualization.

## Run (manual test)

```bash
git clone https://github.com/avraniel/Raniel-Shell.git
cd Raniel-Shell
qs -p "$PWD/shell.qml"
```

If `qs` is not present, install Quickshell according to its distribution documentation. Close the terminal process to stop the prototype. Do not autostart yet.

## Rollback and validation

Stop the foreground instance with Ctrl+C. Run `qs -p "$PWD/controls.qml"` for the working Quick Controls version without the launcher. Run `qs -p "$PWD/dashboard.qml"` for the previous dashboard and sidebar without quick controls. Run `qs -p "$PWD/classic.qml"` for the original frame and sidebar with the previous dashboard. Use `qs -p "$PWD/hover.qml"` to restore the tested hover dashboard without the frame and sidebar, `qs -p "$PWD/preview.qml"` for the previous click-to-open dashboard or `qs -p "$PWD/phase0.qml"` for the floating prototype. Stop it the same way to return to plain Plasma.

Run `scripts/check.sh` for structure and qmllint. Run `scripts/smoke.sh` and `QT_SCALE_FACTOR=1.25 scripts/smoke.sh` for offscreen component tests with Quickshell 0.3.2. These use QtTest pointer events, simulated audio and radio devices, weather, CAVA and qdbus6 responses and regular windows and cannot verify compositor behavior.

Before enabling autostart, test each desktop entrypoint separately on Plasma Wayland with matching Quickshell and Qt builds.

1. Place an application beneath the overlay. Verify clicks and scrolling outside the panel, including transparent lower corners and the top strip. Check while collapsed, expanded and reversing.
2. Open one output independently, then both. Check centering at different scales, hotplug an external display and verify the remaining overlay still responds.
3. Switch all tabs, change virtual desktops and test playback. Stop the shell and verify Plasma input and panel geometry return to normal.

## Architecture

- `shell.qml` - one transparent overlay per screen, input masking
- `modules/island/Island.qml` - isolated animation prototype
- `docs/ROADMAP.md` - milestones and technical acceptance criteria
- `scripts/check.sh` - structure checks (not a runtime verification)

## Safety

This does **not** disable Plasma panels, alter KWin, or change Raniel Island. The shell deliberately avoids systemd services and autostart to prevent conflicts. Run only one shell overlay at first while testing.

## References and credit

Animation ideas studied from:
- https://github.com/caelestia-dots/shell
- https://github.com/bnsplits/dotfiles

This project uses an original implementation of its initial prototype. Check upstream licenses before reusing or distributing their code or visual assets.

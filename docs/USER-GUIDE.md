# Raniel Shell — User guide

[← Back to project overview](../README.md)

An independent, optional **Quickshell/QML desktop enhancement for KDE Plasma Wayland**. Inspired by the visual interaction concepts of Caelestia Shell and bnsplits dotfiles; not a fork or a drop-in replacement for Plasma/KWin.

## Productivity Hub

For a manual preview, run `qs -p "$PWD/shell.qml"` from the checkout after stopping any existing shell instance. The hub needs no account. A fresh library is empty.

### Open and control the panel

Move the pointer to the top edge just left of the right-hand notification area. The Hub is inset by up to 72 logical pixels (less on narrower outputs), so the far-right edge remains free when collapsed. The trigger blends into the top edge with no persistent marker. Hover to reveal Notes, Tasks and the pending count; hover briefly or click to open, depending on your activation preference. **Pin** keeps the panel visible when you leave. **Esc** saves editing changes and closes it, including when pinned. The dashboard and notification drawer yield this corner while the hub is open. Close it to use those panels again.

Open **Dashboard → Settings → Productivity Hub**. Toggle the hub, switch between hover and click, cycle 360, 384 and 400 px widths, hide the counter or disable reminders. The panel shrinks on narrow screens and follows the shell palette, motion preset and reduced-motion setting.

**Shortcut** is off by default. Turn it on and choose **Configure in KDE**. In KDE Shortcuts, search for **Toggle Productivity Hub** under **Raniel Productivity**, assign a free key combination and apply. The shell requests no default binding. The shortcut targets the first screen. To release a custom binding, clear it in KDE.

### Notes

Choose **+ New note** and type a title or a multiline body. Changes save after a short pause and when leaving the editor. Pin a note to sort it first. Search matches titles and bodies. Filter by Personal, Work, Church or Projects. **Preview** renders a local Markdown subset with headings, emphasis, bold, inline code and bullet lists. Raw HTML and remote images stay inert.

**Create task from note** copies the title, category and body to a new task and keeps the original note. Select a row to edit it. **Delete** requires confirmation.

### Tasks

Type in **Quick task** and press Enter, or choose **+ Task** with the field empty to open the full editor. Select High, Medium or Low. Enter an optional due date as `YYYY-MM-DD` and an independent reminder as `YYYY-MM-DD HH:MM` in 24-hour local time. Clear a field to remove it. Invalid schedule edits keep the previous valid schedule. **Done** in the editor closes it. **Done** on a task row completes the task.

- **Today** includes overdue work. New tasks created here default to today.
- **Upcoming** lists future due dates. **All** includes all pending tasks, including undated work.
- **Completed** lets you restore a task. Progress counts tasks finished today against that count plus unfinished tasks due today or earlier.

Reminders require a running shell and `notify-send`. The shared scheduler checks every 15 seconds and catches up on missed times at startup. Tasks due in the same check share a generic desktop alert to keep private text out of notifications. A saved marker prevents repeated alerts across screens and restarts. A failed notification after the marker is saved is not retried automatically. Change the reminder time to schedule it again.

### Files, backups and recovery

The shared library is `$XDG_DATA_HOME/raniel-shell/productivity/hub.json`, normally `~/.local/share/raniel-shell/productivity/hub.json`. Preferences are in `$XDG_CONFIG_HOME/raniel-shell/productivity.ini`. Releases and code rollbacks leave the library in place. Local JSON is private to your user by default and unencrypted. Keep exported copies in a private folder. Only one running shell can write the library.

In Productivity Hub settings, **Backup** creates a timestamped sibling of the library. **Export JSON** saves a copy at a local path you select. **Import JSON** validates a version 1 library of up to 16 MiB, backs up the current library and replaces it. Choose a backup there to restore it. If startup reports a locked or invalid library, stop other shell copies first. For damaged data, stop the shell, keep a copy of the damaged file and restore a known-good backup as `hub.json` before restarting.

### Verification

Run `bash scripts/test-productivity.sh` and `python3 -B scripts/test-productivity.py`. The isolated UI harness exercises two panel instances sharing one store, input and restart at 125% scaling with normal and reduced motion. The helper tests cover invalid imports, interrupted writes, private permissions and backup restoration.

On a physical Plasma 6 Wayland session, verify the following before promoting the branch.

1. Open a text editor, hover the corner, type into a note, press Esc and check where subsequent keystrokes land. Pin the panel and switch applications.
2. Check that clicks outside the rounded corner pass through and the dashboard and notifications remain accessible after closing. Test mixed-DPI displays and unplug a screen during editing.
3. Assign an unused KDE shortcut, verify the launcher binding stays intact, and test the native import and export dialogs.
4. Schedule a reminder, watch for one Plasma notification across displays, then restart and verify it stays dismissed. Check Do Not Disturb separately.

## Install on another computer

Start in a KDE Plasma 6 Wayland session with Git installed. Run this as your desktop user. The package manager may request sudo and confirmation.

```bash
git clone --branch main https://github.com/avraniel/Raniel-Shell.git && cd Raniel-Shell && bash scripts/setup.sh install
```

The installer detects Arch-based, Fedora and Debian/Ubuntu systems. Package availability depends on your release and repositories. It checks Quickshell imports, runs the project checks, saves a versioned copy and registers a KDE startup entry for the next login. It leaves Plasma panels and existing systemd services alone. If a conflicting service is detected, use `--no-autostart`. To start now, run the command printed by the installer.

Run these commands from the Git checkout as needed.

| Task | Command |
| --- | --- |
| Preview package command | `bash scripts/setup.sh plan` |
| Use dependencies you already installed | `bash scripts/setup.sh install --no-deps` |
| Install without adding startup | `bash scripts/setup.sh install --no-autostart` |
| Enable or disable next-login startup | `bash scripts/setup.sh enable` or `bash scripts/setup.sh disable` |
| Update from the tracked branch | `bash scripts/setup.sh update` |
| Save settings and startup files | `bash scripts/setup.sh backup` |
| Swap current and previous releases | `bash scripts/setup.sh rollback` |
| Remove startup and archive installed releases | `bash scripts/setup.sh uninstall` |

Stop a running instance before updating, rolling back or uninstalling. Update uses a fast-forward Git pull and preserves whether setup created an autostart entry. Rollback swaps code only. Backups go under `$XDG_DATA_HOME/raniel-shell-backups` (normally `~/.local/share/raniel-shell-backups`). Uninstall keeps settings, system packages, lock wallpaper plugin and preview. To revert live wallpaper, select a Plasma image before uninstalling. Avoid combining this startup entry with the separate Dynamic Island systemd switch.

## Fusion preview

This development branch is for manual testing. [Validation and open issues](VALIDATION.md) tracks the live KDE checks that still need to pass. Run just one entrypoint at a time.

```bash
git clone --branch main https://github.com/avraniel/Raniel-Shell.git
cd Raniel-Shell
qs -p "$PWD/shell.qml"
```

Stop with Ctrl+C.

## Live settings

Hover at the top center and open **Settings**. Theme, motion, speed, reduced motion, frame thickness, corner radius, sidebar width, desktop label and notification preview duration apply across all outputs. Changes save automatically to `$XDG_CONFIG_HOME/raniel-shell/appearance.ini` (normally `~/.config/raniel-shell/appearance.ini`). **Reset** restores appearance defaults without changing Plasma settings, wallpapers, favorites or launcher history.

**Wallpaper accent** is optional and requires Python Pillow. When enabled it samples a small local copy of the first readable static Plasma wallpaper on startup and picks a new color after wallpaper changes made through Raniel. It never uploads the image. One accent is shared by all displays. Slideshows, third-party plugins and external wallpaper changes are not monitored. Use the launcher to select an image if detection fails. Clicking a thumbnail changes the desktop wallpaper, while enabling the accent alone does not.

Environment variables override saved preferences at startup. Launch without them to use only your saved choices. For example:

```bash
RANIEL_MOTION=Elastic RANIEL_THEME=Glass qs -p "$PWD/shell.qml"
RANIEL_MOTION=Minimal RANIEL_THEME="Minimal Black" qs -p "$PWD/shell.qml"
RANIEL_REDUCED_MOTION=1 qs -p "$PWD/shell.qml"
```

| Variable | Choices |
|---|---|
| `RANIEL_MOTION` | `Fluid` (default), `Classic`, `Elastic`, `Minimal` |
| `RANIEL_THEME` | `Cyberpunk Red` (default), `Minimal Black`, `Glass`, `Snow White` |
| `RANIEL_REDUCED_MOTION` | `1` skips transitions and the live spectrum independently of the preset |
| `RANIEL_NOTIFICATIONS` | `0` disables the passive Plasma subscription |

Edit [Style.qml](../modules/core/Style.qml) for durations in milliseconds, Qt easing curves, overshoot, palette, font, radii, spacing and border thickness. Classic keeps the earlier fixed-width dashboard and easing. Fluid opens from a narrower trigger. Elastic adds a bounded overshoot on opening. Minimal caps transition times at 115 ms before speed adjustment. Glass uses translucency without requesting compositor blur.

## Right notifications

Plasma handles popups by default. When an application has an explicit `ShowPopups=false` in your user plasmanotifyrc, Raniel can reveal its latest summary on the first Quickshell output for 4.5 seconds by default. Hover to keep the panel open and see its history, or use the right edge starting 58 logical pixels below the top. Set `RANIEL_AUTO_PREVIEW=0` for hover only. Updates to existing entries and notifications received when Plasma reports inhibition or the inhibition state is unknown do not trigger a reveal. With Python GObject bindings and a compatible Plasma notification service the panel retains up to 20 recent app names and summaries in memory. It starts empty, skips transient notices, and never claims the notification service. The source is matched by desktop-entry, KDE service or the Other Applications category. Missing or unreadable preferences leave popups to Plasma. Source identification and system-wide overrides can differ across Plasma versions. To let Raniel show a specific app, disable Show popups for that app in Plasma notification settings while leaving notifications enabled. Keep the KDE Notifications widget active, for example in an auto-hidden panel. Clear removes only the local list. Disabling the watcher or losing the service leaves the drawer unavailable. This is separate from Plasma’s own history.

## Bottom launcher

Hover at the bottom center to reveal the launcher. Click the search field to type. Use all arrow keys to move through app results, Enter to launch, Tab to cycle categories, and Escape to close. `Ctrl+Meta+Space` toggles the launcher through KDE KGlobalAccel with on-demand keyboard focus. The Settings tab reports whether KDE registered the shortcut or found a conflict. Raniel leaves other actions' bindings untouched. Moving outside for 380 ms also closes it. A Plasma panel at the bottom may compete for the same edge.

**Kiro Linux shortcut conflict**

If Variety opens instead of Raniel, run `python3 scripts/kiro-shortcut.py` from the checkout in a Plasma session to see both shortcut owners. To keep Raniel on Ctrl+Meta+Space and move the Kiro Variety selector to Ctrl+Meta+Shift+Space, run `python3 scripts/kiro-shortcut.py --apply`. Restart Raniel or sign out and back in if the launcher reported a conflict.

This optional command creates a per-user desktop entry and leaves the packaged file unchanged. It refuses to overwrite a different local entry or take a key from an unrelated action. To undo, remove only the generated `kiro-kb-variety-selector.desktop` under `$XDG_DATA_HOME/applications` (normally `~/.local/share/applications`), then clear the Raniel binding and restore Variety’s default in KDE **System Settings → Shortcuts**.


Star an app to add it to Favorites. Recent contains the last ten distinct apps requested through this launcher. Both lists store only desktop IDs in `$XDG_CONFIG_HOME/raniel-shell/launcher.ini` (normally `~/.config/raniel-shell/launcher.ini`). Remove that file after stopping the shell to clear both lists.

Wallpapers browses images directly inside your XDG Pictures/Wallpapers folder and local and system wallpaper packages. Choose **+ Add folder** to include images directly inside another folder. Raniel remembers added folders across restarts. Scroll the mouse wheel over the gallery or use Right/Down for next and Left/Up for previous. After about 80 ms without another scroll step, Raniel applies the highlighted wallpaper so the desktop follows the selection; the **Apply wallpaper** button applies it immediately. Fast scrolling is coalesced to the latest selection while Plasma finishes an apply. This runs `plasma-apply-wallpaperimage`, changes the Plasma session wallpaper and may affect multiple displays. Closing the shell leaves that choice in place. Use Plasma desktop settings to restore the previous image.

## Lock screen wallpaper

In Dashboard → Settings, enable **Lock screen wallpaper → Follow desktop**. While `shell.qml` runs, the next KDE lock screen follows Plasma screen 0. Raniel reads static Plasma images and local Skwd Paper assignments. Slideshows, network streams and animated scenes are unsupported.

For a local video, **Live (muted)** loops it without audio. **Still frame** uses only its first frame. Both need FFmpeg to make a preview. Live mode installs the bundled Raniel Lock Video wallpaper in your user account with `kpackagetool6` and uses Qt Multimedia. If installation or playback fails, the preview is the fallback. If preview generation fails, the previous background stays in place. KDE handles unlocking.

Off stops syncing and keeps the last background. To stop video playback, select Still frame before switching off or choose Image in Plasma Screen Locking settings. The plugin and last preview remain in your user data directory. Sync uses `kreadconfig6` and `kwriteconfig6`.

Preview the detected image path with `python3 -B modules/core/lock_wallpaper.py`. Run `bash scripts/test-lock-wallpaper.sh` to test with temporary settings.

## Quick controls

Select the current audio output to choose another connected device (requires `pactl`). DND suppresses Raniel notification previews while retaining history. Night toggles the KDE Night Light schedule. Brightness requires `brightnessctl` and a backlight device. Power profiles use `powerprofilesctl` or the system D-Bus service. The panel refreshes every five seconds while open.

Hover over the clock or status icons near the bottom left to reveal Quick controls. Move outside the panel and trigger for 230 ms to close it. Drag the slider for default PipeWire output volume (0–100%) or click Mute. Wi-Fi and Bluetooth tiles toggle the system radios immediately, which can disconnect devices. Hovering alone changes no device settings. Unavailable services disable the corresponding controls. Requires Quickshell Networking, Bluetooth and PipeWire modules and Qt Quick Controls.

## Dashboard

Move the pointer to the top-center strip (8 logical pixels high by default) to reveal the dashboard. Move outside it for 220 ms to close. Click the media card to open Media. Dashboard, Media, Performance, Weather, Workspaces and Settings are separate views. The border and shoulders are decorative. The decorative frame passes clicks through outside interactive areas. The left sidebar reserves 52 logical pixels per output by default. The expanded launcher and power menu enable on-demand keyboard focus. A Plasma panel at the top may overlap it.

- Click a numbered sidebar button to switch KWin desktops. The label updates every three seconds. The bottom shows local time, Wi-Fi radio state and power source. A dash means unavailable.
- Media prefers a playing MPRIS player and shows album art, previous, play/pause and next controls. The 48-bar visualizer uses CAVA with the PulseAudio output monitor (including PipeWire-Pulse) while playing on the Media tab. Reduced motion disables the visualizer.
- Performance uses Python 3 to sample CPU, RAM and network throughput from procfs and optional GPU utilization from sysfs. GPU fields remain unavailable when the driver exports no sensor. Usage graphs update only while the dashboard is open on Dashboard or Performance.
- Workspaces shows numbered KWin desktops. Click a tile to switch via qdbus6.
- Dashboard displays local time, the current month, a mini-player, session/workspace information and compact system gauges. Weather shows current conditions, an 8-hour forecast and a 5-day outlook. While Dashboard or Weather is open, curl requests data from [Open-Meteo](https://open-meteo.com/) with fixed Boulogne-Billancourt coordinates. Change `city` and `coordinates` in `modules/dashboard/Services.qml` to select another location. All outputs share a 15-minute cache. Set `weatherEnabled` to false in Dashboard.qml to disable requests.

## Power menu

The power icon at the bottom of the left rail opens a centered menu on that output. Lock runs immediately; Suspend, Log out, Restart and Shut down ask for confirmation. These actions depend on KDE session D-Bus and systemd services. The offscreen smoke test does not execute or verify live power actions.

## Dependencies and installation

Use Plasma 6 Wayland and Quickshell with a matching Qt build, Qt Quick Shapes, Layouts, Controls, Qt Core and the Quickshell Wayland, Networking, Bluetooth, UPower, MPRIS, PipeWire and IO modules. Tests use QtTest and Qt 6 qmllint. Python 3 supplies the metrics and gallery readers. Python GObject bindings enable KWin signals and KDE notification watching. qdbus6 supplies workspace switching and the polling fallback. Weather uses curl. Playback visualization uses CAVA and PulseAudio or PipeWire-Pulse. Applying an image requires plasma-apply-wallpaperimage.

Manual testing from the checkout requires no installer. To keep versioned user copies, stop the running instance, then run:

```bash
scripts/install.sh
qs -p "${XDG_DATA_HOME:-$HOME/.local/share}/raniel-shell/current/shell.qml"
```

Each install creates a new release under the user data directory. After two or more installs, stop the shell and run `scripts/install.sh rollback` to swap current and previous. Restart with the same qs command. For the first install, stop it and start the [pre-Fusion revision](https://github.com/avraniel/Raniel-Shell/tree/803df414455f3ca2125825e7473863422d74f382) from a separate checkout if needed. To uninstall, stop the shell and remove only its `raniel-shell` data directory. Keep the launcher settings file if you want to retain pins.

After manually confirming the shell works on your Plasma session, `scripts/autostart.sh enable` installs the current release and switches the `graphical-session.target` user service from `dynamic-island.service` to `raniel-shell.service`. It leaves Dynamic Island's service and files in place. Run `scripts/autostart.sh rollback` to stop Raniel Shell and re-enable Dynamic Island. The older `scripts/install.sh rollback` swaps between Raniel Shell releases and does not change autostart.

## Earlier dashboard previews

![Dashboard with sample data](dashboard.png)
![Media with simulated playback](media.png)

## Rollback and validation

Stop the foreground instance with Ctrl+C. Run `qs -p "$PWD/controls.qml"` for the working Quick Controls version without the launcher. Run `qs -p "$PWD/dashboard.qml"` for the previous dashboard and sidebar without quick controls. Run `qs -p "$PWD/classic.qml"` for the original frame and sidebar with the previous dashboard. Use `qs -p "$PWD/hover.qml"` to restore the tested hover dashboard without the frame and sidebar, `qs -p "$PWD/preview.qml"` for the previous click-to-open dashboard or `qs -p "$PWD/phase0.qml"` for the floating prototype. Stop it the same way to return to plain Plasma.

Run `scripts/check.sh` for structure and qmllint. Run `scripts/smoke.sh` and `QT_SCALE_FACTOR=1.25 scripts/smoke.sh` for offscreen component tests with Quickshell 0.3.2. These use QtTest pointer events, simulated audio and radio devices, weather, CAVA and qdbus6 responses and regular windows and cannot verify compositor behavior.

Before enabling autostart, test each desktop entrypoint separately on Plasma Wayland with matching Quickshell and Qt builds. The autostart switch is opt-in and has a rollback command.

1. Place an application beneath the overlay. Verify clicks and scrolling outside the panel, including transparent lower corners and the top strip. Check while collapsed, expanded and reversing.
2. Open one output independently, then both. Check centering at different scales, hotplug an external display and verify the remaining overlay still responds.
3. Switch all tabs, change virtual desktops and test playback. Stop the shell and verify Plasma input and panel geometry return to normal.

## Architecture

- `shell.qml` - one transparent overlay per screen, input masking
- `modules/island/Island.qml` - isolated animation prototype
- [ROADMAP.md](ROADMAP.md) - milestones and technical acceptance criteria
- `scripts/check.sh` - structure checks (not a runtime verification)

## Safety

This does **not** disable Plasma panels, alter KWin, or change Raniel Island. The shell does not install or enable a systemd user service by default. The opt-in autostart script switches away from Dynamic Island and includes a rollback command. Run only one shell overlay at first while testing.

## References and credit

The implementation draws on these references.
- https://github.com/caelestia-dots/shell
- https://github.com/bnsplits/dotfiles

Fusion uses original QML. The reference video and third-party assets are excluded. Check upstream licenses before reusing or distributing their code or visual assets.

### Codex approval badge

The Codex icon shows a pending count on each monitor. Click it from any virtual desktop to review a command, working directory, environment, and request reason. **Approve once** permits only that request. **Decline** rejects it when available. When Codex only offers cancellation, **Stop turn** stops the whole turn. **Close** leaves the request pending. The quota view returns when the queue clears.

This feature needs the local Codex app-server daemon and Python 3.11+ with the `websockets.asyncio` client (Arch package `python-websockets`). The shell checks loaded thread metadata every second and rejoins threads waiting for approval to receive pending requests. It does not start the daemon or change approval policy. Command details appear on the clicked monitor, so take care while screen sharing.

Use the original Codex prompt for file edits, additional permissions, or any request the server cannot replay with complete command details. The listener never grants persistent permissions. If the daemon is unavailable, the existing quota display still works.

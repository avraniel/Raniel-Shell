# Fusion validation

This is a manual-testing branch. The working pre-Fusion shell was demonstrated on Plasma by its owner. That experience does not establish compatibility of this revision.

## Automated checks

| Command | Result and coverage |
|---|---|
| `scripts/check.sh` | Completed with warnings. Qt 6 qmllint cannot fully resolve the PanelWindow backend, object-model values, Bluetooth adapter and singleton metadata. |
| `scripts/smoke.sh` and `QT_SCALE_FACTOR=1.25 scripts/smoke.sh` | Passed under Qt software/offscreen. Instantiates the centered power dialog and covers two dashboard windows, reversals, closed sizes, hover, radio and volume fixtures, mock weather and CAVA process counts, mock workspaces, search, pins, recent history, wheel, arrows, Escape and one simulated wallpaper apply. Linux metrics also ran directly and emitted CPU, temperature, RAM, network and optional GPU fields. |
| `scripts/fusion.sh` | Passed five profiles. Opens and reverses all four edges, checks mask dimensions each sampled frame, tests notification replacement, service loss and reduced motion. |
| `python3 scripts/test-events.py` | Passed with PyGObject and synthetic D-Bus values. Checks notification arguments, transient exclusion and desktop mapping. |
| `scripts/settings.sh` and `QT_SCALE_FACTOR=1.25 scripts/settings.sh` | Passed offscreen. Selects Snow White and Glass, clicks all appearance controls, reads a generated local wallpaper, restarts with a temporary config and resets defaults. |
| `scripts/test-install.sh` | Passed in a temporary data root. Checks first-install rollback refusal, two installs, rollback, restored file, no video or autostart. |

The tests use regular Qt windows. The runtime environment blocks access to the Wayland display, D-Bus, PipeWire and Quickshell IPC sockets. Missing service messages are expected. That prevents live validation of KGlobalAccel, KDE power actions, Plasma input regions and real output geometry. The installed Quickshell 0.3.2 was compiled with Qt 6.12.0 and ran against 6.12.1. Use a matching package before live testing. The sandbox exposes no GPU device.

## Timing sample

The test records Qt FrameAnimation intervals across collapse, expansion and settling in a 1440 × 1080 logical offscreen window. Each row represents one run of 69 samples. These measurements include timer scheduling and idle intervals. They cannot establish compositor presentation rate, GPU cost, or sustained 60 FPS.

| Profile | Scale | Median ms | p95 ms |
|---|---:|---:|---:|
| Fluid / Cyberpunk Red | 100% | 16.17 | 16.58 |
| Elastic / Glass | 125% | 16.20 | 19.30 |
| Minimal / Minimal Black | 150% | 16.19 | 26.42 |
| Classic / Cyberpunk Red | 100% | 16.14 | 16.58 |
| Fluid / Glass, reduced | 125% | 16.20 | 16.34 |

The slower tail at 150% needs hardware testing. Avoid interpreting a single run as a ranking of the presets.

## Window and input audit

- Each output has a transparent reservation window with an empty input region and no keyboard focus. It requests 52 logical pixels on the left. The overlay ignores existing reservations so it can draw a continuous frame. Existing Plasma panels on the same edges can compete with triggers.
- The overlay combines the rail with four moving regions. The top and bottom triggers occupy a central strip. The right trigger occupies a short strip at the right edge. Decorative flares are outside those regions. Radius rounding and fractional device pixels require live checks.
- The expanded launcher and power menu enable on-demand keyboard interaction. The Ctrl+Meta+Space bridge registers with KDE KGlobalAccel only when the key is free and replaces only Raniel's prior binding. Live registration still needs a Plasma session check.
- Earlier entrypoints keep their original window layouts. Some share updated components. The pinned pre-Fusion revision in the README is the exact rollback.
- The optional event bridge listens to KWin and registers a passive watcher with [Plasma's notification manager](https://github.com/KDE/plasma-workspace/blob/master/libnotificationmanager/watchednotificationsmodel.cpp). It may be unavailable on some versions. Workspace polling then provides a fallback when desktop events are unavailable. Notification summaries stay in memory until cleared, replaced, evicted, service loss or exit. Source applications may include sensitive information in titles. Set RANIEL_NOTIFICATIONS=0 before starting to disable this subscription.

## Live KDE acceptance checklist

Keep autostart disabled. Run only one shell. Stop with Ctrl+C between runs.

- [ ] Start on Plasma 6 Wayland with matched Qt packages. Verify startup logs, full-screen apps, screen lock and existing top or bottom panels. Check every rollback entrypoint separately.
- [ ] Test click, drag, context menus and wheel events in an underlying app at the screen center, transparent corners, gaps, trigger sides and decorative shoulders. Repeat during opening and closing.
- [ ] Test two physical displays at 100%, 125% and 150%, different refresh rates and negative output positions. Hotplug while playing audio and while the launcher has focus. Confirm the remaining output stays interactive and only the intended sidebar width is reserved.
- [ ] Reverse all panels rapidly, switch tabs mid-animation, move between monitors, try all themes, reduced motion and keyboard-only navigation after focusing search. Verify Escape returns typing to the previous client and clicking elsewhere does not swallow input.
- [ ] Press Ctrl+Meta+Space on Plasma and verify the launcher toggles on the intended output and receives typing. The Dashboard Settings view shows shortcut registration status. If KDE reports a conflict, inspect System Settings > Shortcuts and decide where to move the existing binding.
- [ ] Open the rail power menu on each monitor and confirm it is centered on that output. Verify Escape/outside click close it; test Lock, Suspend and session-ending actions only when safe.
- [ ] Compare the Dashboard, Performance and Weather pages with the three supplied references. Check missing GPU sensors, five-day/hourly weather, and layout at fractional scale and on a smaller output.
- [ ] Launch a real app, relaunch after pinning, browse large local wallpapers and apply a disposable selection. Check the effect across displays and restore the old wallpaper using Plasma.
- [ ] Verify artwork changes, next, previous, pause, CAVA start/stop, audio sink changes, volume and mute. Test radio toggles only when safe to disconnect. Check unavailable hardware, offline weather, CPU temperature fallback and delayed network recovery.
- [ ] Switch KWin desktops externally and from the panel. Send a test notification, replace it, verify one native popup, open the right drawer, clear its local list and verify Plasma history is unchanged. Check DND and watcher recovery after Plasma restarts.
- [ ] Change settings while two displays are connected. Verify sidebar reservation resizing, the hover regions, saved appearance after restart, and accent changes after applying a wallpaper in the launcher.
- [ ] Measure frame pacing and CPU/GPU usage at idle and under GPU load on real hardware. Check that opening Media on two outputs uses a single CAVA child and closing both stops it. Test the installer and rollback as a normal user.

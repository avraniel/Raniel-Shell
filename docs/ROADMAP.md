# Raniel Shell Roadmap

## Productivity Hub · feature branch review

- [x] Phase 1 — shared top-right panel, motion, note and task editing, atomic local storage
- [x] Phase 2 — category and text filters, priorities, schedule fields, daily progress and dashboard settings
- [x] Phase 3 — offline Markdown subset, note conversion, reminder deduplication, JSON import, export and backups
- [ ] Complete [physical Plasma validation](USER-GUIDE.md#verification) for focus, click-through, mixed-DPI displays, shortcuts and notifications
- [ ] Obtain review approval before merging into main

## Phase 0 — isolated foundation (phase0.qml)
- [x] Minimal Quickshell entrypoint and QML component layout
- [x] Independent top-center island with elastic open/close motion
- [x] Manual-only launch (no autostart)
- [ ] Verify `qs -p` startup on actual KDE Plasma Wayland
- [ ] Validate transparent/click-through region and per-screen behavior
- [ ] Test coexistence with Raniel Island and reserve screen area carefully

## Phase 1 — seamless top edge dashboard
- [x] Replace floating expansion with integrated top-border silhouette
- [x] Curved screen corner and panel geometry using Shapes
- [ ] Unified panel outline and clipping; no opaque full-screen click capture
- [x] Dashboard tabs: media / resources / workspaces / clock
- [x] Animation configuration: reduced motion, durations, easing
- [ ] Open/close stress test, multi-monitor and fractional scaling

## Phase 2 — side panels
- [x] Left quick controls with animated hover and reduced motion
- [x] Right notification drawer
- [ ] Standalone OSD
- [ ] Validate PipeWire audio and NetworkManager/Bluetooth controls on live hardware
- [ ] KDE native notifications integration without duplicate popups

## Phase 3 — bottom launcher and wallpaper
- [x] KDE application search, launcher, favorites and recent app IDs
- [ ] Clipboard with consent
- [x] Local wallpaper browsing and explicit Plasma apply action
- [x] Optional shared accent sampled locally on startup and launcher wallpaper changes
- [ ] Track wallpaper changes from external providers

## Phase 4 — packaging and release
- [x] Shared QML configuration, persistent Settings tab and theme presets
- [ ] Single-instance protection and safe KDE autostart opt-in
- [x] Manual uninstall instructions and smoke tests

### Hard constraints
Do not replace KWin or Plasma; do not touch the separate Raniel Island source. Preserve functional pointer input to the desktop and applications. Avoid dependencies on Hyprland-only IPC. All integrations must be testable on Plasma Wayland.

## Fusion development branch

- [x] Shared motion presets, independent reduced motion and four theme palettes
- [x] Shared MPRIS, spectrum, metrics and weather state with demand tracking
- [x] Animated right notification history and optional KWin event bridge
- [x] Input geometry, service, launcher and frame interval fixtures
- [x] Versioned manual installation and rollback
- [ ] Complete [live Plasma acceptance](VALIDATION.md) before considering autostart
- [ ] Investigate tail latency at high scale on GPU hardware and compact layouts on small displays

## Dashboard and session controls
- [x] Add a centered per-output power menu with confirmation for session-ending actions
- [x] Add KDE KGlobalAccel Ctrl+Meta+Space launcher registration without taking another action's binding
- [x] Separate Dashboard, Media, Performance, Weather, Workspaces and Settings pages
- [x] Add Open-Meteo hourly/daily weather details and responsive forecast cards
- [x] Add network throughput and optional GPU metrics with graceful missing-sensor behavior
- [ ] Manually verify power actions and Ctrl+Meta+Space registration/conflict handling on Plasma Wayland
- [ ] Compare dashboard, weather and performance layouts at fractional scale and on small displays

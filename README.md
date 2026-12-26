<p align="center">
  <img src="docs/raniel-shell-banner.jpg" alt="Raniel Shell — original black-and-crimson project artwork" width="100%">
</p>

<h1 align="center">Raniel Shell</h1>

<p align="center">
  <strong>Make your Plasma desktop feel like your own.</strong>
  <br>
  An independent Quickshell / QML desktop enhancement for KDE Plasma Wayland.
</p>

<p align="center">
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6-20242b?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6"></a>
  <a href="https://quickshell.org/"><img src="https://img.shields.io/badge/Quickshell-QML-bf1735?style=flat-square&logo=qt&logoColor=white" alt="Quickshell / QML"></a>
  <img src="https://img.shields.io/badge/Session-Wayland-20242b?style=flat-square" alt="Wayland session">
  <img src="https://img.shields.io/badge/Status-Development%20preview-bf1735?style=flat-square" alt="Development preview">
</p>

<p align="center">
  <a href="#preview">Preview</a> ·
  <a href="#features">Features</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#customization">Customization</a> ·
  <a href="docs/USER-GUIDE.md">User guide</a> ·
  <a href="docs/ROADMAP.md">Roadmap</a>
</p>

---

Raniel Shell brings animated edge panels, media, system controls, a wallpaper browser and desktop information into one cohesive, customizable overlay — without replacing KDE Plasma or KWin. Built with QML and designed for a KDE Plasma 6 Wayland session.

> **Development preview:** live Plasma, input handling, multi-monitor and hardware-specific checks remain in progress. Try it manually before enabling autostart.

## Preview

<table>
  <tr>
    <td width="50%" align="center"><strong>Dashboard</strong></td>
    <td width="50%" align="center"><strong>Media</strong></td>
  </tr>
  <tr>
    <td><a href="docs/dashboard.png"><img src="docs/dashboard.png" width="100%" alt="Earlier dashboard preview showing local time, calendar, weather and player"></a></td>
    <td><a href="docs/media.png"><img src="docs/media.png" width="100%" alt="Earlier media preview showing album artwork and spectrum visualization"></a></td>
  </tr>
  <tr>
    <td>Clock, calendar, weather and playback at a glance.</td>
    <td>Album art, playback controls and animated audio visualization.</td>
  </tr>
</table>

*Existing development screenshots with simulated/sample data; they show an earlier UI revision, not the current live desktop. The top banner is original project artwork, not an application screenshot.*

## Features

| Desktop area | What it offers |
| :--- | :--- |
| **Top-right Productivity Hub** | Offline notes, Markdown preview, categorized tasks, daily progress, reminders and JSON backups. |
| **Top dashboard** | Dashboard, Media, Performance, Weather, Workspaces and Settings; revealed by hovering at the top center. |
| **Left rail** | Virtual desktops, KDE running-app icons, window previews, session controls and local Codex quota indicators when available. |
| **Bottom launcher** | Search, keyboard navigation, favorites, recent apps, wallpaper gallery and KDE global shortcut. |
| **Quick controls** | PipeWire volume, audio output, Wi-Fi, Bluetooth, brightness, night light and power profiles, subject to available services. |
| **Right drawer** | Passive Plasma notification summaries and optional previews without replacing the native notification service. |
| **Appearance** | Four theme presets, optional wallpaper-derived accent, motion presets, reduced motion and persistent settings. |
| **Lock screen** | Optional desktop wallpaper synchronization, including muted local video or a still frame where supported. |

### Productivity Hub preview

Hover the top-right edge to open **Notes** and **Tasks**. Pin the panel to keep it open or press Escape to close. Configure activation, width, reminders, backups and an optional KDE shortcut under **Dashboard → Settings → Productivity Hub**.

This preview lives on `feature/productivity-hub`. The installation instructions below target the stable branch. To review the feature, use `git switch feature/productivity-hub` in a checkout with the branch fetched, stop the existing shell, and run `qs -p "$PWD/shell.qml"`. See the [user guide](docs/USER-GUIDE.md#productivity-hub) for local storage, recovery and testing.

### Latest additions

- Hover workspace and running-app entries for desktop/window previews using KDE task manager and PipeWire when available.
- A running-app rail and Arco Raniel logo.
- A local Codex usage card with refreshed quota indicators, based on recent local session metadata. No extra sign-in is required by the card; unavailable or expired data is omitted.

These are features present in the current source, not a claim that every combination has completed live KDE validation.

## Installation

**Requirements:** KDE Plasma 6 on Wayland, a compatible Quickshell/Qt 6 build, Git and Python 3. Additional integrations need their corresponding KDE, audio and system services. See the [complete requirements](docs/USER-GUIDE.md#dependencies-and-installation).

### Try it first

Clone the project and run it from your desktop session. With dependencies installed, this is a manual foreground preview; stop it with Ctrl+C.

```bash
git clone --branch main https://github.com/avraniel/Raniel-Shell.git
cd Raniel-Shell
qs -p "$PWD/shell.qml"
```

### Install on your desktop

The setup script supports Arch-based, Fedora and Debian/Ubuntu systems where compatible packages are available. Run as your desktop user. The package manager may request sudo.

```bash
bash scripts/setup.sh plan
bash scripts/setup.sh install --no-autostart
```

Use the command printed by the installer to start the installed copy. Enable next-login KDE startup only after live testing:

```bash
bash scripts/setup.sh enable
```

| Maintenance | Command |
| :--- | :--- |
| Install with dependencies already installed | `bash scripts/setup.sh install --no-deps --no-autostart` |
| Update | `bash scripts/setup.sh update` |
| Back up settings | `bash scripts/setup.sh backup` |
| Roll back to previous release | `bash scripts/setup.sh rollback` |
| Disable startup | `bash scripts/setup.sh disable` |
| Uninstall | `bash scripts/setup.sh uninstall` |

Stop a running instance before updating, rolling back or uninstalling. Read the [installation and rollback notes](docs/USER-GUIDE.md#install-on-another-computer) before making changes.

## Customization

Hover at the top center and open **Settings** to choose your appearance and motion.

| Theme | Character |
| :--- | :--- |
| **Cyberpunk Red** | Signature dark palette with red accents (default). |
| **Minimal Black** | Restrained, dark presentation. |
| **Glass** | Translucent appearance without requesting compositor blur. |
| **Snow White** | Light appearance. |

Motion choices: **Fluid** (default), **Classic**, **Elastic** and **Minimal**. Reduced motion is independent of the selected preset.

Set your preferences once; appearance is saved in `$XDG_CONFIG_HOME/raniel-shell/appearance.ini` (normally `~/.config/raniel-shell/appearance.ini`). The full [live settings guide](docs/USER-GUIDE.md#live-settings) describes overrides, wallpaper accents and reset behavior.

## Project documentation

| Resource | Purpose |
| :--- | :--- |
| [User guide](docs/USER-GUIDE.md) | Detailed installation, settings, launcher, lock screen, notifications and troubleshooting/rollback notes. |
| [Validation](docs/VALIDATION.md) | Recorded offscreen checks, their limits and the live KDE acceptance checklist. |
| [Roadmap](docs/ROADMAP.md) | Milestones, in-progress work and compatibility constraints. |
| [Style.qml](modules/core/Style.qml) | Shared palettes, radii, motion and typography. |
| [Report an issue](https://github.com/avraniel/Raniel-Shell/issues) | Feedback and reproducible bug reports. |

### Development checks

```bash
bash scripts/check.sh
bash scripts/smoke.sh
QT_SCALE_FACTOR=1.25 bash scripts/smoke.sh
```

Offscreen tests do not establish live compositor compatibility. Keep Plasma panels, KWin and your existing Raniel Island installation intact; run only one overlay at a time until interactions are verified.

## Credits

Developed by [avraniel](https://github.com/avraniel). Inspired by the visual interaction concepts of [Caelestia Shell](https://github.com/caelestia-dots/shell) and [bnsplits dotfiles](https://github.com/bnsplits/dotfiles). Raniel Shell is an independent implementation, not a fork or a drop-in replacement for Plasma/KWin. Check upstream licenses before reusing or distributing third-party code or assets.

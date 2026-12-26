#!/usr/bin/env bash
# User installation from a Raniel Shell checkout. Only package installation uses sudo.
set -euo pipefail
cd "$(dirname "$0")/.."
data=${XDG_DATA_HOME:-"$HOME/.local/share"}
config=${XDG_CONFIG_HOME:-"$HOME/.config"}
base=$data/raniel-shell
entry=$config/autostart/raniel-shell.desktop
marker='# Managed by Raniel Shell setup.sh'
fail() { printf '%s\n' "$*" >&2; exit 1; }
[[ $data == /* && $config == /* && ! -L $base ]] || fail 'Use absolute XDG paths and a non-symlink installation directory.'
action=${1:-install}
if (($#)); then shift; fi
deps=yes
startup=yes
while (($#)); do
    case $1 in
        --no-deps) deps=no ;;
        --no-autostart) startup=no ;;
        *) fail "Unknown option: $1" ;;
    esac
    shift
done

dependencies() {
    local ID= ID_LIKE= family
    [[ ! -r /etc/os-release ]] || source /etc/os-release
    printf 'Detected %s\n' "${PRETTY_NAME:-Linux}"
    case " $ID $ID_LIKE " in
        *' arch '*|*' cachyos '*|*' manjaro '*|*' endeavouros '*) family=arch ;;
        *' fedora '*) family=fedora ;;
        *' debian '*|*' ubuntu '*) family=debian ;;
        *) fail 'Install dependencies manually and use --no-deps.' ;;
    esac
    local -a packages=() command
    case $family in
        arch)
            command=(pacman -S --needed)
            packages=(qt6-declarative qt6-tools qt6-multimedia qt6-multimedia-ffmpeg python python-pillow python-gobject curl cava libnotify libpulse brightnessctl ffmpeg kpackage)
            ;;
        fedora)
            command=(dnf install)
            packages=(qt6-qtdeclarative-devel qt6-qttools qt6-qtmultimedia python3 python3-pillow python3-gobject curl cava libnotify pulseaudio-utils brightnessctl kf6-kpackage)
            command -v ffmpeg >/dev/null || packages+=(ffmpeg-free)
            ;;
        debian)
            command=(apt-get install)
            packages=(qt6-declarative-dev-tools qt6-tools-dev-tools qml6-module-qtquick-dialogs qml6-module-qtmultimedia qml6-module-qttest qml6-module-qtquick-controls qml6-module-qtquick-layouts qml6-module-qtquick-shapes python3 python3-pil python3-gi curl cava libnotify-bin pulseaudio-utils brightnessctl ffmpeg)
            ;;
    esac
    if ! command -v qs >/dev/null; then
        if [[ $family == debian ]] && ! apt-cache show quickshell >/dev/null 2>&1; then
            fail 'Quickshell is missing from your apt repositories. Install a compatible Quickshell build first, then retry.'
        fi
        packages+=(quickshell)
    fi
    printf 'Package command: sudo '; printf '%q ' "${command[@]}" "${packages[@]}"; echo
    [[ $action == plan ]] && return
    sudo "${command[@]}" "${packages[@]}" || fail 'Package installation failed. Check package availability or install manually and retry with --no-deps.'
}

check_runtime() (
    local probe
    probe=$(mktemp -d)
    trap 'rm -rf -- "$probe"' EXIT
    unset WAYLAND_DISPLAY
    export XDG_RUNTIME_DIR="$probe" QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
    {
        grep -hE '^import (Qt|Quickshell)[[:alnum:].]*$' shell.qml modules/*/*.qml | sort -u
        echo 'ShellRoot { Component.onCompleted: { console.log("Raniel imports OK"); Qt.callLater(Qt.quit) } }'
    } > "$probe/probe.qml"
    if ! timeout 10 qs -p "$probe/probe.qml" >"$probe/log" 2>&1 || ! grep -q 'Raniel imports OK' "$probe/log"; then
        cat "$probe/log" >&2
        fail 'Quickshell failed the module check. Verify the Qt version and required imports before installing.'
    fi
)

check_entry() {
    [[ ! -L $entry ]] || fail "Refusing to replace symlink: $entry"
    if [[ -e $entry ]]; then
        [[ -f $entry ]] && grep -Fxq "$marker" "$entry" || fail "Unmanaged startup file: $entry"
    fi
}

check_startup() {
    check_entry
    if [[ -e $config/systemd/user/raniel-shell.service ]] || systemctl --user is-enabled --quiet raniel-shell.service 2>/dev/null; then
        fail 'Existing Raniel systemd service detected. Use --no-autostart to keep it.'
    fi
    if systemctl --user is-enabled --quiet dynamic-island.service 2>/dev/null; then
        fail 'Dynamic Island autostart detected. Use --no-autostart or disable it before enabling Raniel autostart.'
    fi
}

enable_startup() {
    [[ -f $base/current/shell.qml ]] || fail 'Install Raniel first.'
    local qs_path tmp
    qs_path=$(command -v qs) || fail 'Missing qs.'
    mkdir -p "$config/autostart"
    tmp=$(mktemp "$config/autostart/.raniel.XXXXXX")
    python3 - "$marker" "$qs_path" "$base/current/shell.qml" >"$tmp" <<'PY'
import sys
def quote(value):
    if any(ord(c) < 32 for c in value):
        raise SystemExit("Unsupported control character in startup path")
    escaped = ''.join(('\\' if c in '\\"$\x60' else '') + c for c in value)
    return '"' + escaped.replace('\\', '\\\\').replace('%', '%%') + '"'
print(sys.argv[1])
print("[Desktop Entry]\nType=Application\nName=Raniel Shell\nOnlyShowIn=KDE;")
print("Exec=" + quote(sys.argv[2]) + " -n -p " + quote(sys.argv[3]))
PY
    mv -T "$tmp" "$entry"
    echo "Autostart enabled for the next KDE login."
}

backup() {
    mkdir -p "$data/raniel-shell-backups"
    snapshot=$(mktemp -d "$data/raniel-shell-backups/$(date +%Y%m%d-%H%M%S).XXXXXX")
    for item in "$config/raniel-shell" "$config/kscreenlockerrc" "$entry"; do
        if [[ -e $item ]]; then cp -a -- "$item" "$snapshot/"; fi
    done
    echo "Backup: $snapshot"
}

case $action in
    plan) dependencies; exit ;;
    install|update)
        ((EUID != 0)) || fail 'Run setup as your desktop user. The package manager will request sudo.'
        if [[ $action == update ]]; then
            [[ -d .git || -f .git ]] || fail 'Run update in your Git checkout.'
            if [[ -e $entry ]]; then check_entry; fi
            [[ -z $(git status --porcelain --untracked-files=no) ]] || fail 'Save your tracked edits before updating.'
            git pull --ff-only
            options=()
            [[ $deps == yes ]] || options+=(--no-deps)
            [[ -f $entry && $startup == yes ]] || options+=(--no-autostart)
            exec bash scripts/setup.sh install "${options[@]}"
        fi
        if [[ $startup == yes ]]; then check_startup; fi
        if [[ $deps == yes ]]; then dependencies; fi
        for tool in qs python3; do command -v "$tool" >/dev/null || fail "Missing $tool"; done
        python3 -c 'from PIL import Image' || fail 'Install Python Pillow.'
        for qt in /usr/lib/qt6/bin /usr/lib64/qt6/bin /usr/lib/qt6/libexec; do
            if [[ -x $qt/qmllint ]]; then export PATH="$qt:$PATH"; break; fi
        done
        check_runtime
        backup
        bash scripts/install.sh install
        if [[ $startup == yes ]]; then enable_startup; fi
        echo 'To sync the wallpaper, open Dashboard > Settings > Lock screen wallpaper > Follow desktop.'
        ;;
    enable) check_startup; enable_startup ;;
    disable) check_entry; rm -f -- "$entry" ;;
    backup) backup ;;
    rollback) backup; bash scripts/install.sh rollback ;;
    uninstall)
        check_entry
        [[ ! -e $config/systemd/user/raniel-shell.service ]] || fail 'Disable and remove the existing Raniel systemd unit first.'
        for link in current previous; do
            if [[ -L $base/$link ]]; then
                [[ $(readlink "$base/$link") =~ ^releases/[a-zA-Z0-9]+$ ]] || fail "Unexpected $link target."
            elif [[ -e $base/$link ]]; then fail "Unmanaged $link"; fi
        done
        [[ ! -L $base/releases ]] || fail 'Unexpected releases symlink.'
        backup
        rm -f -- "$entry"
        for item in current previous releases; do
            if [[ -L $base/$item || -e $base/$item ]]; then mv -- "$base/$item" "$snapshot/"; fi
        done
        rmdir "$base" 2>/dev/null || true
        echo 'Releases archived. Settings, packages and KDE lock wallpaper retained.'
        ;;
    *) fail 'Usage: bash scripts/setup.sh [plan|install|update|enable|disable|backup|rollback|uninstall] [--no-deps] [--no-autostart]' ;;
esac

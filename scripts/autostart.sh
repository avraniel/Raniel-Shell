#!/usr/bin/env bash
# Switch between Raniel Shell and the existing Dynamic Island user service.
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
data_home=${XDG_DATA_HOME:-"$HOME/.local/share"}
config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
install_root="$data_home/raniel-shell"
unit_dir="$config_home/systemd/user"
raniel_unit="$unit_dir/raniel-shell.service"
island_unit="dynamic-island.service"

quote_unit_arg() {
    local value=$1
    value=${value//\\/\\\\}
    value=${value//\"/\\\"}
    value=${value//%/%%}
    printf '"%s"' "$value"
}

case "${1:-}" in
    enable)
        qs_bin=$(command -v qs) || { echo "Quickshell 'qs' was not found in PATH" >&2; exit 1; }
        # Refresh the versioned installation on every explicit enable. A
        # long-lived `current` symlink must not keep an older shell.qml after
        # the user asks to enable the latest checkout.
        "$repo_root/scripts/install.sh" install
        if [[ -e "$raniel_unit" ]] && ! grep -q '^# Managed by Raniel Shell scripts/autostart.sh$' "$raniel_unit"; then
            echo "Refusing to overwrite an existing unit: $raniel_unit" >&2
            exit 1
        fi
        mkdir -p "$unit_dir"
        unit_tmp="$raniel_unit.tmp.$$"
        trap 'rm -f -- "$unit_tmp"' EXIT
        {
            printf '%s\n' '# Managed by Raniel Shell scripts/autostart.sh'
            cat <<'UNIT'
[Unit]
Description=Raniel Shell desktop enhancement
PartOf=graphical-session.target
After=graphical-session.target

[Service]
Type=simple
Restart=on-failure
RestartSec=2
UNIT
            printf 'ExecStart=%s -p %s\n' \
                "$(quote_unit_arg "$qs_bin")" \
                "$(quote_unit_arg "$install_root/current/shell.qml")"
            cat <<'UNIT'

[Install]
WantedBy=graphical-session.target
UNIT
        } > "$unit_tmp"
        mv -f -- "$unit_tmp" "$raniel_unit"
        trap - EXIT
        systemctl --user daemon-reload
        if ! systemctl --user disable --now "$island_unit"; then
            echo "Could not stop Dynamic Island; leaving it enabled." >&2
            exit 1
        fi
        if ! systemctl --user enable raniel-shell.service ||
            ! systemctl --user restart raniel-shell.service; then
            systemctl --user disable --now raniel-shell.service || true
            systemctl --user enable --now "$island_unit" || true
            echo "Raniel Shell did not start. Dynamic Island was restored." >&2
            exit 1
        fi
        echo "Raniel Shell is enabled for graphical-session.target. Roll back with: $0 rollback"
        ;;
    rollback)
        if [[ -f "$raniel_unit" ]] && ! grep -q '^# Managed by Raniel Shell scripts/autostart.sh$' "$raniel_unit"; then
            echo "Refusing to disable an unmanaged unit: $raniel_unit" >&2
            exit 1
        fi
        systemctl --user disable --now raniel-shell.service || true
        systemctl --user enable --now "$island_unit"
        echo "Dynamic Island has been restored. Raniel Shell's installed files were kept for later reuse."
        ;;
    *)
        echo "Usage: $0 enable|rollback" >&2
        exit 2
        ;;
esac

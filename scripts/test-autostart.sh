#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
runtime=$(mktemp -d)
trap 'rm -rf -- "$runtime"' EXIT
mkdir -p "$runtime/bin"
cat > "$runtime/bin/systemctl" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$XDG_RUNTIME_DIR/systemctl.calls"
STUB
chmod +x "$runtime/bin/systemctl"
export HOME="$runtime/home" XDG_RUNTIME_DIR="$runtime" \
    XDG_CONFIG_HOME="$runtime/config" XDG_DATA_HOME="$runtime/data"
mkdir -p "$HOME"
export PATH="$runtime/bin:$PATH"

scripts/autostart.sh enable
unit="$XDG_CONFIG_HOME/systemd/user/raniel-shell.service"
test -f "$XDG_DATA_HOME/raniel-shell/current/shell.qml"
grep -q '^# Managed by Raniel Shell scripts/autostart.sh$' "$unit"
grep -q 'WantedBy=graphical-session.target' "$unit"
grep -q -- '--user disable --now dynamic-island.service' "$XDG_RUNTIME_DIR/systemctl.calls"
grep -q -- '--user enable raniel-shell.service' "$XDG_RUNTIME_DIR/systemctl.calls"
grep -q -- '--user restart raniel-shell.service' "$XDG_RUNTIME_DIR/systemctl.calls"

# Re-enabling must refresh an existing current installation from the checkout.
echo '# stale install marker' >> "$XDG_DATA_HOME/raniel-shell/current/shell.qml"
scripts/autostart.sh enable
if grep -q '# stale install marker' "$XDG_DATA_HOME/raniel-shell/current/shell.qml"; then
    echo 'autostart enable did not refresh the existing installation' >&2
    exit 1
fi
grep -q 'PowerMenu { id: powerDialog }' "$XDG_DATA_HOME/raniel-shell/current/shell.qml"

scripts/autostart.sh rollback
grep -q -- '--user disable --now raniel-shell.service' "$XDG_RUNTIME_DIR/systemctl.calls"
grep -q -- '--user enable --now dynamic-island.service' "$XDG_RUNTIME_DIR/systemctl.calls"
test -f "$unit"
echo 'Autostart switch and rollback passed'

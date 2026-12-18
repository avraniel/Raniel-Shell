#!/usr/bin/env bash
# Manual-only, versioned user installation. Never edit Plasma or autostart.
set -euo pipefail
cd "$(dirname "$0")/.."
base="${XDG_DATA_HOME:-$HOME/.local/share}/raniel-shell"
[[ "$base" == /* ]] || { echo "Use an absolute XDG_DATA_HOME" >&2; exit 1; }
mkdir -p "$base/releases"
for link in current previous; do
    if [[ -e "$base/$link" && ! -L "$base/$link" ]]; then
        echo "Refusing to overwrite $base/$link" >&2
        exit 1
    fi
done
stage=$(mktemp -d "$base/.stage.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
current=$(readlink "$base/current" || true)
case "${1:-install}" in
    install)
        scripts/check.sh
        target="releases/$(basename "$stage" | cut -d. -f3)"
        mkdir "$stage/package"
        cp -R modules scripts docs ./*.qml README.md "$stage/package/"
        mv -T "$stage/package" "$base/$target"
        ;;
    rollback)
        target=$(readlink "$base/previous" || true)
        [[ "$target" =~ ^releases/[a-zA-Z0-9]+$ && -f "$base/$target/shell.qml" ]] ||
            { echo "No previous installation" >&2; exit 1; }
        ;;
    *) echo "Usage: $0 [install|rollback]" >&2; exit 2 ;;
esac
if [[ -n "$current" ]]; then
    ln -s "$current" "$stage/previous"
    mv -Tf "$stage/previous" "$base/previous"
fi
ln -s "$target" "$stage/current"
mv -Tf "$stage/current" "$base/current"
printf 'Start manually with qs -p %q\n' "$base/current/shell.qml"

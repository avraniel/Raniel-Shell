#!/usr/bin/env python3
"""Opt-in fix for Kiro's Variety selector occupying the Raniel launcher key."""
import argparse
import os
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "modules/launcher"))
from global_shortcut import ACTION, COMPONENT, Gio, GLib, KEY, call

DESKTOP = "kiro-kb-variety-selector.desktop"
VARIETY = (DESKTOP, "_launch")
ALTERNATE = KEY | 0x02000000  # Shift
OLD = "Meta+Ctrl+Space"
NEW = "Meta+Ctrl+Shift+Space"


def owners(bus, key):
    rows, = call(bus, "globalShortcutsByKey",
                 GLib.Variant("((ai)(i))", (([key],), (0,))), None).unpack()
    return {(row[2], row[0]) for row in rows}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="move Variety to Ctrl+Meta+Shift+Space")
    args = parser.parse_args()
    bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    current = owners(bus, KEY)
    alternate = owners(bus, ALTERNATE)
    print("Ctrl+Meta+Space", current or "free")
    print("Ctrl+Meta+Shift+Space", alternate or "free")
    if not args.apply:
        return
    if current - {VARIETY, (COMPONENT, ACTION)} or alternate - {VARIETY}:
        sys.exit("Another action owns a required shortcut. No changes made.")
    if VARIETY not in current | alternate:
        sys.exit("Variety has a different assignment. No changes made.")

    source = Path("/usr/share/applications") / DESKTOP
    data = Path(os.getenv("XDG_DATA_HOME") or Path.home() / ".local/share")
    target = data / "applications" / DESKTOP
    original = source.read_text()
    if "X-KDE-Shortcuts=" + OLD not in original.splitlines():
        sys.exit("Unexpected packaged shortcut. No changes made.")
    override = original.replace(OLD, NEW)
    if target.is_symlink() or (target.exists() and target.read_text() != override):
        sys.exit("Preserving an existing custom desktop entry.")
    if VARIETY in current:
        action = [*VARIETY, "Kiro: Variety wallpaper selector", "Kiro: Variety wallpaper selector"]
        keys, = call(bus, "shortcutKeys", GLib.Variant("(as)", (action,)), None).unpack()
        if len(keys) != 1 or [k for k in keys[0][0] if k] != [KEY]:
            sys.exit("Preserving custom Variety bindings.")
        call(bus, "setForeignShortcutKeys",
             GLib.Variant("(asa(ai))", (action, [([ALTERNATE, 0, 0, 0],)])), None)
        if owners(bus, ALTERNATE) != {VARIETY} or VARIETY in owners(bus, KEY):
            sys.exit("KDE did not confirm the change. Check System Settings → Shortcuts.")
    if not target.exists():
        target.parent.mkdir(parents=True, exist_ok=True)
        with target.open("x") as entry:
            entry.write(override)
    print("Variety override ready. Restart Raniel if its shortcut listener was inactive.")


if __name__ == "__main__":
    main()

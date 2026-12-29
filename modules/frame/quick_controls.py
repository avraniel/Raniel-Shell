#!/usr/bin/env python3
"""Safe one-shot system probe and action helper for Quick Controls."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys


def run_cmd(args, timeout=2.0):
    try:
        res = subprocess.run(
            args,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=timeout,
            check=False,
        )
        return res.returncode, res.stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return 1, ""


def get_wifi_ssid():
    if not shutil.which("nmcli"):
        return ""
    rc, out = run_cmd(["nmcli", "-t", "-f", "ACTIVE,SSID", "dev", "wifi", "list", "--rescan", "no"])
    if rc != 0 or not out:
        return ""
    for line in out.splitlines():
        if line.startswith("yes:"):
            return line[4:].strip()
    return ""


def get_brightness():
    root = Path("/sys/class/backlight")
    if root.is_dir():
        for entry in sorted(root.iterdir()):
            cur = entry / "brightness"
            mx = entry / "max_brightness"
            if cur.is_file() and mx.is_file():
                try:
                    val = int(cur.read_text(encoding="utf-8").strip())
                    maximum = int(mx.read_text(encoding="utf-8").strip())
                    if maximum > 0:
                        return max(0, min(100, round(val * 100 / maximum)))
                except (OSError, ValueError):
                    pass
    return None


def set_brightness(percent):
    pct = max(5, min(100, int(percent)))
    if shutil.which("brightnessctl"):
        rc, _ = run_cmd(["brightnessctl", "-q", "set", f"{pct}%"])
        return rc == 0
    return False


NIGHT_KEY = ["--file", "kwinrc", "--group", "NightColor", "--key", "Active"]


def get_night_light():
    if not all(shutil.which(tool) for tool in ("qdbus6", "kreadconfig6", "kwriteconfig6")):
        return None
    if run_cmd(["qdbus6", "org.kde.KWin", "/KWin", "org.freedesktop.DBus.Peer.Ping"])[0]:
        return None
    rc, value = run_cmd(["kreadconfig6", *NIGHT_KEY, "--default", "false"])
    return value == "true" if not rc and value in ("true", "false") else None


def toggle_night_light():
    current = get_night_light()
    if current is None:
        return False
    rc, _ = run_cmd(["kwriteconfig6", *NIGHT_KEY, "--type", "bool", str(not current).lower()])
    return rc == 0 and run_cmd(["qdbus6", "org.kde.KWin", "/KWin", "reconfigure"])[0] == 0


def get_power_profile():
    if shutil.which("powerprofilesctl"):
        rc, out = run_cmd(["powerprofilesctl", "get"])
        if rc == 0 and out in ("power-saver", "balanced", "performance"):
            return out
    if shutil.which("qdbus6"):
        for service, path, iface in (
            ("net.hadess.PowerProfiles", "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles"),
            ("org.freedesktop.UPower.PowerProfiles", "/org/freedesktop/UPower/PowerProfiles", "org.freedesktop.UPower.PowerProfiles"),
        ):
            rc, out = run_cmd([
                "qdbus6", "--system", service, path,
                "org.freedesktop.DBus.Properties.Get", iface, "ActiveProfile",
            ])
            if rc == 0 and out in ("power-saver", "balanced", "performance"):
                return out
    return ""


def set_power_profile(profile):
    if profile not in ("power-saver", "balanced", "performance"):
        return False
    if shutil.which("powerprofilesctl"):
        rc, _ = run_cmd(["powerprofilesctl", "set", profile])
        if rc == 0:
            return True
    if shutil.which("qdbus6"):
        for service, path, iface in (
            ("net.hadess.PowerProfiles", "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles"),
            ("org.freedesktop.UPower.PowerProfiles", "/org/freedesktop/UPower/PowerProfiles", "org.freedesktop.UPower.PowerProfiles"),
        ):
            rc, _ = run_cmd([
                "qdbus6", "--system", service, path,
                "org.freedesktop.DBus.Properties.Set", iface, "ActiveProfile", profile,
            ])
            if rc == 0:
                return True
    return False


def get_sinks():
    if not shutil.which("pactl"):
        return [], ""
    rc_def, default_sink = run_cmd(["pactl", "get-default-sink"])
    rc_list, out = run_cmd(["pactl", "-f", "json", "list", "sinks"])
    if rc_list != 0 or not out:
        return [], default_sink if rc_def == 0 else ""
    try:
        raw = json.loads(out)
    except json.JSONDecodeError:
        return [], ""
    sinks = []
    seen = set()
    for item in raw if isinstance(raw, list) else []:
        if not isinstance(item, dict):
            continue
        name = item.get("name", "")
        if not isinstance(name, str) or not name or name in seen:
            continue
        seen.add(name)
        props = item.get("properties") or {}
        desc = item.get("description") or name
        mixer = props.get("alsa.mixer_name", "")
        icon = "audio-speakers"
        if "hdmi" in name.lower():
            icon = "video-display"
            monitor = desc.rsplit("[", 1)[-1].rstrip("]") if desc.endswith("]") else ""
            if "Radeon" in desc and monitor and "Radeon" not in monitor:
                desc = "AMD HDMI · " + monitor
        elif "usb-Topping_DX1" in name:
            desc, icon = "Topping DX1 · USB DAC", "audio-headphones"
        elif mixer.startswith("Realtek") and "analog" in name:
            desc = mixer + " · Analog"
        elif "headphone" in desc.lower() or "bluez" in name:
            icon = "audio-headphones"
        sinks.append({"name": name, "label": desc, "icon": icon})
    return sinks, (default_sink if rc_def == 0 else "")


def select_sink(target=None):
    sinks, current = get_sinks()
    if len(sinks) < 2:
        return ""
    names = [s["name"] for s in sinks]
    if target is None:
        target = names[(names.index(current) + 1) % len(names)] if current in names else names[0]
    if not target or target not in names:
        return ""
    rc, _ = run_cmd(["pactl", "set-default-sink", target])
    if rc != 0:
        return ""
    # Let the server move default-following streams and respect pinned apps.
    rc, actual = run_cmd(["pactl", "get-default-sink"])
    return target if rc == 0 and actual == target else ""


def spawn_detached(args):
    try:
        subprocess.Popen(
            args,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        )
        return True
    except OSError:
        return False


def audio_status():
    sinks, default_sink = get_sinks()
    active_sink = next((s["label"] for s in sinks if s["name"] == default_sink), "")
    return {"sinks": sinks, "defaultSink": default_sink, "sinkLabel": active_sink}


def status():
    return {
        "ssid": get_wifi_ssid(),
        "brightness": get_brightness() if shutil.which("brightnessctl") else None,
        "nightLight": get_night_light(),
        "powerProfile": get_power_profile(),
        **audio_status(),
    }


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else "status"
    if action == "status":
        print(json.dumps(status()), flush=True)
        return 0
    if action == "brightness" and len(sys.argv) > 2:
        return 0 if set_brightness(sys.argv[2]) else 1
    if action == "night-toggle":
        ok = toggle_night_light()
        print(json.dumps(status()), flush=True)
        return 0 if ok else 1
    if action == "profile" and len(sys.argv) > 2:
        ok = set_power_profile(sys.argv[2])
        print(json.dumps(status()), flush=True)
        return 0 if ok else 1
    if action == "cycle-sink" or (action == "sink" and len(sys.argv) == 3):
        ok = select_sink(sys.argv[2] if action == "sink" else None)
        print(json.dumps(audio_status()), flush=True)
        return 0 if ok else 1
    if action == "screenshot":
        if shutil.which("spectacle"):
            return 0 if spawn_detached(["spectacle", "-r", "-b"]) else 1
        return 1
    if action == "color-picker":
        if shutil.which("kcolorpicker"):
            return 0 if spawn_detached(["kcolorpicker"]) else 1
        if shutil.which("qdbus6"):
            return 0 if spawn_detached(["qdbus6", "org.kde.KWin", "/ColorPicker", "org.kde.kwin.ColorPicker.pick"]) else 1
        if shutil.which("hyprpicker"):
            return 0 if spawn_detached(["hyprpicker", "-a"]) else 1
        return 1
    if action == "lock":
        if shutil.which("qdbus6"):
            return 0 if spawn_detached(["qdbus6", "org.freedesktop.ScreenSaver", "/ScreenSaver", "Lock"]) else 1
        return 1
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception:
        if len(sys.argv) <= 1 or sys.argv[1] == "status":
            print(json.dumps({}), flush=True)
        sys.exit(1)

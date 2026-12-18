"""Choose a readable accent from a local Plasma wallpaper. No network or writes."""
import colorsys
import os
from pathlib import Path
import sys
from urllib.parse import unquote, urlsplit

from PIL import Image


def current_image():
    config = Path(os.getenv("XDG_CONFIG_HOME") or Path.home() / ".config")
    section = False
    for line in (config / "plasma-org.kde.plasma.desktop-appletsrc").read_text().splitlines():
        if line.startswith("["):
            section = line.endswith("[Wallpaper][org.kde.image][General]")
        if section and line.startswith("Image="):
            value = line.split("=", 1)[1]
            url = urlsplit(value)
            if url.scheme == "file" and not url.netloc:
                value = unquote(url.path)
            path = Path(value)
            if path.is_absolute() and path.is_file():
                return path
    raise ValueError("No static desktop image")


def accent(path):
    with Image.open(path) as source:
        source.thumbnail((96, 96))
        image = source.convert("RGB").quantize(colors=12).convert("RGB")
    candidates = []
    for count, rgb in image.getcolors():
        hue, light, sat = colorsys.rgb_to_hls(*(v / 255 for v in rgb))
        score = count ** 0.6 * sat * min(light, 1 - light)
        if sat > 0.16 and 0.08 < light < 0.94:
            candidates.append((score, hue, sat))
    if not candidates:
        return "#dadade"
    _, hue, sat = max(candidates)
    rgb = colorsys.hls_to_rgb(hue, 0.74, min(0.94, max(0.58, sat)))
    return "#" + "".join(f"{round(c * 255):02x}" for c in rgb)


if __name__ == "__main__":
    try:
        path = Path(sys.argv[1]) if len(sys.argv) > 1 else current_image()
        if not path.is_file():
            raise ValueError()
        print(accent(path))
    except (OSError, ValueError, Image.DecompressionBombError):
        sys.exit(1)

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
config=$(mktemp)
trap 'unlink "$config"' EXIT
echo "<fontconfig><include>/etc/fonts/fonts.conf</include><cachedir>$PWD/../../../.ciq/font-cache</cachedir><dir>$PWD/../../mare/art</dir></fontconfig>" > "$config"
export FONTCONFIG_FILE="$config"
# Maré supplies the OFL Barlow fonts, BMFont generator and matching AoD mask.
PYTHONPATH=../../mare/art python3 - <<'PY'
from pathlib import Path
from shutil import copyfile
from string import digits
from fonts import LETTERS, generate
from screens import px, resources

for diameter in (360, 416, 454):
    dest = Path("..") / resources(diameter).name
    fonts = dest / "fonts"
    draw = dest / "drawables"
    fonts.mkdir(exist_ok=True, parents=True)
    draw.mkdir(exist_ok=True)
    for name in ("rest.png", "drawables.xml"):
        copyfile(resources(diameter) / "drawables" / name, draw / name)
    specs = [
        ("Clock", "Bold", 118, digits),
        ("Metric", "SemiBold", 32, digits + "%- kn" + LETTERS),
        ("SleepClock", "Light", 132, digits + ":"),
        ("SleepDate", "Light", 54, digits + " " + LETTERS),
    ]
    tags = [generate(fonts, name, style, px(size, diameter), chars)
            for name, style, size, chars in specs]
    (fonts / "fonts.xml").write_text("<fonts>\n" + "\n".join(tags) + "\n</fonts>\n")
PY
gjs render.js

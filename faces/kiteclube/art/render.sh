#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
config=$(mktemp)
trap 'unlink "$config"' EXIT
echo "<fontconfig><include>/etc/fonts/fonts.conf</include><cachedir>$PWD/../../../.ciq/font-cache</cachedir><dir>$PWD/../../mare/art</dir></fontconfig>" > "$config"
export FONTCONFIG_FILE="$config"
# Maré supplies the OFL Barlow fonts, BMFont generator and matching AoD mask.
PYTHONPATH="../../mare/art:${PYTHONPATH:-}" python3 - <<'PY'
from pathlib import Path
from shutil import copyfile
from string import digits
from instagram import generate as generate_qr
from fonts import LETTERS, generate
from screens import DIAMETERS, px, resources
from xml.etree import ElementTree as ET

for product in ET.parse("../manifest.xml").findall("./{*}application/{*}products/{*}product"):
    profile = Path("resources-" + product.get("id"))
    override = Path("../../mare") / profile / "device.xml"
    if override.exists():
        (Path("..") / profile).mkdir(exist_ok=True)
        copyfile(override, Path("..") / profile / "device.xml")

for diameter in DIAMETERS:
    dest = Path("..") / resources(diameter).name
    fonts = dest / "fonts"
    draw = dest / "drawables"
    fonts.mkdir(exist_ok=True, parents=True)
    draw.mkdir(exist_ok=True)
    copyfile(resources(diameter) / "drawables/rest.png", draw / "rest.png")
    generate_qr(draw, px(268, diameter))
    (draw / "drawables.xml").write_text("""<drawables>
    <bitmap id="Background" filename="background.png" compress="true"/>
    <bitmap id="RestMask" filename="rest.png"/>
    <bitmap id="Instagram" filename="instagram.png" compress="true"/>
</drawables>
""")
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
python3 instagram.py
gjs render.js

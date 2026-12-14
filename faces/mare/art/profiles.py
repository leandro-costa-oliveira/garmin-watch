"""Create model-specific resource overrides from installed Garmin profiles."""
import json
from pathlib import Path
from xml.etree import ElementTree as ET

from screens import PROJECT, DIAMETERS

DEVICES = Path.home() / ".Garmin/ConnectIQ/Devices"


def products():
    manifest = ET.parse(PROJECT / "manifest.xml")
    return [node.get("id") for node in manifest.findall(".//{*}product")]


def overrides(device):
    profile = json.loads((DEVICES / device / "compiler.json").read_text())
    size = profile["resolution"]["width"]
    assert size in DIAMETERS and profile["deviceFamily"] == f"round-{size}x{size}", device
    assert profile["displayType"] == "amoled", device
    assert any(app["type"] == "watchFace" for app in profile["appTypes"]), device
    icon = profile["launcherIcon"]["width"]
    items = []
    if icon != 60:
        items.append(f'<bitmap id="LauncherIcon" filename="../resources/drawables/icon.png" '
                     f'scaleX="{icon}" scaleY="{icon}"/>')
    if "png" in profile.get("imageFormats", []):
        items.append(f'<bitmap id="Background" filename="../resources-round-{size}x{size}/'
                     'drawables/background.png" packingFormat="png"/>')
    return items


if __name__ == "__main__":
    for device in products():
        lines = overrides(device)
        if lines:
            out = PROJECT / f"resources-{device}/device.xml"
            out.parent.mkdir(exist_ok=True)
            out.write_text("<drawables>\n    " + "\n    ".join(lines) + "\n</drawables>\n")

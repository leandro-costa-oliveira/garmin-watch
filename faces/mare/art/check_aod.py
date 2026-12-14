"""Conservative AMOLED checks on the same glyphs and mask packaged in the PRG."""
import math
from pathlib import Path
from xml.etree import ElementTree as ET

from PIL import Image

PROJECT = Path(__file__).resolve().parents[1]
RES = PROJECT / "resources"
SCREEN_PIXELS = math.pi * 208**2


def glyphs(name):
    """Count even the faintest non-black antialiasing samples as lit."""
    font = RES / "fonts" / name
    image = Image.open(font.with_suffix(".png"))
    result = {}
    for line in font.with_suffix(".fnt").read_text().splitlines():
        if line.startswith("char "):
            fields = dict(field.split("=") for field in line.split()[1:])
            code, x, width = (int(fields[k]) for k in ("id", "x", "width"))
            box = image.crop((x, 0, x + width, image.height))
            result[chr(code)] = width * image.height - box.histogram()[0]
    return lambda text: sum(result[c] for c in text)


def check_pixels():
    clock, date, period = map(glyphs, ("SleepClock", "SleepDate", "Metric"))
    # Include AM/PM even for 24-hour times to overestimate the upper bound.
    time_max = max(clock(f"{h:02}:{m:02}") for h in range(24) for m in range(60))
    time_max += max(period("AM"), period("PM"))
    for xml in sorted(PROJECT.glob("resources*/strings/strings.xml")):
        labels = {node.get("id"): node.text for node in ET.parse(xml).getroot()}
        days = [labels[k] for k in "Sun Mon Tue Wed Thu Fri Sat".split()]
        months = [labels[k] for k in "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()]
        date_max = max(date(f"{w} {d:02} {m}") for w in days for d in range(1, 32) for m in months)
        fraction = (time_max + date_max) / SCREEN_PIXELS
        print(f"{xml.parents[1].name}: ≤ {fraction:.3%} before masking")
        assert fraction < 0.10


def check_mask():
    mask = Image.open(RES / "drawables/rest.png").convert("RGBA")
    assert mask.size == (360, 184)
    # The four placements in drawSleep cover every pixel of the text area.
    for y in range(mask.height):
        for x in range(mask.width):
            if x % 2 == 0 and y % 2 == 0:
                assert mask.getpixel((x, y)) == (0, 0, 0, 255)
            else:
                assert mask.getpixel((x, y))[3] == 0


if __name__ == "__main__":
    check_pixels()
    check_mask()

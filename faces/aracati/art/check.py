"""Validate native resources, worst-case text extents and the OLED pixel budget."""
from math import pi
from xml.etree import ElementTree as ET

from PIL import Image

from render import ROOT


class Font:
    def __init__(self, path, name):
        atlas = Image.open(path / f"{name}.png")
        self.height = atlas.height
        self.widths = {}
        self.lit = {}
        for line in (path / f"{name}.fnt").read_text().splitlines()[4:]:
            fields = dict(pair.split("=") for pair in line.split()[1:])
            code, x, width = (int(fields[k]) for k in ("id", "x", "width"))
            glyph = atlas.crop((x, 0, x + width, atlas.height))
            self.widths[chr(code)] = width
            self.lit[chr(code)] = width * atlas.height - glyph.histogram()[0]

    def width(self, text):
        return sum(self.widths[c] for c in text)

    def pixels(self, text):
        return sum(self.lit[c] for c in text)


def dates():
    for path in ROOT.glob("resources*/strings/strings.xml"):
        labels = {node.get("id"): node.text for node in ET.parse(path).getroot()}
        for weekday in "Sun Mon Tue Wed Thu Fri Sat".split():
            for day in range(1, 32):
                for month in "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split():
                    yield f"{labels[weekday]} {day:02} {labels[month]}"


def check(directory):
    w, h = map(int, directory.name.split("-")[-1].split("x"))

    def x(n):
        return (n*w+208)//416

    def y(n):
        return (n*h+208)//416

    banner = Image.open(directory / "airport.png")
    assert banner.size == (w, y(166)) and banner.getbbox()
    big, date, metric, unit, clock, label = (Font(directory, name) for name in
        ("Clock", "Date", "Metric", "Unit", "SleepClock", "SleepDate"))
    top = 184 if "semioctagon" in directory.name else 170
    assert big.width("00") <= x(158) and y(top) + big.height <= y(284)
    assert max(map(date.width, DATES)) <= x(178)
    assert y(284) + date.height <= y(319)
    battery = max(metric.width(f"{n}%") for n in range(101))
    assert x(325) - battery//2 > x(290) + x(3)
    assert max(metric.width(str(n)) for n in range(256)) <= x(54)
    assert max(map(metric.width, ("99,9", "99.9", "9999", "--"))) <= x(68)
    assert max(map(unit.width, ("KM/SEM", "KM/WK"))) <= x(85)
    assert y(348) + unit.height <= y(378)
    if w < 320:
        print(directory.name, "OK")
        return
    mask = Image.open(directory / "mask.png").convert("RGBA")
    assert mask.size == (2*x(180), 2*y(92))
    for j in range(mask.height):
        for i in range(mask.width):
            assert mask.getpixel((i, j)) == (0, 0, 0, 255 if i%2 == j%2 == 0 else 0)
    # Even before masking, count every antialiased sample, at the brightest time and date.
    periods = ("AM", "PM")
    assert max(map(clock.width, TIMES)) / 2 + 5 <= x(180)
    assert max(map(label.width, DATES)) / 2 + 5 <= x(180)
    assert x(149) + max(map(metric.width, periods)) / 2 + 5 <= x(180)
    assert y(125) - 5 >= h//2 - y(92)
    assert y(234) + label.height + 5 < h//2 + y(92)
    lit = max(map(clock.pixels, TIMES)) + max(map(metric.pixels, periods)) + max(map(label.pixels, DATES))
    fraction = lit / (pi * (w/2)**2 if w == h else w*h)
    print(directory.name, f"AoD ≤ {fraction:.2%}")
    assert fraction < .10


TIMES = [f"{hour:02}:{minute:02}" for hour in range(24) for minute in range(60)]
DATES = list(dates())
for bitmap in sorted(ROOT.glob("resources-*/airport.png")):
    check(bitmap.parent)

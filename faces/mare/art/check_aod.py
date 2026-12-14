"""Check packaged BMFonts, active layout and AMOLED budget for each screen."""
import math
from xml.etree import ElementTree as ET

from PIL import Image

from screens import DIAMETERS, PROJECT, px, resources


class Font:
    def __init__(self, directory, name):
        font = directory / "fonts" / name
        image = Image.open(font.with_suffix(".png"))
        self.height = image.height
        self.widths = {}
        self.lit = {}
        for line in font.with_suffix(".fnt").read_text().splitlines():
            if line.startswith("char "):
                fields = dict(field.split("=") for field in line.split()[1:])
                code, x, width = (int(fields[k]) for k in ("id", "x", "width"))
                box = image.crop((x, 0, x + width, image.height))
                self.widths[chr(code)] = width
                # Count even the faintest antialiasing samples as lit.
                self.lit[chr(code)] = width * image.height - box.histogram()[0]

    def width(self, text):
        return sum(self.widths[c] for c in text)

    def pixels(self, text):
        return sum(self.lit[c] for c in text)


def check_mask(directory, size):
    mask = Image.open(directory / "drawables/rest.png").convert("RGBA")
    assert mask.size == (2 * px(180, size), 2 * px(92, size))
    for y in range(mask.height):
        for x in range(mask.width):
            if x % 2 == 0 and y % 2 == 0:
                assert mask.getpixel((x, y)) == (0, 0, 0, 255)
            else:
                assert mask.getpixel((x, y))[3] == 0
    return mask.size


def check_screen(size):
    directory = resources(size)
    assert Image.open(directory / "drawables/background.png").size == (size, size)
    width, height = check_mask(directory, size)
    clock, date, metric, label, big, day, wind = (
        Font(directory, name) for name in
        ("SleepClock", "SleepDate", "Metric", "Label", "Clock", "Day", "Wind")
    )
    # Check the tightest active-mode columns, including three-digit readings.
    assert max(big.width(f"{n:02}") for n in range(60)) <= 2 * (px(208, size) - px(133, size))
    assert max(day.width(f"{n:02}") for n in range(1, 32)) <= 2 * px(50, size)
    assert max(metric.width(f"{n}%") for n in range(101)) <= 2 * px(36, size)
    assert max(metric.width(str(n)) for n in range(256)) <= 2 * px(24, size)
    assert max(wind.width(f"{n} kn") for n in range(100)) <= 2 * px(43, size)
    assert max(metric.width(f"{n} kn") for n in range(100, 256)) <= 2 * px(43, size)

    times = [f"{h:02}:{m:02}" for h in range(24) for m in range(60)]
    periods = ("AM", "PM")
    time_max = max(map(clock.pixels, times)) + max(map(metric.pixels, periods))
    # All four mask phases must cover all text, including the ±4 px shifts.
    extent = max(map(clock.width, times)) / 2
    assert extent + 5 <= width / 2
    assert px(149, size) + max(map(metric.width, periods)) / 2 + 5 <= width / 2
    assert px(125, size) - 5 >= (size - height) / 2
    assert px(125, size) + clock.height <= px(234, size)
    assert px(234, size) + date.height + 5 <= (size + height) / 2
    for xml in sorted(PROJECT.glob("resources*/strings/strings.xml")):
        labels = {node.get("id"): node.text for node in ET.parse(xml).getroot()}
        days = [labels[k] for k in "Sun Mon Tue Wed Thu Fri Sat".split()]
        months = [labels[k] for k in "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()]
        assert max(map(label.width, days + months)) <= 2 * px(38, size)
        dates = [f"{w} {d:02} {m}" for w in days for d in range(1, 32) for m in months]
        assert max(map(date.width, dates)) / 2 + 5 <= width / 2
        fraction = (time_max + max(map(date.pixels, dates))) / (math.pi * (size / 2)**2)
        print(f"{size} {xml.parents[1].name}: ≤ {fraction:.3%} before masking")
        assert fraction < 0.10


if __name__ == "__main__":
    for diameter in DIAMETERS:
        check_screen(diameter)

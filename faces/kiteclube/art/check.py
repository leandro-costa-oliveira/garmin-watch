"""Check actual BMFont advances, AMOLED pixel budget and distribution files."""
import math
import sys
from pathlib import Path
from xml.etree import ElementTree as ET

import zxingcpp
from PIL import Image

from instagram import PROFILE

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT.parent / "mare/art"))
from check_aod import Font, check_mask
from screens import DIAMETERS, px


def check_qr(path):
    with Image.open(path) as image:
        result = zxingcpp.read_barcode(image.convert("L"), formats=zxingcpp.BarcodeFormat.QRCode)
        assert result and result.text == PROFILE, path


def check_screen(size):
    directory = ROOT / f"resources-round-{size}x{size}"
    assert Image.open(directory / "drawables/background.png").size == (size, size)
    check_qr(directory / "drawables/instagram.png")
    width, height = check_mask(directory, size)
    clock, metric, sleep, date = [Font(directory, name) for name in
                                  ("Clock", "Metric", "SleepClock", "SleepDate")]
    for charge in range(101):
        x = px(342 if charge == 100 else 337, size)
        half = math.ceil(metric.width(f"{charge}%") / 2)
        assert x - half > px(307, size)
        assert math.hypot(x + half - size / 2, px(297, size) + metric.height - size / 2) < size / 2
    assert px(191, size) + max(metric.width(f"{n} kn") for n in range(256)) < px(277, size)
    period = max(metric.width(p) for p in ("AM", "PM"))
    assert px(223, size) + max(clock.width(f"{n:02}") for n in range(60)) < px(362, size) - period / 2
    times = [f"{h:02}:{m:02}" for h in range(24) for m in range(60)]
    assert max(map(sleep.width, times)) / 2 + 5 <= width / 2
    assert px(149, size) + period / 2 + 5 <= width / 2
    assert px(125, size) - 5 >= (size - height) / 2
    assert px(234, size) + date.height + 5 <= (size + height) / 2
    lit = max(map(sleep.pixels, times)) + max(metric.pixels(p) for p in ("AM", "PM"))
    for xml in ROOT.glob("resources*/strings/strings.xml"):
        labels = {node.get("id"): node.text for node in ET.parse(xml).getroot()}
        days = [labels[k] for k in "Sun Mon Tue Wed Thu Fri Sat".split()]
        months = [labels[k] for k in "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()]
        short = [f"{w} {d:02}" for w in days for d in range(1, 32)]
        assert px(96, size) + max(map(metric.width, short)) / 2 < px(153, size)
        dates = [f"{day} {month}" for day in short for month in months]
        assert max(map(date.width, dates)) / 2 + 5 <= width / 2
        fraction = (lit + max(map(date.pixels, dates))) / (math.pi * (size / 2)**2)
        print(f"{size} {xml.parents[1].name}: {fraction:.2%} before masking")
        assert fraction < 0.10


def check_image(path, dimensions):
    with Image.open(ROOT / path) as image:
        assert image.size == dimensions and image.mode == "RGB", path
        image.verify()


if __name__ == "__main__":
    for diameter in DIAMETERS:
        check_screen(diameter)
    check_image("store/hero-1440x720.jpg", (1440, 720))
    check_image("store/cover-500x500.png", (500, 500))
    assert (ROOT / "store/cover-500x500.png").stat().st_size < 300_000
    for index, lang in enumerate(("pt-BR", "en", "es")):
        for offset, mode in enumerate(("active", "aod"), 1):
            check_image(f"store/screens/{2*index+offset:02}-{lang}-{mode}.png", (500, 500))
    check_image("store/screens/07-instagram.png", (500, 500))
    check_qr(ROOT / "store/screens/07-instagram.png")
    check_qr(ROOT / "art/instagram.png")
    assert (ROOT / "store/listing.md").read_text().count(PROFILE) == 3
    for position in ("topo", "base"):
        check_qr(ROOT / f"dafit/life-466-hora-{position}.jpg")
        check_qr(ROOT / f"dafit/kiteclube-hora-{position}.jpg")
        check_image(f"dafit/life-466-hora-{position}.jpg", (466, 466))
        check_image(f"dafit/kiteclube-hora-{position}.jpg", (1080, 1080))

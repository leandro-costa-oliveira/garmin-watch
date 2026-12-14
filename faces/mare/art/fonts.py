"""Build the small BMFont subsets used by Maré. Run with Python 3 and Pillow."""
from string import digits
from xml.etree import ElementTree as ET

from PIL import Image, ImageDraw, ImageFont

from screens import DIAMETERS, PROJECT, px, resources

ART = PROJECT / "art"
LETTERS = "".join(sorted(set("".join(
    item.text for xml in PROJECT.glob("resources*/strings/strings.xml")
    for item in ET.parse(xml).getroot() if item.get("id") != "AppName"
))))


def generate(out, name, style, size, chars):
    font = ImageFont.truetype(ART / f"{style}.ttf", size)
    bounds = [font.getbbox(c, anchor="ls") for c in chars]
    baseline = -min(b[1] for b in bounds)
    height = baseline + max(b[3] for b in bounds)
    widths = [round(font.getlength(c)) for c in chars]
    width = sum(widths)
    image = Image.new("L", (width, height), 0)
    draw = ImageDraw.Draw(image)
    lines = [
        f'info face="Barlow Condensed {style}" size={size} bold={int(style == "Bold")} italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=0,0',
        f'common lineHeight={height} base={baseline} scaleW={width} scaleH={height} pages=1 packed=0',
        f'page id=0 file="{name}.png"',
        f'chars count={len(chars)}',
    ]
    x = 0
    for c, advance in zip(chars, widths):
        draw.text((x, baseline), c, font=font, anchor="ls", fill="white")
        lines.append(f'char id={ord(c)} x={x} y=0 width={advance} height={height} '
                     f'xoffset=0 yoffset=0 xadvance={advance} page=0 chnl=15')
        x += advance
    image.save(out / f"{name}.png")
    (out / f"{name}.fnt").write_text("\n".join(lines) + "\n")
    print(f"{name}: {width} × {height}, baseline {baseline}")
    return f'    <font id="{name}" filename="{name}.fnt" antialias="true"/>'


FONTS = [
    ("Clock", "Bold", 151, digits),
    ("Day", "Bold", 91, digits),
    ("Label", "Bold", 43, LETTERS),
    ("Metric", "SemiBold", 34, digits + "%-APM kn"),
    ("Wind", "SemiBold", 41, digits + " kn-"),
    ("SleepClock", "Light", 132, digits + ":"),
    ("SleepDate", "Light", 54, digits + " " + LETTERS),
]


if __name__ == "__main__":
    for diameter in DIAMETERS:
        out = resources(diameter) / "fonts"
        out.mkdir(exist_ok=True, parents=True)
        fonts = [generate(out, name, style, px(size, diameter), chars)
                 for name, style, size, chars in FONTS]
        (out / "fonts.xml").write_text("<fonts>\n" + "\n".join(fonts) + "\n</fonts>\n")

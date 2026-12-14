"""Build the small BMFont subsets used by Maré. Run with Python 3 and Pillow."""
from pathlib import Path
from string import digits
from xml.etree import ElementTree as ET

from PIL import Image, ImageDraw, ImageFont

ART = Path(__file__).resolve().parent
PROJECT = ART.parent
OUT = PROJECT / "resources/fonts"
LETTERS = "".join(sorted(set("".join(
    item.text for xml in PROJECT.glob("resources*/strings/strings.xml")
    for item in ET.parse(xml).getroot() if item.get("id") != "AppName"
))))


def generate(name, style, size, chars):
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
    image.save(OUT / f"{name}.png")
    (OUT / f"{name}.fnt").write_text("\n".join(lines) + "\n")
    print(f"{name}: {width} × {height}, baseline {baseline}")
    return f'    <font id="{name}" filename="{name}.fnt" antialias="true"/>'


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    fonts = [
        generate("Clock", "Bold", 151, digits),
        generate("Day", "Bold", 91, digits),
        generate("Label", "Bold", 43, LETTERS),
        generate("Metric", "SemiBold", 34, digits + "%-APM"),
        generate("Wind", "SemiBold", 41, digits + " kn-"),
        generate("SleepClock", "Light", 132, digits + ":"),
        generate("SleepDate", "Light", 54, digits + " " + LETTERS),
    ]
    (OUT / "fonts.xml").write_text("<fonts>\n" + "\n".join(fonts) + "\n</fonts>\n")

"""Compile the approved artwork and Barlow Condensed subsets for Connect IQ."""
import json
import subprocess
from pathlib import Path
from string import digits
from xml.etree import ElementTree as ET

from PIL import Image, ImageDraw, ImageFont

ART = Path(__file__).resolve().parent
ROOT = ART.parent
TYPE = ROOT.parent / "mare/art"  # Barlow Condensed, SIL OFL
DEVICES = Path.home() / ".Garmin/ConnectIQ/Devices"
LETTERS = " ABCDEFGHIJKLMNOPQRSTUVWXYZÁÉ"
FONTS = {
    "Clock": ("Bold", 153, digits),
    "Date": ("Bold", 33, digits + LETTERS),
    "Metric": ("SemiBold", 30, digits + "%-.,APM"),
    "Unit": ("Bold", 20, "KM/SEW"),
    "SleepClock": ("Light", 128, digits + ":"),
    "SleepDate": ("Light", 49, digits + LETTERS),
}


def font(out, name, width, height, aa, mono):
    style, size, chars = FONTS[name]
    if not aa and style == "Light":
        style = "SemiBold"
    # Preserve horizontal proportions on wide and tall displays.
    size = round(size * width / 416)
    if name == "Unit":
        size = max(size, 10)
    face = ImageFont.truetype(TYPE / f"{style}.ttf", size)
    bounds = [face.getbbox(c, anchor="ls") for c in chars]
    base = -min(b[1] for b in bounds)
    h = base + max(b[3] for b in bounds)
    widths = [round(face.getlength(c)) for c in chars]
    if name == "Clock":
        widths = [round(width * 75 / 416)] * len(chars)
    atlas = Image.new("L", (sum(widths), h))
    x = 0
    lines = []
    for c, advance in zip(chars, widths):
        glyph = Image.new("L", (max(advance, size), h))
        draw = ImageDraw.Draw(glyph)
        stroke = round(width / 180) if name == "Clock" else 0
        draw.text((glyph.width // 2, base), c, font=face, anchor="ms", fill=255,
                  stroke_width=stroke)
        if name == "Clock":
            # Slight forward lean, with fixed-width digits to keep the colon still.
            glyph = glyph.transform(glyph.size, Image.Transform.AFFINE,
                                    (1, .09, -.045*h, 0, 1, 0), Image.Resampling.BICUBIC)
            left, _, right, _ = glyph.getbbox()
            span = round(advance * (.67 if c == "1" else .96))
            glyph = glyph.crop((left, 0, right, h)).resize((span, h), Image.Resampling.LANCZOS)
        else:
            left = glyph.width // 2 - advance // 2
            glyph = glyph.crop((left, 0, left + advance, h))
        atlas.paste(glyph, (x + (advance - glyph.width)//2, 0))
        lines.append(f'char id={ord(c)} x={x} y=0 width={advance} height=HEIGHT '
                     f'xoffset=0 yoffset=0 xadvance={advance} page=0 chnl=15')
        x += advance
    target = round(h * height / width)
    if name == "Unit" and width < 208:
        target = 7
    if mono and name == "Clock":
        target = round(96 * height / 416)
    if name == "Date":
        target = min(target, round(32 * height / 416))
    atlas = atlas.resize((x, target), Image.Resampling.LANCZOS)
    if not aa:
        atlas = atlas.point(lambda p: 255 if p >= 100 else 0)
    atlas.save(out / f"{name}.png")
    header = [
        f'info face="Barlow Condensed {style}" size={size} bold={int(style == "Bold")} italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa={int(aa)} padding=0,0,0,0 spacing=0,0',
        f'common lineHeight={target} base={round(base*target/h)} scaleW={x} scaleH={target} pages=1 packed=0',
        f'page id=0 file="{name}.png"', f'chars count={len(chars)}',
    ]
    (out / f"{name}.fnt").write_text("\n".join(header + lines).replace("HEIGHT", str(target)) + "\n")
    return f'    <font id="{name}" filename="{name}.fnt" antialias="{str(aa).lower()}"/>'


def render(family):
    shape, resolution = family.split("-")
    w, h = map(int, resolution.split("x"))
    mono = shape == "semioctagon"
    amoled = w >= 320
    out = ROOT / ("resources-" + family)
    out.mkdir(exist_ok=True)
    fonts = [font(out, name, w, h, amoled, mono) for name in FONTS]
    (out / "fonts.xml").write_text("<fonts>\n" + "\n".join(fonts) + "\n</fonts>\n")

    def x(n):
        return (n*w+208)//416

    def y(n):
        return (n*h+208)//416

    # Pack only the top banner. Keep the black clock area out of bitmap memory.
    banner = ["magick", ART/"airport.png", "(", "-size", "1110x446", "xc:black",
              "-fill", "white", "-draw", "circle 555,558 555,10", ")",
              "-compose", "Multiply", "-composite", "-compose", "Over", "-resize", f"{w}x{y(166)}!"]
    if mono:
        # Keep the terminal on the main panel and the runner in the Instinct inset.
        banner = [
            "magick", "-size", f"{w}x{y(166)}", "xc:black",
            "(", ART/"airport.png", "-crop", "665x310+60+125", "+repage",
            "-resize", f"{x(242)}x{y(112)}!", "-threshold", "42%", ")",
            "-geometry", f"+0+{y(50)}", "-composite",
            "(", ART/"airport.png", "-crop", "380x54+373+51", "+repage",
            "-resize", f"{x(131)}x{y(18)}!", "-threshold", "57%", ")",
            "-geometry", f"+{x(96)}+{y(23)}", "-composite",
            "(", ART/"airport.png", "-crop", "155x188+735+230", "+repage",
            "-resize", f"{x(92)}x{y(110)}!", "-threshold", "13%", "-negate", ")",
            "-geometry", f"+{x(291)}+{y(24)}", "-composite",
        ]
    subprocess.run(banner + ["-strip", out/"airport.png"], check=True)
    compression = ' compress="true"' if amoled else ""
    items = [f'    <bitmap id="Airport" filename="airport.png"{compression}/>']
    for icon, iw, ih in [("heart", 24, 21), ("shoe", 32, 24)]:
        args = ["magick", ART/f"{icon}.png", "-resize", f"{x(iw)}x{y(ih)}!"]
        if mono:
            args += ["-threshold", "22%"]
        subprocess.run(args + ["-strip", out/f"{icon}.png"], check=True)
        items.append(f'    <bitmap id="{icon.title()}" filename="{icon}.png"/>')
    mask = Image.new("RGBA", (2*x(180), 2*y(92)) if amoled else (1, 1))
    if amoled:
        for j in range(0, mask.height, 2):
            for i in range(0, mask.width, 2):
                mask.putpixel((i, j), (0, 0, 0, 255))
    mask.save(out/"mask.png")
    items.append('    <bitmap id="RestMask" filename="mask.png"/>')
    (out/"drawables.xml").write_text("<drawables>\n" + "\n".join(items) + "\n</drawables>\n")


if __name__ == "__main__":
    families = set()
    for product in ET.parse(ROOT/"manifest.xml").findall(".//{*}product"):
        model = product.get("id")
        profile = json.loads((DEVICES/model/"compiler.json").read_text())
        family = profile["deviceFamily"]
        # Guard against a new profile being silently assigned the wrong layout.
        assert (family.startswith("semioctagon-")) == (profile["bitsPerPixel"] == 1)
        assert (profile["resolution"]["width"] >= 320) == (profile["displayType"] == "amoled")
        families.add(family)
        items = []
        icon = profile["launcherIcon"]["width"]
        icon_h = profile["launcherIcon"]["height"]
        if (icon, icon_h) != (60, 60):
            items.append(f'    <bitmap id="LauncherIcon" filename="../resources/drawables/icon.png" scaleX="{icon}" scaleY="{icon_h}"/>')
        if "png" in profile.get("imageFormats", []):
            items.append(f'    <bitmap id="Airport" filename="../resources-{family}/airport.png" packingFormat="png"/>')
        if items:
            out = ROOT/f"resources-{model}"
            out.mkdir(exist_ok=True)
            (out/"device.xml").write_text("<drawables>\n"+"\n".join(items)+"\n</drawables>\n")
    for family in sorted(families):
        render(family)

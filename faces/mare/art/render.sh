#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
config=$(mktemp)
trap 'unlink "$config"' EXIT
cat > "$config" <<XML
<fontconfig>
  <include>/etc/fonts/fonts.conf</include>
  <cachedir>$PWD/../../../.ciq/font-cache</cachedir>
  <dir>$PWD</dir>
</fontconfig>
XML
export FONTCONFIG_FILE="$config"
gjs -c '
const Rsvg = imports.gi.Rsvg;
const Cairo = imports.cairo;
function render(name, destination, size) {
    const surface = new Cairo.ImageSurface(Cairo.Format.ARGB32, size, size);
    const svg = Rsvg.Handle.new_from_file(name);
    if (destination.endsWith("background.png")) {
        svg.set_stylesheet(new TextEncoder().encode("text, #charge { display: none }"));
    }
    svg.render_cairo(new Cairo.Context(surface));
    surface.writeToPNG(destination);
}
render("preview.svg", "preview.png", 416);
render("preview.svg", "../resources/drawables/background.png", 416);
render("icon.svg", "../resources/drawables/icon.png", 60);

// One opaque pixel in every 2 × 2 cell. Move the mask each minute.
const mask = new Cairo.ImageSurface(Cairo.Format.ARGB32, 360, 184);
const dc = new Cairo.Context(mask);
dc.setSourceRGBA(0, 0, 0, 1);
for (let y = 0; y < 184; y += 2) {
    for (let x = 0; x < 360; x += 2) {
        dc.rectangle(x, y, 1, 1);
    }
    dc.fill();
}
mask.writeToPNG("../resources/drawables/rest.png");
'

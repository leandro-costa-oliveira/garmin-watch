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
    svg.render_cairo(new Cairo.Context(surface));
    surface.writeToPNG(destination);
}
render("preview.svg", "preview.png", 416);
render("icon.svg", "../resources/drawables/icon.png", 60);
'

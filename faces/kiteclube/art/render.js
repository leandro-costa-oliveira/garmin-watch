const Rsvg = imports.gi.Rsvg;
const Cairo = imports.cairo;

function render(path, size, sample, icon = false) {
    const surface = new Cairo.ImageSurface(Cairo.Format.ARGB32, size, size);
    const dc = new Cairo.Context(surface);
    const svg = Rsvg.Handle.new_from_file("face.svg");
    if (!sample) {
        svg.set_stylesheet(new TextEncoder().encode("#sample { display:none }"));
    }
    dc.scale(size / 416, size / 416);
    if (icon) {
        dc.arc(208, 208, 208, 0, 2 * Math.PI);
        dc.clip();
        dc.scale(2.3, 2.3);
        dc.translate(-116, -20);
    }
    svg.render_cairo(dc);
    surface.writeToPNG(path);
}

const scene = new Cairo.ImageSurface(Cairo.Format.ARGB32, 1774, 887);
Rsvg.Handle.new_from_file("tremembe.svg").render_cairo(new Cairo.Context(scene));
scene.writeToPNG("tremembe.png");

for (const size of [360, 390, 416, 454, 466]) {
    render(`../resources-round-${size}x${size}/drawables/background.png`, size, false);
}
render("../resources/drawables/icon.png", 70, false, true);
render("preview.png", 1248, true);

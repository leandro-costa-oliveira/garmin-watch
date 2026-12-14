const Rsvg = imports.gi.Rsvg;
const Cairo = imports.cairo;
function render(name, destination, size, original) {
    const surface = new Cairo.ImageSurface(Cairo.Format.ARGB32, size, size);
    const svg = Rsvg.Handle.new_from_file(name);
    if (destination.endsWith("background.png")) {
        svg.set_stylesheet(new TextEncoder().encode("text, #charge { display: none }"));
    }
    const dc = new Cairo.Context(surface);
    dc.scale(size / original, size / original);
    svg.render_cairo(dc);
    surface.writeToPNG(destination);
}

function renderMask(dir, width, height) {
    // Render at native resolution. Resampling would destroy the off-pixel pattern.
    const mask = new Cairo.ImageSurface(Cairo.Format.ARGB32, width, height);
    const dc = new Cairo.Context(mask);
    dc.setSourceRGBA(0, 0, 0, 1);
    for (let y = 0; y < height; y += 2) {
        for (let x = 0; x < width; x += 2) {
            dc.rectangle(x, y, 1, 1);
        }
        dc.fill();
    }
    mask.writeToPNG(dir + "/rest.png");
}

const [dir, size, width, height] = ARGV;
render("preview.svg", dir + "/background.png", Number(size), 416);
renderMask(dir, Number(width), Number(height));
if (Number(size) === 416) {
    render("preview.svg", "preview.png", 416, 416);
    render("icon.svg", "../resources/drawables/icon.png", 70, 60);
}

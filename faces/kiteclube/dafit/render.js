// The Da Fit editor overlays live time and date on a square photo.
const Rsvg = imports.gi.Rsvg;
const Cairo = imports.cairo;
for (const position of ["topo", "base"]) {
    const svg = Rsvg.Handle.new_from_file("../art/dafit.svg");
    const hidden = position === "topo" ? "base" : "topo";
    svg.set_stylesheet(new TextEncoder().encode(`#${hidden} {display:none}`));
    const size = 1080;
    const surface = new Cairo.ImageSurface(Cairo.Format.RGB24, size, size);
    const dc = new Cairo.Context(surface);
    dc.scale(size / 416, size / 416);
    svg.render_cairo(dc);
    surface.writeToPNG(`${ARGV[0]}/kiteclube-hora-${position}.png`);
}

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
python3 fonts.py
python3 - <<'PY'
import subprocess
from screens import DIAMETERS, px, resources

for size in DIAMETERS:
    out = resources(size) / "drawables"
    out.mkdir(exist_ok=True, parents=True)
    # Round mask dimensions up to whole two-pixel cells.
    width = 2 * px(180, size)
    height = 2 * px(92, size)
    subprocess.run(["gjs", "render.js", out, str(size), str(width), str(height)], check=True)
    (out / "drawables.xml").write_text(
        '<drawables>\n'
        '    <bitmap id="Background" filename="background.png" compress="true"/>\n'
        '    <bitmap id="RestMask" filename="rest.png"/>\n'
        '</drawables>\n'
    )
PY

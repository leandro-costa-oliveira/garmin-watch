#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
out=../../../build/kiteclube/dafit
mkdir -p "$out"
config=$(mktemp)
trap 'unlink "$config"' EXIT
echo "<fontconfig><include>/etc/fonts/fonts.conf</include><cachedir>$PWD/../../../.ciq/font-cache</cachedir><dir>$PWD/../../mare/art</dir></fontconfig>" > "$config"
export FONTCONFIG_FILE="$config"
gjs render.js "$out"
for pos in topo base; do
    magick "$out/kiteclube-hora-$pos.png" -strip -sampling-factor 4:4:4 -quality 96 "kiteclube-hora-$pos.jpg"
    magick "$out/kiteclube-hora-$pos.png" -resize 466x466 -strip -sampling-factor 4:4:4 -quality 96 "life-466-hora-$pos.jpg"
done

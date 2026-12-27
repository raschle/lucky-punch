#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
dest=build/site
mkdir -p "$dest"
cp build/Web/Glueckstreffer.* build/Web/Godot.txt assets/OFL.txt "$dest/"
for font in assets/*.ttf; do
  cp "$font" "$dest/"
  file="$dest/${font##*/}"
  woff2_compress "$file"
  unlink "$file"
done
for screen in glueckstreffer kiosk praemienwand prize-wall; do
  magick "docs/$screen.png" -quality 88 "$dest/$screen.webp"
done
ffmpeg -v error -y -i assets/music/Losparade.ogg -b:a 128k "$dest/Losparade.mp3"
cp website/*.{html,css,js,svg} "$dest/"

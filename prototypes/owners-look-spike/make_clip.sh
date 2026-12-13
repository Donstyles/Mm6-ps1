#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Makes the owner's look: the clip's 477 frames (15.9 s), the frame-to-frame measure and the four
# stills (Godot, Compatibility, under xvfb on the software driver), then the two MP4 files and a
# contact sheet with ffmpeg. Run from anywhere:
#   bash prototypes/owners-look-spike/make_clip.sh <scratch dir>
# Writes <scratch dir>/final/frames/*.png, <scratch dir>/final/*.png (the stills at 1920 by 1080),
# <scratch dir>/final/owners_look_1080.mp4 and sheet_final_every6.jpg, and in this folder
# shots/01_ to 04_*.jpg and shots/owners_look_540.mp4. Delete .godot/ afterwards.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="${1:?give a scratch folder for the frames}"
hit_still="${HIT_STILL:-201}"
hit_name="${HIT_NAME:-04_side_on_at_its_nearest_under_the_torch_after_the_first_strike}"
mkdir -p "$out/final"
cd "$here"
timeout 5400 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . \
  --rendering-driver opengl3 --rendering-method gl_compatibility -- \
  --out "$out" --shots "$here/shots" --part final --hit_still "$hit_still" --hit_name "$hit_name"
# the world picture is 960 by 540; the 1080 copy is smoothed up with the same linear filter the
# game's window uses
ffmpeg -loglevel error -y -framerate 30 -i "$out/final/frames/f_%04d.png" \
  -vf "scale=1920:1080:flags=bilinear" -c:v libx264 -crf 18 -preset slow -pix_fmt yuv420p \
  -movflags +faststart "$out/final/owners_look_1080.mp4"
ffmpeg -loglevel error -y -framerate 30 -i "$out/final/frames/f_%04d.png" \
  -c:v libx264 -crf 25 -preset slow -pix_fmt yuv420p -movflags +faststart \
  "$here/shots/owners_look_540.mp4"
# every 6th frame, ten to a row
ffmpeg -loglevel error -y -i "$out/final/frames/f_%04d.png" \
  -vf "select='not(mod(n\,6))',scale=192:108,tile=10x8" -frames:v 1 -q:v 3 \
  "$out/final/sheet_final_every6.jpg"
ls -la "$out/final/owners_look_1080.mp4" "$out/final/sheet_final_every6.jpg" "$here/shots/"

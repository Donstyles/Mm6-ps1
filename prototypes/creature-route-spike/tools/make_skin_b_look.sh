#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Turns look.tscn's frames into shots/for_owner_skin_b_clip.mp4 (960 x 540, 60 fps) and its four
# stills into shots/for_owner_skin_b_stills.jpg (2 x 2, 1920 x 1080, each labelled).
# Usage: bash tools/make_skin_b_look.sh <out dir given to look.tscn> [fps, default 60]
set -euo pipefail
out="$1"
fps="${2:-60}"
here="$(cd "$(dirname "$0")/.." && pwd)"
ffmpeg -y -loglevel error -framerate "$fps" -i "$out/frames/f_%04d.png" \
  -vf "format=yuv420p" -c:v libx264 -preset slow -crf 21 \
  -movflags +faststart "$here/shots/for_owner_skin_b_clip.mp4"
lab="drawtext=x=14:y=12:fontsize=26:fontcolor=white:box=1:boxcolor=black@0.6:boxborderw=6:text"
ffmpeg -y -loglevel error -i "$out/stills/1.png" -i "$out/stills/2.png" -i "$out/stills/3.png" -i "$out/stills/4.png" \
  -filter_complex "[0:v]${lab}='warning move, torch (soft shadow patch under the roof)'[a];[1:v]${lab}='strike, sun (its sun shadow)'[b];[2:v]${lab}='spell light (kindle at 7.5 m)'[c];[3:v]${lab}='hit (kindle at 2.5 m, torch)'[d];[a][b][c][d]xstack=inputs=4:layout=0_0|w0_0|0_h0|w0_h0" \
  -frames:v 1 -q:v 3 "$here/shots/for_owner_skin_b_stills.jpg"
ls -l "$here/shots/for_owner_skin_b_"*

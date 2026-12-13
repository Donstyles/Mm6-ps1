#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Renders the first 6.6 s of look.tscn three times (15 a second, 20 a second, smooth) at 640 x 540 and
# stitches shots/for_owner_smoothness_abc.mp4 (1920 x 540, 60 fps, labelled panels).
# Usage: bash tools/make_smoothness_abc.sh <scratch dir> [render|stitch|all, default all]
# Run it from the repository root (godot --path prototypes/creature-route-spike).
set -euo pipefail
scratch="$1"
what="${2:-all}"
here="$(cd "$(dirname "$0")/.." && pwd)"
J="${JITTER:-0}"
if [ "$what" != "stitch" ]; then
  for p in a:15 b:20 c:smooth; do
    k="${p%%:*}"; r="${p##*:}"
    mkdir -p "$scratch/$k"
    ( timeout 2400 xvfb-run -a -s "-screen 0 1280x720x24" godot --path "$here" \
        --rendering-driver opengl3 --rendering-method gl_compatibility res://look.tscn -- \
        --out "$scratch/$k" --pose_rate "$r" --pose_jitter "$J" --to 6.6 --view_w 640 \
        > "$scratch/$k.log" 2>&1 ) &
  done
  wait
fi
if [ "$what" != "render" ]; then
  font=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
  lab="fontfile=$font:x=(w-text_w)/2:y=14:fontsize=48:fontcolor=white:box=1:boxcolor=black@0.65:boxborderw=10:text"
  ffmpeg -y -loglevel error -framerate 60 -i "$scratch/a/frames/f_%04d.png" -framerate 60 -i "$scratch/b/frames/f_%04d.png" \
    -framerate 60 -i "$scratch/c/frames/f_%04d.png" \
    -filter_complex "[0:v]drawtext=${lab}='A\: 15 a second'[a];[1:v]drawtext=${lab}='B\: 20 a second'[b];[2:v]drawtext=${lab}='C\: smooth'[c];[a][b][c]hstack=inputs=3,format=yuv420p" \
    -c:v libx264 -preset slow -crf 20 -movflags +faststart "$here/shots/for_owner_smoothness_abc.mp4"
  ls -l "$here/shots/for_owner_smoothness_abc.mp4"
fi

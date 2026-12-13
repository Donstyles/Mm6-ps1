#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Turns fit.tscn --part stepclip frames into shots/C2_stepped_clip.mp4 (960 x 540) and
# shots/C2_smooth_vs_stepped.mp4 (1920 x 540, left smooth, right stepped), both at the render's fps.
# Usage: bash tools/make_step_mp4.sh <out dir given to --part stepclip> [fps, default 60] [side by side: 1|0]
set -euo pipefail
out="$1"
fps="${2:-60}"
sbs="${3:-1}"
here="$(cd "$(dirname "$0")/.." && pwd)"
ffmpeg -y -loglevel error -framerate "$fps" -i "$out/frames_step/f_%04d.png" \
  -vf "scale=960:540:flags=lanczos,format=yuv420p" -c:v libx264 -preset slow -crf 20 \
  -movflags +faststart "$here/shots/C2_stepped_clip.mp4"
if [ "$sbs" = "1" ]; then
  ffmpeg -y -loglevel error -framerate "$fps" -i "$out/frames_smooth/f_%04d.png" \
    -framerate "$fps" -i "$out/frames_step/f_%04d.png" \
    -filter_complex "[0:v]drawtext=text='smooth':x=12:y=10:fontsize=22:fontcolor=white:box=1:boxcolor=black@0.5[a];[1:v]drawtext=text='stepped':x=12:y=10:fontsize=22:fontcolor=white:box=1:boxcolor=black@0.5[b];[a][b]hstack=inputs=2,format=yuv420p" \
    -c:v libx264 -preset slow -crf 20 -movflags +faststart "$here/shots/C2_smooth_vs_stepped.mp4"
fi
ls -l "$here/shots/"C2_*.mp4

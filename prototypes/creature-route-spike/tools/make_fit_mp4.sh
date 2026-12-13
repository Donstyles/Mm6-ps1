#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Turns the fit pass's clip frames into shots/C_fit_clip.mp4 (960 x 540, 30 fps).
# Usage: bash tools/make_fit_mp4.sh <out dir given to fit.tscn --part clip>
set -euo pipefail
out="$1"
here="$(cd "$(dirname "$0")/.." && pwd)"
ffmpeg -y -loglevel error -framerate 30 -i "$out/frames_fit/f_%04d.png" \
  -vf "scale=960:540:flags=lanczos,format=yuv420p" -c:v libx264 -preset slow -crf 21 \
  -movflags +faststart "$here/shots/C_fit_clip.mp4"
ls -l "$here/shots/C_fit_clip.mp4"

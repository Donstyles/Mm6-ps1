#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Turns a route's clip frames into a 540p MP4 in shots/.
# Usage: bash tools/make_mp4.sh <out dir given to --part clip> <route letter a|b|c>
set -euo pipefail
out="$1"
r="$2"
up=$(echo "$r" | tr a-z A-Z)
here="$(cd "$(dirname "$0")/.." && pwd)"
ffmpeg -y -loglevel error -framerate 30 -i "$out/frames_$r/f_%04d.png" \
  -vf "scale=960:540:flags=lanczos,format=yuv420p" -c:v libx264 -preset slow -crf 22 \
  -movflags +faststart "$here/shots/${up}_clip_walk_warning_bite.mp4"
ls -l "$here/shots/${up}_clip_walk_warning_bite.mp4"

#!/bin/bash
# PROTOTYPE - NOT FOR PRODUCTION
# UI scale spike: text crispness under each hinting and subpixel setting, ways d and a1, 1920x1080.
out="$1"
for h in 0 1 2; do for sp in 0 1; do
  o="$out/h${h}_sp${sp}"; mkdir -p "$o/logs"
  for way in d a1; do
    timeout 600 xvfb-run -a -s "-screen 0 3840x2160x24" godot --path "$(dirname "$0")" --rendering-driver opengl3 \
      -- --test crisp_one --way $way --out "$o" --hinting $h --subpixel $sp > "$o/logs/$way.log" 2>&1
  done
  python3 -I "$(dirname "$0")/analyse.py" "$o" d a1 | grep VERDICT | cut -d'|' -f1-6 | sed "s/^/h=$h sp=$sp|/"
done; done

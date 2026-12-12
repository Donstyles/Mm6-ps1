#!/bin/bash
# PROTOTYPE - NOT FOR PRODUCTION
# UI scale spike: runs one test for one or more ways under Xvfb (3840x2160 screen), logs to <out>/logs.
# Usage: ./run.sh <out dir> <test> <way> [<way> ...]
out="$1"; test="$2"; shift 2
mkdir -p "$out/logs"
for way in "$@"; do
  timeout 1500 xvfb-run -a -s "-screen 0 3840x2160x24" godot --path "$(dirname "$0")" \
    --rendering-driver opengl3 -- --test "$test" --way "$way" --out "$out" \
    > "$out/logs/${test}_${way}.log" 2>&1
  grep -E "^(TOTAL|FAIL)" "$out/logs/${test}_${way}.log"
done

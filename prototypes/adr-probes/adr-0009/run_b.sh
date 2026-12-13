#!/bin/bash
# PROTOTYPE - NOT FOR PRODUCTION
# usage: run_b.sh <xkb layout>
cd "$(dirname "$0")"
Xvfb :77 -screen 0 1280x720x24 >/dev/null 2>&1 &
XV=$!
export DISPLAY=:77
for i in $(seq 1 200); do setxkbmap -layout "$1" 2>/dev/null && break; done; setxkbmap -query | grep layout
./xhelper/xkeys &
timeout 60 godot --path . --display-driver x11 --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 -s b_x11.gd 2>&1 | grep -v -E '^(Godot Engine|OpenGL|$)'
wait %2 2>/dev/null
kill $XV

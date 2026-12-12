#!/bin/bash
# PROTOTYPE - NOT FOR PRODUCTION
# Smoke check of the manual-check scene: real X key events from xdotool, AT-SPI listener running, one screenshot.
# Usage: ./demo_smoke.sh <way> <acc> <shot.png>
here="$(cd "$(dirname "$0")" && pwd)"
way="$1"; acc="$2"; shot="$3"
exec dbus-run-session -- bash -c '
  disp=":$((200 + RANDOM % 500))"
  Xvfb $disp -screen 0 1280x720x24 -nolisten tcp >/dev/null 2>&1 &
  xpid=$!
  export DISPLAY=$disp
  /usr/libexec/at-spi-bus-launcher --launch-immediately >/dev/null 2>&1 &
  launcher=$!
  sleep 1
  for prop in IsEnabled ScreenReaderEnabled; do
    dbus-send --session --dest=org.a11y.Bus --print-reply /org/a11y/bus \
      org.freedesktop.DBus.Properties.Set string:org.a11y.Status string:$prop variant:boolean:true >/dev/null
  done
  /usr/bin/python3.12 -u "'"$here"'/atspi_watch.py" 14 2>&1 &
  watcher=$!
  sleep 1
  godot --path "'"$here"'" --rendering-driver opengl3 -- --suite=demo --way='"$way"' --acc='"$acc"' &
  gpid=$!
  for i in $(seq 1 40); do
    w=$(xdotool search --name "ui-focus-spike" 2>/dev/null | head -1)
    [ -n "$w" ] && break; sleep 0.25
  done
  xdotool windowfocus --sync "$w"; sleep 2
  for k in Down Down Right m Right Escape; do echo "KEY|$k"; xdotool key --window "$w" $k; sleep 0.8; done
  xdotool mousemove --window "$w" 420 80; sleep 0.8; echo "KEY|mouse to Key 1"
  xdotool mousemove --window "$w" 470 80; sleep 0.8
  import -window root "'"$shot"'" 2>/dev/null || xwd -root -silent | convert xwd:- "'"$shot"'" 2>/dev/null || echo "NOSHOT"
  wait $watcher
  kill $gpid $launcher $xpid 2>/dev/null
' bash

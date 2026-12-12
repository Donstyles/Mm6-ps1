#!/bin/bash
# PROTOTYPE - NOT FOR PRODUCTION
# Runs godot on its own Xvfb display with a D-Bus session, the AT-SPI bus, the AT-SPI listener
# (atspi_watch.py), and gives the godot window X input focus with xdotool (there is no window manager).
# Usage: ./xrun_acc.sh <listen seconds> <godot args...>     env: ACC=always|auto|disabled (default always)
here="$(cd "$(dirname "$0")" && pwd)"
secs="$1"; shift
exec dbus-run-session -- bash -c '
  disp=":$((200 + RANDOM % 500))"
  Xvfb $disp -screen 0 1280x720x24 -nolisten tcp >/dev/null 2>&1 &
  xpid=$!
  export DISPLAY=$disp
  /usr/libexec/at-spi-bus-launcher --launch-immediately >/dev/null 2>&1 &
  launcher=$!
  sleep 1
  # What Orca does when it starts: mark the accessibility bus enabled and a screen reader running.
  for prop in IsEnabled ScreenReaderEnabled; do
    dbus-send --session --dest=org.a11y.Bus --print-reply /org/a11y/bus \
      org.freedesktop.DBus.Properties.Set string:org.a11y.Status string:$prop variant:boolean:true >/dev/null
  done
  /usr/bin/python3.12 -u "'"$here"'/atspi_watch.py" "'"$secs"'" 2>&1 &
  watcher=$!
  sleep 1
  godot --path "'"$here"'" --rendering-driver opengl3 --accessibility ${ACC:-always} "$@" &
  gpid=$!
  for i in $(seq 1 40); do
    w=$(xdotool search --name "ui-focus-spike" 2>/dev/null | head -1)
    if [ -n "$w" ]; then xdotool windowfocus --sync "$w" 2>/dev/null; echo "XFOCUS|window=$w"; break; fi
    sleep 0.25
  done
  wait $watcher
  wait $gpid
  code=$?
  kill $launcher $xpid 2>/dev/null
  exit $code
' bash "$@"

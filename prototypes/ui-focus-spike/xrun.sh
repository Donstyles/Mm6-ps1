#!/bin/bash
# PROTOTYPE - NOT FOR PRODUCTION
# Runs godot under a virtual X display with a private D-Bus session and the AT-SPI bus, so AccessKit has somewhere to publish.
# Usage: ./xrun.sh <godot args...>
here="$(cd "$(dirname "$0")" && pwd)"
exec dbus-run-session -- bash -c '
  /usr/libexec/at-spi-bus-launcher --launch-immediately >/dev/null 2>&1 &
  launcher=$!
  sleep 1
  xvfb-run -a -s "-screen 0 1280x720x24" godot --path "'"$here"'" --rendering-driver opengl3 "$@"
  code=$?
  kill $launcher 2>/dev/null
  exit $code
' bash "$@"

#!/usr/bin/env bash
# Runs the picture tests (period-rendering lead ruling 5: `tests/picture/`, their own xvfb runner,
# beside `tests/perf/`). Each `tests/picture/*_picture.gd` is a SceneTree script that draws with the
# project's renderer (Compatibility on the container's llvmpipe), measures pixels, prints
# `PICTURE PASS|FAIL <name>: ...` lines and quits 0 or 1. `bash tests/run.sh` is headless and draws
# nothing, so these are not run there. Fails on a failed check, a script or parse error, an engine
# ERROR line, a shader-global warning, or a hang. Missing `xvfb-run` is a failure, never a skip.
# NOTE: story 013 (the picture test's own record: the 2 in 255 compare against kept pictures) is not
# built; this is the minimal runner story 014 needs, written to be replaced or grown by story 013.
# Usage: bash tests/picture/run_picture.sh [filter] [-- extra engine args, e.g. --rendering-method mobile]
# Environment: GODOT (default `godot`), PICTURE_TIME_LIMIT (seconds, default 180)
set -u
cd "$(dirname "$0")/../.."
godot_bin="${GODOT:-godot}"
limit="${PICTURE_TIME_LIMIT:-180}"
filter=""
if [ "$#" -gt 0 ] && [ "$1" != "--" ]; then filter="$1"; shift; fi
[ "${1:-}" = "--" ] && shift
extra=("$@")
command -v xvfb-run >/dev/null || { echo "PICTURE RUN FAILED: xvfb-run not on the PATH"; exit 4; }
status=0
count=0
for script in tests/picture/*_picture.gd; do
  [ -e "$script" ] || continue
  case "$script" in *"$filter"*) ;; *) continue ;; esac
  count=$((count + 1))
  log="$(mktemp)"
  XDG_DATA_HOME="$(mktemp -d)" timeout "$limit" xvfb-run -a "$godot_bin" --audio-driver Dummy --fixed-fps 60 \
    --path . "${extra[@]}" -s "$script" >"$log" 2>&1
  code=$?
  cat "$log"
  if [ "$code" -ne 0 ]; then echo "PICTURE RUN FAILED: $script exited $code"; status=1; fi
  if grep -E -q "SCRIPT ERROR|Parse Error|Failed to load script|SHADER ERROR|^ERROR:|Shader uses global parameter" "$log"; then
    echo "PICTURE RUN FAILED: $script: the engine reported an error (see the lines above)"; status=3
  fi
  if ! grep -q "^PICTURE PASS" "$log"; then echo "PICTURE RUN FAILED: $script printed no PICTURE PASS line"; status=1; fi
  rm -f "$log"
done
[ "$count" -eq 0 ] && { echo "PICTURE RUN FAILED: no picture test matched '$filter'"; exit 1; }
exit "$status"

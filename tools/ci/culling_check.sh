#!/usr/bin/env bash
# Place pipeline story 077: culling never changes the picture (ADR-0020 Validation 1 and 2). Runs
# tests/picture/places/culling_same_picture.gd under xvfb with the project's renderer (Compatibility
# on llvmpipe): every baked place drawn from its arrival eye and the seeded walkable eyes with
# PieceCuller on and off, 0 pixels different, a planted miss caught, the worst view's counts judged.
# Place pipeline story 039: the same run is the budgets check. The view drawn is the game's picture
# (the sky and the far scene through a real FarPicture); PlaceBudgets (tools/place/check_budgets.gd)
# counts and judges each place's worst view, its estimated held memory and its load time (advisory)
# against tools/place/data/place_budgets.json, and one `PICTURE budget` line a place is printed: the
# budgets table.
# Fails on a failed check, an engine ERROR line, a script or parse error, no PASS line, or a hang.
# Missing xvfb-run is a failure, never a skip.
#
# Usage: bash tools/ci/culling_check.sh
# Environment: GODOT (default `godot`), CULLING_EYES (seeded eyes a place, default the script's
#   EYE_COUNT, 500), CULLING_TIME_LIMIT (seconds, default 3600: a hang guard,
#   raised from 1800 on 2026-12-19 when the town of story 058 became the ninth place baked and drawn)
# Exit: 0 passed, 1 a check failed, 3 an engine error, 4 no xvfb-run, 124 a hang.
set -u
cd "$(dirname "$0")/../.."
godot_bin="${GODOT:-godot}"
limit="${CULLING_TIME_LIMIT:-3600}"
script="tests/picture/places/culling_same_picture.gd"
command -v xvfb-run >/dev/null || { echo "CULLING CHECK FAILED: xvfb-run not on the PATH"; exit 4; }
args=()
[ -n "${CULLING_EYES:-}" ] && args+=("--eyes=${CULLING_EYES}")
[ -n "${CULLING_PLANT_MISS:-}" ] && args+=("--plant-miss=${CULLING_PLANT_MISS}")
log="$(mktemp)"
user_root="$(mktemp -d)"
trap 'rm -f "$log"; rm -r "$user_root"' EXIT
XDG_DATA_HOME="$user_root" timeout "$limit" xvfb-run -a "$godot_bin" --audio-driver Dummy --fixed-fps 60 \
  --path . -s "$script" -- "${args[@]}" >"$log" 2>&1
code=$?
cat "$log"
# Story 090: with CULLING_PLANT_MISS=<place> the run clears one bit of that place's table for the
# whole check (`--plant-miss`), so the script must exit 1 with a failure naming the place, an eye
# and the missing piece. Any other outcome fails.
if [ -n "${CULLING_PLANT_MISS:-}" ]; then
  if [ "$code" -eq 1 ] && grep -E -q "^PICTURE FAIL ${CULLING_PLANT_MISS}: eye .* missing: .+" "$log"; then
    echo "CULLING CHECK PLANTED MISS CAUGHT: ${CULLING_PLANT_MISS}"; exit 0
  fi
  echo "CULLING CHECK FAILED: the planted miss in ${CULLING_PLANT_MISS} was not caught (exit $code)"; exit 1
fi
rc=0
if [ "$code" -eq 124 ]; then
  echo "CULLING CHECK FAILED: $script did not end within ${limit} s"; rc=124
elif [ "$code" -ne 0 ]; then
  echo "CULLING CHECK FAILED: $script exited $code"; rc="$code"
fi
if grep -E -q "SCRIPT ERROR|Parse Error|Failed to load script|SHADER ERROR|^ERROR:|Shader uses global parameter" "$log"; then
  echo "CULLING CHECK FAILED: the engine reported an error (see the lines above)"; rc=3
fi
if ! grep -q "^PICTURE PASS culling_same_picture" "$log"; then
  echo "CULLING CHECK FAILED: no 'PICTURE PASS culling_same_picture' line"; [ "$rc" -eq 0 ] && rc=1
fi
[ "$rc" -eq 0 ] && echo "CULLING CHECK PASSED"
exit "$rc"

#!/usr/bin/env bash
# Part id check (ADR-0001 Decision 8 and Key Interfaces; place pipeline story 005): every `part(`
# call in the place scripts, tools/places/**/*.gd, and every kit call that makes a part with its id
# first (PartIdScan.CALLS: the gate's leaves, story 046; lift, door, rotating_bridge, plate, lever,
# counterweight, story 051), and every `puzzle(` declaration (its placed id first, story 052), takes a
# string literal id or
# `layout.mark_id(&"mark") + "/..."`, never a variable, a `%` format or a `str()` call. Prints each
# refused call as file:line; exit 1 if any, 0 on a clean tree, 3 when the engine could not run
# the scan. The scan itself is tools/place/ids/part_id_scan.gd, which the unit tests also drive.
# Usage: tools/ci/part_id_check.sh [project root] [folder under res://]
#   (default: the current directory, and res://tools/places)
# Environment: GODOT (the engine binary, default `godot`)
root="${1:-.}"
dir="${2:-res://tools/places}"
godot_bin="${GODOT:-godot}"
out="$(mktemp)"
trap 'rm -f "$out"' EXIT

timeout 120 "$godot_bin" --headless --path "$root" -s res://tools/place/ids/part_id_check_run.gd -- "$dir" >"$out" 2>&1
status=$?
grep -v '^Godot Engine' "$out"
if grep -E -q "SCRIPT ERROR|Parse Error|Failed to load script" "$out"; then
  echo "part_id_check: the engine could not run the scan (see above)"
  exit 3
fi
exit "$status"

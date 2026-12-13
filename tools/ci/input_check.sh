#!/usr/bin/env bash
# Input ban check (ADR-0009 Implementation Guidelines 1 to 3, Validation 21; Input GDD rule 2,
# AC-02): no code but Input reads a key, a button or a stick. Prints each offending line under a
# [label]; exit 1 if any, 0 on a clean tree. Run by tools/ci/spine_check.sh on the same root, and
# through it by tests/integration/spine/spine_check_input_test.gd over
# tests/fixtures/spine/input_planted/. A text check like the spine check: a match in a comment
# fails too, and the line is rewritten. The `Input.` catch-all leaves out the names the earlier
# labels hold, so a planted line is reported once. The engine's type and constants
# (`Input.MouseMode`, `Input.MOUSE_MODE_*`) are allowed anywhere; a call or property of the
# `Input` singleton is EngineInputHost's alone. What it cannot see (an `Input` held in a variable,
# a device told apart by number through a helper) is code review's.
# Usage: tools/ci/input_check.sh [project root]   (default: the current directory)
root="${1:-.}"
root="${root%/}"
bad=0

mapfile -t all < <(find "$root/src" -name '*.gd' 2>/dev/null | sort)
mapfile -t not_reader < <(find "$root/src" -name '*.gd' ! -path '*/src/input/input_reader.gd' 2>/dev/null | sort)
mapfile -t not_host < <(find "$root/src" -name '*.gd' ! -path '*/src/input/engine_input_host.gd' 2>/dev/null | sort)

# check <label> <pcre> <file>...: prints the label and each matching line, and fails the run.
check() {
  local label="$1" re="$2"; shift 2
  [ "$#" -eq 0 ] && return
  local out
  out="$(grep -P -n -H -e "$re" "$@" 2>/dev/null)"
  if [ -n "$out" ]; then
    echo "[$label]"
    echo "$out"
    bad=1
  fi
}

# The names the catch-all leaves to their own labels.
held='(is_action\w*|get_action_\w*|get_vector|get_axis|action_press|action_release|flush_buffered_events|use_accumulated_input|parse_input_event|mouse_mode)\b'

# Guideline 1: InputReader is the only script with the engine's input callbacks.
check "_input outside InputReader" '\bfunc\s+_input\s*\(' "${not_reader[@]}"
check "engine input callback outside InputReader" '\bfunc\s+_(unhandled_input|unhandled_key_input|shortcut_input|gui_input)\s*\(' "${not_reader[@]}"
# Guideline 2: none of the engine's action map, action queries, buffering or event injection.
check "InputMap" '\bInputMap\b' "${all[@]}"
check "Input action query" '(?<![\w.])Input\.(is_action\w*|get_action_\w*|get_vector|get_axis|action_press|action_release)\s*\(' "${all[@]}"
check "Input buffering" '\b(flush_buffered_events|use_accumulated_input)\b' "${all[@]}"
check "Input.parse_input_event" '\bparse_input_event\s*\(' "${all[@]}"
check "mouse_mode write outside EngineInputHost" '(\bmouse_mode\s*=(?!=)|\bmouse_set_mode\s*\()' "${not_host[@]}"
check "Input outside EngineInputHost" "((?<![\\w.])Input\\.(?!$held)[a-z_]|\\bDisplayServer\\.(?!mouse_set_mode\\b)(mouse_\\w+|warp_mouse|cursor_set_\\w+)\\s*\\()" "${not_host[@]}"
# Guideline 3: a device is told by its event's class, never by comparing its number with 0.
check "device compared with 0" '(\bdevice\s*[=!]=\s*0\b|\b0\s*[=!]=\s*[\w.]*\bdevice\b)' "${all[@]}"

exit "$bad"

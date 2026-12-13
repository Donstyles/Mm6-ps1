#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Spine ban check (ADR-0005 Decisions 1, 8, 9; Guideline 1). Prints each offending line; exit 1 if any.
# A text check: a match inside a string or a comment fails too. It cannot see a script held in a
# variable and constructed (`var s = load(p); s.new()`), nor global state reached in ways not
# listed here: review covers those.
# Usage: spine_grep.sh <project root>
root="${1:-.}"; bad=0
gd_except() { # list .gd files under src/ not under the given subpaths
  local args=(); for p in "$@"; do args+=( ! -path "*/src/$p/*" ); done
  find "$root/src" -name '*.gd' "${args[@]}" 2>/dev/null
}
check() { # $1 label, $2 regex, $3... files
  local label="$1" re="$2"; shift 2
  [ "$#" -eq 0 ] && return
  local out; out="$(grep -E -n -H "$re" "$@" 2>/dev/null)"
  if [ -n "$out" ]; then echo "[$label]"; echo "$out"; bad=1; fi
}
all=$(gd_except)
if grep -q '^\[autoload\]' "$root/project.godot" 2>/dev/null; then echo "[autoload] project.godot has an [autoload] section"; bad=1; fi
check "singleton" 'Engine\.(get_singleton|register_singleton|has_singleton)\(' $all
check "root lookup" "(get_node(_or_null)?\(\s*\^?[\"']/root|\\\$\"?/root|\.get_first_node_in_group\(|\.get_nodes_in_group\()" $all
# A bare get_viewport() or get_window() for an engine service (set_input_as_handled, gui_get_focus_owner)
# is allowed everywhere; only a reach to the root used as a lookup is refused.
check "root lookup outside app and settings" '(get_tree\(\)\.(root|get_root\(\)|current_scene)\b|(get_viewport|get_window)\(\)\.(get_node|get_node_or_null|get_child|get_children|find_child|find_children|get_parent)\(|Engine\.get_main_loop\()' $(gd_except app settings)
check "global state" '(^\s*static\s+var\b|Engine\.set_meta\(|ProjectSettings\.set_setting\(|\bset_meta\()' $all
check "script loaded by path" '\b(pre)?load\(\s*"[^"]*\.gd"' $all
check "static Log" '\bLog\.(info|warn|fault)\(' $all
check "print outside log" '(^|[^_a-zA-Z.])(print|printerr|print_rich|prints|printt)\(' $(gd_except core/log)
check "chance outside core/chance" '((^|[^_a-zA-Z.])(randf|randi|randf_range|randi_range|randfn|randomize|seed|rand_from_seed)\(|RandomNumberGenerator\.new\(|\.shuffle\(|\.pick_random\()' $(gd_except core/chance)
check "ClockWriter made outside app" 'ClockWriter\.new\(' $(gd_except app)
exit $bad

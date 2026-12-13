#!/usr/bin/env bash
# Spine ban check (ADR-0005 Decisions 1, 8, 9; Implementation Guideline 1). Prints each offending
# line under a [label]; exit 1 if any, 0 on a clean tree. Grown from the P5 probe spine_grep.sh.
# A text check: a match inside a string or a comment fails too, and the line is rewritten. It cannot
# see a script held in a variable and constructed (`var s = load(p); s.new()`), nor global state
# reached in ways not listed here: code review covers those.
# Usage: tools/ci/spine_check.sh [project root]   (default: the current directory)
root="${1:-.}"
bad=0

# Prints every .gd file under <root>/src except those under the given subpaths of src/.
gd_except() {
  local args=() p
  for p in "$@"; do args+=( ! -path "*/src/$p/*" ); done
  find "$root/src" -name '*.gd' "${args[@]}" 2>/dev/null | sort
}

# check <label> <regex> <file>...: prints the label and each matching line, and fails the run.
check() {
  local label="$1" re="$2"; shift 2
  [ "$#" -eq 0 ] && return
  local out
  out="$(grep -E -n -H -e "$re" "$@" 2>/dev/null)"
  if [ -n "$out" ]; then
    echo "[$label]"
    echo "$out"
    bad=1
  fi
}

mapfile -t all < <(gd_except)
mapfile -t not_app_settings < <(gd_except app settings)
mapfile -t not_log < <(gd_except core/log)
mapfile -t not_chance < <(gd_except core/chance)
mapfile -t not_app < <(gd_except app)
mapfile -t not_settings_home < <(gd_except settings app)
mapfile -t not_view_homes < <(gd_except render ui/hud app gameplay/movement)

project="$root/project.godot"
if grep -q '^\[autoload\]' "$project" 2>/dev/null; then
  echo "[autoload] project.godot has an [autoload] section"
  bad=1
fi
if ! grep -Eq '^(debug/)?gdscript/warnings/untyped_declaration=2[[:space:]]*$' "$project" 2>/dev/null; then
  echo "[untyped_declaration] project.godot lacks debug/gdscript/warnings/untyped_declaration=2"
  bad=1
fi

check "singleton" 'Engine\.(get_singleton|register_singleton|has_singleton)\(' "${all[@]}"
check "root lookup" "(get_node(_or_null)?\(\s*\^?[\"']/root|\\\$\"?/root|\.get_first_node_in_group\(|\.get_nodes_in_group\()" "${all[@]}"
# A bare get_viewport() or get_window() for an engine service (set_input_as_handled,
# gui_get_focus_owner) is allowed everywhere; only a reach to the root used as a lookup is refused.
check "root lookup outside app and settings" '(get_tree\(\)\.((root|current_scene)\b|get_root\(\))|(get_viewport|get_window)\(\)\.(get_node|get_node_or_null|get_child|get_children|find_child|find_children|get_parent)\(|Engine\.get_main_loop\()' "${not_app_settings[@]}"
check "global state" '(^\s*static\s+var\b|Engine\.set_meta\(|ProjectSettings\.set_setting\(|\bset_meta\()' "${all[@]}"
check "script loaded by path" '\b(pre)?load\(\s*"[^"]*\.gd"' "${all[@]}"
check "static Log" '\bLog\.(info|warn|fault)\(' "${all[@]}"
check "print outside log" '(^|[^_a-zA-Z.])(print|printerr|print_rich|prints|printt)\(' "${not_log[@]}"
check "chance outside core/chance" '((^|[^_a-zA-Z.])(randf|randi|randf_range|randi_range|randfn|randomize|seed|rand_from_seed)\(|RandomNumberGenerator\.new\(|\.shuffle\(|\.pick_random\()' "${not_chance[@]}"
check "ClockWriter made outside app" 'ClockWriter\.new\(' "${not_app[@]}"
check "Settings names outside their folders" '(\bOptionsEditor\b|\bSettings\b|DisplayServer\.window_set_)' "${not_settings_home[@]}"
check "PartyViewSource outside its folders" '\bPartyViewSource\b' "${not_view_homes[@]}"

exit "$bad"

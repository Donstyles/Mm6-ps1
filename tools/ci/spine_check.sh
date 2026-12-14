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

mapfile -t not_settings_dir < <(gd_except settings)
mapfile -t persistence_files < <(find "$root/src/persistence" -name '*.gd' 2>/dev/null | sort)
mapfile -t settings_files < <(find "$root/src/settings" -name '*.gd' 2>/dev/null | sort)
mapfile -t not_persistence < <(gd_except persistence)
# Record files declare `var _sealed`; only they may write it (ADR-0007 Decision 7).
mapfile -t not_record_files < <(gd_except | xargs -r grep -L -E '^\s*var\s+_sealed\b' 2>/dev/null)

mapfile -t not_frame_or_app < <(gd_except core/frame app)
mapfile -t not_frame_loop < <(gd_except | grep -v '/src/core/frame/frame_loop\.gd$')
mapfile -t not_frame_timer < <(gd_except | grep -v '/src/core/frame/frame_timer\.gd$')
# Shader, shader include, resource and scene text under src/ and assets/ (frame rules).
mapfile -t shader_files < <(find "$root/src" "$root/assets" \( -name '*.gdshader' -o -name '*.gdshaderinc' \) 2>/dev/null | sort)
mapfile -t resource_files < <(find "$root/src" "$root/assets" \( -name '*.tres' -o -name '*.tscn' \) 2>/dev/null | sort)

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

# Frame rules (ADR-0004 Guidelines 1 and 4; ADR-0013 Decision 7). The one `_process` is FrameLoop's;
# an exception in src/core/frame/ or src/app/ carries a trailing comment saying why (not parsed).
check "_process outside FrameLoop" '\bfunc\s+_process\s*\(' "${not_frame_loop[@]}"
check "_physics_process" '\bfunc\s+_physics_process\s*\(' "${all[@]}"
check "Time.get_ticks outside FrameTimer" '(Time\.get_ticks_(usec|msec)\(|Engine\.get_physics_frames\()' "${not_frame_timer[@]}"
check "machine time" '(Time\.get_(unix|datetime|date|time)\w*\(|get_process_delta_time\(|get_physics_process_delta_time\(|Engine\.(get_process_frames|get_frames_drawn)\()' "${not_frame_or_app[@]}"
check "pause or time scale" '(\bpaused\s*=|time_scale)' "${not_frame_or_app[@]}"
check "tween or animated sprite" '(create_tween|AnimatedSprite|AnimatedTexture)' "${not_frame_or_app[@]}"
check "engine deferral" '(call_deferred|set_deferred)' "${not_frame_or_app[@]}"
check "CONNECT_DEFERRED" 'CONNECT_DEFERRED' "${all[@]}"
check "avoidance or doppler" '(avoidance_enabled\s*=\s*true|doppler_tracking)' "${not_frame_or_app[@]}"
check "shader or resource time" '\bTIME\b' "${shader_files[@]}" "${resource_files[@]}"
check "shader or resource time" 'input_name\s*=\s*"time"' "${resource_files[@]}"

# Data and text rules (ADR-0007 Decisions 3, 7 and 9). Every shown word comes through Text and every
# knob through DataCatalog; a `tr(` after a letter, digit, or underscore (`attr(`) is not one.
check "JSON.parse_string" '\bJSON\.parse_string\(' "${all[@]}"
check "JSON.to_native outside persistence" '\bJSON\.to_native\(' "${not_persistence[@]}"
check "engine translation" '((^|[^A-Za-z0-9_])tr\(|\bTranslationServer\b)' "${all[@]}"
check "json loaded as a resource" '\b(pre)?load\(\s*"[^"]*\.json"' "${all[@]}"
check "_sealed outside a record file" '\b_sealed\b' "${not_record_files[@]}"

# Settings rules (ADR-0015 Guidelines 1 and 5 and the Alternatives). Only src/settings/ touches the
# two option files; no code asks for an absolute user path; Persistence and Settings never name each
# other's classes; the engine's config and copy helpers are not used.
check "option files outside settings" 'user://(settings|bindings)\.' "${not_settings_dir[@]}"
check "absolute user path" '(OS\.get_user_data_dir\(|\bglobalize_path\()' "${all[@]}"
check "ConfigFile or file copy" '(\bConfigFile\b|\bsave_custom\(|DirAccess\.copy)' "${all[@]}"
check "persistence names Settings" '(\bSettings\b|\bOptionsView\b|user://(settings|bindings)\.)' "${persistence_files[@]}"
check "settings names persistence" '(\bWorldState\b|\bSaveFile\b)' "${settings_files[@]}"

# Event rules (ADR-0006 Decisions 3, 5 and 8; Validation 8 and the CI checks). Only FrameLoop drains
# and enters phases; no connect flag or emit_signal anywhere; only src/app/ connects; a handler
# (`func _on_...`) only records or defers a named method, so its body holds none of the listed calls.
# The body runs from the `func _on_` line to the next non-blank line at the same or a lower indent.
# A text check: a command called through a helper is for review.
mapfile -t not_frame < <(gd_except core/frame)
check "drain or enter_phase outside core/frame" '\.(drain|enter_phase)\(' "${not_frame[@]}"
check "connect flag" 'CONNECT_(ONE_SHOT|PERSIST|REFERENCE_COUNTED)' "${all[@]}"
check "emit_signal" '\bemit_signal\(' "${all[@]}"
check "connect outside app" '\.connect\(' "${not_app[@]}"

# on_bodies <file>...: prints `file:line:text` for each forbidden call inside a `func _on_` body.
on_bodies() {
  [ "$#" -eq 0 ] && return
  awk '
    function indent_of(s,   m) { match(s, /^[ \t]*/); return RLENGTH }
    FNR == 1 { inside = 0 }
    {
      if (inside && $0 !~ /^[ \t]*$/ && indent_of($0) <= base) inside = 0
      if (!inside && $0 ~ /^[ \t]*func[ \t]+_on_/) { inside = 1; base = indent_of($0); next }
      if (inside && $0 ~ /(\.emit\(|(^|[^A-Za-z0-9_])await([^A-Za-z0-9_]|$)|call_deferred|set_deferred|(^|[^A-Za-z0-9_])(request|request_loading|leave|swap|next_phase|choose|next_float|next_int)\()/)
        print FILENAME ":" FNR ":" $0
    }' "$@"
}
out="$(on_bodies "${all[@]}")"
if [ -n "$out" ]; then
  echo "[handler does more than record or defer]"
  echo "$out"
  bad=1
fi

# Sound rules (ADR-0012): the audio bans live in sound_check.sh and run on the same root.
bash "$(dirname "${BASH_SOURCE[0]}")/sound_check.sh" "$root" || bad=1
# Input rules (ADR-0009 Guidelines 1 to 3): the device-read bans live in input_check.sh, same root.
bash "$(dirname "${BASH_SOURCE[0]}")/input_check.sh" "$root" || bad=1
# World query rules (ADR-0010 Guideline 7): engine server names live in world_query_check.sh, same root.
bash "$(dirname "${BASH_SOURCE[0]}")/world_query_check.sh" "$root" || bad=1
# Render rules (ADR-0002 Validation 22, Guidelines; ADR-0017 Guidelines 1 and 2): the shader, light
# and camera bans live in render_check.sh, same root.
bash "$(dirname "${BASH_SOURCE[0]}")/render_check.sh" "$root" || bad=1
# Play module call rules (ADR-0018 Guideline 6): who may call the creature bearer commands lives in
# party_call_check.sh, same root.
bash "$(dirname "${BASH_SOURCE[0]}")/party_call_check.sh" "$root" || bad=1

# Class-name loops (place-pipeline story 084, lead rulings 2, 3 and 7): no two scripts under tools/
# or src/ name each other's classes unless the loop is on tools/ci/class_loop_allow.txt, and every
# entry there is still a loop. A headless GDScript scan (about 0.3 s); GODOT names the engine.
# The scan and its allow-list belong to the project: a root without them (the spine fixture trees
# under tests/fixtures/spine/, which carry src/ only) has no loop rule to check and skips the step.
if [ -f "$root/tools/ci/class_loop_check.gd" ]; then
  loop_out="$(timeout 60 "${GODOT:-godot}" --headless --path "$root" -s res://tools/ci/class_loop_check.gd 2>&1)"
  loop_status=$?
  if [ "$loop_status" -ne 0 ] || grep -E -q "SCRIPT ERROR|Parse Error|Failed to load script" <<<"$loop_out"; then
    echo "[class-name loop]"
    grep -v '^Godot Engine' <<<"$loop_out"
    bad=1
  fi
fi

exit "$bad"

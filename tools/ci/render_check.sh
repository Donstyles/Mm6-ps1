#!/usr/bin/env bash
# Render ban check (ADR-0002 Validation 22 first half and Implementation Guidelines; ADR-0017
# Implementation Guidelines 1 and 2; control manifest Rendering "Forbidden"; period-rendering
# story 026). Prints each offending line under a [label] as file:line:text; exit 1 if any, 0 on a
# clean tree. Run by tools/ci/spine_check.sh on the same root, and over a scratch copy of the tree
# with one line planted at a time by tests/integration/render/render_ban_check_test.gd.
# A text check like the spine check: a match in a comment fails too, and the line is rewritten.
# Words are whole-word matches (`\b`), so LIFETIME never trips the TIME rule. What it cannot see
# (a material built from a variable's class name, a light made through ClassDB, a second sun made
# in a scene) is code review's.
#
# Terms used below:
#   world shader    a .gdshader or .gdshaderinc under src/ or assets/ that is not a canvas_item
#                   shader (the interface's shaders are exempt from the colour-hint rule).
#   grounded shader a world shader that defines `void light(` or whose file name holds `grounded`
#                   (story 026 lead ruling needed: the records name no marker for "grounded").
#
# Allowed by name (kept in step with the test's CLEAN_PLANTS):
#   src/render/shaders/screen.gdshaderinc   the one place that tests the renderer (ADR-0002 D2, D3).
#   src/render/light_pool.gd                the one maker of an OmniLight3D (ADR-0002 Guidelines;
#                                           lead ruling 13: the warm-up borrows its lights from
#                                           LightPool, so warm_up_task.gd is NOT allowed).
#   src/render/render_bridge.gd             the one maker of a Camera3D (ADR-0017 Guideline 1).
#   src/render/                             any DirectionalLight3D made in script (the sun is the
#                                           render code's; story 026 lead ruling needed).
#   src/render/, src/presentation/combat/, src/app/   ViewKick and PictureView (ADR-0017 G2).
#   src/render/piece_culler.gd              the one code that shows or hides a cell mesh or part
#                                           picture (ADR-0020 Decision 3; place pipeline story 022):
#                                           `instance_set_visible` anywhere else fails; so does
#                                           `visible` set (`.visible =`, `set_visible(`, `hide()`,
#                                           `show()`) in src/world/ or src/render/, where cell meshes
#                                           and part pictures are made and held, or on a line that
#                                           reaches one through the ledger or the render view.
#                                           light_pool.gd sets its own lights' `visible` and is
#                                           exempt from the src/world and src/render line only.
# Usage: tools/ci/render_check.sh [project root]   (default: the current directory)
root="${1:-.}"
root="${root%/}"
bad=0

# check <label> <regex> <file>...: prints the label and each matching line, and fails the run.
check() {
  local label="$1" re="$2"; shift 2
  [ "$#" -eq 0 ] && return
  local out
  out="$(grep -E -n -H -e "$re" "$@" 2>/dev/null)"
  if [ -n "$out" ]; then
    echo "[$label]"
    echo "${out//$root\//}"
    bad=1
  fi
}

# Paths print relative to the root so a planted file is named the same way everywhere.
cd "$root" 2>/dev/null || { echo "render_check.sh: no such root: $root"; exit 2; }
root="."

mapfile -t shaders < <(find src assets \( -name '*.gdshader' -o -name '*.gdshaderinc' \) 2>/dev/null | sort)
# World shaders: everything that is not a canvas_item shader.
mapfile -t world_shaders < <(for f in "${shaders[@]}"; do grep -q -E '^\s*shader_type\s+canvas_item' "$f" || echo "$f"; done)
mapfile -t not_screen_inc < <(printf '%s\n' "${shaders[@]}" | grep -v '^src/render/shaders/screen\.gdshaderinc$')
mapfile -t grounded < <(for f in "${world_shaders[@]}"; do
  if grep -q -E '\bvoid\s+light\s*\(' "$f" || [[ "$f" == *grounded* ]]; then echo "$f"; fi
done)

mapfile -t gd < <(find src -name '*.gd' 2>/dev/null | sort)
mapfile -t scenes < <(find src assets \( -name '*.tres' -o -name '*.tscn' \) 2>/dev/null | sort)
mapfile -t code_and_scenes < <(find src assets \( -name '*.gd' -o -name '*.tres' -o -name '*.tscn' \) 2>/dev/null | sort)
mapfile -t gd_not_render < <(printf '%s\n' "${gd[@]}" | grep -v '^src/render/')
mapfile -t gd_not_bridge < <(printf '%s\n' "${gd[@]}" | grep -v '^src/render/render_bridge\.gd$')
mapfile -t gd_not_pool < <(printf '%s\n' "${gd[@]}" | grep -v '^src/render/light_pool\.gd$')
mapfile -t scenes_all < <(printf '%s\n' "${scenes[@]}")
mapfile -t gd_not_culler < <(printf '%s\n' "${gd[@]}" | grep -v '^src/render/piece_culler\.gd$')
mapfile -t mesh_homes < <(printf '%s\n' "${gd[@]}" | grep -E '^src/(world|render)/' | grep -v -E '^src/render/(piece_culler|light_pool)\.gd$')
mapfile -t not_view_homes < <(printf '%s\n' "${gd[@]}" | grep -v -E '^src/(render|presentation/combat|app)/')

# ADR-0002 Validation 22 (first half) and the shader Guidelines.
check "TIME in a shader" '\bTIME\b' "${shaders[@]}"
check "source_color in a world shader" '\bsource_color\b' "${world_shaders[@]}"
check "renderer test outside screen.gdshaderinc" '\b(CURRENT_RENDERER|RENDERER_COMPATIBILITY|RENDERER_MOBILE|RENDERER_FORWARD_PLUS)\b' "${not_screen_inc[@]}"
check "vertex_lighting" '\bvertex_lighting\b' "${shaders[@]}"
check "EMISSION in a grounded shader" '\bEMISSION\b' "${grounded[@]}"

# The world picture's materials and lights (ADR-0002 Guidelines, Decision 9 item 9).
check "StandardMaterial3D in the world" '\bStandardMaterial3D\b' "${code_and_scenes[@]}"
check "SpotLight3D" '\bSpotLight3D\b' "${code_and_scenes[@]}"
check "DirectionalLight3D.new outside src/render" '\bDirectionalLight3D\.new\(' "${gd_not_render[@]}"
check "OmniLight3D outside light_pool.gd" '(\bOmniLight3D\.new\(|type="OmniLight3D")' "${gd_not_pool[@]}" "${scenes_all[@]}"
check "environment fog, glow, ambient light or tone mapping" '(\.|^)(fog_enabled|volumetric_fog_enabled|glow_enabled|ambient_light_source|ambient_light_color|ambient_light_energy|tonemap_mode)\s*=' "${code_and_scenes[@]}"

# ADR-0017 Implementation Guidelines 1 and 2: the camera and the view's names stay in their homes.
check "Camera3D or get_camera_3d outside src/render" '\b(Camera3D|get_camera_3d)\b' "${gd_not_render[@]}"
check "Camera3D.new outside render_bridge.gd" '\bCamera3D\.new\(' "${gd_not_bridge[@]}"
check "far camera named outside render_bridge.gd" '\b(far_camera|FarCamera)\b' "${gd_not_bridge[@]}"
check "ViewKick or PictureView outside its folders" '\b(ViewKick|PictureView)\b' "${not_view_homes[@]}"


# ADR-0020 Decision 3 and Guidelines: only PieceCuller changes a cell mesh's or part picture's
# visibility, and never through `Node3D.visible` (place pipeline story 022).
check "instance_set_visible outside piece_culler.gd" '\binstance_set_visible\b' "${gd_not_culler[@]}"
check "cell mesh or part picture visible set outside piece_culler.gd" '(\.visible\s*=[^=]|\bset_visible\s*\(|\b(hide|show)\s*\(\s*\))' "${mesh_homes[@]}"
check "cell mesh or part picture visible set outside piece_culler.gd" '\b(scene_of|part_picture|piece_mesh_rids|part_picture_rids)\b.*\b(visible|set_visible|hide|show)\b' "${gd_not_culler[@]}"

exit "$bad"

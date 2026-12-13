## Period rendering story 018 lead ruling 4, guarded in story 019: every shader that includes
## `env_ground_light.gdshaderinc` writes `v_patch` and `v_skirt` (0.0 if it has none), since the
## include's `light()` reads both and an unwritten varying draws black. A shader whose `render_mode`
## is `unshaded` runs no `light()` and is exempt. Reads the shader files under `src/` and
## `tests/fixtures/` (an integration test: it reads files).
extends "res://tests/support/test_case.gd"

const INCLUDE: String = "res://src/render/shaders/env_ground_light.gdshaderinc"
const ROOTS: Array[String] = ["res://src", "res://tests/fixtures"]
const VARYINGS: Array[String] = ["v_patch", "v_skirt"]


# The varyings of VARYINGS that `code` includes the shared light for but never writes; empty when it
# does not include it, runs no light(), or writes both.
func _unwritten(code: String) -> Array[String]:
	var missing: Array[String] = []
	if not code.contains(INCLUDE):
		return missing
	var unshaded: RegEx = RegEx.create_from_string("render_mode[^;]*\\bunshaded\\b")
	if unshaded.search(code) != null:
		return missing
	for varying: String in VARYINGS:
		var written: RegEx = RegEx.create_from_string("\\b%s\\s*=[^=]" % varying)
		if written.search(code) == null:
			missing.append(varying)
	return missing


func _shaders_under(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(dir_path):
		if file.ends_with(".gdshader"):
			found.append(dir_path.path_join(file))
	for sub: String in DirAccess.get_directories_at(dir_path):
		found.append_array(_shaders_under(dir_path.path_join(sub)))
	return found


func test_a_shader_missing_v_skirt_is_named() -> void:
	var code: String = "shader_type spatial;\n#include \"%s\"\nvoid fragment() { v_patch = 0.0; }\n" % INCLUDE
	assert_eq(_unwritten(code), ["v_skirt"] as Array[String])


func test_an_unshaded_shader_is_exempt() -> void:
	var code: String = "shader_type spatial;\nrender_mode unshaded;\n#include \"%s\"\nvoid fragment() {}\n" % INCLUDE
	assert_eq(_unwritten(code), [] as Array[String])


func test_a_comparison_is_not_a_write() -> void:
	var code: String = "shader_type spatial;\n#include \"%s\"\nvoid fragment() { v_skirt = 0.0; if (v_patch == 0.0) {} }\n" % INCLUDE
	assert_eq(_unwritten(code), ["v_patch"] as Array[String])


func test_every_shader_including_the_shared_light_writes_v_patch_and_v_skirt() -> void:
	var including: int = 0
	for root: String in ROOTS:
		for path: String in _shaders_under(root):
			var code: String = FileAccess.get_file_as_string(path)
			if code.contains(INCLUDE):
				including += 1
			var missing: Array[String] = _unwritten(code)
			assert_true(missing.is_empty(), "%s includes env_ground_light.gdshaderinc but never writes %s" % [path, ", ".join(missing)])
	assert_ge(including, 1, "no shader includes env_ground_light.gdshaderinc: the check found nothing")

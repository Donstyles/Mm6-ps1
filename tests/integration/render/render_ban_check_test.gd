## Period rendering story 026 (ADR-0002 Validation 22 first half and the Guidelines' greps;
## ADR-0017 Guidelines 1 and 2; ADR-0005 G1): `tools/ci/render_check.sh` fails on each forbidden
## line planted in a shader or script, naming the file, the line and the rule, and passes the
## clean tree. The tree is copied once to a scratch folder under the throwaway `user://`; each case
## plants one file there, runs the check on the copy, and removes the file. The repository is
## never written to.
extends "res://tests/support/test_case.gd"

const CHECK: String = "res://tools/ci/render_check.sh"
const SPINE: String = "res://tools/ci/spine_check.sh"
## What the scratch copy holds: enough for the checks (they read src/ and assets/ only).
const COPIED: Array[String] = ["src", "assets"]
## One forbidden line per case: {name, file (under the root), text, label (the rule's name)}.
const PLANTS: Array[Dictionary] = [
	{"name": "TIME in a shader", "file": "src/render/shaders/planted_time.gdshader",
		"text": "shader_type spatial;\nvoid fragment() { ALBEDO = vec3(sin(TIME)); }\n", "label": "TIME in a shader", "line": 2},
	{"name": "TIME in an include", "file": "assets/shaders/planted_time.gdshaderinc",
		"text": "float t() { return TIME; }\n", "label": "TIME in a shader", "line": 1},
	{"name": "source_color on a world colour", "file": "src/render/shaders/planted_source_color.gdshader",
		"text": "shader_type spatial;\nuniform vec3 tint : source_color = vec3(1.0);\n", "label": "source_color in a world shader", "line": 2},
	{"name": "CURRENT_RENDERER outside screen.gdshaderinc", "file": "src/render/shaders/planted_renderer.gdshader",
		"text": "shader_type spatial;\n#if CURRENT_RENDERER == RENDERER_MOBILE\n#endif\n", "label": "renderer test outside screen.gdshaderinc", "line": 2},
	{"name": "RENDERER_COMPATIBILITY outside screen.gdshaderinc", "file": "src/render/shaders/planted_renderer2.gdshaderinc",
		"text": "#ifdef RENDERER_COMPATIBILITY\n#endif\n", "label": "renderer test outside screen.gdshaderinc", "line": 1},
	{"name": "vertex_lighting", "file": "src/render/shaders/planted_vertex.gdshader",
		"text": "shader_type spatial;\nrender_mode vertex_lighting, unshaded;\n", "label": "vertex_lighting", "line": 2},
	{"name": "EMISSION in a grounded shader", "file": "src/render/shaders/planted_grounded.gdshader",
		"text": "shader_type spatial;\nvoid fragment() {\n\tEMISSION = vec3(0.1);\n}\nvoid light() {}\n", "label": "EMISSION in a grounded shader", "line": 3},
	{"name": "StandardMaterial3D in a script", "file": "src/render/planted_material.gd",
		"text": "var m := StandardMaterial3D.new()\n", "label": "StandardMaterial3D in the world", "line": 1},
	{"name": "StandardMaterial3D in a resource", "file": "src/render/planted_material.tres",
		"text": "[gd_resource type=\"Resource\" format=3]\n[sub_resource type=\"StandardMaterial3D\" id=\"1\"]\n", "label": "StandardMaterial3D in the world", "line": 2},
	{"name": "SpotLight3D", "file": "src/gameplay/planted_spot.gd",
		"text": "var s := SpotLight3D.new()\n", "label": "SpotLight3D", "line": 1},
	{"name": "second DirectionalLight3D", "file": "src/gameplay/planted_sun.gd",
		"text": "var s := DirectionalLight3D.new()\n", "label": "DirectionalLight3D.new outside src/render", "line": 1},
	{"name": "OmniLight3D outside light_pool.gd", "file": "src/render/warm_up_task.gd",
		"text": "var o := OmniLight3D.new()\n", "label": "OmniLight3D outside light_pool.gd", "line": 1},
	{"name": "OmniLight3D in a scene", "file": "src/gameplay/planted_omni.tscn",
		"text": "[gd_scene format=3]\n[node name=\"L\" type=\"OmniLight3D\"]\n", "label": "OmniLight3D outside light_pool.gd", "line": 2},
	{"name": "WorldEnvironment setting fog", "file": "src/render/planted_env.gd",
		"text": "func f(e: Environment) -> void:\n\te.fog_enabled = true\n", "label": "environment fog, glow, ambient light or tone mapping", "line": 2},
	{"name": "WorldEnvironment resource setting glow", "file": "assets/planted_env.tres",
		"text": "[sub_resource type=\"Environment\" id=\"1\"]\nglow_enabled = true\n", "label": "environment fog, glow, ambient light or tone mapping", "line": 2},
	{"name": "Camera3D.new outside render_bridge.gd", "file": "src/render/planted_camera.gd",
		"text": "var c := Camera3D.new()\n", "label": "Camera3D.new outside render_bridge.gd", "line": 1},
	{"name": "Camera3D outside src/render", "file": "src/gameplay/planted_camera_name.gd",
		"text": "var c: Camera3D\n", "label": "Camera3D or get_camera_3d outside src/render", "line": 1},
	{"name": "get_camera_3d outside src/render", "file": "src/ui/planted_get_camera.gd",
		"text": "var c = get_viewport().get_camera_3d()\n", "label": "Camera3D or get_camera_3d outside src/render", "line": 1},
	{"name": "far camera written outside the bridge", "file": "src/render/planted_far_camera.gd",
		"text": "func f(b: RenderBridge) -> void:\n\tb.far_camera().far = 5.0\n", "label": "far camera named outside render_bridge.gd", "line": 2},
	{"name": "ViewKick in gameplay", "file": "src/gameplay/planted_kick.gd",
		"text": "var k: ViewKick\n", "label": "ViewKick or PictureView outside its folders", "line": 1},
	{"name": "PictureView in the interface", "file": "src/ui/planted_picture_view.gd",
		"text": "var k: PictureView\n", "label": "ViewKick or PictureView outside its folders", "line": 1},
	{"name": "instance_set_visible outside piece_culler.gd", "file": "src/gameplay/planted_hide_cell.gd",
		"text": "func f(r: RID) -> void:\n\tRenderingServer.instance_set_visible(r, false)\n", "label": "instance_set_visible outside piece_culler.gd", "line": 2},
	{"name": "visible set on a cell mesh node in src/world", "file": "src/world/planted_cell_visible.gd",
		"text": "func f(m: MeshInstance3D) -> void:\n\tm.visible = false\n", "label": "cell mesh or part picture visible set outside piece_culler.gd", "line": 2},
	{"name": "a cell scene hidden through the ledger", "file": "src/gameplay/planted_scene_hidden.gd",
		"text": "func f(l: LoadedPlace) -> void:\n\tl.scene_of(\"0_0\").hide()\n", "label": "cell mesh or part picture visible set outside piece_culler.gd", "line": 2},
]
## Lines that must NOT trip the check: {file, text}.
const CLEAN_PLANTS: Array[Dictionary] = [
	{"file": "src/render/shaders/planted_lifetime.gdshader", "text": "shader_type spatial;\nuniform float LIFETIME = 1.0;\nuniform float TIMER_X;\n"},
	{"file": "src/render/shaders/screen.gdshaderinc", "text": "#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\n#endif\n"},
	{"file": "src/render/light_pool.gd", "text": "var o := OmniLight3D.new()\n"},
	{"file": "src/render/render_bridge.gd", "text": "var c := Camera3D.new()\n"},
	{"file": "src/render/render_bridge.gd", "text": "var far_camera: Camera3D\n"},
	{"file": "src/render/planted_camera_ok.gd", "text": "var c: Camera3D\n"},
	{"file": "src/presentation/combat/planted_kick_ok.gd", "text": "var k: ViewKick\n"},
	{"file": "src/app/planted_picture_ok.gd", "text": "var k: PictureView\n"},
	{"file": "src/ui/planted_canvas.gdshader", "text": "shader_type canvas_item;\nuniform vec4 c : source_color;\n"},
	{"file": "src/ui/planted_visible_ok.gd", "text": "func f(c: Control) -> void:\n\tc.visible = false\n"},
	{"file": "src/world/planted_visible_read_ok.gd", "text": "func f(m: MeshInstance3D) -> bool:\n\treturn m.visible == false\n"},
	{"file": "src/render/shaders/planted_unshaded_emission.gdshader", "text": "shader_type spatial;\nvoid fragment() { EMISSION = vec3(1.0); }\n"},
]

var _scratch: String = ""


func before_each() -> void:
	_scratch = OS.get_user_data_dir().path_join("render_ban_scratch")
	_run("rm", ["-rf", _scratch])
	DirAccess.make_dir_recursive_absolute(_scratch)
	for folder: String in COPIED:
		_run("cp", ["-r", ProjectSettings.globalize_path("res://" + folder), _scratch.path_join(folder)])
	# The copy holds a pre-existing render_bridge.gd; the planted copies only append in new files.
	_run("cp", [ProjectSettings.globalize_path("res://project.godot"), _scratch.path_join("project.godot")])


func after_each() -> void:
	_run("rm", ["-rf", _scratch])


func _run(program: String, args: Array[String]) -> Dictionary:
	var output: Array = []
	var code: int = OS.execute(program, args, output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


func _check(root: String) -> Dictionary:
	return _run("bash", [ProjectSettings.globalize_path(CHECK), root])


func _plant(file: String, text: String) -> String:
	var path: String = _scratch.path_join(file)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var handle: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	handle.store_string(text)
	handle.close()
	return path


# --- AC: the clean tree passes -----------------------------------------------------------------

func test_the_real_tree_passes() -> void:
	var result: Dictionary = _check(ProjectSettings.globalize_path("res://"))

	assert_eq(result["code"], 0, result["out"])


func test_the_scratch_copy_passes_before_anything_is_planted() -> void:
	var result: Dictionary = _check(_scratch)

	assert_eq(result["code"], 0, result["out"])


# --- AC: each planted line fails, naming file, line and rule ------------------------------------

func test_each_planted_line_fails_naming_the_file_the_line_and_the_rule() -> void:
	for plant: Dictionary in PLANTS:
		var path: String = _plant(plant["file"], plant["text"])
		var result: Dictionary = _check(_scratch)
		var out: String = result["out"]

		assert_eq(result["code"], 1, "%s: the check fails\n%s" % [plant["name"], out])
		assert_true(out.contains("[%s]" % plant["label"]), "%s: names the rule [%s]\n%s" % [plant["name"], plant["label"], out])
		assert_true(out.contains("%s:%d:" % [plant["file"], plant["line"]]),
				"%s: names %s line %d\n%s" % [plant["name"], plant["file"], plant["line"], out])
		DirAccess.remove_absolute(path)
		assert_eq(_check(_scratch)["code"], 0, "%s: passes again once removed" % plant["name"])


func test_the_planted_files_are_found_by_name_and_only_theirs() -> void:
	# One plant alone: no other file is named, so the report holds exactly the one file.
	var plant: Dictionary = PLANTS[0]
	_plant(plant["file"], plant["text"])

	var out: String = _check(_scratch)["out"]
	var named: int = 0
	for line: String in out.split("\n"):
		if line.contains(":") and not line.begins_with("["):
			named += 1
			assert_true(line.contains(plant["file"]), "only the planted file is named: " + line)
	assert_eq(named, 1, "one line reported:\n" + out)


# --- AC: words that look like a banned one, and the allowed homes, pass -------------------------

func test_lifetime_does_not_trip_the_time_rule() -> void:
	_plant(CLEAN_PLANTS[0]["file"], CLEAN_PLANTS[0]["text"])

	var result: Dictionary = _check(_scratch)

	assert_eq(result["code"], 0, result["out"])


func test_each_allowed_home_passes() -> void:
	for plant: Dictionary in CLEAN_PLANTS:
		var path: String = _plant(plant["file"], plant["text"])
		var result: Dictionary = _check(_scratch)

		assert_eq(result["code"], 0, "%s passes:\n%s" % [plant["file"], result["out"]])
		# A file that was already in the copy (render_bridge.gd) was overwritten: restore it.
		if plant["file"] == "src/render/render_bridge.gd":
			_run("cp", [ProjectSettings.globalize_path("res://src/render/render_bridge.gd"), path])
		else:
			DirAccess.remove_absolute(path)


# --- The check is wired in ------------------------------------------------------------------------

func test_spine_check_runs_the_render_check() -> void:
	var spine: String = FileAccess.get_file_as_string(SPINE)

	assert_true(spine.contains("render_check.sh"), "spine_check.sh runs it")


func test_spine_check_fails_on_a_planted_line_through_the_render_check() -> void:
	# A line only the render check knows (the spine check has no Camera3D rule).
	_plant("src/gameplay/planted_spine_camera.gd", "var c: Camera3D\n")

	var result: Dictionary = _run("bash", [ProjectSettings.globalize_path(SPINE), _scratch])
	assert_true(String(result["out"]).contains("[Camera3D or get_camera_3d outside src/render]"), result["out"])

	assert_ne(result["code"], 0, "the spine check fails")

## Period rendering story 038 (ADR-0002 Key Interfaces, the warm-up; Validation Criterion 7; amendment
## 2026-12-14, one air): the warm-up's shader list names every `.gdshader` under `src/render/shaders/`
## that a material can use in play, the cards' own-values forms and `spatial_env_far` among them, and
## the `WarmUpTask` draws a body with every listed shader the handed source left out, at 0 and then 1
## to 8 lights, so a card past `instance_uniform_max` never compiles its shader in play.
## Which part ran where: this suite (headless, no drawing) checks the list against the folder and what
## the task made visible. That nothing compiles in the frame after the warm-up, as the engine's own
## record of compiles reads, is `tests/picture/render_warm_up_own_shaders_picture.gd` (it needs a
## renderer).
extends "res://tests/support/test_case.gd"

const SHADER_DIR: String = "res://src/render/shaders/"
const CARD_MIX: String = SHADER_DIR + "spatial_fx_card_mix.gdshader"
const CARD_ADD: String = SHADER_DIR + "spatial_fx_card_add.gdshader"
const CARD_MIX_OWN: String = SHADER_DIR + "spatial_fx_card_mix_own.gdshader"
const CARD_ADD_OWN: String = SHADER_DIR + "spatial_fx_card_add_own.gdshader"
const ENV_FAR: String = SHADER_DIR + "spatial_env_far.gdshader"
const BATCH: int = 6
## 0 lights, then 1 to 8.
const LIGHT_STEPS: int = 9
const MAX_SLICES: int = 400

## A handed list: the test's stand-in for the held place's and the figures' materials.
class ListedMaterials extends WarmUpSource:
	var listed: Array[Material] = []

	func materials() -> Array[Material]:
		return listed

var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _sun: DirectionalLight3D = null
var _source: ListedMaterials = null


func before_each() -> void:
	_rig = RenderRig.new({"warm_up_batch": BATCH, "room_light_reach_max": 12.0}, null)
	_rig.fx_lights_max = 7
	_bridge = _rig.set_up()
	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = true
	_rig.viewport.add_child(_sun)
	_bridge.hand_sun(_sun)
	_source = ListedMaterials.new()
	_bridge.set_warm_up_source(_source)


func after_each() -> void:
	_rig.free_all()
	_rig = null
	_bridge = null
	_sun = null
	_source = null


## Every `.gdshader` in the folder, as `res://` paths, sorted.
func _shaders_in_folder() -> Array[String]:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(SHADER_DIR):
		if file.get_extension() == "gdshader":
			found.append(SHADER_DIR + file)
	found.sort()
	return found


func _material(path: String) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(path) as Shader
	return material


## Runs the task to its end, one slice a call; for each shader path shown, the light counts it met.
## Answers {"lit": {path: {count: true}}, "materials": {material: true}, "slices": int}.
func _run_all(task: LoadingTask) -> Dictionary:
	var lit: Dictionary = {}
	var materials: Dictionary = {}
	var clocks: ClockView = ClockView.new()
	var slices: int = 0
	for i: int in MAX_SLICES:
		var status: LoadingTask.Status = task.run_slice(clocks)
		slices += 1
		var root: Node = _rig.viewport.get_node_or_null(NodePath(String(WarmUpTask.ROOT_NAME)))
		if root != null:
			for child: Node in root.get_children():
				var body: MeshInstance3D = child as MeshInstance3D
				if body == null or not body.visible:
					continue
				materials[body.material_override] = true
				var shader_material: ShaderMaterial = body.material_override as ShaderMaterial
				if shader_material == null or shader_material.shader == null:
					continue
				var path: String = shader_material.shader.resource_path
				if not lit.has(path):
					lit[path] = {}
				lit[path][_bridge.light_pool().lit_count()] = true
		if status == LoadingTask.Status.DONE or status == LoadingTask.Status.FAILED:
			break
	return {"lit": lit, "materials": materials, "slices": slices}


func test_every_shader_in_the_folder_is_on_the_warm_up_list_or_the_named_skip_list() -> void:
	# Arrange
	var listed: Array[String] = WarmUpSource.SHADERS
	# Act
	var in_folder: Array[String] = _shaders_in_folder()
	# Assert
	assert_ge(in_folder.size(), 1, "the folder holds shaders")
	for path: String in in_folder:
		if not listed.has(path) and not WarmUpSource.NOT_WARMED.has(path):
			fail("%s is not on the warm-up list (WarmUpSource.SHADERS) nor on its skip list (WarmUpSource.NOT_WARMED)" % path.get_file())


func test_the_list_names_the_own_values_card_shaders_and_the_far_shader() -> void:
	# Arrange and act
	var listed: Array[String] = WarmUpSource.SHADERS
	# Assert
	for path: String in [CARD_MIX_OWN, CARD_ADD_OWN, ENV_FAR, CARD_MIX, CARD_ADD]:
		assert_true(listed.has(path), "%s is on the warm-up list" % path.get_file())


func test_every_listed_or_skipped_shader_exists_once_and_each_skip_says_why() -> void:
	# Arrange
	var listed: Array[String] = WarmUpSource.SHADERS
	var seen: Dictionary = {}
	# Act and assert
	for path: String in listed:
		assert_true(FileAccess.file_exists(path), "%s on the list exists" % path)
		assert_false(seen.has(path), "%s is listed once" % path.get_file())
		assert_false(WarmUpSource.NOT_WARMED.has(path), "%s is not both listed and skipped" % path.get_file())
		seen[path] = true
	for path: String in WarmUpSource.NOT_WARMED:
		assert_true(FileAccess.file_exists(path), "%s on the skip list exists" % path)
		assert_ne(String(WarmUpSource.NOT_WARMED[path]).strip_edges(), "", "%s's skip says why" % path.get_file())


func test_a_source_with_the_card_kinds_in_their_instance_form_still_warms_every_listed_shader_at_0_to_8_lights() -> void:
	# Arrange: the source lists each card kind once, in its instance form, as Combat's real list will.
	_source.listed.append(_material(CARD_MIX))
	_source.listed.append(_material(CARD_ADD))
	var task: LoadingTask = _bridge.warm_up_task()
	task.begin()
	# Act
	var run: Dictionary = _run_all(task)
	# Assert
	var lit: Dictionary = run["lit"]
	for path: String in WarmUpSource.SHADERS:
		if not lit.has(path):
			fail("%s was never drawn by the warm-up" % path.get_file())
			continue
		for count: int in LIGHT_STEPS:
			if not (lit[path] as Dictionary).has(count):
				fail("%s met no slice with %d lights" % [path.get_file(), count])
	assert_eq(lit.size(), WarmUpSource.SHADERS.size(), "nothing but the listed shaders was drawn")


func test_a_shader_the_source_already_lists_gets_no_second_body() -> void:
	# Arrange: one material for each listed shader.
	for path: String in WarmUpSource.SHADERS:
		_source.listed.append(_material(path))
	var task: LoadingTask = _bridge.warm_up_task()
	task.begin()
	# Act
	var run: Dictionary = _run_all(task)
	# Assert
	assert_eq((run["materials"] as Dictionary).size(), WarmUpSource.SHADERS.size(), "only the source's own materials were drawn")
	for material: Material in _source.listed:
		assert_true((run["materials"] as Dictionary).has(material), "the source's own material was drawn")
	var batches: int = ceili(float(WarmUpSource.SHADERS.size()) / BATCH)
	assert_eq(run["slices"], batches * LIGHT_STEPS + 1, "a slice a light step of each batch, and one more")

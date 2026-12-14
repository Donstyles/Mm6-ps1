## Period rendering story 025 (ADR-0002 Key Interfaces, the warm-up; ADR-0004's `LoadingTask`;
## ADR-0008 Decision 4): the `WarmUpTask` draws every listed material behind the Loading screen, a
## batch of `warm_up_batch` at most a slice, under the sun with its shadow on and with 0 and then 1 to 8
## lights lent by `LightPool`, and is `DONE` one slice after the last batch was drawn. When it is
## `DONE` or abandoned it has freed every node and mesh it made and ended the lend; a second `begin()`
## runs it from its start. Since story 038 the task also draws a stand-in for each shader on
## `WarmUpSource.SHADERS` the handed list leaves out, so the counts below add those (`_drawn_total`).
## Which part ran where: this suite (headless, no drawing) checks what the task made visible, with
## which lights, in which slice, and that it freed it all. That the engine compiles while drawing is
## Validation 7, Blocked with the first build.
extends "res://tests/support/test_case.gd"

const MATERIALS: int = 20
const BATCH: int = 6
## 0 lights, then 1 to 8.
const LIGHT_STEPS: int = 9
const SHADERS: Array[String] = [
	"res://src/render/shaders/spatial_env_baked.gdshader",
	"res://src/render/shaders/spatial_env_blend.gdshader",
	"res://src/render/shaders/spatial_env_cutout.gdshader",
	"res://src/render/shaders/spatial_env_sprite.gdshader",
	"res://src/render/shaders/spatial_env_water.gdshader",
	"res://src/render/shaders/spatial_fx_glow.gdshader",
	"res://src/render/shaders/spatial_fx_card_mix.gdshader",
	"res://src/render/shaders/spatial_fx_card_add.gdshader",
	"res://src/render/shaders/spatial_fx_card_mix_own.gdshader",
	"res://src/render/shaders/spatial_fx_card_add_own.gdshader",
]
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
	for i: int in MATERIALS:
		var material: ShaderMaterial = ShaderMaterial.new()
		material.shader = load(SHADERS[i % SHADERS.size()]) as Shader
		_source.listed.append(material)
	_bridge.set_warm_up_source(_source)


func after_each() -> void:
	_rig.free_all()
	_rig = null
	_bridge = null
	_sun = null
	_source = null


## How many bodies a full run draws: the handed materials, and one stand-in for each shader on
## `WarmUpSource.SHADERS` the handed list does not use (story 038).
func _drawn_total() -> int:
	var left_out: int = 0
	for path: String in WarmUpSource.SHADERS:
		if not SHADERS.has(path):
			left_out += 1
	return MATERIALS + left_out


## The materials on show in WorldViewport now, under the task's own node.
func _on_show() -> Array[Material]:
	var shown: Array[Material] = []
	var root: Node = _rig.viewport.get_node_or_null(NodePath(String(WarmUpTask.ROOT_NAME)))
	if root == null:
		return shown
	for child: Node in root.get_children():
		var body: MeshInstance3D = child as MeshInstance3D
		if body != null and body.visible:
			shown.append(body.material_override)
	return shown


## Runs the task to its end; one entry a slice: {status, shown, lit}.
func _run_all(task: LoadingTask) -> Array[Dictionary]:
	var slices: Array[Dictionary] = []
	var clocks: ClockView = ClockView.new()
	for i: int in MAX_SLICES:
		var status: LoadingTask.Status = task.run_slice(clocks)
		slices.append({"status": status, "shown": _on_show(), "lit": _rig.bridge.light_pool().lit_count()})
		if status == LoadingTask.Status.DONE or status == LoadingTask.Status.FAILED:
			break
	return slices


func test_the_task_is_named_render_warm_up() -> void:
	var task: LoadingTask = _bridge.warm_up_task()
	assert_eq(task.task_id(), &"render_warm_up", "the task's id")
	assert_eq(task.failure_text_key(), &"", "it names no failure line")


func test_each_slice_shows_at_most_a_batch_of_new_materials_and_every_material_meets_0_and_8_lights() -> void:
	# Arrange
	var task: LoadingTask = _bridge.warm_up_task()
	task.begin()
	# Act
	var slices: Array[Dictionary] = _run_all(task)
	# Assert
	var seen: Dictionary = {}
	var lights_met: Dictionary = {}
	var worst_new: int = 0
	for slice: Dictionary in slices:
		var new_now: int = 0
		for material: Material in slice["shown"]:
			if not seen.has(material):
				seen[material] = true
				lights_met[material] = {}
				new_now += 1
			lights_met[material][slice["lit"]] = true
		worst_new = maxi(worst_new, new_now)
	assert_le(worst_new, BATCH, "at most a batch of new materials a slice")
	assert_eq(seen.size(), _drawn_total(), "every listed material, and a stand-in for each listed shader the list left out, was shown")
	for material: Material in lights_met:
		for count: int in LIGHT_STEPS:
			if not lights_met[material].has(count):
				fail("a material met no slice with %d lights" % count)
				return
	var batches: int = ceili(float(_drawn_total()) / BATCH)
	assert_eq(slices.size(), batches * LIGHT_STEPS + 1, "a slice a light step of each batch, and one more")
	assert_eq(slices[slices.size() - 1]["status"], LoadingTask.Status.DONE, "the last slice is DONE")
	assert_eq(slices[slices.size() - 2]["lit"], 8, "the slice before it drew the last batch under 8 lights")
	assert_ne(slices[slices.size() - 2]["status"], LoadingTask.Status.DONE, "DONE is not early")
	assert_eq((slices[slices.size() - 2]["shown"] as Array).size(), _drawn_total() - (batches - 1) * BATCH, "the last batch is what was drawn last")
	assert_eq((slices[slices.size() - 1]["shown"] as Array).size(), 0, "the DONE slice shows nothing")


func test_the_sun_keeps_its_shadow_and_each_shown_body_casts_one() -> void:
	# Arrange
	var task: LoadingTask = _bridge.warm_up_task()
	task.begin()
	# Act
	task.run_slice(ClockView.new())
	# Assert
	assert_true(_sun.shadow_enabled, "the sun's shadow is on")
	var root: Node = _rig.viewport.get_node_or_null(NodePath(String(WarmUpTask.ROOT_NAME)))
	if not assert_not_null(root, "the task's node is in WorldViewport"):
		return
	for child: Node in root.get_children():
		assert_eq((child as MeshInstance3D).cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "a shown body casts the sun's shadow")
	task.abandon()


func test_done_frees_every_node_mesh_and_light_it_made() -> void:
	# Arrange
	var task: LoadingTask = _bridge.warm_up_task()
	task.begin()
	task.run_slice(ClockView.new())
	var root: Node = _rig.viewport.get_node_or_null(NodePath(String(WarmUpTask.ROOT_NAME)))
	var refs: Array[WeakRef] = [weakref(root)]
	for child: Node in root.get_children():
		refs.append(weakref(child))
		refs.append(weakref((child as MeshInstance3D).mesh))
	# Act
	var clocks: ClockView = ClockView.new()
	var status: LoadingTask.Status = LoadingTask.Status.WORKING
	for i: int in MAX_SLICES:
		status = task.run_slice(clocks)
		if status == LoadingTask.Status.DONE:
			break
	# Assert
	assert_eq(status, LoadingTask.Status.DONE, "the task finished")
	for ref: WeakRef in refs:
		assert_null(ref.get_ref(), "a node or mesh the task made is gone")
	assert_null(_rig.viewport.get_node_or_null(NodePath(String(WarmUpTask.ROOT_NAME))), "nothing left in the tree")
	assert_eq(_bridge.light_pool().lit_count(), 0, "the lend is over")


func test_abandon_part_way_frees_everything_and_a_second_begin_runs_from_the_start() -> void:
	# Arrange
	var task: LoadingTask = _bridge.warm_up_task()
	task.begin()
	var clocks: ClockView = ClockView.new()
	for i: int in 12:
		task.run_slice(clocks)
	var root: Node = _rig.viewport.get_node_or_null(NodePath(String(WarmUpTask.ROOT_NAME)))
	var refs: Array[WeakRef] = [weakref(root)]
	for child: Node in root.get_children():
		refs.append(weakref(child))
		refs.append(weakref((child as MeshInstance3D).mesh))
	assert_ge(_bridge.light_pool().lit_count(), 1, "lights are lent part way through")
	# Act
	task.abandon()
	# Assert
	for ref: WeakRef in refs:
		assert_null(ref.get_ref(), "a node or mesh the task made is gone after abandon")
	assert_eq(_bridge.light_pool().lit_count(), 0, "the lend ended")
	task.begin()
	var again: Array[Dictionary] = _run_all(task)
	var batches: int = ceili(float(_drawn_total()) / BATCH)
	assert_eq(again.size(), batches * LIGHT_STEPS + 1, "the second run has every slice of a first")
	assert_eq((again[0]["shown"] as Array).size(), BATCH, "it starts with the first batch")
	assert_eq(again[0]["lit"], 0, "with no lights")
	assert_eq(again[again.size() - 1]["status"], LoadingTask.Status.DONE, "and ends DONE")


func test_an_empty_list_still_draws_every_listed_shader_and_ends_done() -> void:
	# Arrange
	_source.listed.clear()
	var task: LoadingTask = _bridge.warm_up_task()
	task.begin()
	# Act
	var slices: Array[Dictionary] = _run_all(task)
	# Assert (story 038: the shader list is drawn whatever the source lists)
	var batches: int = ceili(float(WarmUpSource.SHADERS.size()) / BATCH)
	assert_eq(slices.size(), batches * LIGHT_STEPS + 1, "a slice a light step of each batch of stand-ins, and one more")
	assert_eq(slices[slices.size() - 1]["status"], LoadingTask.Status.DONE, "and ends DONE")


func test_done_lets_go_of_every_material_and_a_second_begin_takes_the_list_again() -> void:
	# Arrange (world-structure story 013b: Game flow keeps the launch tasks for "Try again", so a list
	# kept past DONE lived to quit and read the globals the bridge removes there)
	var task: WarmUpTask = _bridge.warm_up_task() as WarmUpTask
	task.begin()
	var taken: int = task.materials_held()
	# Act
	var slices: Array[Dictionary] = _run_all(task)
	slices.clear()
	# Assert
	assert_eq(taken, _drawn_total(), "begin took the handed list and a stand-in for each left-out shader")
	assert_eq(task.materials_held(), 0, "DONE let go of every material")
	assert_eq(task.run_slice(ClockView.new()), LoadingTask.Status.DONE, "a slice after DONE is DONE")
	task.begin()
	assert_eq(task.materials_held(), _drawn_total(), "a second begin takes the list again")
	task.abandon()
	assert_eq(task.materials_held(), 0, "abandon lets go of it too")

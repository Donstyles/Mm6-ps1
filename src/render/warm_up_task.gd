## The render bridge's `LoadingTask`, last in every loading list (period-rendering story 025; ADR-0002
## Key Interfaces, the warm-up; ADR-0008 Decision 4): no material may be drawn first in a play frame, so
## each slice makes the next batch of the listed materials visible in `WorldViewport`, under the place's
## sun (its shadow is on; each body casts it) and with 0 and then 1 to 8 dynamic lights reaching them,
## and returns. The engine compiles while drawing that frame. A batch is `warm_up_batch` materials
## (a bounded count, ADR-0013: counts block, times advise) and stays up for 9 slices, one a light
## count; the slice after the last of the last batch frees everything, lets go of the list and answers
## `DONE`.
## The lights are `LightPool`'s, lent (`lend`) and given back (`end_lend`) at `DONE` or `abandon`.
## Nothing here waits. Not thread-safe: main thread only. Made by `RenderBridge.warm_up_task()`.
##
## Example:
## [codeblock]
## var task: LoadingTask = bridge.warm_up_task()   # last in the loading list
## task.begin()
## while task.run_slice(clocks) != LoadingTask.Status.DONE:
##     pass   # the frame loop runs one a frame
## [/codeblock]
class_name WarmUpTask
extends LoadingTask

## The name of the node that holds the bodies, under `WorldViewport`.
const ROOT_NAME: StringName = &"WarmUp"
## The one task id (ADR-0008 Decision 4).
const TASK_ID: StringName = &"render_warm_up"

## A body's side in metres, and the gap between bodies in a row.
const _BODY_SIDE: float = 0.2
const _BODY_GAP: float = 0.25
## How far in front of the camera the bodies stand, and how far in front of them the lights.
const _AHEAD: float = 3.0
const _LIGHT_OFFSET: Vector3 = Vector3(0.0, 0.5, 1.0)
## The lights' reach asked of the pool, which holds it to `room_light_reach_max`.
const _LIGHT_REACH: float = 12.0
## 0 lights, then 1 to LightPool.LIGHTS_MADE.
const _LIGHT_STEPS: int = LightPool.LIGHTS_MADE + 1

var _source: WarmUpSource
var _viewport: SubViewport
var _pool: LightPool
var _batch: int
var _list: Array[Material] = []
var _slice: int = 0
var _finished: bool = false
var _root: Node3D = null


## `source` gives the list at `begin()`; `viewport` is WorldViewport; `pool` lends the lights; `batch` is
## `RenderKnobs.warm_up_batch` (below 1 is taken as 1).
func _init(source: WarmUpSource, viewport: SubViewport, pool: LightPool, batch: int) -> void:
	_source = source
	_viewport = viewport
	_pool = pool
	_batch = maxi(batch, 1)


## Takes the list again and starts from the first batch; frees anything a run before it left. After the
## source's materials comes one stand-in `ShaderMaterial` (the shader's own default values) for each
## shader on `WarmUpSource.SHADERS` that no listed material uses (story 038), so every shader a
## material can use in play, the cards' own-values forms among them, is drawn here and not first in play.
func begin() -> void:
	_free_made()
	_list.clear()
	var used: Dictionary = {}
	if _source != null:
		for material: Material in _source.materials():
			if material != null:
				_list.append(material)
				var shader_material: ShaderMaterial = material as ShaderMaterial
				if shader_material != null and shader_material.shader != null:
					used[shader_material.shader.resource_path] = true
	for path: String in WarmUpSource.SHADERS:
		if used.has(path):
			continue
		var stand_in: ShaderMaterial = ShaderMaterial.new()
		stand_in.shader = load(path) as Shader
		_list.append(stand_in)
	_slice = 0
	_finished = false


## One slice: batch number slice / 9 is made visible at its first light count (the one before it is
## freed), the lights are lent at the slice's count, and the slice returns `PROGRESSED`. The slice after
## the last batch's 8 lights frees all, ends the lend and answers `DONE`.
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	if _finished:
		return LoadingTask.Status.DONE
	var batches: int = ceili(float(_list.size()) / _batch)
	var batch_at: int = _slice / _LIGHT_STEPS
	if batch_at >= batches:
		_free_made()
		# Lets go of the materials too (world-structure story 013b): Game flow keeps this task for
		# "Try again", and a kept stand-in still reads the globals the bridge removes at quit.
		_list.clear()
		_finished = true
		return LoadingTask.Status.DONE
	var count: int = _slice % _LIGHT_STEPS
	if count == 0:
		_show_batch(batch_at)
	if _pool != null and _root != null:
		_pool.lend(count, _root.position + _LIGHT_OFFSET, _LIGHT_REACH)
	_slice += 1
	return LoadingTask.Status.PROGRESSED


## Frees every node, mesh and light lend it made. Safe to call twice.
func abandon() -> void:
	_free_made()
	_list.clear()
	_finished = true


## How many materials the task holds: the list taken at `begin()` (the source's and the stand-ins),
## until `DONE` or `abandon()`, which let go of every one (world-structure story 013b: Game flow keeps
## the launch tasks for "Try again", so a list kept past `DONE` lives to quit, and the bridge's
## teardown then removes the globals those materials read). 0 before `begin()`.
##
## Example:
## [codeblock]
## task.begin()
## while task.run_slice(clocks) != LoadingTask.Status.DONE:
##     pass
## (task as WarmUpTask).materials_held()   # 0
## [/codeblock]
func materials_held() -> int:
	return _list.size()


## The task has no failure line: it cannot fail.
func failure_text_key() -> StringName:
	return &""


## `&"render_warm_up"`.
func task_id() -> StringName:
	return TASK_ID


## Frees what the last batch made and ends the lend.
func _free_made() -> void:
	if _root != null:
		if _root.get_parent() != null:
			_root.get_parent().remove_child(_root)
		# Children first, so each body and its mesh go at once.
		for child: Node in _root.get_children():
			child.free()
		_root.free()
		_root = null
	if _pool != null:
		_pool.end_lend()


## Frees the batch before and makes batch `batch_at` visible in a row in front of the camera.
func _show_batch(batch_at: int) -> void:
	_free_made_bodies()
	if _root == null:
		_root = Node3D.new()
		_root.name = ROOT_NAME
		_viewport.add_child(_root)
		var camera: Camera3D = _viewport.get_camera_3d()
		var ahead: Vector3 = Vector3(0.0, 0.0, -_AHEAD)
		if camera != null:
			_root.global_position = camera.global_position + camera.global_basis * ahead
		else:
			_root.position = ahead
	var first: int = batch_at * _batch
	var last: int = mini(first + _batch, _list.size())
	var row: int = last - first
	for i: int in row:
		var body: MeshInstance3D = MeshInstance3D.new()
		var mesh: QuadMesh = QuadMesh.new()
		mesh.size = Vector2(_BODY_SIDE, _BODY_SIDE)
		body.mesh = mesh
		body.material_override = _list[first + i]
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_root.add_child(body)
		body.position = Vector3((i - (row - 1) * 0.5) * _BODY_GAP, 0.0, 0.0)


func _free_made_bodies() -> void:
	if _root == null:
		return
	for child: Node in _root.get_children():
		_root.remove_child(child)
		child.free()

## One cell's files and main-thread steps (ADR-0008 Decision 4 step 2, Decision 5, Key Interfaces
## `CellJob`): the unit `LoadPlaceTask` slices, and the unit streaming would reuse (Decision 2).
## Steps, in this order:
## - `CHUNK`, once per chunk in `PlaceCell.chunks` order: take the shape, check it is a
##   `ConcavePolygonShape3D` (else `sys.loading.wrong_type`), make the static body, shape first,
##   in the scratch space (the Jolt build), entered in the ledger in the same call.
## - `MOVE_AND_PROBE`, when the cell has chunks: every chunk body to the world space in `chunks`
##   order (layer 1; a `body_only` chunk layer 3), each checked with `body_get_space`, then the
##   probe ray with every part body excluded: it must hit one of this cell's bodies within 0.01 m
##   of the expected point (else `sys.loading.cell_probe_failed`). The cell is then `QUERYABLE`.
## - `SCENE`: take the scene, check it is a `PackedScene`, instance it as `cell_<id>` under
##   `Place/Cells`. A cell with no collision is `QUERYABLE` here.
## - `NAV`, once per size class whose `nav_paths` entry is not empty: take the mesh, check it is a
##   `NavigationMesh`, make the region (async off, transform, mesh, the class map), enter it in the
##   ledger with the map's iteration id, `NavMaps.set_region`.
##
## A file that comes back null (failed) is `sys.loading.file_failed`. After a failure the job
## stays on the failed step; what it made is in the ledger, freed by `free_all`. The job sets no
## `LOADING` (`LoadPlaceTask.begin()` does) and marks no navigation ready (`LoadPlaceTask` at
## `DONE`). Every call on the main thread (ADR-0008 Guidelines: server calls).
##
## Usage:
## [codeblock]
## var job: CellJob = CellJob.new(cell, Transform3D.IDENTITY)
## for path: String in job.paths():
##     files.request(path)                                       # LoadPlaceTask.begin()
## while job.next_step() != CellJob.Step.DONE and job.next_step_ready(files):
##     if not job.run_step(files, ledger, space, scratch, maps, cells, part_bodies):
##         fail(job.fail_key())                                  # a Text key, ADR-0007
## [/codeblock]
class_name CellJob
extends RefCounted

## A job's steps, in the order they run (`PartJob` uses `CHUNK`, `MOVE_AND_PROBE`, `SCENE`).
enum Step { CHUNK, MOVE_AND_PROBE, SCENE, NAV, DONE }

## ADR-0010 Decision 1's layer bits: cell chunks (layer 1), parts (2), body-only chunks (3).
const LAYER_CHUNK: int = 1
const LAYER_PART: int = 2
const LAYER_BODY_ONLY: int = 4
## The probe ray meets every layer a place body is on; part bodies are excluded by RID.
const PROBE_MASK: int = LAYER_CHUNK | LAYER_PART | LAYER_BODY_ONLY
## How far from the expected point the probe's hit may be, in metres (ADR-0008 Decision 4).
const PROBE_TOLERANCE: float = 0.01
## Failure keys, Text's `sys` group (ADR-0007).
const KEY_WRONG_TYPE: StringName = &"sys.loading.wrong_type"
const KEY_PROBE_FAILED: StringName = &"sys.loading.cell_probe_failed"
const KEY_FILE_FAILED: StringName = &"sys.loading.file_failed"
## The `Place` node's child holding cell scenes, and the one holding part pictures.
const CELLS_NODE: NodePath = ^"Cells"
const PARTS_NODE: NodePath = ^"Parts"

var _cell: PlaceCell
var _origin: Transform3D
var _square: Rect2
var _paths: PackedStringArray = PackedStringArray()
# The size classes with a mesh in this cell, in class order.
var _nav_classes: PackedInt32Array = PackedInt32Array()
var _chunks_done: int = 0
var _moved: bool = false
var _scene_done: bool = false
var _navs_done: int = 0
var _bodies: Array[RID] = []
# Files taken so far: the takes follow `paths()` order, so the rest are `paths()` from here.
var _taken: int = 0
var _fail_key: StringName = &""
var _progress: Array[float] = [0.0]
var _ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()


## A job for `cell`, built at `origin` (the place's; identity today: cells are baked in place).
func _init(cell: PlaceCell, origin: Transform3D) -> void:
	_cell = cell
	_origin = origin
	_square = Rect2(cell.square.position + Vector2(origin.origin.x, origin.origin.z), cell.square.size)
	for chunk: CellChunk in cell.chunks:
		_paths.append(chunk.path)
	_paths.append(cell.scene_path)
	for size_class: int in cell.nav_paths.size():
		if cell.nav_paths[size_class] != "":
			_nav_classes.append(size_class)
			_paths.append(cell.nav_paths[size_class])


## The cell's id.
func cell_id() -> String:
	return _cell.cell_id


## The cell's file paths, chunks first, then the scene, then each class's mesh (a new array).
func paths() -> PackedStringArray:
	return _paths.duplicate()


## The paths of `paths()` this job has not taken yet, in order (a new array): what an abandoned
## load must still take or leave to the stray list (ADR-0008 Decision 7).
func untaken_paths() -> PackedStringArray:
	return _paths.slice(_taken)


## True once the cell is `QUERYABLE`: its bodies moved and probed, or, with no chunks, its scene in.
## An abandoned load keeps such a cell (finished work) and frees any other (ADR-0008 Decision 4).
func is_queryable() -> bool:
	return _moved or (_cell.chunks.is_empty() and _scene_done)


## The cell's square in plan, at the job's origin (what `CellStates.set_state` takes).
func square() -> Rect2:
	return _square


## How many steps the job runs in all, from start to `DONE`.
func step_count() -> int:
	return _cell.chunks.size() + (0 if _cell.chunks.is_empty() else 1) + 1 + _nav_classes.size()


## The next step, or `DONE`.
func next_step() -> CellJob.Step:
	if _chunks_done < _cell.chunks.size():
		return Step.CHUNK
	if not _cell.chunks.is_empty() and not _moved:
		return Step.MOVE_AND_PROBE
	if not _scene_done:
		return Step.SCENE
	if _navs_done < _nav_classes.size():
		return Step.NAV
	return Step.DONE


## The file the next step takes; `""` for `MOVE_AND_PROBE` and `DONE`.
func next_step_path() -> String:
	match next_step():
		Step.CHUNK:
			return _cell.chunks[_chunks_done].path
		Step.SCENE:
			return _cell.scene_path
		Step.NAV:
			return _cell.nav_paths[_nav_classes[_navs_done]]
	return ""


## True when the next step's file has left `IN_FLIGHT` (loaded or failed), or it takes none.
func next_step_ready(files: PlaceFiles) -> bool:
	var path: String = next_step_path()
	if path == "":
		return true
	return files.status(path, _progress) != PlaceFiles.Status.IN_FLIGHT


## Runs the next step; false with `fail_key()` set on a failure, true at once when `DONE`.
## `space` is the world space, `scratch` the never-active build space, `part_bodies` every part
## body made so far (excluded from the probe).
func run_step(files: PlaceFiles, ledger: LoadedPlace, space: RID, scratch: RID,
		maps: NavMaps, cells: CellStates, part_bodies: Array[RID]) -> bool:
	match next_step():
		Step.CHUNK:
			return _run_chunk(files, ledger, scratch)
		Step.MOVE_AND_PROBE:
			return _run_move_and_probe(space, cells, part_bodies)
		Step.SCENE:
			return _run_scene(files, ledger, cells)
		Step.NAV:
			return _run_nav(files, ledger, maps)
	return true


## The first failure's key (Text's `sys` group); `&""` when none.
func fail_key() -> StringName:
	return _fail_key


## Makes a static body of `shape` at `xform` on `layer` bits, asking nothing (mask 0), in `space`:
## shape first, then transform, then space (ADR-0008 Decision 6). Shared with `PartJob`.
static func make_static_body(shape: RID, xform: Transform3D, layer: int, space: RID) -> RID:
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, xform)
	PhysicsServer3D.body_set_collision_layer(body, layer)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, space)
	return body


## Adds `node` under `ledger`'s `Place` node's child `child`; with no `Place` node (or no such
## child) it stays out of the tree, entered in the ledger, which frees it alone.
static func add_under(ledger: LoadedPlace, child: NodePath, node: Node3D) -> void:
	if ledger.place_node == null:
		return
	var parent: Node = ledger.place_node.get_node_or_null(child)
	if parent != null:
		parent.add_child(node)


# Moves `body` into `space`. A seam: a test's subclass leaves a body out to see the check fail.
func _move_body(body: RID, space: RID) -> void:
	PhysicsServer3D.body_set_space(body, space)


func _run_chunk(files: PlaceFiles, ledger: LoadedPlace, scratch: RID) -> bool:
	var chunk: CellChunk = _cell.chunks[_chunks_done]
	var res: Resource = files.take(chunk.path)
	_taken += 1
	if res == null:
		return _fail(KEY_FILE_FAILED)
	var shape: ConcavePolygonShape3D = res as ConcavePolygonShape3D
	if shape == null:
		return _fail(KEY_WRONG_TYPE)
	var layer: int = LAYER_BODY_ONLY if chunk.body_only else LAYER_CHUNK
	var body: RID = make_static_body(shape.get_rid(), _origin, layer, scratch)
	ledger.add_body(_cell.cell_id, body, shape, chunk)
	_bodies.append(body)
	_chunks_done += 1
	return true


func _run_move_and_probe(space: RID, cells: CellStates, part_bodies: Array[RID]) -> bool:
	for body: RID in _bodies:
		_move_body(body, space)
	for body: RID in _bodies:
		if PhysicsServer3D.body_get_space(body) != space:
			return _fail(KEY_PROBE_FAILED)
	var probe: CellProbe = _cell.probe
	if probe == null:
		return _fail(KEY_PROBE_FAILED)
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	if state == null:
		return _fail(KEY_PROBE_FAILED)
	_ray.from = _origin * probe.from
	_ray.to = _origin * (probe.from + probe.direction * probe.length)
	_ray.collision_mask = PROBE_MASK
	_ray.exclude = part_bodies
	_ray.hit_back_faces = true
	_ray.hit_from_inside = false
	var hit: Dictionary = state.intersect_ray(_ray)
	if hit.is_empty() or not _bodies.has(hit.get("rid", RID())):
		return _fail(KEY_PROBE_FAILED)
	var at: Vector3 = hit.get("position", Vector3.INF)
	if at.distance_to(_origin * probe.expected_hit) > PROBE_TOLERANCE:
		return _fail(KEY_PROBE_FAILED)
	_moved = true
	cells.set_state(_cell.cell_id, _square, WorldQuery.CellState.QUERYABLE)
	return true


func _run_scene(files: PlaceFiles, ledger: LoadedPlace, cells: CellStates) -> bool:
	var res: Resource = files.take(_cell.scene_path)
	_taken += 1
	if res == null:
		return _fail(KEY_FILE_FAILED)
	var packed: PackedScene = res as PackedScene
	if packed == null:
		return _fail(KEY_WRONG_TYPE)
	var scene: Node3D = packed.instantiate() as Node3D
	if scene == null:
		return _fail(KEY_WRONG_TYPE)
	scene.name = "cell_" + _cell.cell_id
	scene.transform = _origin
	add_under(ledger, CELLS_NODE, scene)
	ledger.add_scene(_cell.cell_id, scene)
	_scene_done = true
	if _cell.chunks.is_empty():
		cells.set_state(_cell.cell_id, _square, WorldQuery.CellState.QUERYABLE)
	return true


func _run_nav(files: PlaceFiles, ledger: LoadedPlace, maps: NavMaps) -> bool:
	var size_class: int = _nav_classes[_navs_done]
	var res: Resource = files.take(_cell.nav_paths[size_class])
	_taken += 1
	if res == null:
		return _fail(KEY_FILE_FAILED)
	var mesh: NavigationMesh = res as NavigationMesh
	if mesh == null:
		return _fail(KEY_WRONG_TYPE)
	var map: RID = maps.map_of(size_class)
	var region: RID = NavigationServer3D.region_create()
	ledger.add_region(_cell.cell_id, size_class, region, NavigationServer3D.map_get_iteration_id(map))
	NavigationServer3D.region_set_use_async_iterations(region, false)
	NavigationServer3D.region_set_transform(region, _origin)
	NavigationServer3D.region_set_navigation_mesh(region, mesh)
	NavigationServer3D.region_set_map(region, map)
	maps.set_region(_cell.cell_id, size_class, region)
	_navs_done += 1
	return true


func _fail(key: StringName) -> bool:
	if _fail_key == &"":
		_fail_key = key
	return false

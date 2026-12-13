## World structure story 006: a `CellJob` builds one cell in Decision 4's order (each chunk's body
## in a scratch space, every body moved to the world space and proved by the probe, the scene
## instanced, one region per size class with a mesh), and a `PartJob` builds one part (ADR-0008
## Decisions 3 to 6, Key Interfaces `CellJob`, `PartJob`; ADR-0010 Decision 1's layers).
##
## The place is the in-memory test place (`TestPlaceMaker`) through `MemoryPlaceFiles`; the world
## space is a scratch `World3D`'s, the scratch space one `space_create()` freed in `after_each`
## (story 007's `LoadPlaceTask` owns it in the game). Everything a job makes is in the ledger and
## freed by `LoadedPlace.free_all` before the scratch space; a body or region left at exit prints
## "RID allocations ... were leaked at exit", which `tests/run.sh` fails on.
extends "res://tests/support/test_case.gd"

## Physics ticks after which queued navigation commands are applied (story 002's probe).
const APPLY_TICKS: int = 2
## Off the floor by more than the 0.01 m the probe allows, and by less.
const PROBE_OFF: float = 0.02
const PROBE_NEAR: float = 0.009

var _world: World3D
var _place: TestPlace
var _files: MemoryPlaceFiles
var _maps: NavMaps
var _cells: CellStates
var _ledger: LoadedPlace
var _parts: RecordingPartRegistrar
var _scratch: RID
var _node: Node3D
var _part_bodies: Array[RID] = []


## A job whose move leaves one chunk body out of the world space (criterion 3's third case).
class _StrayJob extends CellJob:
	func _move_body(body: RID, _space: RID) -> void:
		PhysicsServer3D.body_set_space(body, RID())


func before_each() -> void:
	_world = World3D.new()
	_place = TestPlaceMaker.make()
	_files = _place.files()
	_maps = NavMaps.new(_place.nav_classes, _place.nav_cell_size, _place.nav_cell_height)
	_cells = CellStates.new(_place.cell_size, _maps.class_count())
	_ledger = LoadedPlace.new()
	_parts = RecordingPartRegistrar.new()
	_scratch = PhysicsServer3D.space_create()
	_node = Node3D.new()
	_node.name = "Place"
	for child_name: String in ["Cells", "Parts"]:
		var child: Node3D = Node3D.new()
		child.name = child_name
		_node.add_child(child)
	scene_root.add_child(_node)
	_ledger.hold(_place.place_name, _place.manifest, _node)


func after_each() -> void:
	_ledger.free_all(_cells, _parts)
	_maps.clear_regions()
	PhysicsServer3D.free_rid(_scratch)
	_maps.teardown()
	_world = null


func _cell_job(cell_id: String) -> CellJob:
	var job: CellJob = CellJob.new(_place.cell(cell_id), Transform3D.IDENTITY)
	for path: String in job.paths():
		_files.request(path)
	_cells.set_state(cell_id, _place.cell(cell_id).square, WorldQuery.CellState.LOADING)
	return job


func _part_job() -> PartJob:
	var job: PartJob = PartJob.new(_place.manifest.parts[0])
	for path: String in job.paths():
		_files.request(path)
	return job


func _step(job: CellJob) -> bool:
	return job.run_step(_files, _ledger, _world.space, _scratch, _maps, _cells, _part_bodies)


# Runs `job` to DONE or its first failure; answers whether it reached DONE.
func _run(job: CellJob) -> bool:
	while job.next_step() != CellJob.Step.DONE:
		if not _step(job):
			return false
	return true


func _run_part(job: PartJob) -> bool:
	while job.next_step() != CellJob.Step.DONE:
		if not job.run_step(_files, _ledger, _world.space, _scratch, _parts, _part_bodies):
			return false
	return true


func _state(cell_id: String) -> WorldQuery.CellState:
	var square: Rect2 = _place.cell(cell_id).square
	return _cells.state_at(Vector3(square.get_center().x, 0.0, square.get_center().y))


# Criterion 1 ---------------------------------------------------------------------------------

func test_cell_0_0_runs_its_steps_in_order_each_on_the_next_file() -> void:
	# Arrange
	var cell: PlaceCell = _place.cell("0_0")
	var job: CellJob = _cell_job("0_0")
	var steps: Array[CellJob.Step] = []
	var taken: PackedStringArray = PackedStringArray()
	var states: Array[WorldQuery.CellState] = []
	# Act
	while job.next_step() != CellJob.Step.DONE:
		assert_true(job.next_step_ready(_files), "step %d ready" % steps.size())
		steps.append(job.next_step())
		if job.next_step_path() != "":
			taken.append(job.next_step_path())
		assert_true(_step(job), "step %d ran: %s" % [steps.size(), job.fail_key()])
		states.append(_state("0_0"))
	# Assert
	assert_eq(job.paths(), PackedStringArray([cell.chunks[0].path, cell.chunks[1].path, cell.scene_path,
			cell.nav_paths[0], cell.nav_paths[1]]), "paths, chunks first")
	assert_eq(steps, [CellJob.Step.CHUNK, CellJob.Step.CHUNK, CellJob.Step.MOVE_AND_PROBE,
			CellJob.Step.SCENE, CellJob.Step.NAV, CellJob.Step.NAV] as Array[CellJob.Step], "the steps")
	assert_eq(taken, job.paths(), "each file the next in paths()")
	var loading: WorldQuery.CellState = WorldQuery.CellState.LOADING
	var queryable: WorldQuery.CellState = WorldQuery.CellState.QUERYABLE
	assert_eq(states, [loading, loading, queryable, queryable, queryable, queryable] as Array[WorldQuery.CellState],
			"QUERYABLE from MOVE_AND_PROBE, not before")
	assert_eq(_files.open_count(), 0, "every request taken once")
	assert_eq(job.fail_key(), &"", "no failure")


func test_cell_1_0_has_one_nav_step_for_its_one_class_with_a_mesh() -> void:
	# Arrange
	var job: CellJob = _cell_job("1_0")
	var steps: Array[CellJob.Step] = []
	# Act
	while job.next_step() != CellJob.Step.DONE:
		steps.append(job.next_step())
		_step(job)
	# Assert
	assert_eq(steps, [CellJob.Step.CHUNK, CellJob.Step.CHUNK, CellJob.Step.MOVE_AND_PROBE,
			CellJob.Step.SCENE, CellJob.Step.NAV] as Array[CellJob.Step])
	assert_eq(job.paths().size(), 4, "two chunks, the scene, one mesh")
	assert_eq(_maps.region_of("1_0", 1), RID(), "no region for the class with no mesh")
	assert_eq(_state("1_0"), WorldQuery.CellState.QUERYABLE)


func test_a_cell_with_no_collision_is_queryable_once_its_scene_is_in() -> void:
	# Arrange
	var cell: PlaceCell = _place.cell("0_0")
	cell.chunks = [] as Array[CellChunk]
	cell.probe = null
	var job: CellJob = _cell_job("0_0")
	# Act
	var first: CellJob.Step = job.next_step()
	var ran: bool = _step(job)
	# Assert
	assert_eq(first, CellJob.Step.SCENE, "no chunk, no move")
	assert_true(ran)
	assert_eq(_state("0_0"), WorldQuery.CellState.QUERYABLE, "queryable with its scene in")


# Criterion 2 ---------------------------------------------------------------------------------

func test_a_built_cell_has_its_bodies_scene_and_regions_in_place() -> void:
	# Arrange
	var cell_0: PlaceCell = _place.cell("0_0")
	var cell_1: PlaceCell = _place.cell("1_0")
	var ids_at_add: Array[int] = []
	var job_0: CellJob = _cell_job("0_0")
	# Act
	while job_0.next_step() != CellJob.Step.DONE:
		if job_0.next_step() == CellJob.Step.NAV:
			ids_at_add.append(NavigationServer3D.map_get_iteration_id(_maps.map_of(ids_at_add.size())))
		_step(job_0)
	var built_1: bool = _run(_cell_job("1_0"))
	await physics_frames(APPLY_TICKS)
	# Assert: bodies
	assert_true(built_1, "1_0 built")
	var bodies: Array[RID] = _ledger.bodies_of("0_0")
	assert_eq(bodies.size(), 2)
	for n: int in bodies.size():
		assert_eq(PhysicsServer3D.body_get_space(bodies[n]), _world.space, "0_0 body %d in the world" % n)
		assert_eq(PhysicsServer3D.body_get_collision_layer(bodies[n]), CellJob.LAYER_CHUNK, "layer 1")
		assert_eq(PhysicsServer3D.body_get_collision_mask(bodies[n]), 0, "a static body asks nothing")
		assert_eq(_ledger.chunk_of(bodies[n]), cell_0.chunks[n], "entered with its chunk, in order")
		assert_eq(PhysicsServer3D.body_get_shape(bodies[n], 0),
				(_place.resources[cell_0.chunks[n].path] as Shape3D).get_rid(), "its shape")
	var wall: RID = _ledger.bodies_of("1_0")[1]
	assert_eq(PhysicsServer3D.body_get_collision_layer(wall), CellJob.LAYER_BODY_ONLY, "body_only: layer 3")
	assert_eq(_ledger.chunk_of(wall), cell_1.chunks[1])
	assert_eq(_ledger.ground_view().ground_kind(bodies[0], 0), TestPlaceMaker.STONE, "kinds through the ledger")
	# Assert: scene
	var scene: Node = _node.get_node_or_null(^"Cells/cell_0_0")
	assert_not_null(scene, "Place/Cells/cell_0_0")
	assert_true(scene == _ledger.scene_of("0_0"), "the scene entered")
	# Assert: regions
	for size_class: int in _maps.class_count():
		var region: RID = _ledger.region_of("0_0", size_class)
		var map: RID = _maps.map_of(size_class)
		assert_true(region.is_valid(), "class %d region" % size_class)
		assert_eq(_maps.region_of("0_0", size_class), region, "class %d set in NavMaps" % size_class)
		assert_true(NavigationServer3D.map_get_regions(map).has(region), "class %d on its map" % size_class)
		assert_false(NavigationServer3D.region_get_use_async_iterations(region), "class %d async off" % size_class)
		assert_eq(_ledger.iteration_id_of("0_0", size_class), ids_at_add[size_class],
				"class %d iteration id recorded" % size_class)
	assert_eq(_ledger.rid_count(), 4 + 3, "four chunk bodies and three regions in the ledger")


# Criterion 3 ---------------------------------------------------------------------------------

func test_a_texture_where_a_shape_is_expected_fails_wrong_type() -> void:
	# Arrange
	_files.add_resource(_place.cell("0_0").chunks[0].path, PlaceholderTexture2D.new())
	var job: CellJob = _cell_job("0_0")
	# Act
	var ran: bool = _step(job)
	# Assert
	assert_false(ran)
	assert_eq(job.fail_key(), CellJob.KEY_WRONG_TYPE)
	assert_eq(_ledger.rid_count(), 0, "nothing made")


func test_a_scene_and_a_mesh_of_the_wrong_class_fail_wrong_type() -> void:
	# Arrange
	var cell: PlaceCell = _place.cell("0_0")
	_files.add_resource(cell.scene_path, PlaceholderTexture2D.new())
	_files.add_resource(cell.nav_paths[1], PlaceholderTexture2D.new())
	var scene_job: CellJob = _cell_job("0_0")
	# Act
	var built: bool = _run(scene_job)
	# Assert
	assert_false(built)
	assert_eq(scene_job.fail_key(), CellJob.KEY_WRONG_TYPE, "the scene")
	assert_eq(scene_job.next_step(), CellJob.Step.SCENE, "stopped at the scene")
	_ledger.free_all(_cells, _parts)
	_files = _place.files()
	_files.add_resource(cell.nav_paths[1], PlaceholderTexture2D.new())
	var nav_job: CellJob = _cell_job("0_0")
	assert_false(_run(nav_job))
	assert_eq(nav_job.fail_key(), CellJob.KEY_WRONG_TYPE, "the second mesh")
	assert_eq(_ledger.region_of("0_0", 1), RID(), "no region made for it")
	assert_true(_ledger.region_of("0_0", 0).is_valid(), "the first class's region stands")


func test_a_missing_file_fails_file_failed() -> void:
	# Arrange
	var job: CellJob = CellJob.new(_place.cell("0_0"), Transform3D.IDENTITY)
	var missing: MemoryPlaceFiles = MemoryPlaceFiles.new()
	for path: String in job.paths():
		missing.request(path)
	# Act
	var ran: bool = job.run_step(missing, _ledger, _world.space, _scratch, _maps, _cells, _part_bodies)
	# Assert
	assert_false(ran)
	assert_eq(job.fail_key(), CellJob.KEY_FILE_FAILED)


func test_a_probe_off_its_triangle_by_two_centimetres_fails_and_by_less_than_one_passes() -> void:
	# Arrange
	_place.cell("0_0").probe.expected_hit.y += PROBE_OFF
	_place.cell("1_0").probe.expected_hit.y += PROBE_NEAR
	var off: CellJob = _cell_job("0_0")
	var near: CellJob = _cell_job("1_0")
	# Act
	var off_built: bool = _run(off)
	var near_built: bool = _run(near)
	# Assert
	assert_false(off_built)
	assert_eq(off.fail_key(), CellJob.KEY_PROBE_FAILED)
	assert_eq(off.next_step(), CellJob.Step.MOVE_AND_PROBE, "stopped at the probe")
	assert_eq(_state("0_0"), WorldQuery.CellState.LOADING, "never queryable")
	assert_true(near_built, "within 0.01 m: %s" % near.fail_key())


func test_a_chunk_body_out_of_the_world_space_fails_the_probe() -> void:
	# Arrange
	var job: CellJob = _StrayJob.new(_place.cell("0_0"), Transform3D.IDENTITY)
	for path: String in job.paths():
		_files.request(path)
	# Act
	var built: bool = _run(job)
	# Assert
	assert_false(built)
	assert_eq(job.fail_key(), CellJob.KEY_PROBE_FAILED)
	for path: String in job.paths():
		_files.take(path)


func test_a_probe_ray_crossing_the_part_passes_with_every_part_body_excluded() -> void:
	# Arrange
	assert_true(_run_part(_part_job()), "the part built first, right under 0_0's probe")
	var job: CellJob = _cell_job("0_0")
	# Act
	var built: bool = _run(job)
	# Assert
	assert_eq(_part_bodies.size(), 1, "the part's body is excluded")
	assert_true(built, "passes: %s" % job.fail_key())
	assert_eq(_state("0_0"), WorldQuery.CellState.QUERYABLE)


func test_the_part_in_the_way_fails_the_probe_when_not_excluded() -> void:
	# Arrange: proves the fixture: the part really is in the probe's way
	assert_true(_run_part(_part_job()))
	_part_bodies.clear()
	var job: CellJob = _cell_job("0_0")
	# Act
	var built: bool = _run(job)
	# Assert
	assert_false(built)
	assert_eq(job.fail_key(), CellJob.KEY_PROBE_FAILED)


# Criterion 4 ---------------------------------------------------------------------------------

func test_a_part_job_builds_the_part_on_layer_two_at_rest_registered_and_pictured() -> void:
	# Arrange
	var part: PlacePart = _place.manifest.parts[0]
	var job: PartJob = _part_job()
	var steps: Array[CellJob.Step] = []
	# Act
	while job.next_step() != CellJob.Step.DONE:
		steps.append(job.next_step())
		assert_true(job.run_step(_files, _ledger, _world.space, _scratch, _parts, _part_bodies),
				"step ran: %s" % job.fail_key())
	# Assert
	var body: RID = _ledger.part_body(part.id)
	assert_eq(steps, [CellJob.Step.CHUNK, CellJob.Step.MOVE_AND_PROBE, CellJob.Step.SCENE] as Array[CellJob.Step])
	assert_eq(job.paths(), PackedStringArray([part.shape_path, part.scene_path]))
	assert_true(body.is_valid(), "the ledger holds the body")
	assert_eq(_part_bodies, [body] as Array[RID], "entered for the probes to exclude")
	assert_eq(PhysicsServer3D.body_get_space(body), _world.space, "in the world")
	assert_eq(PhysicsServer3D.body_get_collision_layer(body), CellJob.LAYER_PART, "layer 2")
	assert_eq(PhysicsServer3D.body_get_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM), part.rest_transform,
			"at rest")
	assert_eq(PhysicsServer3D.body_get_shape(body, 0), (_place.resources[part.shape_path] as Shape3D).get_rid())
	assert_eq(_parts.calls, ["add_part %s" % part.id] as Array[String], "through PartRegistrar.add_part")
	assert_eq(typeof(_parts.bodies.keys()[0]), TYPE_STRING_NAME, "its id as a StringName")
	assert_eq(_parts.bodies.get(part.id, RID()), body)
	assert_eq(_parts.xforms.get(part.id, Transform3D()), part.rest_transform)
	var picture: Node3D = _ledger.part_picture(part.id)
	assert_not_null(picture, "the ledger holds the picture")
	assert_true(picture != null and picture.get_parent() == _node.get_node(^"Parts"), "under Place/Parts")
	assert_true(picture != null and picture.transform == part.rest_transform, "the picture at rest")
	assert_eq(_ledger.ground_view().ground_kind(body, 0), TestPlaceMaker.WOOD, "with the part's kind table")
	assert_eq(_files.open_count(), 0)

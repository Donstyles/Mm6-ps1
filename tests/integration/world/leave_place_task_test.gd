## World structure story 008: `LeavePlaceTask` frees an unplayed place silently in its first slice,
## and for a played place announces `place_change_began` in slice 1, then in one call of slice 2
## `area_left`, the free of every RID and `cell_unloaded` per cell (ADR-0008 Decisions 4, 6, 8 and
## 9; Guideline 10; Validations 3 and 7). Driven through the place harness with the in-memory test
## place and the real `GameFlow`; the played flag comes from Game flow's `level_changed`.
extends "res://tests/support/test_case.gd"

const PLACE: StringName = &"test_place"
const TO: StringName = &"b"
## Frames a Loading may take before the test gives up (a hang guard only).
const FRAME_LIMIT: int = 240
const RAY_TOP: float = 10.0
const RAY_BOTTOM: float = -10.0

var _harness: PlaceHarness
# No helper coroutine returning another's await, and no inner class extending `LoadingTask`: each
# leaked 27 scripts at exit when this suite ran in one process with cell_states_world_query_test
# (4.7.2, measured; a helper coroutine leaks with the committed code too).
## Every leave signal heard: "<frame> <signal> <args>".
var _heard: Array[String] = []
## What `area_left`'s deferred answer read, one entry a cell: "<cell> <state> <hit>".
var _answered: Array[String] = []


func before_each() -> void:
	frame_limit = 1200


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null


func _build() -> PlaceHarness:
	_heard.clear()
	_answered.clear()
	_harness = PlaceHarness.new(scene_root, TestPlaceMaker.make())
	var world: WorldStructure = _harness.world()
	world.place_change_began.connect(_on_change_began)
	world.area_left.connect(_on_area_left_heard)
	world.cell_unloaded.connect(_on_cell_unloaded)
	return _harness


func _on_change_began(from_place: StringName, to_place: StringName) -> void:
	_heard.append("%d place_change_began %s %s" % [_harness.frames, from_place, to_place])


func _on_area_left_heard(place_name: StringName) -> void:
	_heard.append("%d area_left %s" % [_harness.frames, place_name])


func _on_cell_unloaded(place_name: StringName, cell_id: String) -> void:
	_heard.append("%d cell_unloaded %s %s" % [_harness.frames, place_name, cell_id])


# A ray straight down at `at` in plan through the harness's world space, every layer.
func _ray_hits(at: Vector3) -> bool:
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			Vector3(at.x, RAY_TOP, at.z), Vector3(at.x, RAY_BOTTOM, at.z), CellJob.PROBE_MASK)
	return not PhysicsServer3D.space_get_direct_state(_harness.world_3d.space).intersect_ray(params).is_empty()


# One line a cell: "<cell> <state> <hit>", read at each cell's probe point.
func _read_cells() -> Array[String]:
	var lines: Array[String] = []
	for cell: PlaceCell in _harness.place.manifest.cells:
		var probe: Vector3 = cell.probe.expected_hit
		lines.append("%s %d %s" % [cell.cell_id, _harness.cells().state_at(probe), _ray_hits(probe)])
	return lines


# Every cell NOT_LOADED and missed by its ray.
func _all_gone() -> Array[String]:
	var lines: Array[String] = []
	for cell: PlaceCell in _harness.place.manifest.cells:
		lines.append("%s %d %s" % [cell.cell_id, WorldQuery.CellState.NOT_LOADED, false])
	return lines


# A D listener of `area_left` (ADR-0006): the handler only defers; the answer runs at the drain.
func _on_area_left(_place_name: StringName) -> void:
	_harness.deferrer.defer(_answer_area_left)


func _answer_area_left() -> void:
	_answered.append_array(_read_cells())


# Criterion 1 ---------------------------------------------------------------------------------

func test_no_place_held_is_done_in_slice_one_with_no_signal() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	var task: LeavePlaceTask = harness.world().leave_place_task(TO) as LeavePlaceTask
	# Act
	task.begin()
	var status: LoadingTask.Status = task.run_slice(harness.view)
	# Assert
	assert_eq(task.task_id(), &"leave_place", "task id")
	assert_eq(status, LoadingTask.Status.DONE, "DONE in slice 1")
	assert_eq(_heard, [] as Array[String], "no signal")
	assert_eq(harness.world().held_place_name(), &"", "nothing held")


func test_an_unplayed_place_is_freed_silently_in_slice_one() -> void:
	# Arrange: the load runs a slice a frame with Game flow never started, so no level is Running
	var harness: PlaceHarness = _build()
	var load: LoadPlaceTask = harness.load_task_for(PLACE)
	load.begin()
	var loaded: LoadingTask.Status = load.run_slice(harness.view)
	for i: int in FRAME_LIMIT:
		if loaded == LoadingTask.Status.DONE:
			break
		await harness.step(1)
		loaded = load.run_slice(harness.view)
	assert_eq(loaded, LoadingTask.Status.DONE, "loaded")
	assert_false(harness.ledger.played, "never Running, never played")
	var task: LeavePlaceTask = harness.world().leave_place_task(TO) as LeavePlaceTask
	# Act
	task.begin()
	var status: LoadingTask.Status = task.run_slice(harness.view)
	# Assert
	assert_eq(status, LoadingTask.Status.DONE, "DONE in slice 1")
	assert_eq(_heard, [] as Array[String], "no signal heard")
	assert_eq(_read_cells(), _all_gone(), "every cell NOT_LOADED, no ray answers")
	assert_eq(harness.world().held_place_name(), &"", "nothing held")
	assert_eq(harness.world().live_rid_count(), 0, "every RID freed")


# Criterion 2 ---------------------------------------------------------------------------------

func test_a_played_place_announces_change_began_then_area_left_and_cell_unloaded_in_one_call() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", FRAME_LIMIT), "loaded into Exploring")
	assert_true(harness.ledger.played, "Running with the place held marks it played")
	var task: LeavePlaceTask = harness.world().leave_place_task(TO) as LeavePlaceTask
	# Act: each slice is one call; what is heard inside it is that call's
	task.begin()
	var first: LoadingTask.Status = task.run_slice(harness.view)
	var heard_first: Array[String] = _heard.duplicate()
	_heard.clear()
	var second: LoadingTask.Status = task.run_slice(harness.view)
	# Assert
	var frame: int = harness.frames
	assert_eq(first, LoadingTask.Status.PROGRESSED, "slice 1 PROGRESSED")
	assert_eq(heard_first, ["%d place_change_began %s %s" % [frame, PLACE, TO]] as Array[String],
			"slice 1 announces the change only")
	assert_eq(second, LoadingTask.Status.DONE, "slice 2 DONE")
	assert_eq(_heard, ["%d area_left %s" % [frame, PLACE], "%d cell_unloaded %s 0_0" % [frame, PLACE],
			"%d cell_unloaded %s 1_0" % [frame, PLACE]] as Array[String],
			"slice 2, in one call: area_left then cell_unloaded per cell")
	assert_eq(harness.world().held_place_name(), &"", "nothing held")


# Criterion 3 ---------------------------------------------------------------------------------

func test_area_left_answers_find_every_cell_not_loaded_and_every_ray_missing() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	harness.world().area_left.connect(_on_area_left)
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", FRAME_LIMIT), "loaded into Exploring")
	for line: String in _read_cells():
		assert_true(line.ends_with("true"), "before the leave the ray hits: %s" % line)
	var place_node: Variant = harness.ledger.place_node
	var leave: LoadingTask = harness.world().leave_place_task(TO)
	# Act
	harness.request_loading([leave] as Array[LoadingTask], [] as Array[LoadingTask], &"exploring")
	var reached: bool = await harness.step_until_top(&"exploring", FRAME_LIMIT)
	# Assert
	assert_true(reached, "Exploring follows")
	assert_eq(_answered, _all_gone(), "in the answer: every cell NOT_LOADED, every ray misses")
	assert_eq(_read_cells(), _all_gone(), "after the slice: the same")
	assert_eq(harness.world().live_rid_count(), 0, "every RID freed")
	for cell: PlaceCell in harness.place.manifest.cells:
		for size_class: int in harness.nav_maps.class_count():
			assert_eq(harness.nav_maps.region_of(cell.cell_id, size_class), RID(),
					"no region of %s for class %d" % [cell.cell_id, size_class])
	assert_eq(harness.registry.body_of_part(TestPlaceMaker.PART_ID), RID(), "the part removed from the registrar")
	assert_false(is_instance_valid(place_node), "Place freed")


func test_abandon_between_slices_leaves_the_place_held() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", FRAME_LIMIT), "loaded into Exploring")
	var task: LeavePlaceTask = harness.world().leave_place_task(TO) as LeavePlaceTask
	var rids: int = harness.world().live_rid_count()
	# Act
	task.begin()
	var status: LoadingTask.Status = task.run_slice(harness.view)
	task.abandon()
	# Assert
	assert_eq(status, LoadingTask.Status.PROGRESSED, "slice 1 of a played place")
	assert_eq(harness.world().held_place_name(), PLACE, "still held")
	assert_eq(harness.world().live_rid_count(), rids, "nothing freed")

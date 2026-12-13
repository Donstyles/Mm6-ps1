## World structure story 007: `WorldStructure` is the `PlaceRoot`, and its `LoadPlaceTask` builds a
## whole place a bounded slice a frame behind Loading, puts `Place` in the tree last, waits for every
## class map to sync, then announces `cell_loaded` per cell and `place_loaded` (ADR-0008 Decisions
## 1, 2, 4, 5 and 12; Validations 5 and 6). Driven through the place harness with the in-memory
## test place: `MemoryPlaceFiles`, the real `GameFlow`, one awaited physics tick a frame.
extends "res://tests/support/test_case.gd"

const PLACE: StringName = &"test_place"
## Frames a load may take before the test gives up.
const FRAME_LIMIT: int = 240
const RAY_TOP: float = 10.0
const RAY_BOTTOM: float = -10.0
## Three runs for criterion 1's determinism.
const RUNS: int = 3

var _harness: PlaceHarness
## Every signal heard: "<frame> <signal> <args>".
var _heard: Array[String] = []
## What held at `place_loaded`, read in its handler.
var _at_loaded: Dictionary = {}


func before_each() -> void:
	frame_limit = 1200


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null


func _build(place: TestPlace, steps_per_slice: int = 1) -> PlaceHarness:
	if _harness != null:
		_harness.teardown()
	_heard.clear()
	_harness = PlaceHarness.new(scene_root, place, steps_per_slice)
	var world: WorldStructure = _harness.world()
	world.place_change_began.connect(func(from_place: StringName, to_place: StringName) -> void:
		_heard.append("%d place_change_began %s %s" % [_harness.frames, from_place, to_place]))
	world.area_left.connect(func(place_name: StringName) -> void:
		_heard.append("%d area_left %s" % [_harness.frames, place_name]))
	world.cell_loaded.connect(func(place_name: StringName, cell_id: String) -> void:
		_heard.append("%d cell_loaded %s %s" % [_harness.frames, place_name, cell_id]))
	world.cell_unloaded.connect(func(place_name: StringName, cell_id: String) -> void:
		_heard.append("%d cell_unloaded %s %s" % [_harness.frames, place_name, cell_id]))
	world.place_loaded.connect(_on_place_loaded)
	return _harness


func _on_place_loaded(place_name: StringName) -> void:
	_heard.append("%d place_loaded %s" % [_harness.frames, place_name])
	var states: Array[WorldQuery.CellState] = []
	var ready: Array[bool] = []
	for cell: PlaceCell in _harness.place.manifest.cells:
		var centre: Vector3 = Vector3(cell.square.get_center().x, 0.0, cell.square.get_center().y)
		states.append(_harness.cells().state_at(centre))
		for size_class: int in _harness.nav_maps.class_count():
			ready.append(_harness.cells().nav_ready_at(centre, size_class))
	# Every class map holding a region of the place has moved past the id recorded at its add.
	var synced: Array[bool] = []
	for size_class: int in _harness.nav_maps.class_count():
		var largest: int = _harness.ledger.largest_iteration_id(size_class)
		synced.append(largest < 0 or NavigationServer3D.map_get_iteration_id(_harness.nav_maps.map_of(size_class)) > largest)
	_at_loaded = {
		"synced": synced,
		"states": states,
		"ready": ready,
		"manifest": _harness.ledger.render_view().manifest(),
		"held": _harness.world().held_place_name(),
	}


# A ray straight down at `at` in plan through the harness's world space, every layer.
func _ray_hits(at: Vector3) -> bool:
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			Vector3(at.x, RAY_TOP, at.z), Vector3(at.x, RAY_BOTTOM, at.z), CellJob.PROBE_MASK)
	return not PhysicsServer3D.space_get_direct_state(_harness.world_3d.space).intersect_ray(params).is_empty()


# Launches a load of `place_name` into Exploring and steps until Exploring, checking every frame
# that no cell answers a ray before it is QUERYABLE and that `Place` is in the tree only once every
# step is done. Answers the frame `place_loaded` was heard in, or -1.
func _load_and_watch(harness: PlaceHarness, place_name: StringName) -> int:
	var task: LoadPlaceTask = harness.load_task_for(place_name)
	harness.launch([task] as Array[LoadingTask], &"exploring")
	var reached: bool = false
	for i: int in FRAME_LIMIT:
		await harness.step(1)
		for cell: PlaceCell in harness.place.manifest.cells:
			var probe: Vector3 = cell.probe.expected_hit
			if harness.cells().state_at(probe) != WorldQuery.CellState.QUERYABLE:
				assert_false(_ray_hits(probe), "frame %d: cell %s answers before its probe step" % [harness.frames, cell.cell_id])
		var node: Node3D = harness.ledger.place_node
		if node != null and node.is_inside_tree():
			assert_eq(task.steps_done(), task.steps_total(), "frame %d: Place in the tree before the last step" % harness.frames)
		if harness.flow.top().mode_id == &"exploring":
			reached = true
			break
	assert_true(reached, "Exploring follows the load")
	for line: String in _heard:
		if line.contains(" place_loaded "):
			return int(line.get_slice(" ", 0))
	return -1


# Criterion 1 ---------------------------------------------------------------------------------

func test_three_runs_are_done_in_the_same_frame_with_place_in_the_tree_last() -> void:
	# Arrange
	var done_frames: Array[int] = []
	# Act
	for run: int in RUNS:
		var harness: PlaceHarness = _build(TestPlaceMaker.make())
		done_frames.append(await _load_and_watch(harness, PLACE))
		assert_true(harness.ledger.place_node.get_parent() == harness.world(), "run %d: Place under PlaceRoot" % run)
	# Assert
	assert_true(done_frames[0] > 0, "DONE reached: %s" % [done_frames])
	assert_eq(done_frames, [done_frames[0], done_frames[0], done_frames[0]] as Array[int], "same frame count")


func test_the_place_node_holds_one_sun_cells_and_parts() -> void:
	# Arrange
	var harness: PlaceHarness = _build(TestPlaceMaker.make())
	# Act
	await _load_and_watch(harness, PLACE)
	# Assert
	var node: Node3D = harness.ledger.place_node
	assert_eq(node.name, &"Place")
	assert_true(node.get_node_or_null(^"Sun") is DirectionalLight3D, "Place/Sun")
	assert_eq(node.get_node(^"Cells").get_child_count(), 2, "both cells")
	assert_not_null(node.get_node_or_null(^"Cells/cell_0_0"))
	assert_eq(node.get_node(^"Parts").get_child_count(), 1, "the part's picture")
	assert_eq(harness.ledger.render_view().suns().size(), 1, "one sun for the render bridge")


# Criterion 2 ---------------------------------------------------------------------------------

func test_cell_loaded_per_cell_then_place_loaded_in_the_done_frame_with_all_ready() -> void:
	# Arrange
	var harness: PlaceHarness = _build(TestPlaceMaker.make())
	# Act
	var done_frame: int = await _load_and_watch(harness, PLACE)
	# Assert
	assert_eq(_heard, ["%d cell_loaded test_place 0_0" % done_frame, "%d cell_loaded test_place 1_0" % done_frame,
			"%d place_loaded test_place" % done_frame] as Array[String], "the announcements, in order, in one frame")
	var queryable: WorldQuery.CellState = WorldQuery.CellState.QUERYABLE
	assert_eq(_at_loaded.get("states"), [queryable, queryable] as Array[WorldQuery.CellState], "every cell QUERYABLE")
	assert_eq(_at_loaded.get("ready"), [true, true, true, true] as Array[bool], "every class ready on every cell")
	assert_eq(_at_loaded.get("synced"), [true, true] as Array[bool], "every class map synced past its regions")
	assert_eq(_at_loaded.get("manifest"), harness.place.manifest, "manifest() at place_loaded")
	assert_eq(_at_loaded.get("held"), PLACE, "held_place_name()")
	assert_eq(harness.load_task().units_done(), harness.load_task().units_total(), "every unit done")
	assert_eq(harness.files.open_count(), 0, "every request taken")
	assert_eq(harness.world().live_rid_count(), 4 + 3 + 1, "chunk bodies, regions and the part; scratch freed")


# Criterion 3 ---------------------------------------------------------------------------------

func test_classes_with_no_mesh_in_the_place_do_not_hold_done_back() -> void:
	# Arrange: the same place baked for four classes, meshes for classes 0 and 1 only
	var two: PlaceHarness = _build(TestPlaceMaker.make())
	var two_frame: int = await _load_and_watch(two, PLACE)
	var place: TestPlace = TestPlaceMaker.make()
	for name_value: StringName in [&"large", &"huge"]:
		var extra: NavClass = NavClass.new()
		extra.name = name_value
		extra.agent_radius = 1.0
		extra.agent_height = 3.0
		place.nav_classes.append(extra)
		place.manifest.nav_classes.append(extra)
	for cell: PlaceCell in place.manifest.cells:
		cell.nav_paths.append_array(PackedStringArray(["", ""]))
	# Act
	var four: PlaceHarness = _build(place)
	var four_frame: int = await _load_and_watch(four, PLACE)
	# Assert
	assert_eq(four.nav_maps.class_count(), 4)
	assert_true(four_frame > 0, "DONE reached")
	assert_eq(four_frame, two_frame, "no later than with two classes")
	var centre: Vector3 = Vector3(10.0, 0.0, 10.0)
	for size_class: int in 4:
		assert_true(four.cells().nav_ready_at(centre, size_class), "class %d ready" % size_class)


func test_three_steps_a_slice_finish_sooner_and_no_slice_runs_more_than_three() -> void:
	# Arrange
	var one: PlaceHarness = _build(TestPlaceMaker.make())
	var one_frame: int = await _load_and_watch(one, PLACE)
	var three: PlaceHarness = _build(TestPlaceMaker.make(), 3)
	var task: LoadPlaceTask = three.load_task_for(PLACE)
	three.launch([task] as Array[LoadingTask], &"exploring")
	var most: int = 0
	var units_before: int = 0
	var steps_before: int = 0
	# Act
	for i: int in FRAME_LIMIT:
		await three.step(1)
		var step_units: int = task.units_done() - units_before
		if units_before == 0 and step_units > 0:
			# the first slice also counts every file in (MemoryPlaceFiles); totals are set by begin()
			step_units -= task.units_total() - task.steps_total()
		most = maxi(most, step_units)
		assert_le(task.steps_done() - steps_before, 3, "frame %d: at most 3 steps" % three.frames)
		units_before = task.units_done()
		steps_before = task.steps_done()
		if three.flow.top().mode_id == &"exploring":
			break
	# Assert
	var three_frame: int = -1
	for line: String in _heard:
		if line.contains(" place_loaded "):
			three_frame = int(line.get_slice(" ", 0))
	assert_true(three_frame > 0, "DONE reached")
	assert_true(three_frame < one_frame, "fewer frames: %d against %d" % [three_frame, one_frame])
	assert_eq(most, 3, "a slice ran 3 steps, never more (units_done)")


func test_a_load_whose_steps_fit_one_slice_still_waits_for_the_maps_to_sync() -> void:
	# Arrange: 64 steps a slice, so every step runs in the first slice
	var harness: PlaceHarness = _build(TestPlaceMaker.make(), 64)
	var task: LoadPlaceTask = harness.load_task_for(PLACE)
	harness.launch([task] as Array[LoadingTask], &"exploring")
	var last_step_frame: int = -1
	# Act
	for i: int in FRAME_LIMIT:
		await harness.step(1)
		if last_step_frame < 0 and task.steps_done() == task.steps_total():
			last_step_frame = harness.frames - 1
		if harness.flow.top().mode_id == &"exploring":
			break
	# Assert
	var done_frame: int = -1
	for line: String in _heard:
		if line.contains(" place_loaded "):
			done_frame = int(line.get_slice(" ", 0))
	assert_true(last_step_frame >= 0, "every step ran")
	assert_true(done_frame > last_step_frame, "DONE after a physics tick: %d against %d" % [done_frame, last_step_frame])
	assert_eq(_at_loaded.get("synced"), [true, true] as Array[bool], "synced at place_loaded")


# Criterion 4 ---------------------------------------------------------------------------------

func test_an_unknown_place_fails_its_first_slice_with_place_unknown() -> void:
	# Arrange
	var harness: PlaceHarness = _build(TestPlaceMaker.make())
	var task: LoadingTask = harness.world().load_place_task(&"nowhere")
	# Act
	task.begin()
	var status: LoadingTask.Status = task.run_slice(harness.view)
	# Assert
	assert_eq(status, LoadingTask.Status.FAILED)
	assert_eq(task.failure_text_key(), &"sys.loading.place_unknown")
	assert_eq(task.task_id(), &"load_place")
	assert_eq(harness.world().held_place_name(), &"", "nothing held")
	assert_eq(harness.world().live_rid_count(), 0, "nothing made")
	task.abandon()


func test_setup_adds_the_three_standing_nodes_and_makes_nothing_else() -> void:
	# Arrange and act
	var harness: PlaceHarness = _build(TestPlaceMaker.make())
	# Assert
	var children: Array[Node] = harness.world().get_children()
	assert_eq(children, [harness.figures, harness.party_view, harness.effects] as Array[Node], "only the standing nodes")
	assert_eq(harness.world().held_place_name(), &"")
	assert_eq(harness.world().live_rid_count(), 0)
	assert_null(harness.ledger.place_node, "no Place before a load")


func test_no_source_file_changes_the_scene() -> void:
	# Arrange
	var found: Array[String] = []
	# Act
	_scan("res://src", "change_scene_to", found)
	# Assert
	assert_eq(found, [] as Array[String], "Decision 1: PlaceRoot swaps Place; no change_scene_to_*")


func _scan(folder: String, needle: String, found: Array[String]) -> void:
	for sub: String in DirAccess.get_directories_at(folder):
		_scan(folder.path_join(sub), needle, found)
	for file_name: String in DirAccess.get_files_at(folder):
		if file_name.ends_with(".gd") and FileAccess.get_file_as_string(folder.path_join(file_name)).contains(needle):
			found.append(folder.path_join(file_name))

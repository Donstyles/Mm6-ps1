## World structure story 009: a load that fails names its key; an abandoned load lets go of
## everything in hand and keeps its finished cells; "try again" frees the unplayed place and builds
## it once more; requests nobody wants are taken as strays (ADR-0008 Decisions 4, 6, 7, Guideline 5,
## Validations 8 and 10; ADR-0004's `abandon()` and "try again"). Driven through the place harness
## with the in-memory test place; criteria 1 and 2 call the task's slices directly, criteria 3 and 4
## run it through the real `GameFlow`.
extends "res://tests/support/test_case.gd"

const PLACE: StringName = &"test_place"
## Frames or slices a load may take before the test gives up (a hang guard only).
const LIMIT: int = 240
## How many polls the slow files answer `IN_FLIGHT` before `LOADED` (criterion 4).
const SLOW_POLLS: int = 5
const RAY_TOP: float = 10.0
const RAY_BOTTOM: float = -10.0
## Moves a probe off every triangle of its cell (criterion 1's fourth case).
const OFF_TRIANGLE: Vector3 = Vector3(0.0, 0.0, -50.0)

var _harness: PlaceHarness
# No helper coroutine returning another's await, and no inner class extending `LoadingTask` (the
# leak traps in tests/README.md). `_StrayJob` extends `CellJob`, which is not abstract.
## Every world signal heard: "<signal> <args>".
var _heard: Array[String] = []


## A cell job whose move step leaves every body out of the world space.
class _StrayJob extends CellJob:
	func _move_body(body: RID, _space: RID) -> void:
		PhysicsServer3D.body_set_space(body, RID())


func before_each() -> void:
	frame_limit = 1200


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null


func _build(place: TestPlace) -> PlaceHarness:
	_heard.clear()
	_harness = PlaceHarness.new(scene_root, place)
	var world: WorldStructure = _harness.world()
	world.place_change_began.connect(_on_change_began)
	world.area_left.connect(_on_area_left)
	world.cell_loaded.connect(_on_cell_loaded)
	world.cell_unloaded.connect(_on_cell_unloaded)
	world.place_loaded.connect(_on_place_loaded)
	return _harness


func _on_change_began(from_place: StringName, to_place: StringName) -> void:
	_heard.append("place_change_began %s %s" % [from_place, to_place])


func _on_area_left(place_name: StringName) -> void:
	_heard.append("area_left %s" % place_name)


func _on_cell_loaded(place_name: StringName, cell_id: String) -> void:
	_heard.append("cell_loaded %s %s" % [place_name, cell_id])


func _on_cell_unloaded(place_name: StringName, cell_id: String) -> void:
	_heard.append("cell_unloaded %s %s" % [place_name, cell_id])


func _on_place_loaded(place_name: StringName) -> void:
	_heard.append("place_loaded %s" % place_name)


func _count_heard(prefix: String) -> int:
	var count: int = 0
	for line: String in _heard:
		if line.begins_with(prefix):
			count += 1
	return count


# Slices `task` by direct calls (no frames) until it is FAILED or DONE; the last status.
func _slice_to_end(task: LoadingTask) -> LoadingTask.Status:
	var status: LoadingTask.Status = LoadingTask.Status.WORKING
	for i: int in LIMIT:
		status = task.run_slice(_harness.view)
		if status == LoadingTask.Status.FAILED or status == LoadingTask.Status.DONE:
			return status
	return status


func _make_stray_job(cell: PlaceCell) -> CellJob:
	return _StrayJob.new(cell, Transform3D.IDENTITY)


# A ray straight down at `at` in plan through the harness's world space, every layer.
func _ray_hits(at: Vector3) -> bool:
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			Vector3(at.x, RAY_TOP, at.z), Vector3(at.x, RAY_BOTTOM, at.z), CellJob.PROBE_MASK)
	return not PhysicsServer3D.space_get_direct_state(_harness.world_3d.space).intersect_ray(params).is_empty()


func _probe_at(cell_id: String) -> Vector3:
	return _harness.place.cell(cell_id).probe.expected_hit


# The RIDs one cell of the test place holds when made: its chunk bodies and its regions.
func _cell_rids(cell: PlaceCell) -> int:
	var count: int = cell.chunks.size()
	for path: String in cell.nav_paths:
		if path != "":
			count += 1
	return count


# One whole place's RIDs: every cell's and one body a part (the scratch space freed).
func _place_rids() -> int:
	var count: int = _harness.place.manifest.parts.size()
	for cell: PlaceCell in _harness.place.manifest.cells:
		count += _cell_rids(cell)
	return count


# Every path the test place's manifest names, cells first then parts.
func _all_paths() -> PackedStringArray:
	var paths: PackedStringArray = PackedStringArray()
	for cell: PlaceCell in _harness.place.manifest.cells:
		for chunk: CellChunk in cell.chunks:
			paths.append(chunk.path)
		paths.append(cell.scene_path)
		for path: String in cell.nav_paths:
			if path != "":
				paths.append(path)
	for part: PlacePart in _harness.place.manifest.parts:
		paths.append(part.shape_path)
		paths.append(part.scene_path)
	return paths


# Criterion 1 ---------------------------------------------------------------------------------


func test_a_missing_file_fails_the_load_file_failed() -> void:
	var place: TestPlace = TestPlaceMaker.make()
	place.resources.erase(place.cell("1_0").chunks[0].path)
	_build(place)
	var task: LoadPlaceTask = _harness.load_task_for(PLACE)
	task.begin()
	assert_eq(_slice_to_end(task), LoadingTask.Status.FAILED, "a missing file fails the load")
	assert_eq(task.failure_text_key(), &"sys.loading.file_failed")
	task.abandon()
	assert_eq(_harness.files.open_count(), 0, "every request taken after abandon")


func test_a_texture_where_a_shape_is_expected_fails_the_load_wrong_type() -> void:
	_build(TestPlaceMaker.make())
	_harness.files.add_resource(_harness.place.cell("0_0").chunks[1].path, ImageTexture.new())
	var task: LoadPlaceTask = _harness.load_task_for(PLACE)
	task.begin()
	assert_eq(_slice_to_end(task), LoadingTask.Status.FAILED, "a texture for a shape fails the load")
	assert_eq(task.failure_text_key(), &"sys.loading.wrong_type")
	task.abandon()
	assert_eq(_harness.files.open_count(), 0, "every request taken after abandon")


func test_a_chunk_body_not_in_the_world_fails_the_load_cell_probe_failed() -> void:
	_build(TestPlaceMaker.make())
	var task: LoadPlaceTask = _harness.load_task_for(PLACE)
	task.use_cell_job_maker(_make_stray_job)
	task.begin()
	assert_eq(_slice_to_end(task), LoadingTask.Status.FAILED, "a body left out fails the load")
	assert_eq(task.failure_text_key(), &"sys.loading.cell_probe_failed")


func test_a_probe_off_its_triangle_fails_the_load_cell_probe_failed() -> void:
	var place: TestPlace = TestPlaceMaker.make()
	var probe: CellProbe = place.cell("1_0").probe
	probe.from += OFF_TRIANGLE
	probe.expected_hit += OFF_TRIANGLE
	_build(place)
	var task: LoadPlaceTask = _harness.load_task_for(PLACE)
	task.begin()
	assert_eq(_slice_to_end(task), LoadingTask.Status.FAILED, "a probe off its triangle fails the load")
	assert_eq(task.failure_text_key(), &"sys.loading.cell_probe_failed")
	task.abandon()
	assert_eq(_harness.cells().state_at(_probe_at("1_0")), WorldQuery.CellState.NOT_LOADED,
			"the failed cell is NOT_LOADED after abandon")
	assert_true(_harness.world().ledger().bodies_of("1_0").is_empty(), "the failed cell's bodies freed")


# Criterion 2 ---------------------------------------------------------------------------------


func test_an_abandon_with_0_0_queryable_and_1_0_half_made_keeps_0_0_and_frees_1_0() -> void:
	_build(TestPlaceMaker.make())
	var ledger: LoadedPlace = _harness.world().ledger()
	var free_log: Array[String] = []
	ledger.record_free_order(free_log)
	var task: LoadPlaceTask = _harness.load_task_for(PLACE)
	task.begin()
	for i: int in LIMIT:
		if ledger.bodies_of("1_0").size() == 1:
			break
		task.run_slice(_harness.view)
	assert_eq(ledger.bodies_of("1_0").size(), 1, "1_0 half made before abandon")
	assert_eq(_harness.cells().state_at(_probe_at("0_0")), WorldQuery.CellState.QUERYABLE, "0_0 QUERYABLE before")
	assert_eq(_harness.cells().state_at(_probe_at("1_0")), WorldQuery.CellState.LOADING, "1_0 LOADING before")
	task.abandon()
	assert_eq(_harness.cells().state_at(_probe_at("0_0")), WorldQuery.CellState.QUERYABLE, "0_0 stays QUERYABLE")
	assert_true(_ray_hits(_probe_at("0_0")), "0_0 still answers its ray")
	assert_eq(_harness.world().held_place_name(), PLACE, "the place stays held")
	assert_eq(_harness.cells().state_at(_probe_at("1_0")), WorldQuery.CellState.NOT_LOADED, "1_0 NOT_LOADED")
	assert_false(_ray_hits(_probe_at("1_0")), "1_0 answers no ray")
	assert_true(ledger.bodies_of("1_0").is_empty(), "none of 1_0's bodies left")
	assert_eq(free_log, ["free_body 1_0 0", "drop_shape 1_0 0", "free_space"] as Array[String],
			"the scratch bodies freed, then their shapes dropped, then the scratch space")
	assert_eq(_harness.world().live_rid_count(), _cell_rids(_harness.place.cell("0_0")),
			"only 0_0's RIDs live")
	assert_eq(_harness.files.open_count(), 0, "every finished request taken")
	var leave: LoadingTask = _harness.world().leave_place_task(&"")
	leave.begin()
	assert_eq(leave.run_slice(_harness.view), LoadingTask.Status.DONE, "the leave frees 0_0 in one slice")
	assert_eq(_heard, [] as Array[String], "freed silently")
	assert_eq(_harness.world().live_rid_count(), 0, "nothing live after the leave")
	assert_eq(_harness.cells().state_at(_probe_at("0_0")), WorldQuery.CellState.NOT_LOADED, "0_0 NOT_LOADED")
	assert_false(_ray_hits(_probe_at("0_0")), "0_0 answers no ray")


# Criterion 3 ---------------------------------------------------------------------------------


func test_try_again_after_a_failing_task_builds_the_place_twice_freeing_it_once_silently() -> void:
	_build(TestPlaceMaker.make())
	var free_log: Array[String] = []
	_harness.world().ledger().record_free_order(free_log)
	var task_log: Array[String] = []
	var fails: FailingOnceLoadingTask = FailingOnceLoadingTask.new(&"fails_once", task_log)
	_harness.launch([_harness.load_task_for(PLACE), fails] as Array[LoadingTask], &"exploring")
	var at_notice: bool = await _harness.step_until_top(&"notice", LIMIT)
	assert_true(at_notice, "the failing task raises the failure notice")
	assert_eq(_count_heard("place_loaded"), 1, "built once before the failure")
	assert_eq(_harness.world().live_rid_count(), _place_rids(), "abandon after DONE undoes nothing")
	assert_eq(_harness.cells().state_at(_probe_at("1_0")), WorldQuery.CellState.QUERYABLE, "still QUERYABLE")
	_harness.flow.mode_choices().choose(&"notice", &"try_again")
	var explored: bool = await _harness.step_until_top(&"exploring", LIMIT)
	assert_true(explored, "the retry reaches Exploring")
	assert_eq(_count_heard("place_loaded"), 2, "the place built twice")
	assert_eq(free_log.count("free_place"), 1, "freed once in between")
	assert_eq(_count_heard("area_left"), 0, "no area_left")
	assert_eq(_count_heard("cell_unloaded"), 0, "no cell_unloaded")
	assert_eq(_count_heard("place_change_began"), 0, "no place_change_began")
	assert_eq(_harness.world().live_rid_count(), _place_rids(), "one place's worth of RIDs")


# Criterion 4 ---------------------------------------------------------------------------------


func test_an_abandon_at_closing_with_requests_in_flight_leaves_no_ray_hit_and_takes_strays_once_finished() -> void:
	_build(TestPlaceMaker.make())
	_harness.files.set_in_flight_polls(SLOW_POLLS)
	var paths: PackedStringArray = _all_paths()
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	for i: int in LIMIT:
		if _harness.files.polls_of(paths[0]) >= 2:
			break
		await _harness.step(1)
	assert_eq(_harness.files.polls_of(paths[0]), 2, "two slices polled before closing")
	_harness.flow.quit_game()
	var world: WorldStructure = _harness.world()
	assert_eq(world.stray_count(), paths.size(), "every request in flight went to the stray list")
	assert_eq(_harness.files.open_count(), paths.size(), "no stray taken while in flight")
	assert_eq(world.live_rid_count(), 0, "no RID live after abandon")
	for cell_id: String in ["0_0", "1_0"]:
		assert_eq(_harness.cells().state_at(_probe_at(cell_id)), WorldQuery.CellState.NOT_LOADED,
				"%s NOT_LOADED after abandon" % cell_id)
		assert_false(_ray_hits(_probe_at(cell_id)), "%s answers no ray after abandon" % cell_id)
	# Each later begin() and slice polls each stray once; one poll past SLOW_POLLS finishes it.
	var start: int = _harness.files.polls_of(paths[0])
	var probe_task: LoadingTask = world.load_place_task(&"nowhere")
	var calls: int = 0
	var seen: Array[String] = []
	var expected: Array[String] = []
	while world.stray_count() > 0 and calls <= SLOW_POLLS:
		if calls == 0:
			probe_task.begin()
		else:
			probe_task.run_slice(_harness.view)
		calls += 1
		var polls: PackedInt32Array = PackedInt32Array()
		for path: String in paths:
			polls.append(_harness.files.polls_of(path))
		seen.append("%d %s" % [calls, polls])
		var want: PackedInt32Array = PackedInt32Array()
		want.resize(paths.size())
		want.fill(start + calls)
		expected.append("%d %s" % [calls, want])
	assert_eq(seen, expected, "every stray polled once in each later begin() and slice")
	assert_eq(calls, SLOW_POLLS + 1 - start, "taken in the call whose poll finished it")
	assert_eq(_harness.files.open_count(), 0, "open_count 0 once the strays are taken")
	probe_task.run_slice(_harness.view)
	assert_eq(_harness.files.polls_of(paths[0]), SLOW_POLLS + 1, "a taken stray is polled no more")


func test_teardown_polls_each_stray_once_and_takes_the_finished() -> void:
	_build(TestPlaceMaker.make())
	_harness.files.set_in_flight_polls(SLOW_POLLS)
	var paths: PackedStringArray = _all_paths()
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	for i: int in LIMIT:
		if _harness.files.polls_of(paths[0]) >= SLOW_POLLS - 1:
			break
		await _harness.step(1)
	_harness.flow.quit_game()
	assert_eq(_harness.files.polls_of(paths[0]), SLOW_POLLS, "abandon polled each once more, still in flight")
	assert_eq(_harness.world().stray_count(), paths.size(), "every request a stray")
	_harness.world().teardown()
	assert_eq(_harness.files.polls_of(paths[0]), SLOW_POLLS + 1, "teardown polled each stray once")
	assert_eq(_harness.world().stray_count(), 0, "teardown took the finished strays")
	assert_eq(_harness.files.open_count(), 0, "open_count 0 after teardown")

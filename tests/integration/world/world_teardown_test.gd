## World structure story 010: `WorldStructure.teardown()` frees the held place silently, the scratch
## space, the class maps and the finished strays, and is safe twice; a World structure freed
## without it frees the same in `_exit_tree`; a headless run that quits after it prints no
## `RID allocations of type` line, and `tests/run.sh` fails a run that does (ADR-0008 Decision 6,
## Guideline 12, Validation 13; ADR-0005 teardown). Driven through the place harness with the
## in-memory test place and the real `GameFlow`.
##
## Server-side truth for "every RID freed" is the child process: the engine names every body,
## shape, region, map or space still alive at exit. In process the suite reads what can be read
## without a server error: the ledger's free log against its count, every class map out of
## `NavigationServer3D.get_maps()`, and the world space empty under a box covering the place.
extends "res://tests/support/test_case.gd"

const PLACE: StringName = &"test_place"
## Frames a Loading may take before the test gives up (a hang guard only).
const LIMIT: int = 240
## Polls a request stays in flight in `MemoryPlaceFiles` (the slow stand-in of story 009).
const SLOW_POLLS: int = 5
## Half the side of the box that covers the whole test place, in metres.
const COVER_HALF: float = 200.0
const QUIT_CHECK: String = "res://tests/smoke/place_quit_leak_check.gd"
const PLANTED_LEAK: String = "res://tests/smoke/planted_rid_leak_fixture.gd"
## Seconds a child engine may run before `timeout` ends it.
const CHILD_LIMIT: String = "120"
const LEAK_LINE: String = "RID allocations of type"

var _harness: PlaceHarness
# No helper coroutine returning another's await, and no inner class extending `LoadingTask`
# (tests/README.md, Known leak traps).
## Every World structure signal heard after the arrange step: "<signal> <args>".
var _heard: Array[String] = []


func before_each() -> void:
	frame_limit = 1200
	_heard.clear()


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null


func _build() -> PlaceHarness:
	_harness = PlaceHarness.new(scene_root, TestPlaceMaker.make())
	return _harness


# Starts hearing every World structure signal (after the load's own announcements).
func _listen() -> void:
	var world: WorldStructure = _harness.world()
	world.place_change_began.connect(_on_change_began)
	world.area_left.connect(_on_area_left)
	world.cell_loaded.connect(_on_cell_loaded)
	world.cell_unloaded.connect(_on_cell_unloaded)
	world.place_loaded.connect(_on_place_loaded)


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


# Every class map's RID, read before a teardown.
func _maps() -> Array[RID]:
	var maps: Array[RID] = []
	for size_class: int in _harness.nav_maps.class_count():
		maps.append(_harness.nav_maps.map_of(size_class))
	return maps


# The class maps of `maps` the navigation server still lists. A freed map leaves `get_maps()` only
# at the server's next sync (measured on 4.7.2: still listed in the call that freed it), so read it
# after one physics tick.
func _maps_still_listed(maps: Array[RID]) -> int:
	var listed: Array[RID] = NavigationServer3D.get_maps()
	var count: int = 0
	for map: RID in maps:
		if listed.has(map):
			count += 1
	return count


# How many bodies of the world space a box covering the whole place touches.
func _bodies_in_world() -> int:
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3.ONE * COVER_HALF * 2.0
	var params: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	params.shape = box
	params.collision_mask = 0xFFFFFFFF
	var space: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_harness.world_3d.space)
	return space.intersect_shape(params, 64).size()


# The lines of `free_log` that free a server RID (a body, a region or a scratch space).
func _rid_frees(free_log: Array[String]) -> int:
	var count: int = 0
	for line: String in free_log:
		if line.begins_with("free_body") or line.begins_with("free_region") or line.begins_with("free_space"):
			count += 1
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


# Every cell's state at its probe point: one "<cell> <state>" line a cell.
func _cell_states() -> Array[String]:
	var lines: Array[String] = []
	for cell: PlaceCell in _harness.place.manifest.cells:
		lines.append("%s %d" % [cell.cell_id, _harness.cells().state_at(cell.probe.expected_hit)])
	return lines


func _all_not_loaded() -> Array[String]:
	var lines: Array[String] = []
	for cell: PlaceCell in _harness.place.manifest.cells:
		lines.append("%s %d" % [cell.cell_id, WorldQuery.CellState.NOT_LOADED])
	return lines


# Runs `args` under `timeout` in a child engine or shell; `{"code", "lines"}`, output merged.
func _run_child(command: String, args: Array[String]) -> Dictionary:
	var out: Array = []
	var code: int = OS.execute(command, args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}


func _lines_with(lines: Array[String], text: String) -> Array[String]:
	var found: Array[String] = []
	for line: String in lines:
		if line.contains(text):
			found.append(line)
	return found


# Criterion 1 ---------------------------------------------------------------------------------

func test_teardown_of_a_played_place_frees_every_rid_and_the_maps_announcing_nothing() -> void:
	# Arrange: the test place loaded through Game flow into Exploring, so it is played
	_build()
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	var there: bool = await _harness.step_until_top(&"exploring", LIMIT)
	assert_true(there, "Exploring reached")
	await _harness.step(1)
	var world: WorldStructure = _harness.world()
	assert_true(world.held_played(), "the place was played")
	var rids: int = world.live_rid_count()
	assert_true(rids > 0, "the place holds RIDs")
	assert_true(_bodies_in_world() > 0, "the place's bodies are in the world space")
	var maps: Array[RID] = _maps()
	assert_eq(_maps_still_listed(maps), maps.size(), "every class map is a server map")
	var free_log: Array[String] = []
	_harness.ledger.record_free_order(free_log)
	_listen()
	var faults: int = _harness.sink.fault_count()
	# Act
	world.teardown()
	# Assert
	assert_eq(world.live_rid_count(), 0, "live_rid_count 0 after the first call")
	assert_eq(_rid_frees(free_log), rids, "one server free a RID the ledger counted")
	assert_true(free_log.has("free_place"), "Place freed")
	await scene_root.get_tree().physics_frame
	assert_eq(_maps_still_listed(maps), 0, "no class map left on the navigation server")
	assert_eq(_harness.nav_maps.map_of(0), RID(), "the class maps forgotten")
	assert_eq(_bodies_in_world(), 0, "no body left in the world space")
	assert_eq(_cell_states(), _all_not_loaded(), "every cell NOT_LOADED")
	assert_eq(world.held_place_name(), &"", "nothing held")
	assert_eq(_harness.registry.body_of_part(TestPlaceMaker.PART_ID), RID(), "the part removed")
	assert_eq(_heard, [] as Array[String], "no signal announced")
	assert_false(_harness.flow.level_changed.is_connected(world._on_level_changed),
			"Game flow's level_changed no longer reaches World structure (Decision 6: disconnects)")
	# Act again: the second call does nothing
	var entries: int = _harness.sink.entries.size()
	var frees: int = free_log.size()
	world.teardown()
	assert_eq(free_log.size(), frees, "the second call frees nothing")
	assert_eq(_harness.sink.entries.size(), entries, "the second call logs nothing")
	assert_eq(_harness.sink.fault_count(), faults, "no fault logged")
	assert_eq(_heard, [] as Array[String], "still no signal")


func test_teardown_mid_load_frees_the_scratch_space_after_its_half_made_bodies() -> void:
	# Arrange: sliced by direct calls until cell 1_0 has one chunk body in the scratch space
	_build()
	var ledger: LoadedPlace = _harness.ledger
	var task: LoadPlaceTask = _harness.load_task_for(PLACE)
	task.begin()
	for i: int in LIMIT:
		if ledger.bodies_of("1_0").size() == 1:
			break
		task.run_slice(_harness.view)
	assert_eq(ledger.bodies_of("1_0").size(), 1, "1_0 half made")
	var rids: int = _harness.world().live_rid_count()
	var free_log: Array[String] = []
	ledger.record_free_order(free_log)
	_listen()
	# Act
	_harness.world().teardown()
	# Assert
	assert_eq(_harness.world().live_rid_count(), 0, "live_rid_count 0")
	assert_eq(_rid_frees(free_log), rids, "one server free a RID the ledger counted")
	assert_eq(free_log.count("free_space"), 1, "the scratch space freed")
	assert_true(free_log.find("free_space") > free_log.find("free_body 1_0 0"),
			"the scratch space freed after the body built in it")
	assert_eq(_bodies_in_world(), 0, "no body left in the world space")
	assert_eq(_heard, [] as Array[String], "no signal announced")


# Criterion 2 ---------------------------------------------------------------------------------

func test_teardown_after_an_abandon_in_flight_takes_the_finished_strays_and_frees_everything() -> void:
	# Arrange: requests in flight when closing abandons the load
	_build()
	_harness.files.set_in_flight_polls(SLOW_POLLS)
	var paths: PackedStringArray = _all_paths()
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	for i: int in LIMIT:
		if _harness.files.polls_of(paths[0]) >= SLOW_POLLS - 1:
			break
		await _harness.step(1)
	_harness.flow.quit_game()
	var world: WorldStructure = _harness.world()
	assert_eq(world.stray_count(), paths.size(), "every request a stray")
	var maps: Array[RID] = _maps()
	_listen()
	# Act
	world.teardown()
	# Assert
	assert_eq(world.stray_count(), 0, "the finished strays taken")
	assert_eq(_harness.files.open_count(), 0, "no request left open")
	assert_eq(world.live_rid_count(), 0, "live_rid_count 0")
	await scene_root.get_tree().physics_frame
	assert_eq(_maps_still_listed(maps), 0, "no class map left on the navigation server")
	assert_eq(_heard, [] as Array[String], "no signal announced")


func test_a_world_freed_without_teardown_takes_its_strays_in_exit_tree() -> void:
	# Arrange: as above, then the viewport freed with World structure in it, never torn down
	_build()
	_harness.files.set_in_flight_polls(SLOW_POLLS)
	var paths: PackedStringArray = _all_paths()
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	for i: int in LIMIT:
		if _harness.files.polls_of(paths[0]) >= SLOW_POLLS - 1:
			break
		await _harness.step(1)
	_harness.flow.quit_game()
	assert_eq(_harness.world().stray_count(), paths.size(), "every request a stray")
	var maps: Array[RID] = _maps()
	var viewport: SubViewport = _harness.viewport
	# Act
	viewport.get_parent().remove_child(viewport)
	viewport.free()
	# Assert
	assert_false(is_instance_valid(_harness.world()), "World structure freed")
	assert_eq(_harness.files.open_count(), 0, "the finished strays taken in _exit_tree")
	assert_eq(_harness.ledger.rid_count(), 0, "live_rid_count 0")
	await scene_root.get_tree().physics_frame
	assert_eq(_maps_still_listed(maps), 0, "no class map left on the navigation server")


func test_a_world_freed_without_teardown_frees_its_played_place_in_exit_tree() -> void:
	# Arrange: the test place played, then the viewport freed with World structure in it
	_build()
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	var there: bool = await _harness.step_until_top(&"exploring", LIMIT)
	assert_true(there, "Exploring reached")
	var rids: int = _harness.world().live_rid_count()
	var maps: Array[RID] = _maps()
	var free_log: Array[String] = []
	_harness.ledger.record_free_order(free_log)
	_listen()
	var viewport: SubViewport = _harness.viewport
	# Act
	viewport.get_parent().remove_child(viewport)
	viewport.free()
	# Assert
	assert_false(is_instance_valid(_harness.world()), "World structure freed")
	assert_eq(_harness.ledger.rid_count(), 0, "live_rid_count 0")
	assert_eq(_rid_frees(free_log), rids, "one server free a RID the ledger counted")
	assert_true(free_log.has("free_place"), "Place freed")
	await scene_root.get_tree().physics_frame
	assert_eq(_maps_still_listed(maps), 0, "no class map left on the navigation server")
	assert_eq(_cell_states(), _all_not_loaded(), "every cell NOT_LOADED")
	assert_eq(_heard, [] as Array[String], "no signal announced")


# Criterion 3 ---------------------------------------------------------------------------------

func test_a_headless_run_quitting_after_teardown_prints_no_rid_leak_line_and_exits_zero() -> void:
	# Act
	var run: Dictionary = _run_child("timeout", [CHILD_LIMIT, OS.get_executable_path(), "--headless",
			"--fixed-fps", "60", "--path", ProjectSettings.globalize_path("res://"), "-s", QUIT_CHECK])
	# Assert
	var lines: Array[String] = run["lines"]
	assert_eq(_lines_with(lines, LEAK_LINE), [] as Array[String], "no RID leak line")
	assert_eq(_lines_with(lines, "SCRIPT ERROR"), [] as Array[String], "no script error")
	assert_eq(_lines_with(lines, "ERROR:"), [] as Array[String], "no engine error")
	assert_eq(run["code"], 0, "exit code 0 (1 not Exploring, 2 not played, 3 RIDs live, 4 maps left)")


func test_run_sh_fails_a_run_whose_output_holds_a_planted_rid_leak() -> void:
	# Act: the runner on a suite that leaves one server body alive at exit
	var run: Dictionary = _run_child("bash", [ProjectSettings.globalize_path("res://tests/run.sh"),
			"--suite=" + PLANTED_LEAK])
	# Assert
	var lines: Array[String] = run["lines"]
	assert_eq(_lines_with(lines, LEAK_LINE).size(), 1, "the engine printed one RID leak line")
	assert_eq(_lines_with(lines, "PASS").size(), 1, "the planted test itself passed")
	assert_eq(_lines_with(lines, "TEST RUN FAILED").size(), 1, "run.sh named the fault")
	assert_eq(run["code"], 3, "run.sh exit 3")

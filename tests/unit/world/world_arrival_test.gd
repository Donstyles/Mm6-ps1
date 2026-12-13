## World structure story 011: `WorldStructure.arrival(arrival_id, out)` gives the transform of the
## held place's arrival placement of that id, and false for an id the place does not have, for a
## placement that is not an arrival, with no place held, and while the held place's load is not
## `DONE` (ADR-0008 Decision 4 and Key Interfaces `arrival`, `held_place_name`; ADR-0001
## `Placement.arrival`; Lead ruling 2026-12-14: false until `DONE`). Driven through the place
## harness with the in-memory test place, its placements replaced by the story's three.
extends "res://tests/support/test_case.gd"

const PLACE: StringName = &"test_place"
const ROAD: String = "p/arrival/road"
const GATE: String = "p/arrival/gate"
const CRATE: String = "p/crate/1"
const NONE: String = "p/none"
## The road arrival's transform: a turn and a place, so a wrong placement cannot match it.
const ROAD_AT: Transform3D = Transform3D(Basis(Vector3.UP, 0.5), Vector3(20.0, 1.0, 12.0))
const GATE_AT: Transform3D = Transform3D(Basis.IDENTITY, Vector3(80.0, 0.0, 16.0))
const CRATE_AT: Transform3D = Transform3D(Basis.IDENTITY, Vector3(24.0, 0.0, 24.0))
## Frames a load may take before the test gives up (a hang guard only).
const FRAME_LIMIT: int = 240
## Calls of `arrival` in the allocation test (criterion 2).
const CALLS: int = 1000

var _harness: PlaceHarness
# No helper coroutine returning another's await, and no inner class extending `LoadingTask`
# (tests/README.md "Known leak traps").


func before_each() -> void:
	frame_limit = 1200


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null


func _build() -> PlaceHarness:
	var place: TestPlace = TestPlaceMaker.make()
	place.manifest.placements = [_placement(ROAD, &"arrival", true, ROAD_AT),
			_placement(GATE, &"arrival", true, GATE_AT),
			_placement(CRATE, &"crate", false, CRATE_AT)] as Array[PlacementInfo]
	_harness = PlaceHarness.new(scene_root, place)
	return _harness


func _placement(id: String, kind: StringName, is_arrival: bool, at: Transform3D) -> PlacementInfo:
	var placement: PlacementInfo = PlacementInfo.new()
	placement.id = id
	placement.kind = kind
	placement.arrival = is_arrival
	placement.transform = at
	return placement


# Criterion 1 ---------------------------------------------------------------------------------

func test_held_place_arrival_of_known_id_gives_its_transform() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", FRAME_LIMIT), "loaded into Exploring")
	assert_true(harness.ledger.done, "the load is DONE")
	var road: Array[Transform3D] = []
	var gate: Array[Transform3D] = []
	# Act
	var found_road: bool = harness.world().arrival(ROAD, road)
	var found_gate: bool = harness.world().arrival(GATE, gate)
	# Assert
	assert_true(found_road, "the road arrival is found")
	assert_eq(road, [ROAD_AT] as Array[Transform3D], "out[0] is the road's transform, alone")
	assert_true(found_gate, "the gate arrival is found")
	assert_eq(gate, [GATE_AT] as Array[Transform3D], "out[0] is the gate's transform, alone")
	assert_eq(harness.world().held_place_name(), PLACE, "the place is held")


func test_held_place_non_arrival_and_unknown_ids_are_false_and_leave_out_empty() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", FRAME_LIMIT), "loaded into Exploring")
	var crate: Array[Transform3D] = []
	var none: Array[Transform3D] = []
	# Act
	var found_crate: bool = harness.world().arrival(CRATE, crate)
	var found_none: bool = harness.world().arrival(NONE, none)
	# Assert
	assert_false(found_crate, "a placement that is not an arrival is no arrival")
	assert_eq(crate, [] as Array[Transform3D], "out left empty for the crate")
	assert_false(found_none, "an id the place does not have is no arrival")
	assert_eq(none, [] as Array[Transform3D], "out left empty for an unknown id")


# Criterion 2 ---------------------------------------------------------------------------------

func test_no_place_held_arrival_is_false_and_held_name_is_empty() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	var out: Array[Transform3D] = []
	# Act
	var found: Array[bool] = []
	for id: String in [ROAD, GATE, CRATE, NONE]:
		found.append(harness.world().arrival(id, out))
	# Assert
	assert_eq(found, [false, false, false, false] as Array[bool], "false for every id")
	assert_eq(out, [] as Array[Transform3D], "out left empty")
	assert_eq(harness.world().held_place_name(), &"", "no place held")


func test_load_not_done_arrival_is_false_and_held_name_is_the_loading_place() -> void:
	# Arrange: the load begun and one slice run, a step a slice, so it is held and not DONE
	var harness: PlaceHarness = _build()
	var load: LoadPlaceTask = harness.load_task_for(PLACE)
	load.begin()
	var status: LoadingTask.Status = load.run_slice(harness.view)
	assert_ne(status, LoadingTask.Status.DONE, "the load is not DONE after one slice")
	assert_false(harness.ledger.done, "the ledger is not done")
	var out: Array[Transform3D] = []
	# Act
	var found: Array[bool] = []
	for id: String in [ROAD, GATE, CRATE, NONE]:
		found.append(harness.world().arrival(id, out))
	# Assert
	assert_eq(found, [false, false, false, false] as Array[bool], "false for every id until DONE")
	assert_eq(out, [] as Array[Transform3D], "out left empty")
	assert_eq(harness.world().held_place_name(), PLACE, "the loading place's name")


func test_place_left_arrival_is_false_and_held_name_is_empty() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", FRAME_LIMIT), "loaded into Exploring")
	harness.world().leave_held()
	var out: Array[Transform3D] = []
	# Act
	var found: bool = harness.world().arrival(ROAD, out)
	# Assert
	assert_false(found, "the left place's arrival is gone")
	assert_eq(out, [] as Array[Transform3D], "out left empty")
	assert_eq(harness.world().held_place_name(), &"", "no place held")


func test_a_thousand_calls_of_arrival_allocate_nothing_beyond_out() -> void:
	# Arrange: out already holds one transform, as each found call leaves it
	var harness: PlaceHarness = _build()
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", FRAME_LIMIT), "loaded into Exploring")
	var world: WorldStructure = harness.world()
	var out: Array[Transform3D] = []
	var found: int = 0
	if world.arrival(GATE, out):
		found += 1
	var memory_before: int = OS.get_static_memory_usage()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	# Act: found, not an arrival, unknown, found again (out back to one transform)
	for i: int in CALLS:
		if world.arrival(ROAD, out):
			found += 1
		if world.arrival(CRATE, out):
			found += 1
		if world.arrival(NONE, out):
			found += 1
		if world.arrival(GATE, out):
			found += 1
	# Assert
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT) - objects_before, 0.0, "objects made")
	assert_eq(OS.get_static_memory_usage() - memory_before, 0, "bytes allocated")
	assert_eq(found, CALLS * 2 + 1, "every answer as expected")
	assert_eq(out, [GATE_AT] as Array[Transform3D], "out holds the last found transform")

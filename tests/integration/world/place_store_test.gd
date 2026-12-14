## World structure story 014: World structure and the store (ADR-0008 Decisions 4, 8, 9;
## Guidelines 9 to 11; Validations 3 and 7 to 9; ADR-0003 Decision 3; ADR-0005 `PlaceTasks`).
## Leaving a played place collects first, then announces `area_left`, then frees and tells the
## store each cell unloaded, in one call; `LoadPlaceTask` `DONE` tells the store each cell loaded
## and writes `game/world.place`; an unplayed or retried place never reaches the store's unload;
## `load_place_task(&"")` reads the place from the store at `begin()`; `place_tasks()` is one
## `WorldPlaceTasks` of Callables. Driven through the place harness with the in-memory test place
## (also held under the names `b` and `gate_court`), a real `WorldState` (lead ruling 2: no
## stand-in store) and a `RecordingCollectStep`.
extends "res://tests/support/test_case.gd"

const PLACE: StringName = &"test_place"
const OTHER: StringName = &"b"
const GATE: StringName = &"gate_court"
const ROAD: String = "test_place/arrival/road"
const NOWHERE: String = "test_place/arrival/none"
## Frames a Loading may take before the test gives up (a hang guard only).
const LIMIT: int = 240
## A placed record of the held place with a kept and a lost-on-unload field.
const LAMP: String = "test_place/lamp/1"
## The same, in `b`.
const LAMP_B: String = "b/lamp/1"
## A traveller whose owner moves it in answer to `place_change_began`, and one whose owner does not.
const FOLLOWER: String = "game/follower"
const STAYER: String = "game/stayer"
const MOOD: int = 3
const NO_MOOD: int = -1

var _harness: PlaceHarness
# The test owners' writers and the store are held as `Object`, never typed `FieldWriter` or
# `WorldState`: run alone, this suite left world_state.gd, field_writer.gd, load_result.gd and
# log.gd in use at exit (4.7.2, measured) while it named those types in its own vars, like the
# typed-knobs trap in tests/README.md. No helper coroutine returning another's await, and no
# inner class extending `LoadingTask`; `ScriptedPlaceAtTask` has its own file.
var _lamps: Object
var _followers: Object
var _stayers: Object
## Every place_loaded heard, by name.
var _loaded: Array[StringName] = []
## The place whose first `place_loaded` sets its lamp lit (a later task's write); `&""` for none.
var _light_on_first_load: StringName = &""
## What `LAMP`'s lit field held when `area_left` was heard.
var _lit_at_area_left: Variant = null


func before_each() -> void:
	frame_limit = 1200


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null
	_lamps = null
	_followers = null
	_stayers = null


func _build(place: TestPlace = null) -> PlaceHarness:
	_loaded.clear()
	_light_on_first_load = &""
	_lit_at_area_left = null
	_harness = PlaceHarness.new(scene_root, place if place != null else TestPlaceMaker.make())
	for extra: StringName in [OTHER, GATE]:
		_harness.catalog.add_manifest(_harness.place.manifest, ValidationReport.new(), extra)
	var store: Object = _harness.store
	_lamps = store.register(&"lamp", "seen", StateClass.KEPT, TYPE_BOOL)
	_lamps.register(&"lamp", "lit", StateClass.UNLOAD, TYPE_BOOL)
	_followers = store.register(&"follower", "loyal", StateClass.KEPT, TYPE_BOOL)
	_followers.register(&"follower", "mood", StateClass.UNLOAD, TYPE_INT)
	_stayers = store.register(&"stayer", "loyal", StateClass.KEPT, TYPE_BOOL)
	_stayers.register(&"stayer", "mood", StateClass.UNLOAD, TYPE_INT)
	_harness.world().place_loaded.connect(_on_place_loaded)
	return _harness


func _on_place_loaded(place_name: StringName) -> void:
	if place_name == _light_on_first_load and not _loaded.has(place_name):
		_lamps.set_field(_lamp_of(place_name), &"lamp", "lit", true)
	_loaded.append(place_name)


func _lamp_of(place_name: StringName) -> String:
	return LAMP if place_name == PLACE else LAMP_B


func _on_area_left_journal(_place_name: StringName) -> void:
	_harness.journal.append(&"area_left")
	_lit_at_area_left = _harness.store.get_field(LAMP, "lit", false)


# The follower's owner (D, ADR-0006): records only, and moves its record at the drain.
func _on_change_began_follow(_from_place: StringName, to_place: StringName) -> void:
	_harness.deferrer.defer(_follow.bind(to_place))


func _follow(to_place: StringName) -> void:
	if to_place != &"":
		_followers.set_place(FOLLOWER, &"follower", to_place)


# The store's loaded cells as "<place>:<cells>" lines, sorted, read from its canonical dump.
func _loaded_cells() -> Array[String]:
	var lines: Array[String] = []
	var sections: Array = JSON.parse_string(_harness.store.dump())
	for section: Array in sections:
		if section[0] == "loaded_cells":
			var cells: Dictionary = section[1]
			for place_name: String in cells:
				lines.append("%s:%s" % [place_name, ",".join(PackedStringArray(cells[place_name]))])
	lines.sort()
	return lines


func _world_place() -> Variant:
	return _harness.store.get_field("game/world", "place", &"")


func _faults() -> int:
	return _harness.sink.fault_count()


# One whole place's RIDs: every cell's chunk bodies and regions, and one body a part.
func _place_rids() -> int:
	var count: int = _harness.place.manifest.parts.size()
	for cell: PlaceCell in _harness.place.manifest.cells:
		count += cell.chunks.size()
		for path: String in cell.nav_paths:
			if path != "":
				count += 1
	return count


func _count_loaded(place_name: StringName) -> int:
	return _loaded.count(place_name)


# register_fields --------------------------------------------------------------------------------

func test_register_fields_declares_world_place_as_a_kept_string_name() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	# Act
	var table: Dictionary = harness.store.field_table()
	# Assert
	assert_true(table.has(&"world"), "kind world registered")
	if table.has(&"world"):
		assert_eq(table[&"world"], {"place": {"state_class": StateClass.KEPT, "type": TYPE_STRING_NAME,
				"range": []}}, "one field, place: StringName, kept")
	assert_eq(_faults(), 0, "no fault")


# Criterion 1 (Validation 7, the store's part) -----------------------------------------------------

func test_leaving_a_played_place_collects_once_before_area_left_in_one_call_then_unloads_it_in_the_store() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	_lamps.set_field(LAMP, &"lamp", "seen", true)
	_lamps.set_field(LAMP, &"lamp", "lit", true)
	harness.world().area_left.connect(_on_area_left_journal)
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", LIMIT), "loaded into Exploring")
	assert_eq(_loaded_cells(), ["test_place:0_0,1_0"] as Array[String], "DONE counted both cells")
	assert_eq(_world_place(), PLACE, "DONE wrote game/world.place")
	var task: LoadingTask = harness.world().leave_place_task(OTHER)
	task.begin()
	assert_eq(task.run_slice(harness.view), LoadingTask.Status.PROGRESSED, "slice 1 of a played place")
	var before: Array[StringName] = harness.journal.duplicate()
	# Act: slice 2 is one call
	var status: LoadingTask.Status = task.run_slice(harness.view)
	# Assert
	assert_eq(status, LoadingTask.Status.DONE, "slice 2 DONE")
	assert_eq(before, [] as Array[StringName], "nothing collected before slice 2")
	assert_eq(harness.journal, [&"collect", &"area_left"] as Array[StringName],
			"in slice 2's one call: one collect, then area_left")
	assert_eq(harness.collect_calls(), 1, "exactly one collect")
	assert_eq(_lit_at_area_left, true, "the store unloads the place only after area_left")
	assert_eq(harness.store.get_field(LAMP, "lit", false), false, "the lost-on-unload field cleared")
	assert_eq(harness.store.get_field(LAMP, "seen", false), true, "the kept field stays")
	assert_eq(_loaded_cells(), [] as Array[String], "the store counts no cell")
	assert_eq(_world_place(), PLACE, "game/world.place is kept")
	assert_eq(harness.world().live_rid_count(), 0, "every RID freed")
	assert_eq(_faults(), 0, "no fault")


func test_an_unplayed_place_is_freed_with_no_collect_and_no_store_call() -> void:
	# Arrange: sliced by hand with Game flow never started, so the place is never played
	var harness: PlaceHarness = _build()
	var load: LoadPlaceTask = harness.load_task_for(PLACE)
	load.begin()
	var loaded: LoadingTask.Status = load.run_slice(harness.view)
	for i: int in LIMIT:
		if loaded == LoadingTask.Status.DONE:
			break
		await harness.step(1)
		loaded = load.run_slice(harness.view)
	assert_eq(loaded, LoadingTask.Status.DONE, "loaded")
	_lamps.set_field(LAMP, &"lamp", "lit", true)
	var task: LoadingTask = harness.world().leave_place_task(OTHER)
	# Act
	task.begin()
	var status: LoadingTask.Status = task.run_slice(harness.view)
	# Assert
	assert_eq(status, LoadingTask.Status.DONE, "DONE in slice 1")
	assert_eq(harness.collect_calls(), 0, "no collect")
	assert_eq(harness.journal, [] as Array[StringName], "nothing in the journal")
	assert_eq(_loaded_cells(), ["test_place:0_0,1_0"] as Array[String], "no cell_unloaded reached the store")
	assert_eq(harness.store.get_field(LAMP, "lit", false), true, "the place was not unloaded in the store")
	assert_eq(harness.world().live_rid_count(), 0, "every RID freed")
	assert_eq(_faults(), 0, "no fault")


# Criterion 2 (Validation 8) ---------------------------------------------------------------------

func test_a_later_task_failing_then_try_again_collects_once_and_never_unloads_the_retried_place_in_the_store() -> void:
	# Arrange: a played place, then a crossing whose load is followed by a task that fails once
	var harness: PlaceHarness = _build()
	_light_on_first_load = OTHER
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", LIMIT), "loaded into Exploring")
	var task_log: Array[String] = []
	var fails: FailingOnceLoadingTask = FailingOnceLoadingTask.new(&"fails_once", task_log)
	harness.request_loading([harness.world().leave_place_task(OTHER)] as Array[LoadingTask],
			[harness.world().load_place_task(OTHER), fails] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"notice", LIMIT), "the failing task raises the notice")
	assert_eq(harness.store.get_field(LAMP_B, "lit", false), true, "b's lamp lit after its first DONE")
	# Act
	harness.flow.mode_choices().choose(&"notice", &"try_again")
	var explored: bool = await harness.step_until_top(&"exploring", LIMIT)
	# Assert
	assert_true(explored, "the retry reaches Exploring")
	assert_eq(_count_loaded(OTHER), 2, "b built twice")
	assert_eq(harness.collect_calls(), 1, "one collect in all")
	assert_eq(harness.store.get_field(LAMP_B, "lit", false), true,
			"no cell_unloaded of b reached the store: its lost-on-unload field stays")
	assert_eq(_loaded_cells(), ["b:0_0,1_0"] as Array[String], "the store counts b's cells, once")
	assert_eq(_world_place(), OTHER, "game/world.place names b")
	assert_eq(harness.world().live_rid_count(), _place_rids(), "one place's worth of RIDs")
	assert_eq(_faults(), 0, "no fault (a cell unloaded twice would be one)")


func test_a_place_at_failing_on_an_unknown_arrival_then_try_again_counts_the_cells_once() -> void:
	# Arrange: the launch's load reaches DONE, then place_at fails on an id the place lacks
	var place: TestPlace = TestPlaceMaker.make()
	var road: PlacementInfo = PlacementInfo.new()
	road.id = ROAD
	road.kind = &"arrival"
	road.arrival = true
	road.transform = Transform3D(Basis.IDENTITY, Vector3(5.0, 0.0, 9.0))
	place.manifest.placements = [road] as Array[PlacementInfo]
	var harness: PlaceHarness = _build(place)
	_light_on_first_load = PLACE
	var place_at: ScriptedPlaceAtTask = ScriptedPlaceAtTask.new(harness.world(), NOWHERE)
	harness.launch([harness.load_task_for(PLACE), place_at] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"notice", LIMIT), "place_at raises the notice")
	assert_eq(place_at.failure_text_key(), WorldStructure.KEY_ARRIVAL_UNKNOWN, "failed on the unknown arrival")
	assert_eq(_loaded_cells(), ["test_place:0_0,1_0"] as Array[String], "the first DONE counted the cells")
	# Act
	place_at.arrival_id = ROAD
	harness.flow.mode_choices().choose(&"notice", &"try_again")
	var explored: bool = await harness.step_until_top(&"exploring", LIMIT)
	# Assert
	assert_true(explored, "the retry reaches Exploring")
	assert_eq(_count_loaded(PLACE), 2, "the place built twice")
	assert_eq(harness.collect_calls(), 0, "never played: no collect")
	assert_eq(_loaded_cells(), ["test_place:0_0,1_0"] as Array[String], "the store counts the cells once")
	assert_eq(harness.store.get_field(LAMP, "lit", false), true,
			"the retry's silent free reached no store unload")
	assert_eq(_world_place(), PLACE, "game/world.place names the place")
	assert_eq(_faults(), 0, "no fault")


# Criterion 3 (Validation 9) ---------------------------------------------------------------------

func test_an_owner_that_moves_its_record_keeps_its_lost_on_unload_field_across_a_crossing_and_one_that_does_not_loses_it() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	_place_travellers()
	harness.world().place_change_began.connect(_on_change_began_follow)
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", LIMIT), "loaded into Exploring")
	# Act
	harness.request_loading([harness.world().leave_place_task(OTHER)] as Array[LoadingTask],
			[harness.world().load_place_task(OTHER)] as Array[LoadingTask], &"exploring")
	var crossed: bool = await harness.step_until_top(&"exploring", LIMIT)
	# Assert
	assert_true(crossed, "the crossing reaches Exploring")
	_assert_travellers()


func test_an_owner_that_moves_its_record_keeps_its_field_across_a_crossing_whose_load_fails_once_and_is_retried() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	_place_travellers()
	harness.world().place_change_began.connect(_on_change_began_follow)
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", LIMIT), "loaded into Exploring")
	var task_log: Array[String] = []
	var fails: FailingOnceLoadingTask = FailingOnceLoadingTask.new(&"fails_once", task_log)
	harness.request_loading([harness.world().leave_place_task(OTHER)] as Array[LoadingTask],
			[harness.world().load_place_task(OTHER), fails] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"notice", LIMIT), "the load fails once")
	# Act
	harness.flow.mode_choices().choose(&"notice", &"try_again")
	var crossed: bool = await harness.step_until_top(&"exploring", LIMIT)
	# Assert
	assert_true(crossed, "the retried crossing reaches Exploring")
	assert_eq(_count_loaded(OTHER), 2, "b built twice")
	_assert_travellers()


func _place_travellers() -> void:
	_followers.set_place(FOLLOWER, &"follower", PLACE)
	_followers.set_field(FOLLOWER, &"follower", "loyal", true)
	_followers.set_field(FOLLOWER, &"follower", "mood", MOOD)
	_stayers.set_place(STAYER, &"stayer", PLACE)
	_stayers.set_field(STAYER, &"stayer", "loyal", true)
	_stayers.set_field(STAYER, &"stayer", "mood", MOOD)


func _assert_travellers() -> void:
	var store: Object = _harness.store
	assert_eq(store.record(FOLLOWER).get("place", &""), OTHER, "the follower's owner moved it to b")
	assert_eq(store.get_field(FOLLOWER, "mood", NO_MOOD), MOOD, "the follower keeps its lost-on-unload field")
	assert_eq(store.record(STAYER).get("place", &""), PLACE, "the stayer stays in test_place")
	assert_eq(store.get_field(STAYER, "mood", NO_MOOD), NO_MOOD, "the stayer loses its lost-on-unload field")
	assert_eq(store.get_field(STAYER, "loyal", false), true, "its kept field stays")
	assert_eq(_harness.collect_calls(), 1, "one collect")
	assert_eq(_loaded_cells(), ["b:0_0,1_0"] as Array[String], "the store counts b's cells only")
	assert_eq(_faults(), 0, "no fault")


# Criterion 4 ------------------------------------------------------------------------------------

func test_load_place_task_of_empty_reads_the_place_the_store_names_at_begin() -> void:
	# Arrange: the task is made before the store names any place
	var harness: PlaceHarness = _build()
	var from_store: LoadingTask = harness.world().load_place_task(&"")
	harness.launch([harness.load_task_for(GATE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", LIMIT), "gate_court loaded by name")
	assert_eq(_world_place(), GATE, "the store names gate_court")
	# Act: a load of a save: leave, then load the place the store names
	harness.request_loading([harness.world().leave_place_task(&"")] as Array[LoadingTask],
			[from_store] as Array[LoadingTask], &"exploring")
	var loaded: bool = await harness.step_until_top(&"exploring", LIMIT)
	# Assert
	assert_true(loaded, "the load reaches Exploring")
	assert_eq(harness.world().held_place_name(), GATE, "it loaded gate_court")
	assert_eq(_count_loaded(GATE), 2, "gate_court announced loaded twice")
	assert_eq(_faults(), 0, "no fault")


func test_load_place_task_of_empty_fails_place_unknown_when_the_store_names_no_place() -> void:
	# Arrange: a place was held, then the store was emptied (a new game's clear)
	var harness: PlaceHarness = _build()
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", LIMIT), "loaded into Exploring")
	harness.store.clear()
	var task: LoadingTask = harness.world().load_place_task(&"")
	# Act
	task.begin()
	var status: LoadingTask.Status = task.run_slice(harness.view)
	# Assert
	assert_eq(status, LoadingTask.Status.FAILED, "nothing named: FAILED")
	assert_eq(task.failure_text_key(), LoadPlaceTask.KEY_PLACE_UNKNOWN, "sys.loading.place_unknown")
	assert_eq(harness.world().held_place_name(), &"", "the held place was freed by begin(), not reloaded")


func test_place_tasks_is_one_adapter_holding_only_callables_whose_tasks_load_and_leave_the_world() -> void:
	# Arrange
	var harness: PlaceHarness = _build()
	# Act
	var places: PlaceTasks = harness.world().place_tasks()
	# Assert
	assert_true(places is WorldPlaceTasks, "a WorldPlaceTasks")
	assert_true(harness.world().place_tasks() == places, "the same adapter each call")
	if not places is WorldPlaceTasks:
		return
	var kinds: Array[String] = []
	for property: Dictionary in places.get_script().get_script_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			kinds.append("%s %s" % [property["name"], type_string(property["type"])])
	assert_eq(kinds.size(), 2, "two members: %s" % [kinds])
	for kind: String in kinds:
		assert_true(kind.ends_with(" Callable"), "only Callables: %s" % kind)
	var load: LoadingTask = places.load_place_task(PLACE)
	assert_true(load is LoadPlaceTask, "load_place_task makes a LoadPlaceTask")
	assert_true(places.leave_place_task(OTHER) is LeavePlaceTask, "leave_place_task makes a LeavePlaceTask")
	harness.launch([load] as Array[LoadingTask], &"exploring")
	assert_true(await harness.step_until_top(&"exploring", LIMIT), "the adapter's task loads the place")
	assert_eq(harness.world().held_place_name(), PLACE, "held")
	var save_and_load: SaveAndLoad = SaveAndLoad.new(harness.store, [] as Array[SaveWriter], harness.logger)
	save_and_load.bind_places(places)
	assert_true(save_and_load.places_bound(), "Save and load keeps it (App's stage 10 (e) call)")
	save_and_load.teardown()
	assert_eq(_faults(), 0, "no fault")

## Save-and-load story 001 (ADR-0005 Decision 6, Collect; Decision 2, `bind_*`; Decision 10;
## Validation 9 and 10): `SaveAndLoad` is a `CollectStep` whose `collect()` calls each
## `SaveWriter.write_to(store)` once, in the order App gave, and nothing else; `bind_places`
## keeps one `PlaceTasks`; `teardown()` drops the writers and the partner.
##
## Objects that may hold a cycle are compared to null with `assert_true(x == null, ...)`, never
## printed (tests/README.md, "Never print an object that may hold a cycle").
extends "res://tests/support/test_case.gd"

const DOOR: String = "vale/door/1"

var _sink: RecordingLogSink
var _store: WorldState


func before_each() -> void:
	_sink = RecordingLogSink.new()
	_store = WorldState.new(Log.new(RecordingLogSink.new()))
	var doors: FieldWriter = _store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	doors.set_field(DOOR, &"door", "open", true)


# A `SaveAndLoad` over the test's store and `writers`, logging into `_sink`.
func _made(writers: Array[SaveWriter]) -> SaveAndLoad:
	return SaveAndLoad.new(_store, writers, Log.new(_sink))


# Three recording writers labelled in the fixed order's shape, sharing `journal`.
func _three_writers(journal: Array[StringName]) -> Array[SaveWriter]:
	return [RecordingSaveWriter.new(&"game_flow", journal),
			RecordingSaveWriter.new(&"movement", journal),
			RecordingSaveWriter.new(&"heroes", journal)] as Array[SaveWriter]


# True when `weak` still reaches its object. A helper, so the strong temporary `get_ref()` makes
# dies with this frame and does not keep the object alive in the caller's.
func _is_held(weak: WeakRef) -> bool:
	return weak.get_ref() != null


# ---- AC 1: collect calls each writer once, in order, handing the same store -------------------

func test_collect_calls_each_writer_once_in_the_order_given() -> void:
	var journal: Array[StringName] = []
	var save_and_load: SaveAndLoad = _made(_three_writers(journal))

	save_and_load.collect()

	assert_eq(journal, [&"game_flow", &"movement", &"heroes"] as Array[StringName])


func test_collect_hands_every_writer_the_one_store() -> void:
	var journal: Array[StringName] = []
	var writers: Array[SaveWriter] = _three_writers(journal)
	var save_and_load: SaveAndLoad = _made(writers)

	save_and_load.collect()

	for writer: SaveWriter in writers:
		var handed: Array[WorldState] = (writer as RecordingSaveWriter).stores_handed
		assert_eq(handed.size(), 1, "one write_to per writer")
		assert_true(handed.size() == 1 and handed[0] == _store, "the store App gave")


func test_collect_does_nothing_else_no_log_no_store_change_no_signal() -> void:
	var journal: Array[StringName] = []
	var save_and_load: SaveAndLoad = _made(_three_writers(journal))
	var dump_before: String = _store.dump()
	var report_before: Array[String] = _store.report()

	save_and_load.collect()

	assert_eq(_sink.entries.size(), 0, "nothing logged, no fault")
	assert_eq(_store.dump(), dump_before, "the store is unchanged (no clear, no write)")
	assert_eq(_store.report(), report_before)
	var script: Script = save_and_load.get_script() as Script
	assert_eq(script.get_script_signal_list(), [], "SaveAndLoad declares no signal to emit")


func test_a_second_collect_appends_the_same_three_again() -> void:
	var journal: Array[StringName] = []
	var save_and_load: SaveAndLoad = _made(_three_writers(journal))

	save_and_load.collect()
	save_and_load.collect()

	assert_eq(journal, [&"game_flow", &"movement", &"heroes",
			&"game_flow", &"movement", &"heroes"] as Array[StringName])
	assert_eq(_sink.fault_count(), 0)


func test_the_writers_are_kept_in_the_order_app_gave_even_if_its_array_changes() -> void:
	var journal: Array[StringName] = []
	var writers: Array[SaveWriter] = _three_writers(journal)
	var save_and_load: SaveAndLoad = _made(writers)
	writers.reverse()
	writers.clear()

	save_and_load.collect()

	assert_eq(journal, [&"game_flow", &"movement", &"heroes"] as Array[StringName])


func test_a_null_writer_logs_one_fault_when_made_and_the_rest_are_collected_in_order() -> void:
	var journal: Array[StringName] = []
	var writers: Array[SaveWriter] = _three_writers(journal)
	writers.insert(1, null)

	var save_and_load: SaveAndLoad = _made(writers)
	save_and_load.collect()

	assert_eq(_sink.fault_count(), 1, "the null is App's misuse")
	assert_eq(journal, [&"game_flow", &"movement", &"heroes"] as Array[StringName])


# ---- AC 2: no writers, nothing; SaveAndLoad is a CollectStep --------------------------------

func test_collect_with_no_writers_does_nothing_and_logs_nothing() -> void:
	var save_and_load: SaveAndLoad = _made([] as Array[SaveWriter])
	var dump_before: String = _store.dump()

	save_and_load.collect()

	assert_eq(_sink.entries.size(), 0)
	assert_eq(_store.dump(), dump_before)


func test_save_and_load_is_a_collect_step() -> void:
	var step: CollectStep = _made([] as Array[SaveWriter])

	assert_true(step is SaveAndLoad)
	assert_true(_made([] as Array[SaveWriter]) is CollectStep)


# ---- AC 3: bind_places once; a second call or null logs one fault and binds nothing ---------

func test_bind_places_keeps_the_partner() -> void:
	var save_and_load: SaveAndLoad = _made([] as Array[SaveWriter])
	assert_false(save_and_load.places_bound(), "nothing bound yet")

	save_and_load.bind_places(RecordingPlaceTasks.new())

	assert_true(save_and_load.places_bound())
	assert_eq(_sink.fault_count(), 0)


func test_a_second_bind_logs_one_fault_and_the_first_is_kept() -> void:
	var save_and_load: SaveAndLoad = _made([] as Array[SaveWriter])
	var first: RecordingPlaceTasks = RecordingPlaceTasks.new()
	var second: RecordingPlaceTasks = RecordingPlaceTasks.new()
	var first_weak: WeakRef = weakref(first)
	var second_weak: WeakRef = weakref(second)
	save_and_load.bind_places(first)

	save_and_load.bind_places(second)
	first = null
	second = null

	assert_eq(_sink.fault_count(), 1, "one fault for the second bind")
	assert_true(save_and_load.places_bound())
	assert_true(_is_held(first_weak), "the first partner is still held")
	assert_false(_is_held(second_weak), "the second was not kept")


func test_bind_places_null_logs_one_fault_and_binds_nothing() -> void:
	var save_and_load: SaveAndLoad = _made([] as Array[SaveWriter])

	save_and_load.bind_places(null)

	assert_eq(_sink.fault_count(), 1)
	assert_false(save_and_load.places_bound())


func test_asking_places_bound_changes_nothing() -> void:
	var save_and_load: SaveAndLoad = _made([] as Array[SaveWriter])
	var places: RecordingPlaceTasks = RecordingPlaceTasks.new()
	save_and_load.bind_places(places)

	save_and_load.places_bound()
	save_and_load.places_bound()

	assert_eq(places.leave_calls.size() + places.load_calls.size(), 0, "the partner is not called")
	assert_eq(_sink.entries.size(), 0)


# ---- AC 4: teardown drops the writers and the partner, and is safe twice --------------------

func test_teardown_drops_the_writers_and_the_bound_place_tasks() -> void:
	var journal: Array[StringName] = []
	var writers: Array[SaveWriter] = _three_writers(journal)
	var weak_writers: Array[WeakRef] = []
	for writer: SaveWriter in writers:
		weak_writers.append(weakref(writer))
	var places: RecordingPlaceTasks = RecordingPlaceTasks.new()
	var weak_places: WeakRef = weakref(places)
	var save_and_load: SaveAndLoad = _made(writers)
	save_and_load.bind_places(places)
	writers.clear()
	places = null
	assert_true(_is_held(weak_places), "held while bound")

	save_and_load.teardown()

	for weak: WeakRef in weak_writers:
		assert_false(_is_held(weak), "a writer is dropped")
	assert_false(_is_held(weak_places), "the place tasks are dropped")
	assert_false(save_and_load.places_bound())


func test_a_collect_after_teardown_calls_no_writer() -> void:
	var journal: Array[StringName] = []
	var save_and_load: SaveAndLoad = _made(_three_writers(journal))

	save_and_load.teardown()
	save_and_load.collect()

	assert_eq(journal, [] as Array[StringName])


func test_a_second_teardown_does_nothing_and_logs_nothing() -> void:
	var save_and_load: SaveAndLoad = _made(_three_writers([] as Array[StringName]))
	save_and_load.bind_places(RecordingPlaceTasks.new())

	save_and_load.teardown()
	save_and_load.teardown()

	assert_false(save_and_load.places_bound())
	assert_eq(_sink.entries.size(), 0)

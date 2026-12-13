## World-state story 009 (ADR-0003 Decision 12, "A new game clears the store in place"; Key
## Interfaces `clear()`, `loaded(report: LoadResult)`, `LoadResult`; Validation Criterion 14, its
## `clear()` half): `clear()` empties the one store in place, keeps its field table, required
## fields and writers, and emits `loaded` once with an empty `LoadResult`.
extends "res://tests/support/test_case.gd"

const DOOR: String = "gorge/door/1"
const WOLF: String = "gorge/wolf/1"
const PARTY: String = "game/party"
const SEED: String = "game/chance"


## A store where `chance` owns `master_seed` (required), `doors` owns `door` (`open` KEPT,
## `ajar` UNLOAD) and `wolf` (`hp` KEPT), and `items` owns `item` (`count` KEPT). It holds a door
## record, a removed wolf, one made item from `game/party`, a counted cell of `gorge` and one
## report line. Returns [store, chance, doors, items].
func _filled(sink: RecordingLogSink) -> Array:
	var store: WorldState = WorldState.new(Log.new(sink))
	var chance: FieldWriter = store.register(&"chance", "master_seed", StateClass.KEPT, TYPE_INT,
			[0, ChanceStreams.MASTER_SEED_MAX])
	store.require(SEED, "master_seed")
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	doors.register(&"door", "ajar", StateClass.UNLOAD, TYPE_BOOL)
	doors.register(&"wolf", "hp", StateClass.KEPT, TYPE_INT)
	var items: FieldWriter = store.register(&"item", "count", StateClass.KEPT, TYPE_INT)
	chance.set_field(SEED, &"chance", "master_seed", 42)
	doors.set_field(DOOR, &"door", "open", true)
	doors.set_field(DOOR, &"door", "ajar", true)
	doors.remove(WOLF, &"wolf")
	items.make(PARTY, &"party", "drop", &"item")
	store.cell_loaded(&"gorge", "c0")
	doors.set_field(DOOR, &"door", "open", 7)  # refused: one report line, one fault
	return [store, chance, doors, items]


## Every listener call `loaded` makes, recorded into `heard`.
func _listen(store: WorldState, heard: Array) -> void:
	store.loaded.connect(func(report: LoadResult) -> void: heard.append(report))


# ---- AC 1: the same object is emptied; the table and writers stay ------------------------------

func test_clear_empties_records_marks_counts_cells_and_report_of_the_same_object() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _filled(sink)
	var store: WorldState = made[0]
	var held: WorldState = store
	assert_eq(store.report().size(), 1, "the fixture holds one report line")
	assert_eq(store.made_counts(), {PARTY: 1}, "the fixture holds one made count")
	var faults_before: int = sink.fault_count()

	store.clear()

	assert_true(held == store, "the reference taken first is the cleared store")
	for kind: StringName in [&"chance", &"door", &"wolf", &"item"]:
		assert_eq(held.ids_by_kind(kind), [] as Array[String], "no record or mark of %s" % kind)
	assert_eq(held.record(DOOR), {}, "no door record")
	assert_false(held.is_removed(WOLF), "no removal mark")
	assert_eq(held.ids_in_place(&"gorge"), [] as Array[String])
	assert_eq(held.made_counts(), {}, "no made counts")
	assert_eq(held.report(), [] as Array[String], "an empty report")
	assert_eq(sink.fault_count(), faults_before, "clear logs no fault")
	held.cell_unloaded(&"gorge", "c0")
	assert_eq(sink.fault_count(), faults_before + 1, "the counted cell is no longer counted")


func test_clear_keeps_the_field_table_and_the_required_fields() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _filled(sink)[0]
	var table: Dictionary = store.field_table()
	var required: Array = store.required_fields()

	store.clear()

	assert_eq(store.field_table(), table, "the field table is unchanged")
	assert_eq(store.required_fields(), required, "the required fields are unchanged")
	assert_eq(store.required_fields(), [[SEED, "master_seed"]])


func test_a_writer_made_before_clear_still_writes_its_own_kinds() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _filled(sink)
	var store: WorldState = made[0]
	var chance: FieldWriter = made[1]
	var doors: FieldWriter = made[2]
	var items: FieldWriter = made[3]
	var faults_before: int = sink.fault_count()

	store.clear()

	assert_true(chance.set_field(SEED, &"chance", "master_seed", 7), "chance writes after clear")
	assert_true(doors.set_field(DOOR, &"door", "open", false), "doors writes after clear")
	assert_true(doors.set_field(WOLF, &"wolf", "hp", 3), "a removed id is writable after clear")
	assert_eq(items.make(PARTY, &"party", "drop", &"item"), PARTY + "#drop#1",
			"the maker's count starts again")
	assert_true(store.is_owned_by(&"door", doors), "ownership is kept")
	assert_false(chance.set_field(DOOR, &"door", "open", true), "a foreign kind is still refused")
	assert_eq(store.get_field(SEED, "master_seed", -1), 7)
	assert_eq(sink.fault_count(), faults_before + 1, "only the foreign write faulted")


func test_a_kind_registered_before_clear_cannot_be_registered_again_after_it() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _filled(sink)[0]
	store.clear()
	var faults_before: int = sink.fault_count()

	var again: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)

	assert_true(again == null, "the table survives clear, so the kind is still taken")
	assert_eq(sink.fault_count(), faults_before + 1)


# ---- AC 2: `loaded` once per clear, with an empty report; no other call emits it --------------

func test_one_clear_emits_loaded_once_with_an_empty_load_result() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _filled(sink)[0]
	var heard: Array = []
	_listen(store, heard)

	store.clear()

	assert_eq(heard.size(), 1, "loaded emitted once")
	if heard.size() != 1:
		return
	var report: LoadResult = heard[0]
	assert_true(report != null, "the argument is a LoadResult")
	assert_eq(report.result, LoadResult.Result.EMPTY, "no save was read")
	assert_eq(report.copy, "")
	assert_eq(report.migrated_from, 0)
	assert_eq(report.newer_format, 0)
	assert_eq(report.report, [] as Array[String], "an empty report")


func test_the_store_is_already_empty_when_loaded_is_heard() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _filled(sink)[0]
	var seen: Array = []
	# A weak reference: the store holds this listener, so a strong one would be a cycle.
	var weak: WeakRef = weakref(store)
	store.loaded.connect(func(_report: LoadResult) -> void:
		seen.append((weak.get_ref() as WorldState).get_field(DOOR, "open", false)))

	store.clear()

	assert_eq(seen, [false], "a holder reading on loaded reads its default")


func test_two_clears_emit_loaded_twice_each_with_its_own_empty_result() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _filled(sink)[0]
	var heard: Array = []
	_listen(store, heard)

	store.clear()
	store.clear()

	assert_eq(heard.size(), 2, "loaded emitted twice")
	if heard.size() == 2:
		assert_false(heard[0] == heard[1], "each clear sends a new LoadResult")


func test_no_other_call_of_the_store_or_its_writers_emits_loaded() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var heard: Array = []
	_listen(store, heard)

	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	doors.register(&"door", "ajar", StateClass.UNLOAD, TYPE_BOOL)
	doors.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)
	doors.register(&"item", "count", StateClass.KEPT, TYPE_INT)
	store.require("game/door", "open")
	doors.set_field(DOOR, &"door", "open", true)
	doors.set_field(DOOR, &"door", "ajar", true)
	doors.set_field("gorge/lever/1", &"lever", "pulled", true)
	doors.clear_field(DOOR, "ajar")
	var made_id: String = doors.make(PARTY, &"party", "drop", &"item")
	doors.set_place(made_id, &"item", &"vale")
	doors.remove("gorge/item/ring", &"item")
	var lever_kinds: Array[StringName] = [&"lever"]
	doors.rest(lever_kinds)
	store.cell_loaded(&"gorge", "c0")
	store.cell_unloaded(&"gorge", "c0")
	store.unload_place(&"vale")
	store.get_field(DOOR, "open", false)
	store.ids_by_kind(&"door")
	store.ids_in_place(&"gorge")
	store.is_removed("gorge/item/ring")
	store.record(DOOR)
	store.field_table()
	store.required_fields()
	store.made_counts()
	store.report()
	store.dump()

	assert_eq(heard.size(), 0, "only clear emits loaded")
	assert_eq(sink.fault_count(), 0, "the calls were all good ones")


# ---- AC 3: `LoadResult` ----------------------------------------------------------------------

func test_load_result_is_a_global_ref_counted_class() -> void:
	var found: bool = false
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if entry["class"] == &"LoadResult":
			found = true
			assert_eq(entry["base"], &"RefCounted", "LoadResult extends RefCounted")
	assert_true(found, "LoadResult is a global class_name")
	var made: LoadResult = LoadResult.new()
	assert_true(made is RefCounted)


func test_load_result_names_four_results_and_defaults_to_an_empty_read() -> void:
	var results: Array = [LoadResult.Result.LOADED, LoadResult.Result.EMPTY,
			LoadResult.Result.NEWER, LoadResult.Result.REFUSED]
	var distinct: Dictionary = {}
	for result: int in results:
		distinct[result] = true
	var made: LoadResult = LoadResult.new()

	assert_eq(distinct.size(), 4, "four distinct results")
	assert_eq(LoadResult.Result.size(), 4, "and no other")
	assert_eq(made.result, LoadResult.Result.EMPTY)
	assert_eq(made.copy, "")
	assert_eq(made.migrated_from, 0)
	assert_eq(made.newer_format, 0)
	assert_eq(made.report.get_typed_builtin(), TYPE_STRING, "report lines are Array[String]")
	assert_true(made.report.is_empty())


func test_the_loaded_signal_names_load_result_as_its_one_argument() -> void:
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var args: Array = []
	for entry: Dictionary in store.get_signal_list():
		if entry["name"] == &"loaded":
			args = entry["args"]
	assert_eq(args.size(), 1, "loaded has one argument")
	if args.size() == 1:
		assert_eq(args[0]["name"], "report")
		assert_eq(args[0]["class_name"], &"LoadResult")

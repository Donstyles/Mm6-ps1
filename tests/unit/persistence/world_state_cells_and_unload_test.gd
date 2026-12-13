## World-state story 008 (ADR-0003 Decision 3, "Lost on unload"; Key Interfaces `cell_loaded`,
## `cell_unloaded`, `unload_place`; Validation Criterion 13, its cell half; ADR-0008 Decision 9):
## the store counts each place's loaded cells and clears a place's lost-on-unload state only when
## its last cell unloads. A record whose kind has only lost-on-unload fields is removed then.
extends "res://tests/support/test_case.gd"

const WOLF: String = "gorge/wolf/1"
const STOOD: Vector3 = Vector3(4.0, 0.5, -3.0)
const GORGE_CELLS: Array[String] = ["c0", "c1", "c2"]


## A store where writer A owns `wolf` (`stood` UNLOAD, `wounds` KEPT), `summon` (`stood` and
## `hp`, both UNLOAD) and `item` (`count` KEPT), and writer B owns `door` (`open` KEPT, `ajar`
## UNLOAD). `gorge/wolf/1` has both fields set. Returns [store, a, b].
func _store(sink: RecordingLogSink) -> Array:
	var store: WorldState = WorldState.new(Log.new(sink))
	var a: FieldWriter = store.register(&"wolf", "stood", StateClass.UNLOAD, TYPE_VECTOR3)
	a.register(&"wolf", "wounds", StateClass.KEPT, TYPE_INT)
	a.register(&"summon", "stood", StateClass.UNLOAD, TYPE_VECTOR3)
	a.register(&"summon", "hp", StateClass.UNLOAD, TYPE_INT)
	a.register(&"item", "count", StateClass.KEPT, TYPE_INT)
	var b: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	b.register(&"door", "ajar", StateClass.UNLOAD, TYPE_BOOL)
	a.set_field(WOLF, &"wolf", "stood", STOOD)
	a.set_field(WOLF, &"wolf", "wounds", 2)
	return [store, a, b]


func _load_cells(store: WorldState, place: StringName, cells: Array[String]) -> void:
	for cell: String in cells:
		store.cell_loaded(place, cell)


## Every record and mark a holder can read, by kind.
func _snapshot(store: WorldState) -> Dictionary:
	var records: Dictionary = {}
	for kind: StringName in store.field_table():
		for id: String in store.ids_by_kind(kind):
			records[id] = [store.record(id), store.is_removed(id)]
	return records


# ---- AC 1: the place, not the cell, is the unit ------------------------------------------------

func test_lost_on_unload_state_stays_until_the_last_cell_of_its_place_unloads() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	_load_cells(store, &"gorge", GORGE_CELLS)

	store.cell_unloaded(&"gorge", "c0")
	store.cell_unloaded(&"gorge", "c1")
	var after_two: Variant = store.get_field(WOLF, "stood", Vector3.ZERO)
	store.cell_unloaded(&"gorge", "c2")

	assert_eq(after_two, STOOD, "stood after two of three cells unloaded")
	assert_eq(store.get_field(WOLF, "stood", Vector3.ZERO), Vector3.ZERO, "stood after the last")
	assert_eq(store.get_field(WOLF, "wounds", 0), 2, "wounds kept")
	assert_eq(store.record(WOLF).get("place"), &"gorge", "a mixed kind's record stays")
	assert_eq(sink.fault_count(), 0)


func test_cells_coming_and_going_within_a_place_clear_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	_load_cells(store, &"gorge", GORGE_CELLS)

	store.cell_unloaded(&"gorge", "c0")
	store.cell_loaded(&"gorge", "c0")
	store.cell_unloaded(&"gorge", "c1")
	store.cell_unloaded(&"gorge", "c2")

	assert_eq(store.get_field(WOLF, "stood", Vector3.ZERO), STOOD)
	store.cell_unloaded(&"gorge", "c0")
	assert_eq(store.get_field(WOLF, "stood", Vector3.ZERO), Vector3.ZERO)


# ---- AC 2: a kind with only lost-on-unload fields is removed; other places untouched ------------

func test_last_cell_unloading_removes_only_unload_kinds_and_leaves_other_places() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var b: FieldWriter = made[2]
	var summon: String = a.make("gorge/creature/shaman", &"creature", "summon", &"summon")
	a.set_place(summon, &"summon", &"gorge")
	a.set_field(summon, &"summon", "stood", STOOD)
	a.set_field(summon, &"summon", "hp", 7)
	var drop: String = a.make("game/party", &"party", "drop", &"item")
	a.set_place(drop, &"item", &"vale")
	a.set_field(drop, &"item", "count", 3)
	b.set_field("vale/door/1", &"door", "open", true)
	b.set_field("vale/door/1", &"door", "ajar", true)
	b.set_field("gorge/door/1", &"door", "ajar", true)
	var counts: Dictionary = store.made_counts()
	var vale: Dictionary = {}
	for id: String in store.ids_in_place(&"vale"):
		vale[id] = store.record(id)
	store.cell_loaded(&"gorge", "c0")

	store.cell_unloaded(&"gorge", "c0")

	assert_eq(summon, "gorge/creature/shaman#summon#1")
	assert_eq(store.ids_by_kind(&"summon"), [] as Array[String])
	assert_eq(store.record(summon), {})
	assert_false(store.is_removed(summon), "an unload leaves no removal mark")
	assert_eq(store.record("gorge/door/1"), {"kind": &"door", "place": &"gorge", "kept": {},
			"rest": {}, "unload": {}}, "a mixed kind's emptied record stays")
	var vale_after: Dictionary = {}
	for id: String in store.ids_in_place(&"vale"):
		vale_after[id] = store.record(id)
	assert_eq(vale_after, vale, "every record of vale reads as before")
	assert_eq(vale.size(), 2)
	assert_eq(store.made_counts(), counts, "the counts are kept for good")
	assert_eq(sink.fault_count(), 0)


func test_unload_never_clears_unplaced_records_or_removal_marks() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var loose: String = a.make("gorge/creature/shaman", &"creature", "summon", &"summon")
	a.set_field(loose, &"summon", "hp", 4)
	a.remove("gorge/wolf/9", &"wolf")
	a.remove("gorge/creature/shaman#summon#5", &"summon")
	store.cell_loaded(&"gorge", "c0")

	store.cell_unloaded(&"gorge", "c0")

	assert_eq(store.get_field(loose, "hp", 0), 4, "a record with place &\"\" is never cleared")
	assert_true(store.is_removed("gorge/wolf/9"), "a wolf's removal mark stays")
	assert_true(store.is_removed("gorge/creature/shaman#summon#5"), "a summon's mark stays")


# ---- AC 3: a cell counted twice counts once -------------------------------------------------------

func test_cell_loaded_twice_counts_once_with_no_fault() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.set_field("p/wolf/1", &"wolf", "stood", STOOD)

	store.cell_loaded(&"p", "c0")
	store.cell_loaded(&"p", "c0")
	var faults: int = sink.fault_count()
	store.cell_unloaded(&"p", "c0")

	assert_eq(faults, 0, "faults after the second cell_loaded")
	assert_eq(store.get_field("p/wolf/1", "stood", Vector3.ZERO), Vector3.ZERO)
	assert_eq(sink.fault_count(), 0)


# ---- AC 4: an uncounted cell is a fault; unload_place called directly ----------------------------

func test_cell_unloaded_of_an_uncounted_cell_logs_one_fault_and_clears_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	store.cell_loaded(&"gorge", "c0")
	var before: Dictionary = _snapshot(store)

	store.cell_unloaded(&"gorge", "c9")

	assert_eq(sink.fault_count(), 1)
	assert_eq(_snapshot(store), before)
	store.cell_unloaded(&"gorge", "c0")
	assert_eq(store.get_field(WOLF, "stood", Vector3.ZERO), Vector3.ZERO, "c0 still counted")
	assert_eq(sink.fault_count(), 1)


func test_cell_unloaded_of_a_place_never_loaded_logs_one_fault_and_clears_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var before: Dictionary = _snapshot(store)

	store.cell_unloaded(&"gorge", "c0")

	assert_eq(sink.fault_count(), 1)
	assert_eq(_snapshot(store), before)


func test_unload_place_clears_the_place_and_empties_its_cell_count() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	_load_cells(store, &"gorge", GORGE_CELLS)

	store.unload_place(&"gorge")

	assert_eq(store.get_field(WOLF, "stood", Vector3.ZERO), Vector3.ZERO)
	assert_eq(store.get_field(WOLF, "wounds", 0), 2)
	assert_eq(sink.fault_count(), 0)
	store.cell_unloaded(&"gorge", "c1")
	assert_eq(sink.fault_count(), 1, "c1 is no longer counted")


func test_places_count_their_cells_apart() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.set_field("vale/wolf/1", &"wolf", "stood", STOOD)
	store.cell_loaded(&"gorge", "c0")
	store.cell_loaded(&"vale", "c0")

	store.cell_unloaded(&"vale", "c0")

	assert_eq(store.get_field("vale/wolf/1", "stood", Vector3.ZERO), Vector3.ZERO)
	assert_eq(store.get_field(WOLF, "stood", Vector3.ZERO), STOOD)
	assert_eq(sink.fault_count(), 0)


func test_a_place_that_cannot_be_named_is_refused_with_one_fault_each() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var loose: String = a.make("game/party", &"party", "summon", &"summon")
	a.set_field(loose, &"summon", "hp", 1)
	var before: Dictionary = _snapshot(store)

	store.cell_loaded(&"", "c0")
	store.cell_unloaded(&"", "c0")
	store.unload_place(&"")
	store.unload_place(&"game")
	store.cell_loaded(&"gorge", "")

	assert_eq(sink.fault_count(), 5)
	assert_eq(_snapshot(store), before)

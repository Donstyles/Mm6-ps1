## World-state story 004 (ADR-0003 Decision 1, the three id forms and the record; Implementation
## Guidelines, ids and made-ness; Key Interfaces `get_field`, `ids_by_kind`, `ids_in_place`):
## the store takes only placed, made and game-wide ids, gives each record its kind and place, and
## answers its reads in a fixed order without changing anything.
extends "res://tests/support/test_case.gd"

## Ids of each of the three forms the store must accept (criterion 1, and a nested made id from
## the id-form ruling).
const GOOD_IDS: Array[String] = [
	"gorge/shrine/head_of_the_fall",
	"game/party",
	"game/party/hero/2",
	"game/party#drop#3",
	"gorge/creature/shaman#summon#2#summon#1",
	"gorge/a",
	"game/party#drop_2#10",
]
## Ids the store must refuse: criterion 1's list, then further cases of the id-form ruling.
const BAD_IDS: Array[String] = [
	"", "gorge", "/gorge/a", "gorge/a/", "gorge//a", "game", "game#drop#1", "gorge/a#drop",
	"gorge/a#drop#0", "gorge/a#drop#x", "gorge/a#Drop#1",
	"game/", "gorge/a#drop#01", "gorge/a##1", "#drop#1", "gorge/a#drop#1#", "gorge/a#dr-op#1",
	"gorge/a#drop#-1", "gorge#drop#1",
]


## A store where kind `probe` has one field of each class and writer `probe` owns it.
func _store(sink: RecordingLogSink) -> Array:
	var store: WorldState = WorldState.new(Log.new(sink))
	var writer: FieldWriter = store.register(&"probe", "k", StateClass.KEPT, TYPE_INT)
	writer.register(&"probe", "r", StateClass.REST, TYPE_INT)
	writer.register(&"probe", "u", StateClass.UNLOAD, TYPE_INT)
	return [store, writer]


## A store holding criterion 3's records: three doors and a lever.
func _doors_and_lever(sink: RecordingLogSink) -> WorldState:
	var store: WorldState = WorldState.new(Log.new(sink))
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	doors.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)
	doors.set_field("gorge/door/2", &"door", "open", true)
	doors.set_field("gorge/door/1", &"door", "open", true)
	doors.set_field("vale/door/1", &"door", "open", false)
	doors.set_field("gorge/lever/1", &"lever", "pulled", true)
	return store


func _strings(values: Array) -> Array[String]:
	var out: Array[String] = []
	out.assign(values)
	return out


## Everything a holder can read of `store`, for a before-and-after check (stands in for the
## canonical dump until story 010).
func _snapshot(store: WorldState) -> Dictionary:
	var by_kind: Dictionary = {}
	var records: Dictionary = {}
	for kind: StringName in store.field_table():
		var ids: Array[String] = store.ids_by_kind(kind)
		by_kind[kind] = ids
		for id: String in ids:
			records[id] = store.record(id)
	return {"table": store.field_table(), "by_kind": by_kind, "records": records,
			"report": store.report(), "required": store.required_fields()}


# ---- AC 1: the three id forms are taken; every other id is refused by name ---------------------

func test_set_field_accepts_each_well_formed_id() -> void:
	for id: String in GOOD_IDS:
		var sink: RecordingLogSink = RecordingLogSink.new()
		var made: Array = _store(sink)
		var store: WorldState = made[0]
		var writer: FieldWriter = made[1]

		var accepted: bool = writer.set_field(id, &"probe", "k", 1)

		assert_true(accepted, "refused '%s'" % id)
		assert_eq(store.record(id)["kept"], {"k": 1}, "record of '%s'" % id)
		assert_eq(sink.fault_count(), 0, "faults for '%s'" % id)
		assert_eq(store.report(), [] as Array[String], "report for '%s'" % id)


func test_set_field_refuses_each_malformed_id_by_name_and_changes_nothing() -> void:
	for id: String in BAD_IDS:
		var sink: RecordingLogSink = RecordingLogSink.new()
		var made: Array = _store(sink)
		var store: WorldState = made[0]
		var writer: FieldWriter = made[1]
		writer.set_field("gorge/probe/1", &"probe", "k", 1)
		var before: Dictionary = _snapshot(store)

		var accepted: bool = writer.set_field(id, &"probe", "k", 2)

		assert_false(accepted, "accepted '%s'" % id)
		assert_eq(store.record(id), {}, "record made for '%s'" % id)
		assert_eq(store.report().size(), 1, "report lines for '%s'" % id)
		if store.report().size() == 1:
			assert_true(store.report()[0].contains("'%s'" % id),
					"report names '%s': %s" % [id, store.report()])
		assert_eq(sink.fault_count(), 1, "faults for '%s'" % id)
		var after: Dictionary = _snapshot(store)
		after["report"] = before["report"]
		assert_eq(after, before, "store changed by '%s'" % id)


# ---- AC 2: a record's kind and place ------------------------------------------------------------

func test_placed_record_takes_its_kind_and_its_id_place() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)

	doors.set_field("gorge/door/1", &"door", "open", true)

	var record: Dictionary = store.record("gorge/door/1")
	assert_eq(record["kind"], &"door")
	assert_eq(record["place"], &"gorge")


func test_made_and_game_wide_records_have_empty_place_before_set_place() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var items: FieldWriter = store.register(&"item", "count", StateClass.KEPT, TYPE_INT)
	items.register(&"party", "gold", StateClass.KEPT, TYPE_INT)

	items.set_field("game/party", &"party", "gold", 5)
	items.set_field("game/party#drop#3", &"item", "count", 1)
	items.set_field("gorge/creature/shaman#drop#1", &"item", "count", 1)

	assert_eq(store.record("game/party")["place"], &"")
	assert_eq(store.record("game/party#drop#3")["place"], &"")
	assert_eq(store.record("gorge/creature/shaman#drop#1")["place"], &"")
	assert_eq(typeof(store.record("game/party")["place"]), TYPE_STRING_NAME)


# ---- AC 3: ids_by_kind and ids_in_place, sorted, as new arrays ----------------------------------

func test_ids_by_kind_lists_ids_of_that_kind_sorted() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _doors_and_lever(sink)

	assert_eq(store.ids_by_kind(&"door"),
			_strings(["gorge/door/1", "gorge/door/2", "vale/door/1"]))
	assert_eq(store.ids_by_kind(&"lever"), _strings(["gorge/lever/1"]))


func test_ids_in_place_lists_ids_of_that_place_sorted() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _doors_and_lever(sink)

	assert_eq(store.ids_in_place(&"gorge"),
			_strings(["gorge/door/1", "gorge/door/2", "gorge/lever/1"]))
	assert_eq(store.ids_in_place(&"vale"), _strings(["vale/door/1"]))


func test_ids_sort_by_code_point_not_by_number() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	for id: String in ["gorge/door/2", "gorge/door/10", "gorge/Door/3", "gorge/door/1"]:
		doors.set_field(id, &"door", "open", true)

	var expected: Array[String] = _strings(
			["gorge/Door/3", "gorge/door/1", "gorge/door/10", "gorge/door/2"])
	assert_eq(store.ids_by_kind(&"door"), expected)
	assert_eq(store.ids_in_place(&"gorge"), expected)


func test_kind_or_place_with_no_record_gives_empty_array() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _doors_and_lever(sink)

	assert_eq(store.ids_by_kind(&"chest"), [] as Array[String])
	assert_eq(store.ids_in_place(&"marsh"), [] as Array[String])
	assert_eq(sink.fault_count(), 0)


func test_ids_in_place_never_lists_unplaced_made_or_game_wide_records() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var items: FieldWriter = store.register(&"item", "count", StateClass.KEPT, TYPE_INT)
	items.set_field("game/party#drop#1", &"item", "count", 1)
	items.set_field("gorge/creature/shaman#drop#1", &"item", "count", 1)
	items.set_field("game/stash", &"item", "count", 1)

	assert_eq(store.ids_in_place(&""), [] as Array[String])
	assert_eq(store.ids_in_place(&"gorge"), [] as Array[String])
	assert_eq(store.ids_in_place(&"game"), [] as Array[String])
	assert_eq(store.ids_by_kind(&"item"),
			_strings(["game/party#drop#1", "game/stash", "gorge/creature/shaman#drop#1"]))


func test_each_ids_call_returns_new_array_caller_may_change() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _doors_and_lever(sink)

	var by_kind: Array[String] = store.ids_by_kind(&"door")
	by_kind.clear()
	by_kind.append("marsh/door/9")
	var in_place: Array[String] = store.ids_in_place(&"gorge")
	in_place.reverse()
	in_place.append("gorge/door/9")

	assert_eq(store.ids_by_kind(&"door"),
			_strings(["gorge/door/1", "gorge/door/2", "vale/door/1"]))
	assert_eq(store.ids_in_place(&"gorge"),
			_strings(["gorge/door/1", "gorge/door/2", "gorge/lever/1"]))
	assert_eq(store.record("marsh/door/9"), {})


# ---- AC 4: get_field --------------------------------------------------------------------------

func test_get_field_gives_set_value_else_caller_default() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	doors.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)
	doors.set_field("gorge/door/1", &"door", "open", true)

	assert_eq(store.get_field("gorge/door/1", "open", false), true)
	assert_eq(store.get_field("gorge/door/2", "open", false), false)
	assert_eq(store.get_field("gorge/door/1", "locked", false), false)
	assert_eq(store.get_field("gorge/door/1", "locked", true), true)
	assert_eq(sink.fault_count(), 0)


func test_get_field_reads_each_class_table() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var writer: FieldWriter = made[1]
	writer.set_field("gorge/probe/1", &"probe", "k", 1)
	writer.set_field("gorge/probe/1", &"probe", "r", 2)
	writer.set_field("gorge/probe/1", &"probe", "u", 3)

	assert_eq([store.get_field("gorge/probe/1", "k", 0), store.get_field("gorge/probe/1", "r", 0),
			store.get_field("gorge/probe/1", "u", 0)], [1, 2, 3])
	assert_eq(sink.fault_count(), 0)


func test_get_field_not_registered_for_record_kind_gives_default_and_one_fault() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	doors.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)
	doors.set_field("gorge/door/1", &"door", "open", true)

	var value: Variant = store.get_field("gorge/door/1", "pulled", "fallback")

	assert_eq(value, "fallback")
	assert_eq(sink.fault_count(), 1)
	assert_true(String(sink.entries[0][2]).contains("pulled"), str(sink.entries))


func test_reads_change_nothing_in_the_store() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _doors_and_lever(sink)
	var before: Dictionary = _snapshot(store)

	store.get_field("gorge/door/1", "open", false)
	store.get_field("gorge/door/3", "open", false)
	store.get_field("gorge/door/1", "pulled", false)
	store.get_field("", "open", false)
	store.ids_by_kind(&"door")
	store.ids_by_kind(&"chest")
	store.ids_in_place(&"gorge")
	store.ids_in_place(&"marsh")

	assert_eq(_snapshot(store), before)
	assert_eq(store.record("gorge/door/3"), {})

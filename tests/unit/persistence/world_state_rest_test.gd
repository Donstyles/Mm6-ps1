## World-state story 007 (ADR-0003 Decision 3, "Reset on rest"; Key Interfaces
## `FieldWriter.rest(kinds)`): `rest(kinds)` clears the reset-on-rest fields of the named kinds,
## each registered through the writer, and nothing else: not kept or lost-on-unload fields, not
## other kinds, not the makers' counts. A list naming a foreign kind is refused whole.
extends "res://tests/support/test_case.gd"

const WOLF_1: String = "gorge/creature/wolf_1"
const WOLF_2: String = "vale/creature/wolf_2"
const SHRINE: String = "gorge/shrine/1"
const LEVER: String = "gorge/lever/1"
const STOOD: Vector3 = Vector3(1.5, 0.0, -2.0)


## A store where writer A owns `creature` (`dead` REST, `slain_for_good` KEPT, `stood` UNLOAD)
## and `shrine` (`used` REST), and writer B owns `lever` (`pulled` REST). Two creatures have all
## three fields set, the shrine is used, the lever pulled, and A has made one thing.
## Returns [store, a, b].
func _store(sink: RecordingLogSink) -> Array:
	var store: WorldState = WorldState.new(Log.new(sink))
	var a: FieldWriter = store.register(&"creature", "dead", StateClass.REST, TYPE_BOOL)
	a.register(&"creature", "slain_for_good", StateClass.KEPT, TYPE_BOOL)
	a.register(&"creature", "stood", StateClass.UNLOAD, TYPE_VECTOR3)
	a.register(&"shrine", "used", StateClass.REST, TYPE_BOOL)
	var b: FieldWriter = store.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)
	for id: String in [WOLF_1, WOLF_2]:
		a.set_field(id, &"creature", "dead", true)
		a.set_field(id, &"creature", "slain_for_good", true)
		a.set_field(id, &"creature", "stood", STOOD)
	a.set_field(SHRINE, &"shrine", "used", true)
	b.set_field(LEVER, &"lever", "pulled", true)
	a.make("game/party", &"party", "drop", &"creature")
	return [store, a, b]


func _kinds(values: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(values)
	return out


## Every record and mark a holder can read, by kind.
func _snapshot(store: WorldState) -> Dictionary:
	var records: Dictionary = {}
	for kind: StringName in store.field_table():
		for id: String in store.ids_by_kind(kind):
			records[id] = [store.record(id), store.is_removed(id)]
	return records


# ---- AC 1: REST fields of the named kind read the default; the rest stays ----------------------

func test_rest_clears_reset_on_rest_fields_of_the_named_kind_on_every_record() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	var accepted: bool = a.rest(_kinds([&"creature"]))

	assert_true(accepted)
	for id: String in [WOLF_1, WOLF_2]:
		assert_eq(store.get_field(id, "dead", false), false, "dead of %s" % id)
		assert_eq(store.record(id).get("rest"), {}, "rest table of %s" % id)


func test_rest_keeps_kept_and_lost_on_unload_fields_and_the_records() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	a.rest(_kinds([&"creature"]))

	for id: String in [WOLF_1, WOLF_2]:
		assert_eq(store.get_field(id, "slain_for_good", false), true, "slain_for_good of %s" % id)
		assert_eq(store.get_field(id, "stood", Vector3.ZERO), STOOD, "stood of %s" % id)
		assert_eq(store.record(id).get("kind"), &"creature", "kind of %s" % id)
	assert_eq(store.record(WOLF_1).get("place"), &"gorge")
	assert_eq(store.record(WOLF_2).get("place"), &"vale")
	assert_eq(store.ids_by_kind(&"creature"),
			["game/party#drop#1", WOLF_1, WOLF_2] as Array[String])
	assert_eq(store.report(), [] as Array[String])
	assert_eq(sink.fault_count(), 0)


func test_record_whose_fields_are_all_cleared_by_rest_stays() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.set_field("gorge/creature/wolf_3", &"creature", "dead", true)

	a.rest(_kinds([&"creature"]))

	assert_eq(store.record("gorge/creature/wolf_3"), {"kind": &"creature", "place": &"gorge",
			"kept": {}, "rest": {}, "unload": {}})


# ---- AC 2: other kinds, other writers' kinds and the counts are untouched -----------------------

func test_rest_leaves_other_kinds_and_the_makers_counts_as_they_were() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.remove("gorge/creature/wolf_9", &"creature")
	var shrine: Dictionary = store.record(SHRINE)
	var lever: Dictionary = store.record(LEVER)
	var counts: Dictionary = store.made_counts()

	a.rest(_kinds([&"creature"]))

	assert_eq(store.record(SHRINE), shrine)
	assert_eq(store.get_field(SHRINE, "used", false), true)
	assert_eq(store.record(LEVER), lever)
	assert_eq(store.made_counts(), counts)
	assert_eq(counts, {"game/party": 1})
	assert_true(store.is_removed("gorge/creature/wolf_9"), "a removal mark stays")


func test_rest_of_two_own_kinds_clears_both() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	assert_true(a.rest(_kinds([&"creature", &"shrine"])))

	assert_eq(store.get_field(SHRINE, "used", false), false)
	assert_eq(store.get_field(WOLF_1, "dead", false), false)
	assert_eq(store.get_field(LEVER, "pulled", false), true)


# ---- AC 3: a foreign kind refuses the whole call; an empty list does nothing --------------------

func test_rest_naming_a_foreign_kind_is_refused_whole_and_names_it() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var before: Dictionary = _snapshot(store)

	var accepted: bool = a.rest(_kinds([&"creature", &"lever"]))

	assert_false(accepted)
	assert_eq(store.report().size(), 1)
	if store.report().size() == 1:
		assert_true(store.report()[0].contains("lever"), "line names lever: %s" % store.report()[0])
	assert_eq(sink.fault_count(), 1)
	assert_eq(_snapshot(store), before, "nothing cleared")
	assert_eq(store.get_field(WOLF_1, "dead", false), true)


func test_rest_of_an_empty_list_changes_nothing_and_logs_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var before: Dictionary = _snapshot(store)
	var counts: Dictionary = store.made_counts()
	var entries: int = sink.entries.size()

	var accepted: bool = a.rest(_kinds([]))

	assert_true(accepted)
	assert_eq(_snapshot(store), before)
	assert_eq(store.made_counts(), counts)
	assert_eq(store.report(), [] as Array[String])
	assert_eq(sink.entries.size(), entries, "log entries")

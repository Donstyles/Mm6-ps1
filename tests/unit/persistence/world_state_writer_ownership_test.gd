## World-state story 005 (ADR-0003 Key Interfaces `FieldWriter`: `set_field`, `clear_field`,
## `remove`, `set_place`, the stored-kind check, the writers' identity set; Validation Criterion
## 14, its writer half; ADR-0005 Decision 4 and Validation 8): a writer writes only the kinds
## registered through it, only as the record's stored kind, and only if this store made it.
extends "res://tests/support/test_case.gd"


func _strings(values: Array) -> Array[String]:
	var out: Array[String] = []
	out.assign(values)
	return out


## A store with writer A owning `door`, `item`, `crate` and `chest`, and writer B owning
## `lever`, with `gorge/lever/1` pulled by B. Returns [store, a, b].
func _two_writers(sink: RecordingLogSink) -> Array:
	var store: WorldState = WorldState.new(Log.new(sink))
	var a: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	a.register(&"item", "count", StateClass.KEPT, TYPE_INT)
	a.register(&"crate", "count", StateClass.KEPT, TYPE_INT)
	a.register(&"chest", "open", StateClass.KEPT, TYPE_BOOL)
	var b: FieldWriter = store.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)
	b.set_field("gorge/lever/1", &"lever", "pulled", true)
	return [store, a, b]


## Everything a holder can read of `store` but its report (stands in for story 010's dump).
func _snapshot(store: WorldState) -> Dictionary:
	var by_kind: Dictionary = {}
	var records: Dictionary = {}
	var removed: Dictionary = {}
	for kind: StringName in store.field_table():
		var ids: Array[String] = store.ids_by_kind(kind)
		by_kind[kind] = ids
		for id: String in ids:
			records[id] = store.record(id)
			removed[id] = store.is_removed(id)
	return {"table": store.field_table(), "by_kind": by_kind, "records": records,
			"removed": removed, "required": store.required_fields()}


# ---- AC 1: a kind not registered through the writer is refused by every call --------------------

func test_each_write_naming_another_writer_kind_is_refused_by_name() -> void:
	var calls: Array[String] = ["set_field", "clear_field", "remove", "set_place", "rest"]
	for call_name: String in calls:
		var sink: RecordingLogSink = RecordingLogSink.new()
		var made: Array = _two_writers(sink)
		var store: WorldState = made[0]
		var a: FieldWriter = made[1]
		var before: Dictionary = _snapshot(store)
		var lever_ids: Array[String] = store.ids_by_kind(&"lever")

		var accepted: bool = false
		match call_name:
			"set_field":
				accepted = a.set_field("gorge/lever/1", &"lever", "pulled", false)
			"clear_field":
				accepted = a.clear_field("gorge/lever/1", "pulled")
			"remove":
				accepted = a.remove("gorge/lever/1", &"lever")
			"set_place":
				accepted = a.set_place("game/party#lever#1", &"lever", &"vale")
			"rest":
				var kinds: Array[StringName] = [&"lever"]
				accepted = a.rest(kinds)

		assert_false(accepted, "%s accepted" % call_name)
		assert_eq(store.report().size(), 1, "report lines of %s" % call_name)
		if store.report().size() == 1:
			assert_true(store.report()[0].contains("lever"),
					"%s line names lever: %s" % [call_name, store.report()])
		assert_eq(sink.fault_count(), 1, "faults of %s" % call_name)
		assert_eq(_snapshot(store), before, "store changed by %s" % call_name)
		assert_eq(store.ids_by_kind(&"lever"), lever_ids, "lever ids after %s" % call_name)


func test_rest_naming_one_foreign_kind_among_own_is_refused_whole() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var kinds: Array[StringName] = [&"door", &"lever"]

	var accepted: bool = a.rest(kinds)

	assert_false(accepted)
	assert_eq(store.report().size(), 1)
	assert_eq(sink.fault_count(), 1)


# ---- AC 2: a kind other than the record's stored kind is refused, naming both -------------------

func test_write_naming_other_kind_than_stored_is_refused_naming_both() -> void:
	for call_name: String in ["set_field", "remove", "set_place"]:
		var sink: RecordingLogSink = RecordingLogSink.new()
		var made: Array = _two_writers(sink)
		var store: WorldState = made[0]
		var a: FieldWriter = made[1]
		a.set_field("game/party#drop#3", &"item", "count", 2)
		var before: Dictionary = store.record("game/party#drop#3")

		var accepted: bool = false
		match call_name:
			"set_field":
				accepted = a.set_field("game/party#drop#3", &"crate", "count", 5)
			"remove":
				accepted = a.remove("game/party#drop#3", &"crate")
			"set_place":
				accepted = a.set_place("game/party#drop#3", &"crate", &"vale")

		assert_false(accepted, "%s accepted" % call_name)
		assert_eq(store.record("game/party#drop#3"), before, "record after %s" % call_name)
		assert_false(store.is_removed("game/party#drop#3"), "removed by %s" % call_name)
		assert_eq(store.report().size(), 1, "report lines of %s" % call_name)
		if store.report().size() == 1:
			var line: String = store.report()[0]
			assert_true(line.contains("item") and line.contains("crate"),
					"%s line names both kinds: %s" % [call_name, line])
		assert_eq(sink.fault_count(), 1, "faults of %s" % call_name)


# ---- AC 3: on no record, remove marks, set_place makes, clear_field does nothing ----------------

func test_remove_with_no_record_leaves_a_removal_mark_of_that_kind() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	var removed: bool = a.remove("gorge/chest/1", &"chest")

	assert_true(removed)
	assert_eq(store.ids_by_kind(&"chest"), _strings(["gorge/chest/1"]))
	assert_true(store.is_removed("gorge/chest/1"))
	assert_false(store.is_removed("gorge/chest/2"))
	assert_eq(sink.fault_count(), 0)
	assert_eq(store.report(), [] as Array[String])


func test_set_field_on_removed_id_is_refused_with_a_line() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.remove("gorge/chest/1", &"chest")

	var accepted: bool = a.set_field("gorge/chest/1", &"chest", "open", true)

	assert_false(accepted)
	assert_true(store.is_removed("gorge/chest/1"))
	assert_eq(store.record("gorge/chest/1"), {})
	assert_eq(store.get_field("gorge/chest/1", "open", false), false)
	assert_eq(store.report().size(), 1)
	if store.report().size() == 1:
		assert_true(store.report()[0].contains("gorge/chest/1"), str(store.report()))
	assert_eq(sink.fault_count(), 1)


func test_remove_of_existing_record_drops_its_fields_and_keeps_its_mark() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.set_field("game/party#drop#3", &"item", "count", 2)
	a.set_place("game/party#drop#3", &"item", &"vale")

	var removed: bool = a.remove("game/party#drop#3", &"item")
	var again: bool = a.remove("game/party#drop#3", &"item")

	assert_true(removed)
	assert_true(again)
	assert_true(store.is_removed("game/party#drop#3"))
	assert_eq(store.record("game/party#drop#3"), {})
	assert_eq(store.ids_by_kind(&"item"), _strings(["game/party#drop#3"]))
	assert_eq(store.ids_in_place(&"vale"), [] as Array[String])
	assert_eq(store.get_field("game/party#drop#3", "count", 0), 0)
	assert_eq(sink.fault_count(), 0)


func test_set_place_with_no_record_makes_the_record_in_that_place() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	var placed: bool = a.set_place("game/party#drop#1", &"item", &"vale")

	assert_true(placed)
	assert_eq(store.record("game/party#drop#1"),
			{"kind": &"item", "place": &"vale", "kept": {}, "rest": {}, "unload": {}})
	assert_eq(store.ids_in_place(&"vale"), _strings(["game/party#drop#1"]))
	assert_eq(sink.fault_count(), 0)


func test_clear_field_with_no_record_does_nothing_and_says_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var before: Dictionary = _snapshot(store)

	a.clear_field("gorge/chest/2", "open")

	assert_eq(store.record("gorge/chest/2"), {})
	assert_eq(store.report(), [] as Array[String])
	assert_eq(sink.fault_count(), 0)
	assert_eq(_snapshot(store), before)


func test_clear_field_removes_only_that_field_and_keeps_the_record() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	doors.register(&"door", "jammed", StateClass.REST, TYPE_BOOL)
	doors.set_field("gorge/door/1", &"door", "open", true)
	doors.set_field("gorge/door/1", &"door", "jammed", true)

	var first: bool = doors.clear_field("gorge/door/1", "jammed")
	var second: bool = doors.clear_field("gorge/door/1", "open")

	assert_true(first)
	assert_true(second)
	assert_eq(store.record("gorge/door/1"),
			{"kind": &"door", "place": &"gorge", "kept": {}, "rest": {}, "unload": {}})
	assert_eq(store.get_field("gorge/door/1", "open", false), false)
	assert_eq(sink.fault_count(), 0)


func test_clear_field_not_registered_for_record_kind_is_refused_by_name() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.set_field("gorge/door/1", &"door", "open", true)
	var before: Dictionary = store.record("gorge/door/1")

	var accepted: bool = a.clear_field("gorge/door/1", "count")

	assert_false(accepted)
	assert_eq(store.record("gorge/door/1"), before)
	assert_eq(store.report().size(), 1)
	if store.report().size() == 1:
		assert_true(store.report()[0].contains("door.count"), str(store.report()))
	assert_eq(sink.fault_count(), 1)


# ---- AC 4: a placed record keeps its id's place; a made one moves --------------------------------

func test_set_place_on_placed_id_is_refused_with_a_line() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.set_field("gorge/door/1", &"door", "open", true)
	var before: Dictionary = store.record("gorge/door/1")

	var moved: bool = a.set_place("gorge/door/1", &"door", &"vale")
	var made_new: bool = a.set_place("gorge/door/2", &"door", &"vale")

	assert_false(moved)
	assert_false(made_new)
	assert_eq(store.record("gorge/door/1"), before)
	assert_eq(store.record("gorge/door/2"), {})
	assert_eq(store.ids_in_place(&"vale"), [] as Array[String])
	assert_eq(store.report().size(), 2)
	assert_eq(sink.fault_count(), 2)


func test_set_place_moves_a_made_record_between_places() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.set_field("game/party#drop#3", &"item", "count", 2)
	a.set_place("game/party#drop#3", &"item", &"gorge")

	var moved: bool = a.set_place("game/party#drop#3", &"item", &"vale")

	assert_true(moved)
	assert_eq(store.ids_in_place(&"gorge"), _strings(["gorge/lever/1"]))
	assert_eq(store.ids_in_place(&"vale"), _strings(["game/party#drop#3"]))
	assert_eq(store.get_field("game/party#drop#3", "count", 0), 2)
	assert_eq(sink.fault_count(), 0)


func test_set_place_moves_a_game_wide_record() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var people: FieldWriter = store.register(&"follower", "mood", StateClass.KEPT, TYPE_INT)

	var placed: bool = people.set_place("game/follower/ada", &"follower", &"vale")

	assert_true(placed)
	assert_eq(store.ids_in_place(&"vale"), _strings(["game/follower/ada"]))


func test_set_place_to_a_name_no_place_can_have_is_refused() -> void:
	for place: StringName in [&"", &"game", &"gorge/east", &"go#rge"]:
		var sink: RecordingLogSink = RecordingLogSink.new()
		var made: Array = _two_writers(sink)
		var store: WorldState = made[0]
		var a: FieldWriter = made[1]

		var placed: bool = a.set_place("game/party#drop#1", &"item", place)

		assert_false(placed, "placed in '%s'" % place)
		assert_eq(store.record("game/party#drop#1"), {}, "record for '%s'" % place)
		assert_eq(store.report().size(), 1, "report lines for '%s'" % place)
		assert_eq(sink.fault_count(), 1, "faults for '%s'" % place)


func test_remove_and_set_place_refuse_a_malformed_id() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	var removed: bool = a.remove("gorge", &"chest")
	var placed: bool = a.set_place("game#drop#1", &"item", &"vale")

	assert_false(removed)
	assert_false(placed)
	assert_eq(store.ids_by_kind(&"chest"), [] as Array[String])
	assert_eq(store.ids_by_kind(&"item"), [] as Array[String])
	assert_eq(store.report().size(), 2)
	assert_eq(sink.fault_count(), 2)


# ---- AC 5: a writer this store did not make is refused; no cycle ---------------------------------

func test_writer_made_with_new_changes_nothing_and_logs_one_fault_per_call() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var stray: FieldWriter = FieldWriter.new(store, Log.new(sink))
	var before: Dictionary = _snapshot(store)
	var kinds: Array[StringName] = [&"lever"]

	var results: Array = [
		stray.set_field("gorge/door/1", &"door", "open", true),
		stray.clear_field("gorge/lever/1", "pulled"),
		stray.remove("gorge/lever/1", &"lever"),
		stray.set_place("game/party#drop#1", &"item", &"vale"),
		stray.rest(kinds),
		stray.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL),
	]

	assert_eq(results, [false, false, false, false, false, false])
	assert_eq(sink.fault_count(), 6)
	assert_eq(_snapshot(store), before)
	assert_eq(store.report(), [] as Array[String])


func test_writer_of_second_store_changes_neither_store_and_logs_one_fault_per_call() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var second_sink: RecordingLogSink = RecordingLogSink.new()
	var second: WorldState = WorldState.new(Log.new(second_sink))
	var foreign: FieldWriter = second.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	foreign.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)
	var before: Dictionary = _snapshot(store)
	var second_before: Dictionary = _snapshot(second)
	var kinds: Array[StringName] = [&"lever"]

	# The writer's own calls go to its own store; these are calls to the first store through it.
	var results: Array = [
		store._set_through(foreign, "gorge/door/1", &"door", "open", true),
		store._clear_through(foreign, "gorge/lever/1", "pulled"),
		store._remove_through(foreign, "gorge/lever/1", &"lever"),
		store._place_through(foreign, "game/party#drop#1", &"item", &"vale"),
		store._rest_through(foreign, kinds),
		store._register_through(foreign, &"door", "locked", StateClass.KEPT, TYPE_BOOL, []),
	]

	assert_eq(results, [false, false, false, false, false, false])
	assert_eq(sink.fault_count(), 6)
	assert_eq(second_sink.fault_count(), 0)
	assert_eq(_snapshot(store), before)
	assert_eq(_snapshot(second), second_before)
	assert_eq(store.report(), [] as Array[String])
	assert_eq(second.report(), [] as Array[String])


func test_dropped_store_and_writers_leave_every_weak_ref_empty() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _two_writers(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var b: FieldWriter = made[2]
	a.set_field("gorge/door/1", &"door", "open", true)
	a.remove("gorge/chest/1", &"chest")
	a.set_place("game/party#drop#1", &"item", &"vale")
	var store_ref: WeakRef = weakref(store)
	var a_ref: WeakRef = weakref(a)
	var b_ref: WeakRef = weakref(b)

	made.clear()
	store = null
	a = null
	b = null

	# Compared, never printed: a store caught in a cycle would print without end.
	assert_true(store_ref.get_ref() == null, "the store outlived its holders")
	assert_true(a_ref.get_ref() == null, "writer A outlived its holders")
	assert_true(b_ref.get_ref() == null, "writer B outlived its holders")

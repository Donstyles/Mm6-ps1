## World-state story 001 (ADR-0003 Decisions 2, 3, 12; Key Interfaces `WorldState.register`,
## `FieldWriter.register`, `require`, `enum StateClass`): the field table, the per-owner writer,
## the refusals of a bad registration and the required game-wide field.
extends "res://tests/support/test_case.gd"

const SOURCE_DIR: String = "res://src/persistence/world_state"
## 2^53, the edge of a whole number a save keeps exactly (ADR-0003 Decision 2).
const TWO_53: int = 9007199254740992
## The master seed's registered range, [0, 2^53 - 1] (ADR-0003 Decision 12).
const SEED_RANGE: Array = [0, 9007199254740991]


func _store(sink: RecordingLogSink) -> WorldState:
	return WorldState.new(Log.new(sink))


func _faults_naming(sink: RecordingLogSink, word: String) -> int:
	var count: int = 0
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.FAULT and String(entry[2]).contains(word):
			count += 1
	return count


# ---- AC 1: a first register makes the writer and the table entry -------------------------------

func test_register_new_kind_returns_writer_and_lists_field() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)

	var writer: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)

	assert_not_null(writer)
	assert_eq(sink.fault_count(), 0)
	assert_eq(store.field_table(), {
		&"door": {"open": {"state_class": StateClass.KEPT, "type": TYPE_BOOL, "range": []}},
	})


# ---- AC 2: a kind registered once; further fields and kinds through the writer -----------------

func test_register_kind_twice_on_store_returns_null_and_one_fault() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	var before: Dictionary = store.field_table()

	var second: FieldWriter = store.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)

	assert_null(second)
	assert_eq(sink.fault_count(), 1)
	assert_eq(_faults_naming(sink, "door"), 1)
	assert_eq(store.field_table(), before)


func test_writer_register_adds_field_and_second_kind_it_owns() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	var writer: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)

	var added_field: bool = writer.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)
	var added_kind: bool = writer.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)

	assert_true(added_field)
	assert_true(added_kind)
	assert_eq(sink.fault_count(), 0)
	assert_eq(store.field_table(), {
		&"door": {
			"open": {"state_class": StateClass.KEPT, "type": TYPE_BOOL, "range": []},
			"locked": {"state_class": StateClass.KEPT, "type": TYPE_BOOL, "range": []},
		},
		&"lever": {"pulled": {"state_class": StateClass.REST, "type": TYPE_BOOL, "range": []}},
	})
	assert_true(store.is_owned_by(&"door", writer))
	assert_true(store.is_owned_by(&"lever", writer))


func test_kind_added_through_writer_is_refused_on_store_register() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	var writer: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	writer.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)

	var other: FieldWriter = store.register(&"lever", "bent", StateClass.KEPT, TYPE_BOOL)

	assert_null(other)
	assert_eq(_faults_naming(sink, "lever"), 1)


func test_writer_register_on_kind_owned_by_other_writer_returns_false() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	var chests: FieldWriter = store.register(&"chest", "emptied", StateClass.KEPT, TYPE_BOOL)
	var before: Dictionary = store.field_table()

	var added: bool = chests.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)

	assert_false(added)
	assert_eq(_faults_naming(sink, "door"), 1)
	assert_eq(store.field_table(), before)
	assert_true(store.is_owned_by(&"door", doors))
	assert_false(store.is_owned_by(&"door", chests))


# ---- AC 3: the refusals, on the store and on the writer ----------------------------------------

## Each case: [kind, field, state_class, type, int_range]; every one must be refused.
func _bad_cases() -> Array:
	return [
		[&"probe", "a", StateClass.KEPT, TYPE_ARRAY, []],
		[&"probe", "a", StateClass.KEPT, TYPE_DICTIONARY, []],
		[&"probe", "a", StateClass.KEPT, TYPE_OBJECT, []],
		[&"probe", "a", StateClass.KEPT, TYPE_VECTOR2, []],
		[&"probe", "a", StateClass.KEPT, TYPE_FLOAT, [0, 1]],
		[&"probe", "a", StateClass.KEPT, TYPE_BOOL, [0, 1]],
		[&"probe", "a", StateClass.KEPT, TYPE_INT, [0]],
		[&"probe", "a", StateClass.KEPT, TYPE_INT, [0, 1, 2]],
		[&"probe", "a", StateClass.KEPT, TYPE_INT, [0.0, 1]],
		[&"probe", "a", StateClass.KEPT, TYPE_INT, [0, "1"]],
		[&"probe", "a", StateClass.KEPT, TYPE_INT, [2, 1]],
		[&"probe", "a", StateClass.KEPT, TYPE_INT, [-TWO_53 - 1, 0]],
		[&"probe", "a", StateClass.KEPT, TYPE_INT, [0, TWO_53 + 1]],
		[&"", "a", StateClass.KEPT, TYPE_BOOL, []],
		[&"probe", "", StateClass.KEPT, TYPE_BOOL, []],
		[&"probe", "a", 3, TYPE_BOOL, []],
		[&"probe", "a", -1, TYPE_BOOL, []],
	]


func test_store_register_refuses_each_bad_case_with_null_and_one_fault() -> void:
	for bad: Array in _bad_cases():
		var sink: RecordingLogSink = RecordingLogSink.new()
		var store: WorldState = _store(sink)

		var writer: FieldWriter = store.register(bad[0], bad[1], bad[2], bad[3], bad[4])

		assert_null(writer, "store register accepted %s" % [bad])
		assert_eq(sink.fault_count(), 1, "faults for %s" % [bad])
		assert_eq(store.field_table(), {}, "table after %s" % [bad])


func test_writer_register_refuses_each_bad_case_with_false_and_one_fault() -> void:
	for bad: Array in _bad_cases():
		var sink: RecordingLogSink = RecordingLogSink.new()
		var store: WorldState = _store(sink)
		var writer: FieldWriter = store.register(&"probe", "z", StateClass.KEPT, TYPE_BOOL)
		var before: Dictionary = store.field_table()

		var added: bool = writer.register(bad[0], bad[1], bad[2], bad[3], bad[4])

		assert_false(added, "writer register accepted %s" % [bad])
		assert_eq(sink.fault_count(), 1, "faults for %s" % [bad])
		assert_eq(store.field_table(), before, "table after %s" % [bad])


func test_writer_register_refuses_field_already_registered_for_kind() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	var writer: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	var before: Dictionary = store.field_table()

	var added: bool = writer.register(&"door", "open", StateClass.REST, TYPE_INT)

	assert_false(added)
	assert_eq(sink.fault_count(), 1)
	assert_eq(_faults_naming(sink, "open"), 1)
	assert_eq(store.field_table(), before)


func test_register_accepts_int_range_at_both_edges_of_two_53() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)

	var writer: FieldWriter = store.register(&"probe", "wide", StateClass.KEPT, TYPE_INT,
			[-TWO_53, TWO_53])
	var added: bool = writer.register(&"probe", "point", StateClass.UNLOAD, TYPE_INT, [5, 5])

	assert_not_null(writer)
	assert_true(added)
	assert_eq(sink.fault_count(), 0)
	assert_eq(store.field_table()[&"probe"]["wide"]["range"], [-TWO_53, TWO_53])
	assert_eq(store.field_table()[&"probe"]["point"]["state_class"], StateClass.UNLOAD)


func test_register_accepts_each_of_the_six_types() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	var writer: FieldWriter = store.register(&"probe", "b", StateClass.KEPT, TYPE_BOOL)

	var added: Array = [
		writer.register(&"probe", "i", StateClass.KEPT, TYPE_INT),
		writer.register(&"probe", "f", StateClass.KEPT, TYPE_FLOAT),
		writer.register(&"probe", "s", StateClass.KEPT, TYPE_STRING),
		writer.register(&"probe", "n", StateClass.KEPT, TYPE_STRING_NAME),
		writer.register(&"probe", "v", StateClass.KEPT, TYPE_VECTOR3),
	]

	assert_eq(added, [true, true, true, true, true])
	assert_eq(sink.fault_count(), 0)
	assert_eq(store.field_table()[&"probe"].size(), 6)


func test_field_table_copy_does_not_change_store() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)

	var copy: Dictionary = store.field_table()
	copy[&"door"]["open"]["type"] = TYPE_INT
	copy[&"door"]["shut"] = {}

	assert_eq(store.field_table(), {
		&"door": {"open": {"state_class": StateClass.KEPT, "type": TYPE_BOOL, "range": []}},
	})


# ---- AC 4: require marks a registered game-wide field ------------------------------------------

func test_require_master_seed_marks_it_required() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	store.register(&"chance", "master_seed", StateClass.KEPT, TYPE_INT, SEED_RANGE)

	store.require("game/chance", "master_seed")

	assert_eq(sink.fault_count(), 0)
	assert_eq(store.required_fields(), [["game/chance", "master_seed"]])
	assert_eq(store.field_table()[&"chance"]["master_seed"]["range"], SEED_RANGE)


func test_require_unregistered_field_logs_one_fault_and_marks_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	store.register(&"chance", "master_seed", StateClass.KEPT, TYPE_INT, SEED_RANGE)

	store.require("game/chance", "seed")

	assert_eq(sink.fault_count(), 1)
	assert_eq(store.required_fields(), [])


func test_require_id_not_game_wide_logs_one_fault_and_marks_nothing() -> void:
	for id: String in ["gorge/door/1", "game", "game/", "", "gamex/chance"]:
		var sink: RecordingLogSink = RecordingLogSink.new()
		var store: WorldState = _store(sink)
		store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)

		store.require(id, "open")

		assert_eq(sink.fault_count(), 1, "faults for %s" % id)
		assert_eq(store.required_fields(), [], "marks for %s" % id)


func test_require_same_field_twice_marks_it_once_without_fault() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _store(sink)
	store.register(&"chance", "master_seed", StateClass.KEPT, TYPE_INT, SEED_RANGE)

	store.require("game/chance", "master_seed")
	store.require("game/chance", "master_seed")

	assert_eq(sink.fault_count(), 0)
	assert_eq(store.required_fields(), [["game/chance", "master_seed"]])


# ---- AC 5: StateClass is the enum and nothing else; no static var ------------------------------

func test_state_class_script_is_the_three_value_enum_only() -> void:
	var script: Script = StateClass as Script

	assert_eq(script.get_script_constant_map(), {"KEPT": 0, "REST": 1, "UNLOAD": 2})
	assert_eq(script.get_script_method_list(), [])
	assert_eq(script.get_script_signal_list(), [])
	# The property list carries the script's own category row; only variables count.
	var variables: Array = []
	for property: Dictionary in script.get_script_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			variables.append(property["name"])
	assert_eq(variables, [])


func test_world_state_folder_declares_no_static_var() -> void:
	var found: Array[String] = []
	var scanned: int = 0
	for file_name: String in DirAccess.get_files_at(SOURCE_DIR):
		if not file_name.ends_with(".gd"):
			continue
		scanned += 1
		var text: String = FileAccess.get_file_as_string(SOURCE_DIR + "/" + file_name)
		for line: String in text.split("\n"):
			if line.strip_edges().begins_with("static var"):
				found.append(file_name)

	assert_ge(scanned, 3)
	assert_eq(found, [])

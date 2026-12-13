## World-state story 003 (ADR-0003 Decision 2, the six types and their checks; Decision 12, the
## `int` range; Key Interfaces `FieldWriter.set_field`; Validation Criteria 7 and 14): every value
## is checked when it is set, never converted; a refusal returns false, writes one report line
## naming the kind and field, logs one fault, and changes nothing.
extends "res://tests/support/test_case.gd"

const ID: String = "gorge/probe/1"
const SEED_ID: String = "game/chance"
## 2^53 and the master seed's range (boundary values: the exact number is the point).
const TWO_53: int = 9007199254740992
const SEED_RANGE: Array = [0, 9007199254740991]
## The most negative 64-bit int, written so the parser never sees 2^63 as a literal.
const MOST_NEGATIVE: int = -9223372036854775807 - 1
const MOST_POSITIVE: int = 9223372036854775807


## A store with kind `probe` holding one KEPT field of each type, and its writer.
func _probe_store(sink: RecordingLogSink) -> Array:
	var store: WorldState = WorldState.new(Log.new(sink))
	var writer: FieldWriter = store.register(&"probe", "b", StateClass.KEPT, TYPE_BOOL)
	writer.register(&"probe", "i", StateClass.KEPT, TYPE_INT)
	writer.register(&"probe", "f", StateClass.KEPT, TYPE_FLOAT)
	writer.register(&"probe", "s", StateClass.KEPT, TYPE_STRING)
	writer.register(&"probe", "n", StateClass.KEPT, TYPE_STRING_NAME)
	writer.register(&"probe", "v", StateClass.KEPT, TYPE_VECTOR3)
	return [store, writer]


## Fitting values, [field, value].
func _fitting() -> Array:
	return [
		["b", true], ["i", 42], ["f", 1.5], ["s", "x"], ["n", &"x"], ["v", Vector3(1.0, 2.0, 3.0)],
	]


## Values each field must refuse, [field, value].
func _refused() -> Array:
	return [
		["f", NAN], ["f", INF], ["f", -INF],
		["v", Vector3(NAN, 0.0, 0.0)], ["v", Vector3(0.0, INF, 0.0)], ["v", Vector3(0.0, 0.0, -INF)],
		["i", TWO_53 + 1], ["i", -TWO_53 - 1], ["i", MOST_NEGATIVE], ["i", MOST_POSITIVE],
		["f", 1], ["i", 1.0], ["n", "x"], ["s", &"x"], ["b", 0],
	]


func _count_faults(sink: RecordingLogSink) -> int:
	return sink.fault_count()


# ---- AC 1: a fitting value of each type is kept with its type ----------------------------------

func test_fitting_value_of_each_type_is_set_with_its_type() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _probe_store(sink)
	var store: WorldState = made[0]
	var writer: FieldWriter = made[1]
	var types: Dictionary = {"b": TYPE_BOOL, "i": TYPE_INT, "f": TYPE_FLOAT, "s": TYPE_STRING,
			"n": TYPE_STRING_NAME, "v": TYPE_VECTOR3}

	for pair: Array in _fitting():
		assert_true(writer.set_field(ID, &"probe", pair[0], pair[1]), "set %s" % [pair])

	var kept: Dictionary = store.record(ID)["kept"]
	assert_eq(sink.fault_count(), 0)
	assert_eq(store.report(), [] as Array[String])
	for pair: Array in _fitting():
		assert_eq(kept[pair[0]], pair[1], "value of %s" % pair[0])
		assert_eq(typeof(kept[pair[0]]), types[pair[0]], "type of %s" % pair[0])
	assert_eq(store.record(ID)["kind"], &"probe")


func test_set_field_keeps_value_in_its_class_table() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var writer: FieldWriter = store.register(&"probe", "k", StateClass.KEPT, TYPE_INT)
	writer.register(&"probe", "r", StateClass.REST, TYPE_INT)
	writer.register(&"probe", "u", StateClass.UNLOAD, TYPE_INT)

	writer.set_field(ID, &"probe", "k", 1)
	writer.set_field(ID, &"probe", "r", 2)
	writer.set_field(ID, &"probe", "u", 3)

	var record: Dictionary = store.record(ID)
	assert_eq(record["kept"], {"k": 1})
	assert_eq(record["rest"], {"r": 2})
	assert_eq(record["unload"], {"u": 3})


# ---- AC 2: each bad value is refused by name and changes nothing -------------------------------

func test_bad_value_on_new_id_is_refused_and_makes_no_record() -> void:
	for pair: Array in _refused():
		var sink: RecordingLogSink = RecordingLogSink.new()
		var made: Array = _probe_store(sink)
		var store: WorldState = made[0]
		var writer: FieldWriter = made[1]

		var accepted: bool = writer.set_field(ID, &"probe", pair[0], pair[1])

		assert_false(accepted, "accepted %s" % [pair])
		assert_eq(store.record(ID), {}, "record made by %s" % [pair])
		assert_eq(store.report().size(), 1, "report lines for %s" % [pair])
		assert_true(store.report()[0].contains("probe.%s" % pair[0]),
				"report names the field for %s: %s" % [pair, store.report()])
		assert_eq(sink.fault_count(), 1, "faults for %s" % [pair])


func test_bad_value_on_existing_record_leaves_it_exactly_as_it_was() -> void:
	for pair: Array in _refused():
		var sink: RecordingLogSink = RecordingLogSink.new()
		var made: Array = _probe_store(sink)
		var store: WorldState = made[0]
		var writer: FieldWriter = made[1]
		for good: Array in _fitting():
			writer.set_field(ID, &"probe", good[0], good[1])
		var before: Dictionary = store.record(ID)

		var accepted: bool = writer.set_field(ID, &"probe", pair[0], pair[1])

		assert_false(accepted, "accepted %s" % [pair])
		assert_eq(store.record(ID), before, "record changed by %s" % [pair])
		assert_eq(store.report().size(), 1, "report lines for %s" % [pair])
		assert_eq(sink.fault_count(), 1, "faults for %s" % [pair])


# ---- AC 3: the master seed's range and the bare 2^53 edges -------------------------------------

func test_master_seed_range_accepts_its_ends_and_refuses_one_past_each() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var writer: FieldWriter = store.register(&"chance", "master_seed", StateClass.KEPT, TYPE_INT,
			SEED_RANGE)

	var low_end: bool = writer.set_field(SEED_ID, &"chance", "master_seed", 0)
	var high_end: bool = writer.set_field(SEED_ID, &"chance", "master_seed", 9007199254740991)
	var below: bool = writer.set_field(SEED_ID, &"chance", "master_seed", -1)
	var above: bool = writer.set_field(SEED_ID, &"chance", "master_seed", TWO_53)

	assert_eq([low_end, high_end, below, above], [true, true, false, false])
	assert_eq(store.record(SEED_ID)["kept"], {"master_seed": 9007199254740991})
	assert_eq(store.report().size(), 2)
	for line: String in store.report():
		assert_true(line.contains("chance.master_seed"), line)
	assert_eq(sink.fault_count(), 2)


func test_unranged_int_accepts_plus_and_minus_two_53() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _probe_store(sink)
	var store: WorldState = made[0]
	var writer: FieldWriter = made[1]

	var top: bool = writer.set_field(ID, &"probe", "i", TWO_53)
	var top_kept: int = store.record(ID)["kept"]["i"]
	var bottom: bool = writer.set_field(ID, &"probe", "i", -TWO_53)

	assert_true(top)
	assert_true(bottom)
	assert_eq(top_kept, TWO_53)
	assert_eq(store.record(ID)["kept"]["i"], -TWO_53)
	assert_eq(sink.fault_count(), 0)


# ---- AC 4: an unregistered field or kind is refused by name ------------------------------------

func test_field_not_registered_for_kind_is_refused_by_name() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _probe_store(sink)
	var store: WorldState = made[0]
	var writer: FieldWriter = made[1]

	var accepted: bool = writer.set_field(ID, &"probe", "missing", true)

	assert_false(accepted)
	assert_eq(store.record(ID), {})
	assert_eq(store.report().size(), 1)
	assert_true(store.report()[0].contains("probe.missing"), str(store.report()))


func test_kind_not_registered_is_refused_by_name() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _probe_store(sink)
	var store: WorldState = made[0]
	var writer: FieldWriter = made[1]

	var accepted: bool = writer.set_field("gorge/ghost/1", &"ghost", "b", true)

	assert_false(accepted)
	assert_eq(store.record("gorge/ghost/1"), {})
	assert_eq(store.report().size(), 1)
	assert_true(store.report()[0].contains("ghost"), str(store.report()))


func test_report_copy_does_not_change_store_report() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _probe_store(sink)
	var store: WorldState = made[0]
	var writer: FieldWriter = made[1]
	writer.set_field(ID, &"probe", "missing", true)

	var copy: Array[String] = store.report()
	copy.clear()

	assert_eq(store.report().size(), 1)

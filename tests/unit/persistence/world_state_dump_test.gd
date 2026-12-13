## World-state story 010 (ADR-0003 Decision 2, "Written in the file as"; Decision 7, sorted keys;
## Decision 12, the canonical dump of finding 14; Validation Criterion 14; GDD rule 39): the store
## reads out whole in a fixed order, each value by Decision 2's encoding, so two stores holding the
## same things give the same text, character for character.
extends "res://tests/support/test_case.gd"

const SECTIONS: Array[String] = [
	"fields", "required", "records", "removed", "made_counts", "loaded_cells", "report",
]
const PARTY: String = "game/party"
const BOX: String = "gorge/box/1"
## Decision 2's encodings of three doubles, the base64 of each one's 8 bytes (little-endian),
## measured on 4.7.2: the exact text is the point of the test.
const MINUS_ZERO_B64: String = "AAAAAAAAAIA="
const SMALLEST_SUBNORMAL_B64: String = "AQAAAAAAAAA="
const ONE_TENTH_B64: String = "mpmZmZmZuT8="
## The widest master seed, 2^53 - 1.
const SEED_MAX: int = 9007199254740991


## Registers `door` (`open` KEPT bool, `ajar` UNLOAD bool, `name` KEPT StringName) and `lever`
## (`pulled` REST bool) on one writer, and `item` (`count` KEPT int in [0, 99], `at` KEPT Vector3,
## `label` KEPT String) on another, kinds in the order given. Returns { kind: writer }.
func _register(store: WorldState, doors_first: bool) -> Dictionary:
	var writers: Dictionary = {}
	for step: int in 2:
		if (step == 0) == doors_first:
			var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
			doors.register(&"door", "ajar", StateClass.UNLOAD, TYPE_BOOL)
			doors.register(&"door", "name", StateClass.KEPT, TYPE_STRING_NAME)
			doors.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)
			writers[&"door"] = doors
		else:
			var items: FieldWriter = store.register(&"item", "count", StateClass.KEPT, TYPE_INT,
					[0, 99])
			items.register(&"item", "at", StateClass.KEPT, TYPE_VECTOR3)
			items.register(&"item", "label", StateClass.KEPT, TYPE_STRING)
			writers[&"item"] = items
	store.require("game/doors", "open")
	return writers


## A store of `doors`, `items` and `bits` (`x` KEPT float), its floats set from `values` on
## `game/bits/<n>` in order.
func _float_store(values: Array[float]) -> WorldState:
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var bits: FieldWriter = store.register(&"bits", "x", StateClass.KEPT, TYPE_FLOAT)
	for index: int in values.size():
		bits.set_field("game/bits/%d" % index, &"bits", "x", values[index])
	return store


## The value of `field` of `id` in the parsed dump's records section.
func _dumped_field(dump: String, id: String, state_class: String, field: String) -> Variant:
	var parsed: Array = JSON.parse_string(dump)
	for section: Array in parsed:
		if section[0] == "records":
			return section[1][id][state_class][field]
	return null


## The double whose 8 bytes are `bytes` (little-endian), built at run time: GDScript reads the
## literal `4.9e-324` as 0 and folds `-0.0` and `0.0` into one constant (measured on 4.7.2).
func _double_of(bytes: Array) -> float:
	return PackedByteArray(bytes).decode_double(0)


# ---- AC 1: the same things give the same text, whatever the order of the calls -----------------

func test_two_stores_filled_in_different_orders_give_the_same_dump() -> void:
	var first: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var w1: Dictionary = _register(first, true)
	var second: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var w2: Dictionary = _register(second, false)

	var d1: FieldWriter = w1[&"door"]
	var i1: FieldWriter = w1[&"item"]
	d1.set_field("gorge/door/1", &"door", "open", true)
	d1.set_field("gorge/door/1", &"door", "name", &"gate")
	d1.set_field("vale/door/2", &"door", "ajar", true)
	d1.set_field("gorge/lever/1", &"lever", "pulled", true)
	var made_a: String = i1.make(PARTY, &"party", "drop", &"item")
	var made_b: String = i1.make(PARTY, &"party", "drop", &"item")
	i1.set_field(made_a, &"item", "count", 3)
	i1.set_field(made_b, &"item", "at", Vector3(1.5, -2.0, 0.25))
	i1.set_place(made_b, &"item", &"vale")
	i1.set_field(BOX, &"item", "label", "oak")
	i1.remove("gorge/item/ring", &"item")
	first.cell_loaded(&"gorge", "c0")
	first.cell_loaded(&"gorge", "c1")
	first.cell_loaded(&"vale", "c0")

	var d2: FieldWriter = w2[&"door"]
	var i2: FieldWriter = w2[&"item"]
	second.cell_loaded(&"vale", "c0")
	second.cell_loaded(&"gorge", "c1")
	i2.remove("gorge/item/ring", &"item")
	var made_c: String = i2.make(PARTY, &"party", "drop", &"item")
	var made_d: String = i2.make(PARTY, &"party", "drop", &"item")
	i2.set_place(made_d, &"item", &"vale")
	i2.set_field(made_d, &"item", "at", Vector3(1.5, -2.0, 0.25))
	i2.set_field(BOX, &"item", "label", "oak")
	d2.set_field("gorge/lever/1", &"lever", "pulled", true)
	d2.set_field("vale/door/2", &"door", "ajar", true)
	d2.set_field("gorge/door/1", &"door", "name", &"gate")
	i2.set_field(made_c, &"item", "count", 3)
	second.cell_loaded(&"gorge", "c0")
	d2.set_field("gorge/door/1", &"door", "open", true)

	assert_eq(first.dump(), second.dump(), "the same things read the same")
	assert_false(first.dump().is_empty())


func test_stores_differing_in_one_field_give_different_dumps() -> void:
	var first: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var second: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var w1: Dictionary = _register(first, true)
	var w2: Dictionary = _register(second, true)

	(w1[&"door"] as FieldWriter).set_field("gorge/door/1", &"door", "open", true)
	(w2[&"door"] as FieldWriter).set_field("gorge/door/1", &"door", "open", false)

	assert_ne(first.dump(), second.dump())


# ---- AC 2: Decision 2's encodings ------------------------------------------------------------

func test_each_float_appears_as_the_base64_of_its_eight_bytes() -> void:
	var minus_zero: float = _double_of([0, 0, 0, 0, 0, 0, 0, 0x80])
	var subnormal: float = _double_of([1, 0, 0, 0, 0, 0, 0, 0])
	assert_true(subnormal > 0.0, "the smallest subnormal was built")
	var values: Array[float] = [minus_zero, subnormal, 0.1]

	var dump: String = _float_store(values).dump()

	assert_eq(_dumped_field(dump, "game/bits/0", "kept", "x"), MINUS_ZERO_B64, "-0.0")
	assert_eq(_dumped_field(dump, "game/bits/1", "kept", "x"), SMALLEST_SUBNORMAL_B64, "subnormal")
	assert_eq(_dumped_field(dump, "game/bits/2", "kept", "x"), ONE_TENTH_B64, "0.1")


func test_stores_differing_in_one_bit_of_one_float_give_different_dumps() -> void:
	var one_tenth_next: float = _double_of([0x9b, 0x99, 0x99, 0x99, 0x99, 0x99, 0xb9, 0x3f])
	var zero: float = _double_of([0, 0, 0, 0, 0, 0, 0, 0])
	var minus_zero: float = _double_of([0, 0, 0, 0, 0, 0, 0, 0x80])
	var tenth: Array[float] = [0.1]
	var tenth_next: Array[float] = [one_tenth_next]
	var plain_zero: Array[float] = [zero]
	var signed_zero: Array[float] = [minus_zero]

	assert_ne(_float_store(tenth).dump(), _float_store(tenth_next).dump(), "the last bit of 0.1")
	assert_ne(_float_store(plain_zero).dump(), _float_store(signed_zero).dump(), "the sign of zero")
	assert_eq(_float_store(tenth).dump(), _float_store(tenth).dump(), "the same bits read the same")


func test_the_widest_seed_appears_as_a_whole_number_with_no_fraction() -> void:
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var chance: FieldWriter = store.register(&"chance", "master_seed", StateClass.KEPT, TYPE_INT,
			[0, ChanceStreams.MASTER_SEED_MAX])
	chance.set_field("game/chance", &"chance", "master_seed", SEED_MAX)

	var dump: String = store.dump()

	var at: int = dump.find(":%d" % SEED_MAX)
	assert_true(at != -1, "the seed is written as a number")
	if at != -1:
		var after: String = dump.substr(at + 1 + str(SEED_MAX).length(), 1)
		assert_false(after == "." or after == "e" or after == "E", "no fraction or exponent")


func test_a_vector_appears_as_three_json_numbers_and_names_as_strings() -> void:
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var writers: Dictionary = _register(store, true)
	(writers[&"item"] as FieldWriter).set_field(BOX, &"item", "at", Vector3(1.5, -2.0, 0.25))
	(writers[&"door"] as FieldWriter).set_field("gorge/door/1", &"door", "name", &"gate")

	var dump: String = store.dump()

	assert_eq(_dumped_field(dump, BOX, "kept", "at"), [1.5, -2.0, 0.25])
	assert_eq(_dumped_field(dump, "gorge/door/1", "kept", "name"), "gate")


# ---- AC 3: stable, read-only, in the stated order --------------------------------------------

func test_dump_twice_gives_the_same_string_and_changes_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var writers: Dictionary = _register(store, true)
	var items: FieldWriter = writers[&"item"]
	items.set_field(items.make(PARTY, &"party", "drop", &"item"), &"item", "count", 4)
	items.set_field(BOX, &"item", "count", 100)  # refused: a report line and a fault
	store.cell_loaded(&"gorge", "c0")
	var heard: Array = []
	store.loaded.connect(func(report: LoadResult) -> void: heard.append(report))
	var table: Dictionary = store.field_table()
	var counts: Dictionary = store.made_counts()
	var report: Array[String] = store.report()
	var faults: int = sink.fault_count()

	var once: String = store.dump()
	var twice: String = store.dump()

	assert_eq(once, twice)
	assert_eq(store.field_table(), table)
	assert_eq(store.made_counts(), counts)
	assert_eq(store.report(), report)
	assert_eq(store.ids_by_kind(&"item"), [PARTY + "#drop#1"] as Array[String])
	assert_eq(sink.fault_count(), faults, "dump logs nothing")
	assert_eq(heard.size(), 0, "dump does not emit loaded")


func test_dump_lists_its_seven_sections_in_the_stated_order() -> void:
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	_register(store, true)

	var parsed: Variant = JSON.parse_string(store.dump())

	assert_true(parsed is Array, "the dump is a JSON array of sections")
	if not parsed is Array:
		return
	var names: Array[String] = []
	for section: Array in parsed:
		names.append(section[0])
	assert_eq(names, SECTIONS)


func test_each_section_holds_what_the_store_holds() -> void:
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var writers: Dictionary = _register(store, true)
	var items: FieldWriter = writers[&"item"]
	var made: String = items.make(PARTY, &"party", "drop", &"item")
	items.set_place(made, &"item", &"vale")
	items.set_field(BOX, &"item", "count", 7)
	items.remove("gorge/item/ring", &"item")
	items.set_field(BOX, &"item", "count", -1)  # refused
	store.cell_loaded(&"gorge", "c1")
	store.cell_loaded(&"gorge", "c0")

	var parsed: Array = JSON.parse_string(store.dump())
	var by_name: Dictionary = {}
	for section: Array in parsed:
		by_name[section[0]] = section[1]

	assert_eq(by_name["fields"]["item"]["count"],
			{"class": float(StateClass.KEPT), "type": float(TYPE_INT), "range": [0.0, 99.0]},
			"a field's class, type and range")
	assert_eq(by_name["fields"]["lever"]["pulled"]["class"], float(StateClass.REST))
	assert_eq(by_name["required"], [["game/doors", "open"]])
	assert_eq(by_name["records"][BOX], {"kind": "item", "place": "gorge",
			"kept": {"count": 7.0}, "rest": {}, "unload": {}}, "a record by id, fields by class")
	assert_eq(by_name["records"][made]["place"], "vale")
	assert_eq(by_name["removed"], {"gorge/item/ring": "item"})
	assert_eq(by_name["made_counts"], {PARTY: 1.0})
	assert_eq(by_name["loaded_cells"], {"gorge": ["c0", "c1"]}, "cells sorted")
	assert_eq(by_name["report"], store.report())
	assert_eq((by_name["report"] as Array).size(), 1)

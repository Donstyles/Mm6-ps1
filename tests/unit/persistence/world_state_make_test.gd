## World-state story 006 (ADR-0003 Decision 5; Decision 3, the counts kept for good; Key
## Interfaces `make`; Implementation Guidelines on makers' counts; Validation Criterion 4, its
## in-store half): `make()` hands out `<maker id>#<what>#<n>` from the store's own count of all
## the maker has made (keyed by maker id alone, lead ruling 2026-12-14), raised past any id
## already in the store, and creates the made record at once, so no id is handed out twice.
extends "res://tests/support/test_case.gd"

## The four makers of the long run (criterion 5), with the kinds they name.
const RUN_MAKERS: Array[String] = [
	"game/party", "gorge/creature/shaman", "vale/chest/1", "game/party/hero/1",
]
const RUN_WHATS: Array[String] = ["drop", "gift", "summon"]
const RUN_MAKES: int = 200


func _strings(values: Array) -> Array[String]:
	var out: Array[String] = []
	out.assign(values)
	return out


## A store whose writer A owns `item`, `creature` and `condition` (with `order`), and whose
## writer B owns `lever`. Returns [store, a, b].
func _store(sink: RecordingLogSink) -> Array:
	var store: WorldState = WorldState.new(Log.new(sink))
	var a: FieldWriter = store.register(&"item", "count", StateClass.KEPT, TYPE_INT)
	a.register(&"creature", "hp", StateClass.KEPT, TYPE_INT)
	a.register(&"condition", "order", StateClass.KEPT, TYPE_INT)
	var b: FieldWriter = store.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)
	return [store, a, b]


## Everything a holder can read of `store` but its report and counts.
func _snapshot(store: WorldState) -> Dictionary:
	var records: Dictionary = {}
	var by_kind: Dictionary = {}
	for kind: StringName in store.field_table():
		var ids: Array[String] = store.ids_by_kind(kind)
		by_kind[kind] = ids
		for id: String in ids:
			records[id] = [store.record(id), store.is_removed(id)]
	return {"by_kind": by_kind, "records": records}


# ---- AC 1: one count per maker, over all it makes ------------------------------------------------

func test_make_numbers_from_one_with_one_count_per_maker_over_all_it_makes() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	var ids: Array[String] = []
	for i: int in 3:
		ids.append(a.make("game/party", &"party", "drop", &"item"))
	ids.append(a.make("game/party", &"party", "gift", &"item"))

	assert_eq(ids, _strings(["game/party#drop#1", "game/party#drop#2", "game/party#drop#3",
			"game/party#gift#4"]))
	assert_eq(store.made_counts(), {"game/party": 4})
	assert_eq(store.report(), [] as Array[String])
	assert_eq(sink.fault_count(), 0)


func test_make_creates_an_empty_record_of_the_made_kind_with_no_place() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	var id: String = a.make("game/party/hero/1", &"hero", "condition", &"condition")

	assert_eq(id, "game/party/hero/1#condition#1")
	assert_eq(store.record(id), {"kind": &"condition", "place": &"", "kept": {}, "rest": {},
			"unload": {}})
	assert_eq(store.ids_by_kind(&"condition"), _strings([id]))
	assert_eq(store.ids_in_place(&""), [] as Array[String])
	assert_true(a.set_field(id, &"condition", "order", 0), "the owner's next call is a set")


func test_counts_are_keyed_by_maker_id_alone_not_by_maker_kind() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]

	var first: String = a.make("game/party", &"party", "drop", &"item")
	var second: String = a.make("game/party", &"hero", "drop", &"item")

	assert_eq(first, "game/party#drop#1")
	assert_eq(second, "game/party#drop#2")
	assert_eq(store.made_counts(), {"game/party": 2})


func test_made_counts_is_a_copy() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.make("game/party", &"party", "drop", &"item")

	var counts: Dictionary = store.made_counts()
	counts["game/party"] = 0

	assert_eq(store.made_counts(), {"game/party": 1})
	assert_eq(a.make("game/party", &"party", "drop", &"item"), "game/party#drop#2")


# ---- AC 2: a removed id is never handed out again; n is raised past any id in the store ----------

func test_removed_made_id_is_never_handed_out_again() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	for i: int in 2:
		a.make("game/party", &"party", "drop", &"item")

	assert_true(a.remove("game/party#drop#2", &"item"))
	var next: String = a.make("game/party", &"party", "drop", &"item")

	assert_eq(next, "game/party#drop#3")
	assert_true(store.is_removed("game/party#drop#2"))
	assert_eq(store.record(next).get("kind"), &"item")


func test_make_is_raised_past_a_record_already_in_the_store() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	# As a later read may leave it: the record is there, the count is not.
	a.set_field("gorge/creature/shaman#summon#7", &"creature", "hp", 3)
	assert_eq(store.made_counts(), {})

	var next: String = a.make("gorge/creature/shaman", &"creature", "summon", &"creature")

	assert_eq(next, "gorge/creature/shaman#summon#8")
	assert_eq(store.made_counts(), {"gorge/creature/shaman": 8})
	assert_eq(store.get_field("gorge/creature/shaman#summon#7", "hp", 0), 3)


func test_make_is_raised_past_a_grandchild_whose_parent_is_gone() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var a: FieldWriter = made[1]
	# As a later read may leave it: a summon's summon is there, its maker and the count are not.
	a.set_field("gorge/creature/shaman#summon#9#summon#1", &"creature", "hp", 3)

	var next: String = a.make("gorge/creature/shaman", &"creature", "summon", &"creature")

	assert_eq(next, "gorge/creature/shaman#summon#10")


func test_make_is_raised_past_a_removal_mark_already_in_the_store() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var a: FieldWriter = made[1]
	a.remove("game/party#drop#5", &"item")

	assert_eq(a.make("game/party", &"party", "gift", &"item"), "game/party#gift#6")


func test_make_scan_reads_only_ids_of_that_maker() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var a: FieldWriter = made[1]
	# Another maker whose id starts with this maker's, and a maker's own made thing's made thing.
	a.set_field("gorge/creature/shamanx#summon#9", &"creature", "hp", 1)
	a.set_field("gorge/creature/sham#summon#9", &"creature", "hp", 1)

	assert_eq(a.make("gorge/creature/shaman", &"creature", "summon", &"creature"),
			"gorge/creature/shaman#summon#1")


# ---- AC 3: a made thing's own makes have a count apart from its maker's -------------------------

func test_summon_of_a_summon_has_a_count_apart_from_its_maker() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	a.make("gorge/creature/shaman", &"creature", "summon", &"creature")
	var summon: String = a.make("gorge/creature/shaman", &"creature", "summon", &"creature")

	var grandchild: String = a.make(summon, &"creature", "summon", &"creature")
	var third: String = a.make("gorge/creature/shaman", &"creature", "summon", &"creature")

	assert_eq(summon, "gorge/creature/shaman#summon#2")
	assert_eq(grandchild, "gorge/creature/shaman#summon#2#summon#1")
	assert_eq(third, "gorge/creature/shaman#summon#3")
	assert_eq(store.made_counts(), {"gorge/creature/shaman": 3,
			"gorge/creature/shaman#summon#2": 1})


# ---- AC 4: a refused make returns "", one line, one fault, no count changed ---------------------

func test_refused_make_returns_empty_with_one_line_and_one_fault_and_no_change() -> void:
	# [maker id, what, kind, the word the line must hold]
	var cases: Array = [
		["game/party", "drop", &"lever", "lever"],       # another writer's kind
		["game/party", "drop", &"chest", "chest"],       # a kind nobody registered
		["game/party", "", &"item", "what"],             # empty what
		["game/party", "dr#op", &"item", "what"],        # what holding #
		["game/party", "dr/op", &"item", "what"],        # what holding /
		["", "drop", &"item", "id"],                     # maker id empty
		["gorge", "drop", &"item", "id"],                # maker id of one segment
		["game/party#drop#0", "drop", &"item", "id"],    # maker id a malformed made id
		["gorge//shaman", "drop", &"item", "id"],        # maker id with an empty segment
	]
	for case: Array in cases:
		var sink: RecordingLogSink = RecordingLogSink.new()
		var made: Array = _store(sink)
		var store: WorldState = made[0]
		var a: FieldWriter = made[1]
		a.make("game/party", &"party", "drop", &"item")
		var counts: Dictionary = store.made_counts()
		var before: Dictionary = _snapshot(store)

		var id: String = a.make(case[0], &"party", case[1], case[2])

		var label: String = "make(%s, %s, %s)" % [case[0], case[1], case[2]]
		assert_eq(id, "", label)
		assert_eq(store.report().size(), 1, "report lines of %s" % label)
		if store.report().size() == 1:
			assert_true(store.report()[0].contains(case[3]),
					"%s line names %s: %s" % [label, case[3], store.report()[0]])
		assert_eq(sink.fault_count(), 1, "faults of %s" % label)
		assert_eq(store.made_counts(), counts, "counts after %s" % label)
		assert_eq(_snapshot(store), before, "store after %s" % label)


func test_make_through_a_writer_the_store_did_not_make_is_refused() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var stray: FieldWriter = FieldWriter.new(store, Log.new(sink))
	var before: Dictionary = _snapshot(store)

	var id: String = stray.make("game/party", &"party", "drop", &"item")

	assert_eq(id, "")
	assert_eq(sink.fault_count(), 1)
	assert_eq(store.made_counts(), {})
	assert_eq(_snapshot(store), before)


func test_make_through_a_writer_whose_store_is_gone_is_refused() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = WorldState.new(Log.new(sink))
	var a: FieldWriter = store.register(&"item", "count", StateClass.KEPT, TYPE_INT)
	store = null

	assert_eq(a.make("game/party", &"party", "drop", &"item"), "")
	assert_eq(sink.fault_count(), 1)


# ---- AC 5: 200 makes from four makers, removes and rests between: no id twice -------------------

func test_two_hundred_makes_with_removes_and_rests_never_repeat_an_id() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Array = _store(sink)
	var store: WorldState = made[0]
	var a: FieldWriter = made[1]
	var rest_kinds: Array[StringName] = [&"item"]
	var seen: Dictionary = {}
	var live: Array[String] = []
	var removed: Array[String] = []
	var rests: int = 0

	for i: int in RUN_MAKES:
		var kind: StringName = &"item" if i % 2 == 0 else &"creature"
		var id: String = a.make(RUN_MAKERS[i % RUN_MAKERS.size()], &"maker",
				RUN_WHATS[i % RUN_WHATS.size()], kind)
		assert_ne(id, "", "make %d refused" % i)
		assert_false(seen.has(id), "make %d handed out %s twice" % [i, id])
		seen[id] = kind
		live.append(id)
		if i % 7 == 6:
			var gone: String = live.pop_front()
			assert_true(a.remove(gone, seen[gone]), "remove of %s" % gone)
			removed.append(gone)
		if i % 11 == 10:
			var counts: Dictionary = store.made_counts()
			assert_true(a.rest(rest_kinds), "rest after make %d" % i)
			assert_eq(store.made_counts(), counts, "counts changed by the rest after make %d" % i)
			rests += 1
		for held: String in live:
			if store.record(held).is_empty():
				fail("%s is not in the store after make %d" % [held, i])
				break

	assert_eq(seen.size(), RUN_MAKES)
	assert_eq(rests, 18, "rests after makes 10, 21, ... 197")
	for gone: String in removed:
		assert_true(store.is_removed(gone), "%s not marked removed" % gone)
	var total: int = 0
	var counts: Dictionary = store.made_counts()
	for maker: String in counts:
		total += counts[maker]
	assert_eq(total, RUN_MAKES, "the counts hold every make")
	assert_eq(store.report(), [] as Array[String])
	assert_eq(sink.fault_count(), 0)

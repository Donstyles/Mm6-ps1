## Heroes and party story 019, the saved hero records (GDD rules 2 and 20; AC-23, the save half;
## ADR-0003 Decisions 1, 2, 3, 10, 11, 12; ADR-0005 Decision 6; ADR-0018 Decision 9, Key Interfaces
## `register_fields`, `save_writer`). `register_fields(store)` declares kind `hero` with rule 2's
## fields; `save_writer().write_to(store)` writes each hero's record `game/party/hero/<slot>` (slots
## 1 to 4) at the collect step, and never a final value, a modifier, a band or a `BearerId`; it writes
## nothing in No party or while Building; it runs last of `SaveAndLoad`'s writers.
##
## A real `WorldState` and `RecordingLogSink`. A part's callback and a writer's `on_write` are
## Callables to methods of this suite (held by object id), so module, part and suite hold no cycle.
extends "res://tests/support/test_case.gd"

const KIND: StringName = &"hero"
# Rule 2's fields as registered, in the order H&P registers them.
const RECORD_FIELDS: Array[String] = ["slot", "name_text", "calling", "portrait_set", "voice_set",
		"brawn", "aim", "quickness", "grit", "wits", "spirit", "fortune", "health", "mana"]
const SYSTEM: StringName = &"test_gear"
const LABEL: StringName = &"party.test.gear"
# The committed field-table snapshot of the current save format (ADR-0003 Decision 10).
const SNAPSHOT_PATH: String = "res://tests/fixtures/save/field_table_snapshot.json"
# The snapshot's words for a class and a type.
const CLASS_WORDS: Dictionary = {"kept": StateClass.KEPT, "rest": StateClass.REST, "unload": StateClass.UNLOAD}
const TYPE_WORDS: Dictionary = {"bool": TYPE_BOOL, "int": TYPE_INT, "float": TYPE_FLOAT,
		"String": TYPE_STRING, "StringName": TYPE_STRING_NAME, "Vector3": TYPE_VECTOR3}
# A 14-character name (`hero_name_max`) with letters outside ASCII (QA edge case).
const WIDE_NAME: String = "Ælfrida Þórsdó"

var _rig: PartyRig = null
var _store: WorldState = null
var _store_sink: RecordingLogSink = null
# What each recording writer saw: the hero records in the store at its turn.
var _heroes_at_turn: Array[int] = []
# A dump of the store taken by a part's callback, and the fault count then.
var _building_dump_before: String = ""
var _building_dump_after: String = ""


func before_each() -> void:
	_store_sink = RecordingLogSink.new()
	_store = WorldState.new(Log.new(_store_sink))


func after_each() -> void:
	_rig = null
	_store = null
	_store_sink = null
	_heroes_at_turn.clear()
	_building_dump_before = ""
	_building_dump_after = ""


# ---- fixtures ---------------------------------------------------------------------------------

func _change(bearer: BearerId, stat_name: StringName, value: float, item: StringName) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = bearer
	change.stat_name = stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = value
	change.source_system = SYSTEM
	change.source_item = item
	change.label = LABEL
	return change


# A Live party with gear on every hero (+2 Brawn, +1 Grit, +10 max health), Aldith harmed by 10,
# Wenna Down, Tobin 5 mana spent, Corm's Grit raised by 1.
func _mid_play() -> void:
	_rig = PartyRig.new()
	_rig.party.register_fields(_store)
	_rig.build_live()
	var changes: Array[ModifierChange] = []
	for slot: int in BearerId.HERO_SLOTS:
		changes.append(_change(BearerId.hero(slot), &"brawn", 2.0, &"ring"))
		changes.append(_change(BearerId.hero(slot), &"grit", 1.0, &"belt"))
		changes.append(_change(BearerId.hero(slot), &"max_health", 10.0, &"charm"))
	var answer: ChangeAnswer = ChangeAnswer.new()
	_rig.party.apply(changes, answer)
	assert_true(answer.accepted, "the gear is put on: %s" % answer.reason)
	var pool: PoolAnswer = PoolAnswer.new()
	_rig.party.party_pools().change_health(PartyRig.ALDITH, -10, &"blow", pool)
	_rig.party.party_pools().change_health(PartyRig.WENNA, -500, &"blow", pool)
	_rig.party.party_pools().spend_mana(PartyRig.TOBIN, 5, &"spell")
	_rig.party.raise_natural(PartyRig.CORM, &"grit", 1, &"find")
	_rig.forget()


func _id(slot: int) -> String:
	return HeroesAndParty.saved_id(slot)


# The expected kept fields of the hero in `slot`, read from the module's own record, natural table
# and pools.
func _expected_record(slot: int) -> Dictionary:
	var record: HeroRecord = HeroRecord.new()
	_rig.party.hero_of(slot, record)
	var want: Dictionary = {"slot": slot + 1, "name_text": record.name_text, "calling": record.calling,
			"portrait_set": record.portrait_set, "voice_set": record.voice_set,
			"health": _rig.party.health_of(slot), "mana": _rig.party.mana_of(slot)}
	for attribute: StringName in PartyData.ATTRIBUTES:
		want[String(attribute)] = _rig.party.natural_of(slot, attribute)
	return want


func _count_heroes(store: WorldState) -> void:
	_heroes_at_turn.append(store.ids_by_kind(KIND).size())


# A part's callback: the module's writer run while Building.
func _write_while_building(_part_store: WorldState, _from_save: bool) -> void:
	_building_dump_before = _store.dump()
	_rig.party.save_writer().write_to(_store)
	_building_dump_after = _store.dump()


# The field table of kind `hero` in the snapshot's words.
func _in_words(table: Dictionary) -> Dictionary:
	var words: Dictionary = {}
	for field: String in table:
		var entry: Dictionary = table[field]
		words[field] = {"class": CLASS_WORDS.find_key(entry["state_class"]),
				"type": TYPE_WORDS.find_key(entry["type"]), "range": entry["range"]}
	return words


# The snapshot's `hero` kind with its JSON numbers made whole (ranges are ints in the table).
func _snapshot_heroes() -> Dictionary:
	var text: String = FileAccess.get_file_as_string(SNAPSHOT_PATH)
	var parsed: Variant = JSON.parse_string(text)
	assert_true(parsed is Dictionary, "the snapshot is a JSON object")
	if not parsed is Dictionary:
		return {}
	var heroes: Dictionary = (parsed as Dictionary).get("hero", {})
	for field: String in heroes:
		var whole: Array = []
		for end: Variant in heroes[field]["range"]:
			whole.append(int(end))
		heroes[field]["range"] = whole
	return heroes


func _shipped_party(logger: Log) -> HeroesAndParty:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	catalog.load_all("res://assets/data", RealSchemas.all())
	var callings: Array[CallingDef] = []
	callings.assign(catalog.records(PartySchema.CALLINGS_FILE_ID))
	var heroes: Array[FirstHeroDef] = []
	heroes.assign(catalog.records(PartySchema.FIRST_PARTY_FILE_ID))
	return HeroesAndParty.new(callings, heroes, catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning,
			Deferrer.new(PartyData.DEFERRED_CALLS_MAX, logger), logger)


# ---- criterion 1: register_fields declares kind hero with rule 2's fields ----------------------

func test_register_fields_declares_kind_hero_with_rule_2s_fields_classes_types_and_ranges() -> void:
	# Arrange
	_rig = PartyRig.new()
	# Act
	_rig.party.register_fields(_store)
	# Assert
	var table: Dictionary = _store.field_table()
	assert_eq(table.keys(), [KIND], "H&P registers one kind, hero (no game/party record)")
	var heroes: Dictionary = table.get(KIND, {})
	assert_eq(heroes.keys(), RECORD_FIELDS, "rule 2's fields and nothing more")
	var kept: int = StateClass.KEPT
	assert_eq(heroes.get("slot"), {"state_class": kept, "type": TYPE_INT, "range": [1, 4]})
	assert_eq(heroes.get("name_text"), {"state_class": kept, "type": TYPE_STRING, "range": []})
	for field: String in ["calling", "portrait_set", "voice_set"]:
		assert_eq(heroes.get(field), {"state_class": kept, "type": TYPE_STRING_NAME, "range": []}, field)
	for attribute: StringName in PartyData.ATTRIBUTES:
		assert_eq(heroes.get(String(attribute)), {"state_class": kept, "type": TYPE_INT, "range": [1, 50]},
				"%s: [attr_min, attr_natural_max]" % attribute)
	for pool: String in ["health", "mana"]:
		assert_eq(heroes.get(pool), {"state_class": kept, "type": TYPE_INT, "range": [0, 999]},
				"%s: [0, pool_limit_cap]" % pool)
	assert_eq(_rig.faults(), [] as Array[String])
	assert_eq(_store_sink.fault_count(), 0)


func test_the_ranges_come_from_the_knobs_registered_at_boot() -> void:
	# Arrange: other knobs (inside the schema's safe ranges).
	_rig = PartyRig.new([], [], {"knobs": {"attr_natural_max": 60, "pool_limit_cap": 700}})
	# Act
	_rig.party.register_fields(_store)
	# Assert
	var heroes: Dictionary = _store.field_table().get(KIND, {})
	assert_eq(heroes.get("grit", {}).get("range"), [1, 60])
	assert_eq(heroes.get("health", {}).get("range"), [0, 700])
	assert_eq(heroes.get("mana", {}).get("range"), [0, 700])


func test_a_second_register_fields_is_one_fault_and_keeps_the_first_writer() -> void:
	# Arrange
	_rig = PartyRig.new()
	_rig.party.register_fields(_store)
	var other: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	_rig.build_live()
	# Act
	_rig.party.register_fields(other)
	_rig.party.save_writer().write_to(_store)
	# Assert
	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))
	assert_true(_rig.faults().size() == 1 and _rig.faults()[0].contains("register_fields"), str(_rig.faults()))
	assert_eq(other.field_table(), {}, "nothing registered in the second store")
	assert_eq(_store.ids_by_kind(KIND).size(), 4, "the first writer still writes")


func test_register_fields_with_no_store_is_one_fault_and_registers_nothing() -> void:
	# Arrange
	_rig = PartyRig.new()
	# Act
	_rig.party.register_fields(null)
	# Assert
	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))
	_rig.party.register_fields(_store)
	assert_eq(_store.field_table().keys(), [KIND], "a later good call registers")


func test_a_refused_registration_keeps_no_writer_and_a_later_call_may_register() -> void:
	# Arrange: kind hero already taken by another owner.
	_rig = PartyRig.new()
	var squatter: FieldWriter = _store.register(KIND, "slot", StateClass.KEPT, TYPE_INT)
	assert_not_null(squatter)
	var other: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	# Act
	_rig.party.register_fields(_store)
	_rig.party.register_fields(other)
	# Assert
	assert_eq(_store_sink.fault_count(), 1, "the store refused the kind once")
	assert_eq(other.field_table().keys(), [KIND], "no writer was kept, so the second call registered")


func test_saved_id_numbers_slots_1_to_4() -> void:
	assert_eq(HeroesAndParty.saved_id(0), "game/party/hero/1")
	assert_eq(HeroesAndParty.saved_id(3), "game/party/hero/4")


# ---- criterion 2: four records, rule 2's fields and pools, no final value ---------------------

func test_write_to_puts_four_records_with_each_heros_rule_2_fields_and_current_pools() -> void:
	# Arrange
	_mid_play()
	# Act
	_rig.party.save_writer().write_to(_store)
	# Assert
	assert_eq(_store.ids_by_kind(KIND), ["game/party/hero/1", "game/party/hero/2", "game/party/hero/3",
			"game/party/hero/4"] as Array[String])
	for slot: int in BearerId.HERO_SLOTS:
		var record: Dictionary = _store.record(_id(slot))
		assert_eq(record.get("kind"), KIND)
		assert_eq(record.get("kept"), _expected_record(slot), "slot %d" % slot)
		assert_eq(record.get("rest"), {}, "slot %d: nothing reset on rest" % slot)
		assert_eq(record.get("unload"), {}, "slot %d: nothing lost on unload" % slot)
	assert_eq(_rig.heard, [], "the writer announces nothing")
	assert_eq(_rig.faults(), [] as Array[String])
	assert_eq(_store.report(), [] as Array[String], "no write refused")


func test_the_record_holds_natural_values_and_pools_not_finals_modifiers_or_bands() -> void:
	# Arrange: every hero's Brawn final is its natural + 2, Grit + 1; Corm's Grit raised.
	_mid_play()
	# Act
	_rig.party.save_writer().write_to(_store)
	# Assert
	for slot: int in BearerId.HERO_SLOTS:
		var kept: Dictionary = _store.record(_id(slot)).get("kept", {})
		var hero: BearerId = BearerId.hero(slot)
		assert_eq(kept.get("brawn"), _rig.party.natural_of(slot, &"brawn"), "natural Brawn, slot %d" % slot)
		assert_ne(float(kept.get("brawn", 0)), _rig.party.stat_value(hero, &"brawn"), "not the final, slot %d" % slot)
		assert_eq(kept.keys(), RECORD_FIELDS, "only rule 2's fields, slot %d" % slot)
		for field: String in kept:
			var value: Variant = kept[field]
			assert_true(typeof(value) in [TYPE_INT, TYPE_STRING, TYPE_STRING_NAME],
					"slot %d %s is a plain value, no object" % [slot, field])
	assert_eq(_store.record(_id(PartyRig.CORM)).get("kept", {}).get("grit"), 15, "Corm's raise is saved (14 + 1)")
	assert_eq(_store.record(_id(PartyRig.WENNA)).get("kept", {}).get("health"), 0, "a Down hero is written as 0")
	assert_eq(_store.record(_id(PartyRig.ALDITH)).get("kept", {}).get("health"), 98, "108 at the build, harmed by 10 (gear raised the limit, filled nothing)")
	assert_eq(_store.record(_id(PartyRig.TOBIN)).get("kept", {}).get("mana"), 61, "66 less 5 spent")
	var dumped: String = _store.dump()
	for word: String in ["max_health", "band", "modifier", "stack", "counted", "bearer"]:
		assert_false(dumped.contains(word), "the store holds no %s" % word)


func test_a_fourteen_character_name_outside_ascii_is_written_as_a_string() -> void:
	# Arrange
	var rows: Array = PartyData.first_party_rows()
	rows = PartyData.with_row(rows, 0, {"name_text": WIDE_NAME})
	_rig = PartyRig.new(PartyData.first_heroes(rows))
	_rig.party.register_fields(_store)
	assert_eq(WIDE_NAME.length(), 14)
	_rig.build_live()
	# Act
	_rig.party.save_writer().write_to(_store)
	# Assert
	var written: Variant = _store.get_field(_id(PartyRig.ALDITH), "name_text", null)
	assert_eq(typeof(written), TYPE_STRING)
	assert_eq(written, WIDE_NAME)


func test_writing_twice_overwrites_the_same_four_records() -> void:
	# Arrange
	_mid_play()
	_rig.party.save_writer().write_to(_store)
	var pool: PoolAnswer = PoolAnswer.new()
	_rig.party.party_pools().change_health(PartyRig.CORM, -7, &"blow", pool)
	# Act
	_rig.party.save_writer().write_to(_store)
	# Assert
	assert_eq(_store.ids_by_kind(KIND).size(), 4)
	assert_eq(_store.get_field(_id(PartyRig.CORM), "health", -1), _rig.party.health_of(PartyRig.CORM))


func test_save_writer_is_made_once() -> void:
	_rig = PartyRig.new()
	assert_true(_rig.party.save_writer() == _rig.party.save_writer(), "the same adapter every call")


func test_a_live_party_with_no_register_fields_writes_nothing_and_is_one_fault() -> void:
	# Arrange
	_rig = PartyRig.new()
	_rig.build_live()
	var before: String = _store.dump()
	# Act
	_rig.party.save_writer().write_to(_store)
	# Assert
	assert_eq(_store.dump(), before)
	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))


# ---- criterion 3: No party and Building write nothing and log nothing ---------------------------

func test_in_no_party_the_writer_writes_nothing_and_logs_nothing() -> void:
	# Arrange
	_rig = PartyRig.new()
	_rig.party.register_fields(_store)
	var before: String = _store.dump()
	# Act
	_rig.party.save_writer().write_to(_store)
	# Assert
	assert_eq(_store.dump(), before, "the store is unchanged")
	assert_eq(_rig.sink.entries, [], "nothing logged")
	assert_eq(_store_sink.entries, [], "the store logged nothing")


func test_after_a_drop_the_writer_writes_nothing() -> void:
	# Arrange
	_rig = PartyRig.new()
	_rig.party.register_fields(_store)
	_rig.build_live()
	_rig.party.drop_party()
	_rig.forget()
	# Act
	_rig.party.save_writer().write_to(_store)
	# Assert
	assert_eq(_store.ids_by_kind(KIND), [] as Array[String])
	assert_eq(_rig.sink.entries, [])


func test_while_building_the_writer_writes_nothing_and_logs_nothing() -> void:
	# Arrange: a part runs the writer while the party is Building.
	_rig = PartyRig.new()
	_rig.party.register_fields(_store)
	var part: RecordingBuildPart = RecordingBuildPart.new(&"probe", [] as Array[StringName])
	part.on_rebuild = _write_while_building
	_rig.party.bind_build_parts([part] as Array[PartyBuildPart])
	# Act
	var status: int = _rig.build_live()
	# Assert
	assert_eq(status, LoadingTask.Status.DONE)
	assert_ne(_building_dump_before, "", "the part ran")
	assert_eq(_building_dump_after, _building_dump_before, "the store is unchanged while Building")
	assert_eq(_rig.sink.entries, [], "nothing logged")


# ---- criterion 4: the field-table snapshot ------------------------------------------------------

func test_the_hero_kind_over_the_shipped_data_matches_the_committed_snapshot() -> void:
	# Arrange: H&P over the shipped knobs, as App builds it.
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _shipped_party(Log.new(sink))
	# Act
	party.register_fields(_store)
	# Assert: any difference fails; an addition is written into the snapshot in the same change.
	var live: Dictionary = _in_words(_store.field_table().get(KIND, {}))
	var snapshot: Dictionary = _snapshot_heroes()
	assert_eq(live.keys(), snapshot.keys(), "the same fields in the same order")
	for field: String in live:
		assert_eq(live[field], snapshot.get(field), "hero.%s" % field)
	assert_eq(sink.fault_count(), 0)


# ---- criterion 5: last of SaveAndLoad's writers -------------------------------------------------

func test_in_the_collect_heroes_and_party_writes_after_every_other_writer() -> void:
	# Arrange: the fixed order's writers that exist now (ADR-0005 Decision 6), H&P last.
	_mid_play()
	var journal: Array[StringName] = []
	var writers: Array[SaveWriter] = []
	for label: StringName in [&"game_flow", &"movement", &"conditions"]:
		var recording: RecordingSaveWriter = RecordingSaveWriter.new(label, journal)
		recording.on_write = _count_heroes
		writers.append(recording)
	writers.append(_rig.party.save_writer())
	var save_and_load: SaveAndLoad = SaveAndLoad.new(_store, writers, Log.new(RecordingLogSink.new()))
	# Act
	save_and_load.collect()
	# Assert
	assert_eq(journal, [&"game_flow", &"movement", &"conditions"] as Array[StringName])
	assert_eq(_heroes_at_turn, [0, 0, 0] as Array[int], "no hero record existed at any other writer's turn")
	assert_eq(_store.ids_by_kind(KIND).size(), 4, "H&P wrote, last")
	save_and_load.teardown()


# ---- the adapter holds a Callable, never the module ---------------------------------------------

func test_the_writer_does_not_keep_the_module_alive_and_once_it_is_freed_is_one_fault() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var writer: SaveWriter = _writer_of_a_freed_module(Log.new(sink))
	# Act
	writer.write_to(_store)
	# Assert
	assert_eq(sink.fault_count(), 1, str(sink.entries))
	assert_eq(_store.ids_by_kind(KIND), [] as Array[String])


func _writer_of_a_freed_module(logger: Log) -> SaveWriter:
	var party: HeroesAndParty = PartyData.module(logger)
	return party.save_writer()


# ---- story 017 lead ruling 2: parts are handed the store register_fields kept --------------------

func test_after_register_fields_each_build_part_is_handed_that_store() -> void:
	# Arrange
	_rig = PartyRig.new()
	_rig.party.register_fields(_store)
	var part: RecordingBuildPart = RecordingBuildPart.new(&"probe", [] as Array[StringName])
	_rig.party.bind_build_parts([part] as Array[PartyBuildPart])
	# Act
	_rig.build_live()
	# Assert
	assert_eq(part.calls.size(), 1)
	assert_true(part.calls.size() == 1 and part.calls[0][1] == _store, "the registered store, for reads")

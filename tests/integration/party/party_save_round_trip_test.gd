## Heroes and party story 020, the round trip (GDD rule 20; AC-23; TR-party-001 and TR-party-015
## save halves; ADR-0003 Decisions 11 and 12; ADR-0018 Decision 9; story 020's lead ruling 3). A
## party in mid-play (gear from a build part, pools changed, a raise, a hero Down) is collected by
## the real `SaveAndLoad.collect`, the records are read with `store.record`, the store is cleared,
## the records are put back through the module's own writer (a stand-in for `SaveFile.read`), the
## party is dropped and built from the store with the same gear part: every record field and every
## final value is the same as before, and the store held no final value and no modifier.
##
## A part's callback is a Callable to a method of this suite (held by object id), so module, part
## and suite hold no cycle.
extends "res://tests/support/test_case.gd"

const KIND: StringName = &"hero"
const DONE: int = LoadingTask.Status.DONE
# Rule 2's saved fields, as story 019 registers them; nothing else may be in a record.
const RECORD_FIELDS: Array[String] = ["slot", "name_text", "calling", "portrait_set", "voice_set",
		"brawn", "aim", "quickness", "grit", "wits", "spirit", "fortune", "health", "mana"]
const SYSTEM: StringName = &"test_gear"
const LABEL: StringName = &"party.test.gear"

var _rig: PartyRig = null
var _store: WorldState = null
var _store_sink: RecordingLogSink = null
var _journal: Array[StringName] = []
var _part: RecordingBuildPart = null


func before_each() -> void:
	_store_sink = RecordingLogSink.new()
	_store = WorldState.new(Log.new(_store_sink))
	_rig = PartyRig.new()
	_rig.party.register_fields(_store)
	_part = RecordingBuildPart.new(&"gear", _journal)
	_part.on_rebuild = _gear
	_rig.party.bind_build_parts([_part] as Array[PartyBuildPart])


func after_each() -> void:
	_rig = null
	_store = null
	_store_sink = null
	_journal.clear()
	_part = null


# ---- fixtures ---------------------------------------------------------------------------------

func _change(slot: int, stat_name: StringName, kind: ModifierChange.Kind, value: float, item: StringName) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = BearerId.hero(slot)
	change.stat_name = stat_name
	change.kind = kind
	change.value = value
	change.source_system = SYSTEM
	change.source_item = item
	change.label = LABEL
	return change


# The gear part, in every build: on each hero +2 Brawn, +1 Grit, +10 max health, +10% Wits.
func _gear(_part_store: WorldState, _from_save: bool) -> void:
	var changes: Array[ModifierChange] = []
	for slot: int in BearerId.HERO_SLOTS:
		changes.append(_change(slot, &"brawn", ModifierChange.Kind.FLAT, 2.0, &"ring"))
		changes.append(_change(slot, &"grit", ModifierChange.Kind.FLAT, 1.0, &"belt"))
		changes.append(_change(slot, &"max_health", ModifierChange.Kind.FLAT, 10.0, &"charm"))
		changes.append(_change(slot, &"wits", ModifierChange.Kind.PERCENT, 10.0, &"circlet"))
	var answer: ChangeAnswer = ChangeAnswer.new()
	_rig.party.apply(changes, answer)
	assert_true(answer.accepted, "the gear is put on: %s" % answer.reason)


# A Live party with the gear, Aldith harmed by 10, Wenna Down, Tobin 5 mana spent, Corm's Grit
# raised by 1.
func _mid_play() -> void:
	assert_eq(_rig.build_live(), DONE)
	var pool: PoolAnswer = PoolAnswer.new()
	_rig.party.party_pools().change_health(PartyRig.ALDITH, -10, &"blow", pool)
	_rig.party.party_pools().change_health(PartyRig.WENNA, -500, &"blow", pool)
	_rig.party.party_pools().spend_mana(PartyRig.TOBIN, 5, &"spell")
	assert_eq(_rig.party.raise_natural(PartyRig.CORM, &"grit", 1, &"find"), 1)
	_rig.forget()


# Every record field and every final value the module answers, per hero.
func _everything() -> Array:
	var all: Array = []
	var record: HeroRecord = HeroRecord.new()
	for slot: int in BearerId.HERO_SLOTS:
		var id: BearerId = BearerId.hero(slot)
		_rig.party.hero_of(slot, record)
		var hero: Dictionary = {"slot": record.slot, "name_text": record.name_text, "calling": record.calling,
				"portrait_set": record.portrait_set, "voice_set": record.voice_set,
				"health": _rig.party.health_of(slot), "mana": _rig.party.mana_of(slot),
				"down": _rig.party.is_down(slot), "band": _rig.party.band_of(slot),
				"modifiers": _rig.party.modifier_count(id)}
		for attribute: StringName in PartyData.ATTRIBUTES:
			hero["natural " + attribute] = _rig.party.natural_of(slot, attribute)
			hero["edge " + attribute] = _rig.party.edge_of(slot, attribute)
		for def: StatDef in PartyData.party_stat_defs():
			hero["final " + def.stat_name] = _rig.party.stat_value(id, def.stat_name)
		all.append(hero)
	return all


func _saved_records() -> Dictionary:
	var records: Dictionary = {}
	for slot: int in BearerId.HERO_SLOTS:
		records[HeroesAndParty.saved_id(slot)] = _store.record(HeroesAndParty.saved_id(slot))
	return records


# Puts each record's kept fields back through the module's own writer (a stand-in for a read).
func _put_back(records: Dictionary) -> void:
	var writer: FieldWriter = _rig.party._writer
	for id: String in records:
		var kept: Dictionary = records[id]["kept"]
		for field: String in kept:
			assert_true(writer.set_field(id, KIND, field, kept[field]), "%s of %s is put back" % [field, id])


func _collect() -> void:
	var writers: Array[SaveWriter] = [_rig.party.save_writer()]
	var save_and_load: SaveAndLoad = SaveAndLoad.new(_store, writers, Log.new(_store_sink))
	save_and_load.collect()
	save_and_load.teardown()


func _warnings() -> Array[String]:
	var found: Array[String] = []
	for entry: Array in _rig.sink.entries:
		if entry[0] == Log.Level.WARN:
			found.append(String(entry[2]))
	return found


# ---- AC-23 -------------------------------------------------------------------------------------

func test_a_party_in_mid_play_saved_cleared_put_back_and_built_from_the_store_is_the_same() -> void:
	# Arrange
	_mid_play()
	var before: Array = _everything()
	_collect()
	var saved: Dictionary = _saved_records()
	_store.clear()
	assert_eq(_store.ids_by_kind(KIND), [] as Array[String], "the store is empty after clear")
	_put_back(saved)
	assert_true(_rig.party.drop_party(), "the party is dropped")
	_rig.forget()
	# Act
	var status: int = _rig.run_task(_rig.party.build_task(true))
	# Assert
	assert_eq(status, DONE)
	var after: Array = _everything()
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(after[slot], before[slot], "slot %d" % (slot + 1))
	assert_eq(_rig.heard, [[&"party_ready"]])
	assert_eq(_rig.faults(), [] as Array[String])
	assert_eq(_warnings(), [] as Array[String], "nothing out of range in a real round trip")
	assert_eq(_part.calls.size(), 2, "the gear part ran in both builds")
	if _part.calls.size() == 2:
		assert_eq(_part.calls[1][2], true, "the second build is from a save")


func test_the_mid_play_values_are_not_the_starting_ones() -> void:
	# Arrange: guards the round trip test against a party that never changed
	_mid_play()
	# Act
	var now: Array = _everything()
	# Assert
	assert_eq(now[PartyRig.ALDITH]["health"], 108 + 4 + 10 - 10, "Grit 17 and +10 gear, harmed by 10")
	assert_eq(now[PartyRig.WENNA]["down"], true)
	assert_eq(now[PartyRig.CORM]["natural grit"], 15)
	assert_eq(now[PartyRig.TOBIN]["mana"], int(now[PartyRig.TOBIN]["final max_mana"]) - 5, "5 spent from full")
	assert_true(now[PartyRig.TOBIN]["final wits"] != 18.0, "the percent gear moved Wits")


func test_the_store_holds_rule_2s_fields_only_no_final_value_and_no_modifier() -> void:
	# Arrange
	_mid_play()
	# Act
	_collect()
	# Assert
	var saved: Dictionary = _saved_records()
	for id: String in saved:
		var record: Dictionary = saved[id]
		var fields: Array = (record["kept"] as Dictionary).keys()
		fields.sort()
		var want: Array = RECORD_FIELDS.duplicate()
		want.sort()
		assert_eq(fields, want, "%s holds rule 2's fields and nothing else" % id)
		assert_eq([record["rest"], record["unload"]], [{}, {}], "%s holds no other class" % id)
	var corm: Dictionary = saved[HeroesAndParty.saved_id(PartyRig.CORM)]["kept"]
	assert_eq(corm["grit"], 15, "the natural Grit, not the final 16")
	assert_eq(corm["brawn"], 18, "the natural Brawn, not the final 20")


func test_collecting_again_after_the_round_trip_gives_the_same_store() -> void:
	# Arrange
	_mid_play()
	_collect()
	var dump_before: String = _store.dump()
	var saved: Dictionary = _saved_records()
	_store.clear()
	_put_back(saved)
	_rig.party.drop_party()
	_rig.run_task(_rig.party.build_task(true))
	_store.clear()
	# Act
	_collect()
	# Assert
	assert_eq(_store.dump(), dump_before, "the rebuilt party saves the same records")

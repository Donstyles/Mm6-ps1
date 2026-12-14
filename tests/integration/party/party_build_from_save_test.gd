## Heroes and party story 020, the party built from a save (GDD rule 20; Edge Cases "The party and
## its records"; States and Transitions; AC-22, AC-28 load half; ADR-0018 Decision 9 and Validation
## 11; ADR-0003 Decision 9). `build_task(true)` reads the four hero records back from the store
## kept at `register_fields`: step 1 checks every record before any part runs; not exactly four
## records fails with `party.build.hero_count`, an unknown calling with
## `party.build.unknown_calling`, the party left in No party, no part run, nothing announced. A
## number out of range is brought into range with one warning each and the build goes on. Finals
## are rebuilt from the records and the parts; `party_ready` is the one announcement.
##
## Crafted records are written through the module's own `FieldWriter` (story 020's lead ruling 2,
## a stand-in until `SaveFile.read` exists, as story 013 used `_book`); out-of-range values come
## from `OutOfRangeWorldState` (lead ruling 1), since the registered ranges keep them out of a real
## store. A part's callback is a Callable to a method of this suite (held by object id), so module,
## part and suite hold no cycle.
extends "res://tests/support/test_case.gd"

const KIND: StringName = &"hero"
const DONE: int = LoadingTask.Status.DONE
const FAILED: int = LoadingTask.Status.FAILED
const NO_PARTY: int = PartyStats.PartyState.NO_PARTY
const BUILDING: int = PartyStats.PartyState.BUILDING
const LIVE: int = PartyStats.PartyState.LIVE
const SYSTEM: StringName = &"test_gear"
const LABEL: StringName = &"party.test.gear"
# Rule 22's first party as saved records: name, calling, portrait, voice, health, mana.
const FIRST: Array = [
	["Aldith", &"warden", &"aldith", &"voice_a", 108, 0],
	["Corm", &"hewer", &"corm", &"voice_b", 92, 0],
	["Wenna", &"outrider", &"wenna", &"voice_a", 63, 0],
	["Tobin", &"scrivener", &"tobin", &"voice_b", 36, 66],
]
# A 20-character name and its first 14 (`hero_name_max`).
const TWENTY: String = "Aldithwynnebertha Ro"
const FOURTEEN: String = "Aldithwynneber"

var _rig: PartyRig = null
var _store: WorldState = null
var _store_sink: RecordingLogSink = null
var _journal: Array[StringName] = []
var _part: RecordingBuildPart = null
# What the part saw while a build from a save was Building (criterion 5).
var _while_building: Array = []


func before_each() -> void:
	_store_sink = RecordingLogSink.new()
	_store = WorldState.new(Log.new(_store_sink))


func after_each() -> void:
	_rig = null
	_store = null
	_store_sink = null
	_journal.clear()
	_part = null
	_while_building.clear()


# ---- fixtures ---------------------------------------------------------------------------------

# A rig over `_store` with one recording part bound, its callback `on_rebuild` when given.
func _rig_over_store(on_rebuild: Callable = Callable()) -> void:
	_rig = PartyRig.new()
	_rig.party.register_fields(_store)
	_part = RecordingBuildPart.new(&"gear", _journal)
	_part.on_rebuild = on_rebuild
	_rig.party.bind_build_parts([_part] as Array[PartyBuildPart])


# The saved record of the first party's hero in code slot `slot`, with `changes` over it.
func _record(slot: int, changes: Dictionary = {}) -> Dictionary:
	var row: Array = FIRST[slot]
	var record: Dictionary = {"slot": slot + 1, "name_text": row[0], "calling": row[1],
			"portrait_set": row[2], "voice_set": row[3], "health": row[4], "mana": row[5]}
	var spread: Dictionary = {}
	for calling: Dictionary in PartyData.calling_rows():
		if StringName(calling["id"]) == row[1]:
			spread = calling["spread"]
	for attribute: StringName in PartyData.ATTRIBUTES:
		record[String(attribute)] = int(spread[String(attribute)])
	record.merge(changes, true)
	return record


# Writes `record` as the hero record of code slot `slot` through the module's own writer.
func _write(slot: int, record: Dictionary) -> void:
	var writer: FieldWriter = _rig.party._writer
	for field: String in record:
		var written: bool = writer.set_field(HeroesAndParty.saved_id(slot), KIND, field, record[field])
		assert_true(written, "%s of slot %d is written" % [field, slot + 1])


# Writes the four first-party records, `changes_by_slot[slot]` over each.
func _write_four(changes_by_slot: Dictionary = {}) -> void:
	for slot: int in BearerId.HERO_SLOTS:
		_write(slot, _record(slot, changes_by_slot.get(slot, {})))


func _from_save() -> int:
	return _rig.run_task(_rig.party.build_task(true))


func _name_of(slot: int) -> String:
	var record: HeroRecord = HeroRecord.new()
	_rig.party.hero_of(slot, record)
	return record.name_text


func _warnings() -> Array[String]:
	var found: Array[String] = []
	for entry: Array in _rig.sink.entries:
		if entry[0] == Log.Level.WARN:
			found.append(String(entry[2]))
	return found


# A part's callback: +2 Grit on slot 1 (code slot 0).
func _grit_plus_2(_part_store: WorldState, _from_save_flag: bool) -> void:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = BearerId.hero(PartyRig.ALDITH)
	change.stat_name = &"grit"
	change.kind = ModifierChange.Kind.FLAT
	change.value = 2.0
	change.source_system = SYSTEM
	change.source_item = &"belt"
	change.label = LABEL
	var answer: ChangeAnswer = ChangeAnswer.new()
	_rig.party.apply([change] as Array[ModifierChange], answer)
	assert_true(answer.accepted, "the part's +2 Grit is taken: %s" % answer.reason)


# A part's callback in a build from a save: the calls AC-28 says are refused while Building, and
# a raise of Aldith's Aim (12) by 2, each with the state and the faults it made.
func _calls_while_building(_part_store: WorldState, from_save: bool) -> void:
	if not from_save:
		return
	var faults_before: int = _rig.sink.fault_count()
	var pool: PoolAnswer = PoolAnswer.new()
	_rig.party.party_pools().change_health(PartyRig.CORM, -5, &"blow", pool)
	_while_building.append([&"state", _rig.party.party_state()])
	_while_building.append([&"change_health", pool.refused])
	_rig.party.restore_hero(PartyRig.CORM, &"rest")
	_rig.party.restore_party(&"rest")
	_while_building.append([&"restore_faults", _rig.sink.fault_count() - faults_before])
	var added: int = _rig.party.raise_natural(PartyRig.ALDITH, &"aim", 2, &"find")
	_while_building.append([&"raise", added, _rig.party.natural_of(PartyRig.ALDITH, &"aim")])
	_while_building.append([&"heard", _rig.heard.size()])


# ---- AC-22: a Warden with Grit 16 and health 200, +2 Grit from a part --------------------------

func test_a_saved_warden_at_health_200_with_plus_2_grit_from_a_part_is_held_to_116() -> void:
	# Arrange
	_rig_over_store(_grit_plus_2)
	_write_four({PartyRig.ALDITH: {"health": 200}})
	_rig.forget()
	# Act
	var status: int = _from_save()
	# Assert
	assert_eq(status, DONE)
	assert_eq(_rig.party.party_state(), LIVE)
	assert_eq(_rig.party.natural_of(PartyRig.ALDITH, &"grit"), 16, "the saved natural Grit")
	assert_eq(_rig.party.stat_value(BearerId.hero(PartyRig.ALDITH), &"grit"), 18.0)
	assert_eq(_rig.party.stat_value(BearerId.hero(PartyRig.ALDITH), &"max_health"), 116.0, "44 + 4 x 18")
	assert_eq(_rig.party.health_of(PartyRig.ALDITH), 116)
	assert_eq(_rig.heard, [[&"party_ready"]], "party_ready is the first and only announcement")
	assert_eq(_rig.faults(), [] as Array[String])
	assert_eq(_warnings(), [] as Array[String], "a pool above its rebuilt limit is held, not reported")


func test_the_part_is_handed_the_kept_store_and_from_save_true_after_step_1() -> void:
	# Arrange
	_rig_over_store()
	_write_four()
	# Act
	var status: int = _from_save()
	# Assert
	assert_eq(status, DONE)
	assert_eq(_part.calls.size(), 1)
	if _part.calls.size() == 1:
		assert_true(_part.calls[0][1] == _store, "the part reads the store kept at register_fields")
		assert_eq(_part.calls[0][2], true, "from_save")
	assert_eq(_rig.states, [NO_PARTY, BUILDING, BUILDING, LIVE] as Array[int], "step 1, the part, step 3")


func test_every_saved_field_comes_back_as_the_heroes_records_naturals_and_pools() -> void:
	# Arrange
	_rig_over_store()
	_write_four({PartyRig.WENNA: {"health": 20, "quickness": 19}, PartyRig.TOBIN: {"mana": 10, "name_text": "Tobias"}})
	# Act
	_from_save()
	# Assert
	var record: HeroRecord = HeroRecord.new()
	for slot: int in BearerId.HERO_SLOTS:
		_rig.party.hero_of(slot, record)
		var row: Array = FIRST[slot]
		assert_eq([record.calling, record.portrait_set, record.voice_set], [row[1], row[2], row[3]], "slot %d" % (slot + 1))
	assert_eq(_name_of(PartyRig.TOBIN), "Tobias")
	assert_eq(_rig.party.natural_of(PartyRig.WENNA, &"quickness"), 19)
	assert_eq([_rig.party.health_of(PartyRig.WENNA), _rig.party.mana_of(PartyRig.TOBIN)], [20, 10])
	assert_eq(_rig.party.health_of(PartyRig.CORM), 92)


# ---- AC-22, Validation 11: the refusals -------------------------------------------------------

func test_an_unknown_calling_fails_the_build_before_any_part_runs_and_announces_nothing() -> void:
	# Arrange
	_rig_over_store()
	_write_four({PartyRig.WENNA: {"calling": &"berserker"}, PartyRig.ALDITH: {"name_text": ""}})
	var task: LoadingTask = _rig.party.build_task(true)
	_rig.forget()
	# Act
	var status: int = _rig.run_task(task)
	# Assert
	assert_eq(status, FAILED)
	assert_eq(task.failure_text_key(), &"party.build.unknown_calling")
	assert_eq(_rig.party.party_state(), NO_PARTY)
	assert_eq(_rig.states, [NO_PARTY, NO_PARTY] as Array[int], "never Building")
	assert_eq(_part.calls.size(), 0, "no bound part ran")
	assert_eq(_rig.heard, [], "nothing announced")
	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))
	if _rig.faults().size() == 1:
		assert_true(_rig.faults()[0].contains("slot 3") and _rig.faults()[0].contains("berserker"), _rig.faults()[0])
	assert_eq(_warnings(), [] as Array[String], "no correction is reported for a refused build")
	assert_false(_rig.party.hero_of(PartyRig.ALDITH, HeroRecord.new()), "nothing written")


func test_three_hero_records_fail_the_build_with_hero_count() -> void:
	# Arrange
	_rig_over_store()
	for slot: int in 3:
		_write(slot, _record(slot))
	var task: LoadingTask = _rig.party.build_task(true)
	_rig.forget()
	# Act
	var status: int = _rig.run_task(task)
	# Assert
	assert_eq(status, FAILED)
	assert_eq(task.failure_text_key(), &"party.build.hero_count")
	assert_eq(_rig.party.party_state(), NO_PARTY)
	assert_eq(_part.calls.size(), 0, "no bound part ran")
	assert_eq(_rig.heard, [], "nothing announced")
	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))


func test_an_empty_store_fails_the_build_with_hero_count() -> void:
	# Arrange
	_rig_over_store()
	var task: LoadingTask = _rig.party.build_task(true)
	# Act
	var status: int = _rig.run_task(task)
	# Assert
	assert_eq([status, task.failure_text_key(), _rig.party.party_state()], [FAILED, &"party.build.hero_count", NO_PARTY])


func test_a_fifth_hero_record_fails_the_build_with_hero_count() -> void:
	# Arrange
	_rig_over_store()
	_write_four()
	_write(4, _record(0, {"slot": 4}))
	var task: LoadingTask = _rig.party.build_task(true)
	# Act
	var status: int = _rig.run_task(task)
	# Assert
	assert_eq([status, task.failure_text_key()], [FAILED, &"party.build.hero_count"])
	assert_eq(_part.calls.size(), 0)


func test_a_removed_hero_record_counts_as_missing() -> void:
	# Arrange
	_rig_over_store()
	_write_four()
	assert_true(_rig.party._writer.remove(HeroesAndParty.saved_id(PartyRig.TOBIN), KIND), "slot 4 removed")
	var task: LoadingTask = _rig.party.build_task(true)
	# Act
	var status: int = _rig.run_task(task)
	# Assert
	assert_eq([status, task.failure_text_key()], [FAILED, &"party.build.hero_count"])


func test_after_a_refused_build_the_corrected_save_builds() -> void:
	# Arrange
	_rig_over_store()
	_write_four({PartyRig.CORM: {"calling": &"berserker"}})
	_rig.run_task(_rig.party.build_task(true))
	_write(PartyRig.CORM, _record(PartyRig.CORM))
	_rig.forget()
	# Act
	var status: int = _from_save()
	# Assert
	assert_eq(status, DONE)
	assert_eq(_rig.heard, [[&"party_ready"]])
	assert_eq(_part.calls.size(), 1)


# ---- AC-22, Edge Cases: numbers out of range ---------------------------------------------------

func test_out_of_range_values_are_corrected_one_warning_each_and_the_build_goes_live() -> void:
	# Arrange
	_store = OutOfRangeWorldState.new(Log.new(_store_sink))
	_rig_over_store()
	_write_four()
	var fake: OutOfRangeWorldState = _store as OutOfRangeWorldState
	fake.hand_back(HeroesAndParty.saved_id(PartyRig.ALDITH), "brawn", 60)
	fake.hand_back(HeroesAndParty.saved_id(PartyRig.CORM), "aim", 0)
	fake.hand_back(HeroesAndParty.saved_id(PartyRig.WENNA), "health", -5)
	fake.hand_back(HeroesAndParty.saved_id(PartyRig.TOBIN), "name_text", "")
	fake.hand_back(HeroesAndParty.saved_id(PartyRig.ALDITH), "name_text", TWENTY)
	_rig.forget()
	# Act
	var status: int = _from_save()
	# Assert
	assert_eq(status, DONE)
	assert_eq(_rig.party.party_state(), LIVE)
	assert_eq(_rig.party.natural_of(PartyRig.ALDITH, &"brawn"), 50)
	assert_eq(_rig.party.natural_of(PartyRig.CORM, &"aim"), 1)
	assert_eq(_rig.party.health_of(PartyRig.WENNA), 0)
	assert_eq(_name_of(PartyRig.TOBIN), "Scrivener", "the calling's default_hero_name")
	assert_eq(_name_of(PartyRig.ALDITH), FOURTEEN)
	assert_eq(_warnings().size(), 5, str(_warnings()))
	assert_eq(_rig.faults(), [] as Array[String])
	assert_eq(_rig.heard, [[&"party_ready"]], "corrections are reports, not announcements")
	assert_eq(_part.calls.size(), 1, "the build went on through its parts")


# ---- Edge Cases: a save with all four heroes at 0 ----------------------------------------------

func test_a_save_with_all_four_at_health_0_gives_party_ready_then_party_down_at_end_frame() -> void:
	# Arrange
	_rig_over_store()
	var zero: Dictionary = {"health": 0}
	_write_four({0: zero, 1: zero, 2: zero, 3: zero})
	_rig.forget()
	# Act
	var status: int = _from_save()
	var after_build: Array = _rig.heard.duplicate()
	_rig.party.end_frame(_rig.clocks)
	# Assert
	assert_eq(status, DONE)
	assert_eq(after_build, [[&"party_ready"]])
	assert_eq(_rig.heard, [[&"party_ready"], [&"party_down"]])
	assert_true(_rig.party.is_party_down())


# ---- AC-28 load half: Live, No party, Building, Live ------------------------------------------

func test_drop_then_build_from_the_store_goes_live_no_party_building_live_refusing_pools_and_restores() -> void:
	# Arrange
	_rig_over_store(_calls_while_building)
	_rig.build_live()
	_rig.party.save_writer().write_to(_store)
	var seen: Array[int] = [_rig.party.party_state()]
	_rig.forget()
	# Act
	_rig.party.drop_party()
	seen.append(_rig.party.party_state())
	var status: int = _from_save()
	for state: int in _rig.states:
		if seen[seen.size() - 1] != state:
			seen.append(state)
	# Assert
	assert_eq(status, DONE)
	assert_eq(seen, [LIVE, NO_PARTY, BUILDING, LIVE] as Array[int])
	assert_eq(_while_building, [
		[&"state", BUILDING],
		[&"change_health", HeroesAndParty.BUILDING],
		[&"restore_faults", 2],
		[&"raise", 2, 14],
		[&"heard", 0],
	])
	assert_eq(_rig.party.natural_of(PartyRig.ALDITH, &"aim"), 14)
	assert_eq(_rig.heard, [[&"party_ready"]], "the raise while Building announced nothing")

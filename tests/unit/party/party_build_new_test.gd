## Heroes and party story 005: the first party built from new (GDD rules 1, 2, 7, 20, 22; States
## and Transitions; Edge Cases "The party and its records"; ADR-0018 Decision 9). `build_task(false)`
## takes No party to Building to Live, fills four hero records from the first party, works out the
## limits, fills each unset pool and announces only `party_ready`. A Live party refuses a slot
## outside 0 to 3 and a second build; a bad new name fails the build back to No party, silent.
## `drop_party()` and `drop_task()` take Live to No party (epic lead ruling 2). AC-01, AC-02, AC-07
## and AC-08 (starting halves), AC-22 (last clause), AC-25.
extends "res://tests/support/test_case.gd"

const NAMES: Array[String] = ["Aldith", "Corm", "Wenna", "Tobin"]
const CALLINGS: Array[StringName] = [&"warden", &"hewer", &"outrider", &"scrivener"]
const PORTRAITS: Array[StringName] = [&"aldith", &"corm", &"wenna", &"tobin"]
const VOICES: Array[StringName] = [&"voice_a", &"voice_b", &"voice_a", &"voice_b"]
# Formula 3 and 4 at each calling's starting spread (GDD AC-07, AC-08; rule 22's table).
const FIRST_HEALTH: Array[int] = [108, 92, 63, 36]
const FIRST_MANA: Array[int] = [0, 0, 0, 66]
const SIX_CALLINGS: Array[String] = ["warden", "hewer", "outrider", "wayfarer", "tender", "scrivener"]
const SIX_HEALTH: Array[int] = [108, 92, 63, 64, 60, 36]
const SIX_MANA: Array[int] = [0, 0, 0, 19, 44, 66]
const KEY_BAD_NAME: StringName = &"party.build.bad_name"
const KEY_UNKNOWN_CALLING: StringName = &"party.build.unknown_calling"
const KEY_BAD_PARTY: StringName = &"party.build.bad_party"
const KEY_PARTY_EXISTS: StringName = &"party.build.party_exists"
const NO_PARTY: int = PartyStats.PartyState.NO_PARTY
const BUILDING: int = PartyStats.PartyState.BUILDING
const LIVE: int = PartyStats.PartyState.LIVE
const DONE: int = LoadingTask.Status.DONE
const FAILED: int = LoadingTask.Status.FAILED


# ---- fixtures ---------------------------------------------------------------------------------

func _first_rows() -> Array:
	return PartyData.first_party_rows()


func _rig_with_second_name(hero_name: String) -> PartyRig:
	var rows: Array = PartyData.with_row(_first_rows(), 1, {"name_text": hero_name})
	return PartyRig.new(PartyData.first_heroes(rows))


func _record(rig: PartyRig, slot: int) -> HeroRecord:
	var out: HeroRecord = HeroRecord.new()
	rig.party.hero_of(slot, out)
	return out


func _record_fields(record: HeroRecord) -> Array:
	return [record.slot, record.name_text, record.calling, record.portrait_set, record.voice_set]


func _health_limits(rig: PartyRig) -> Array[int]:
	var limits: Array[int] = []
	for slot: int in BearerId.HERO_SLOTS:
		limits.append(int(rig.party.stat_value(BearerId.hero(slot), &"max_health")))
	return limits


func _mana_limits(rig: PartyRig) -> Array[int]:
	var limits: Array[int] = []
	for slot: int in BearerId.HERO_SLOTS:
		limits.append(int(rig.party.stat_value(BearerId.hero(slot), &"max_mana")))
	return limits


func _healths(rig: PartyRig) -> Array[int]:
	var pools: Array[int] = []
	for slot: int in BearerId.HERO_SLOTS:
		pools.append(rig.party.health_of(slot))
	return pools


func _manas(rig: PartyRig) -> Array[int]:
	var pools: Array[int] = []
	for slot: int in BearerId.HERO_SLOTS:
		pools.append(rig.party.mana_of(slot))
	return pools


func _a_party_bearer_stat() -> Array[StatDef]:
	return PartyData.stat_defs([PartyData.stat_row("t_party", "party", "constant", 3, {"base_value": 7})])


# ---- AC-01, AC-25, AC-07, AC-08: the first party from new ------------------------------------

func test_a_new_build_goes_no_party_building_live_in_that_order() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	var status: int = rig.build_live()
	# Assert
	assert_eq(status, DONE)
	assert_eq(rig.states[0], NO_PARTY, "before the first slice")
	assert_eq(rig.states[1], BUILDING, "after the first slice")
	assert_eq(rig.states[rig.states.size() - 1], LIVE, "after the last slice")
	var order: Array[int] = []
	for state: int in rig.states:
		if order.is_empty() or order[order.size() - 1] != state:
			order.append(state)
	assert_eq(order, [NO_PARTY, BUILDING, LIVE] as Array[int])
	assert_eq(rig.faults(), [] as Array[String])


func test_the_first_party_is_aldith_corm_wenna_tobin_with_their_sets_in_the_datas_order() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	rig.build_live()
	# Assert
	for slot: int in BearerId.HERO_SLOTS:
		var out: HeroRecord = HeroRecord.new()
		assert_true(rig.party.hero_of(slot, out), "slot %d answers" % slot)
		assert_eq(_record_fields(out), [slot, NAMES[slot], CALLINGS[slot], PORTRAITS[slot], VOICES[slot]])
	assert_eq(rig.faults(), [] as Array[String])


func test_the_first_party_starts_with_health_108_92_63_36_and_mana_0_0_0_66() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	rig.build_live()
	# Assert
	assert_eq(_healths(rig), FIRST_HEALTH)
	assert_eq(_manas(rig), FIRST_MANA)
	assert_eq(_health_limits(rig), FIRST_HEALTH)
	assert_eq(_mana_limits(rig), FIRST_MANA)
	assert_eq(rig.faults(), [] as Array[String])


func test_party_ready_is_the_first_and_only_announcement_and_comes_at_the_last_slice() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	# Act
	var first: int = task.run_slice(rig.clocks)
	var heard_after_first: Array[StringName] = rig.heard_names()
	var last: int = first
	for i: int in PartyRig.SLICE_LIMIT:
		if last == DONE:
			break
		last = task.run_slice(rig.clocks)
	# Assert
	assert_eq(heard_after_first, [] as Array[StringName], "nothing while building")
	assert_eq(last, DONE)
	assert_eq(rig.heard_names(), [&"party_ready"] as Array[StringName])
	assert_false(rig.party.is_announcing(), "the burst has ended")


func test_a_build_with_no_parts_bound_takes_three_slices_or_fewer() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	rig.build_live()
	# Assert
	assert_le(rig.statuses.size(), 3, str(rig.statuses))
	assert_eq(rig.statuses[rig.statuses.size() - 1], DONE)


func test_the_build_task_is_build_party_and_has_no_failure_text_when_done() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.build_task(false)
	# Act
	var status: int = rig.run_task(task)
	# Assert
	assert_eq(status, DONE)
	assert_eq(task.task_id(), &"build_party")
	assert_eq(task.failure_text_key(), &"")


func test_the_natural_values_are_each_callings_starting_spread() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	rig.build_live()
	# Assert
	assert_eq(rig.party.natural_of(PartyRig.ALDITH, &"grit"), 16)
	assert_eq(rig.party.natural_of(PartyRig.CORM, &"brawn"), 18)
	assert_eq(rig.party.natural_of(PartyRig.WENNA, &"quickness"), 17)
	assert_eq(rig.party.natural_of(PartyRig.TOBIN, &"wits"), 18)
	assert_almost_eq(rig.party.stat_value(BearerId.hero(PartyRig.CORM), &"brawn"), 18.0, 0.0)
	assert_eq(rig.faults(), [] as Array[String])


func test_edge_band_and_standing_answer_for_a_live_hero() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	rig.build_live()
	# Assert: Corm's Brawn 18 is edge 2, Tobin's Brawn 7 is edge -1 (formula 2); full pools are Whole.
	assert_eq(rig.party.edge_of(PartyRig.CORM, &"brawn"), 2)
	assert_eq(rig.party.edge_of(PartyRig.TOBIN, &"brawn"), -1)
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(rig.party.band_of(slot), PartyStats.Band.WHOLE)
		assert_false(rig.party.is_down(slot))
	assert_eq(rig.faults(), [] as Array[String])


func test_a_per_edge_hero_stat_reads_on_each_hero_once_live() -> void:
	# Arrange: story 004's AC-1 half, a tier-2 stat of 2 per edge of Aim.
	var extra: Array[StatDef] = PartyData.stat_defs([PartyData.stat_row("t_aim", "hero", "per_edge", 2,
			{"per_edge": 2, "attribute": "aim"})])
	var rig: PartyRig = PartyRig.new([] as Array[FirstHeroDef], extra)
	# Act
	rig.build_live()
	# Assert: Aim 12, 12, 16, 11 give edge 0, 0, 1, 0.
	var values: Array[float] = []
	for slot: int in BearerId.HERO_SLOTS:
		values.append(rig.party.stat_value(BearerId.hero(slot), &"t_aim"))
	assert_eq(values, [0.0, 0.0, 2.0, 0.0] as Array[float])
	assert_eq(rig.faults(), [] as Array[String])


# ---- AC-07, AC-08: one hero of each calling --------------------------------------------------

func test_each_calling_at_its_starting_spread_has_its_limits_and_full_pools() -> void:
	# Arrange: six callings in two parties of four (the second repeats two).
	var first: PartyRig = PartyRig.new(PartyData.party_of(["warden", "hewer", "outrider", "wayfarer"]))
	var second: PartyRig = PartyRig.new(PartyData.party_of(["tender", "scrivener", "warden", "hewer"]))
	# Act
	first.build_live()
	second.build_live()
	# Assert
	var health: Array[int] = _health_limits(first).slice(0, 4) + _health_limits(second).slice(0, 2)
	var mana: Array[int] = _mana_limits(first).slice(0, 4) + _mana_limits(second).slice(0, 2)
	assert_eq(health, SIX_HEALTH)
	assert_eq(mana, SIX_MANA)
	assert_eq(_healths(first), _health_limits(first))
	assert_eq(_manas(first), _mana_limits(first))
	assert_eq(_healths(second), _health_limits(second))
	assert_eq(_manas(second), _mana_limits(second))
	assert_eq(first.faults() + second.faults(), [] as Array[String])


func test_two_heroes_with_one_name_and_four_of_one_calling_are_accepted() -> void:
	# Arrange (Edge Cases: slots tell heroes apart)
	var rows: Array = [PartyData.hero_row(1, "Ana", "tender"), PartyData.hero_row(2, "Ana", "tender"),
			PartyData.hero_row(3, "Bo", "tender"), PartyData.hero_row(4, "Cy", "tender")]
	var rig: PartyRig = PartyRig.new(PartyData.first_heroes(rows))
	# Act
	var status: int = rig.build_live()
	# Assert
	assert_eq(status, DONE)
	assert_eq(rig.party.party_state(), LIVE)
	assert_eq(_record(rig, 0).name_text, "Ana")
	assert_eq(_record(rig, 1).name_text, "Ana")
	assert_eq(_healths(rig), [60, 60, 60, 60] as Array[int])
	assert_eq(rig.faults(), [] as Array[String])


func test_heroes_take_the_slot_their_row_names_not_their_place_in_the_file() -> void:
	# Arrange (rule 1: slots 1 to 4 as the data numbers them)
	var rows: Array = _first_rows()
	rows.reverse()
	var rig: PartyRig = PartyRig.new(PartyData.first_heroes(rows))
	# Act
	rig.build_live()
	# Assert
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(_record(rig, slot).name_text, NAMES[slot])


# ---- AC-01, AC-22: a Live party refuses ------------------------------------------------------

func test_every_query_naming_slot_minus_1_or_4_is_refused_with_the_neutral_answer_and_one_fault() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	for slot: int in [-1, 4]:
		# Act and Assert, one call at a time
		rig.forget()
		var out: HeroRecord = HeroRecord.new()
		out.name_text = "left over"
		assert_false(rig.party.hero_of(slot, out), "hero_of %d" % slot)
		assert_eq(out.name_text, "", "hero_of clears out")
		assert_eq(rig.faults().size(), 1, "hero_of %d: %s" % [slot, rig.faults()])
		rig.forget()
		assert_eq(rig.party.health_of(slot), 0)
		assert_eq(rig.faults().size(), 1, "health_of %d" % slot)
		rig.forget()
		assert_eq(rig.party.mana_of(slot), 0)
		assert_eq(rig.faults().size(), 1, "mana_of %d" % slot)
		rig.forget()
		assert_eq(rig.party.natural_of(slot, &"brawn"), 0)
		assert_eq(rig.faults().size(), 1, "natural_of %d" % slot)
		rig.forget()
		assert_eq(rig.party.edge_of(slot, &"brawn"), 0)
		assert_eq(rig.faults().size(), 1, "edge_of %d" % slot)
		rig.forget()
		assert_eq(rig.party.band_of(slot), PartyStats.Band.WHOLE)
		assert_eq(rig.faults().size(), 1, "band_of %d" % slot)
		rig.forget()
		assert_false(rig.party.is_down(slot))
		assert_eq(rig.faults().size(), 1, "is_down %d" % slot)
		rig.forget()
		assert_almost_eq(rig.party.stat_value(BearerId.hero(slot), &"brawn"), 0.0, 0.0)
		assert_eq(rig.faults().size(), 1, "stat_value %d" % slot)
		assert_true(rig.faults()[0].contains(str(slot)), "the fault names the slot: %s" % rig.faults())
		rig.forget()
		assert_false(rig.party.list_stat(BearerId.hero(slot), &"brawn", StatListing.new()))
		assert_eq(rig.faults().size(), 1, "list_stat %d" % slot)
	assert_eq(rig.heard, [], "nothing announced")


func test_build_task_while_live_is_refused_with_null_and_one_fault() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	var before: Array = _record_fields(_record(rig, PartyRig.ALDITH))
	rig.forget()
	# Act
	var task: LoadingTask = rig.party.build_task(false)
	# Assert
	assert_true(task == null, "no task")
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	if rig.faults().size() == 1:
		assert_true(rig.faults()[0].contains("dropped"), "the party must be dropped first: %s" % rig.faults()[0])
	assert_eq(rig.party.party_state(), LIVE)
	assert_eq(_record_fields(_record(rig, PartyRig.ALDITH)), before)
	assert_eq(rig.heard, [])


func test_a_second_task_made_before_the_first_went_live_fails_and_leaves_the_party_live() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var late: LoadingTask = rig.party.build_task(false)
	rig.build_live()
	rig.forget()
	# Act
	var status: int = rig.run_task(late)
	# Assert
	assert_eq(status, FAILED)
	assert_eq(late.failure_text_key(), KEY_PARTY_EXISTS)
	assert_eq(rig.party.party_state(), LIVE)
	assert_eq(_healths(rig), FIRST_HEALTH)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_eq(rig.heard, [])


func test_run_slice_after_done_changes_nothing() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.build_task(false)
	rig.run_task(task)
	rig.forget()
	# Act
	var again: int = task.run_slice(rig.clocks)
	# Assert
	assert_eq(again, DONE)
	assert_eq(rig.party.party_state(), LIVE)
	assert_eq(_healths(rig), FIRST_HEALTH)
	assert_eq(rig.heard, [], "party_ready is not announced again")
	assert_eq(rig.faults(), [] as Array[String])


func test_a_build_from_a_save_with_no_store_kept_is_refused_with_one_fault() -> void:
	# Arrange: story 020's lead ruling 5; `register_fields` was never called
	var rig: PartyRig = PartyRig.new()
	# Act
	var task: LoadingTask = rig.party.build_task(true)
	# Assert
	assert_true(task == null, "no task")
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_eq(rig.party.party_state(), NO_PARTY)


# ---- AC-02 second half: a bad new name -------------------------------------------------------

func test_a_15_character_second_name_fails_the_build_naming_slot_2_and_back_to_no_party() -> void:
	# Arrange
	var rig: PartyRig = _rig_with_second_name("Cormwellington1")
	var task: LoadingTask = rig.party.build_task(false)
	# Act
	var status: int = rig.run_task(task)
	# Assert
	assert_eq(status, FAILED)
	assert_eq(task.failure_text_key(), KEY_BAD_NAME)
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.heard, [], "nothing announced")
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	if rig.faults().size() == 1:
		assert_true(rig.faults()[0].contains("slot 2"), "the report names slot 2: %s" % rig.faults()[0])
		assert_true(rig.faults()[0].contains("name"), "the report names the name rule: %s" % rig.faults()[0])


func test_an_empty_second_name_fails_the_build_naming_slot_2_and_back_to_no_party() -> void:
	# Arrange
	var rig: PartyRig = _rig_with_second_name("")
	var task: LoadingTask = rig.party.build_task(false)
	# Act
	var status: int = rig.run_task(task)
	# Assert
	assert_eq(status, FAILED)
	assert_eq(task.failure_text_key(), KEY_BAD_NAME)
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.heard, [])
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	if rig.faults().size() == 1:
		assert_true(rig.faults()[0].contains("slot 2"), "the report names slot 2: %s" % rig.faults()[0])


func test_a_name_of_exactly_14_characters_passes() -> void:
	# Arrange
	var rig: PartyRig = _rig_with_second_name("Cormwellington")
	# Act
	var status: int = rig.build_live()
	# Assert
	assert_eq(status, DONE)
	assert_eq(_record(rig, PartyRig.CORM).name_text, "Cormwellington")
	assert_eq(rig.faults(), [] as Array[String])


func test_a_failed_build_leaves_no_hero_bearer_and_every_hero_query_refused() -> void:
	# Arrange
	var rig: PartyRig = _rig_with_second_name("")
	rig.build_live()
	rig.forget()
	# Act
	var value: float = rig.party.stat_value(BearerId.hero(PartyRig.ALDITH), &"brawn")
	var health: int = rig.party.health_of(PartyRig.ALDITH)
	# Assert
	assert_almost_eq(value, 0.0, 0.0)
	assert_eq(health, 0)
	assert_eq(rig.faults().size(), 2, str(rig.faults()))


func test_a_failed_build_can_be_run_again_once_the_data_is_good() -> void:
	# Arrange: the same task, begun again after it failed, fails again with the same key.
	var rig: PartyRig = _rig_with_second_name("")
	var task: LoadingTask = rig.party.build_task(false)
	rig.run_task(task)
	rig.forget()
	# Act
	var status: int = rig.run_task(task)
	# Assert
	assert_eq(status, FAILED)
	assert_eq(task.failure_text_key(), KEY_BAD_NAME)
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.faults().size(), 1, "a refusal per run: %s" % rig.faults())


func test_an_unknown_calling_fails_the_build_naming_its_slot() -> void:
	# Arrange
	var rows: Array = PartyData.with_row(_first_rows(), 2, {"calling": "bard"})
	var rig: PartyRig = PartyRig.new(PartyData.first_heroes(rows))
	var task: LoadingTask = rig.party.build_task(false)
	# Act
	var status: int = rig.run_task(task)
	# Assert
	assert_eq(status, FAILED)
	assert_eq(task.failure_text_key(), KEY_UNKNOWN_CALLING)
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.heard, [])
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	if rig.faults().size() == 1:
		assert_true(rig.faults()[0].contains("slot 3"), "the report names slot 3: %s" % rig.faults()[0])


func test_a_slot_outside_1_to_4_or_three_heroes_fails_the_build() -> void:
	# Arrange
	var slot_five: PartyRig = PartyRig.new(PartyData.first_heroes(PartyData.with_row(_first_rows(), 3, {"slot": 5})))
	var three: PartyRig = PartyRig.new(PartyData.first_heroes(_first_rows().slice(0, 3)))
	var twice: PartyRig = PartyRig.new(PartyData.first_heroes(PartyData.with_row(_first_rows(), 3, {"slot": 1})))
	for rig: PartyRig in [slot_five, three, twice]:
		var task: LoadingTask = rig.party.build_task(false)
		# Act
		var status: int = rig.run_task(task)
		# Assert
		assert_eq(status, FAILED)
		assert_eq(task.failure_text_key(), KEY_BAD_PARTY)
		assert_eq(rig.party.party_state(), NO_PARTY)
		assert_eq(rig.heard, [])
		assert_eq(rig.faults().size(), 1, str(rig.faults()))


func test_an_abandoned_build_goes_back_to_no_party_silently() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	task.run_slice(rig.clocks)
	var mid: int = rig.party.party_state()
	# Act
	task.abandon()
	# Assert
	assert_eq(mid, BUILDING)
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.heard, [])
	assert_eq(rig.faults(), [] as Array[String])
	assert_eq(rig.build_live(), DONE, "a new build runs after it")


# ---- AC-02 first half and dropping the party -------------------------------------------------

func test_each_heroes_record_is_the_same_before_and_after_drop_party_and_a_rebuild() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	var held: Array[HeroRecord] = []
	var before: Array = []
	for slot: int in BearerId.HERO_SLOTS:
		held.append(_record(rig, slot))
		before.append(_record_fields(held[slot]))
	# Act
	var dropped: bool = rig.party.drop_party()
	var status: int = rig.build_live()
	# Assert
	assert_true(dropped)
	assert_eq(status, DONE)
	var after: Array = []
	var kept: Array = []
	for slot: int in BearerId.HERO_SLOTS:
		after.append(_record_fields(_record(rig, slot)))
		kept.append(_record_fields(held[slot]))
	assert_eq(after, before, "the rebuilt records")
	assert_eq(kept, before, "the caller's copies are untouched by the drop")


func test_drop_party_takes_live_to_no_party_silently_and_keeps_the_party_bearer() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new([] as Array[FirstHeroDef], _a_party_bearer_stat())
	rig.build_live()
	rig.forget()
	# Act
	var dropped: bool = rig.party.drop_party()
	# Assert
	assert_true(dropped)
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.heard, [], "nothing announced")
	assert_eq(rig.faults(), [] as Array[String])
	assert_almost_eq(rig.party.stat_value(BearerId.party(), &"t_party"), 7.0, 0.0)
	assert_false(rig.party.hero_of(PartyRig.ALDITH, HeroRecord.new()))
	assert_eq(rig.faults().size(), 1, "a hero query after the drop: %s" % rig.faults())


func test_drop_party_in_no_party_is_one_fault_and_changes_nothing() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	var dropped: bool = rig.party.drop_party()
	# Assert
	assert_false(dropped)
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_eq(rig.heard, [])


func test_drop_party_while_building_is_refused() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	task.run_slice(rig.clocks)
	# Act
	var dropped: bool = rig.party.drop_party()
	# Assert
	assert_false(dropped)
	assert_eq(rig.party.party_state(), BUILDING)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))


func test_the_drop_task_drops_a_live_party_in_one_slice() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	rig.forget()
	var task: LoadingTask = rig.party.drop_task()
	# Act
	var status: int = rig.run_task(task)
	# Assert
	assert_eq(status, DONE)
	assert_eq(rig.statuses.size(), 1)
	assert_eq(task.task_id(), &"drop_party")
	assert_eq(task.failure_text_key(), &"")
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.heard, [])
	assert_eq(rig.faults(), [] as Array[String])


func test_the_drop_task_in_no_party_is_done_with_no_fault() -> void:
	# Arrange (a load from the title: nothing to drop)
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.drop_task()
	# Act
	var status: int = rig.run_task(task)
	# Assert
	assert_eq(status, DONE)
	assert_eq(rig.party.party_state(), NO_PARTY)
	assert_eq(rig.faults(), [] as Array[String])


func test_drop_then_build_goes_live_no_party_building_live_with_full_pools() -> void:
	# Arrange (rule 20: "Try again" goes Live, No party, Building, Live)
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	rig.forget()
	# Act
	var dropped: int = rig.run_task(rig.party.drop_task())
	var built: int = rig.build_live()
	# Assert
	assert_eq(dropped, DONE)
	assert_eq(built, DONE)
	assert_eq(rig.states[0], NO_PARTY)
	assert_eq(rig.states[rig.states.size() - 1], LIVE)
	assert_eq(_healths(rig), FIRST_HEALTH)
	assert_eq(_manas(rig), FIRST_MANA)
	assert_eq(rig.heard_names(), [&"party_ready"] as Array[StringName])

## Heroes and party story 004: the stat catalogue (GDD rule 12; ADR-0018 Decision 3, "The
## catalogue"; ADR-0007's TR-party-008 row). Each module's stat rows are sealed `StatDef`s, handed
## to `HeroesAndParty.register_stats` at stage 9 and closed by `close_catalogue()`; an entry is
## known by name and bearer kind; a repeat, a tier breach, a base its bearer kind cannot have, and
## anything after closing are refused, each with one report naming the stat and the reason; the
## catalogue is otherwise unchanged. `stat_value` answers the party bearer from its base in every
## state (lead ruling 1 of the epic); an unknown stat answers 0.0 with one fault. AC-14.
extends "res://tests/support/test_case.gd"

## Movement's row as `movement_stats.json` ships it (party movement story 001).
const WALK_ROW: Dictionary = {"name": "party_walk_speed", "bearer": "party", "base": "constant",
		"base_value": 5.0, "lowest": 1.5, "highest": 9.0, "step": "hundredths", "tier": 3,
		"owner": "movement"}
const WALK: StringName = &"party_walk_speed"
const TOLERANCE: float = 0.0000001


# ---- fixtures ---------------------------------------------------------------------------------

func _made(sink: RecordingLogSink) -> HeroesAndParty:
	var party: HeroesAndParty = PartyData.module(Log.new(sink))
	party.register_stats(PartyData.party_stat_defs())
	return party


func _faults(sink: RecordingLogSink) -> Array[String]:
	var found: Array[String] = []
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.FAULT:
			found.append(String(entry[2]))
	return found


func _one_report_naming(sink: RecordingLogSink, stat_name: String, reason: String) -> void:
	var faults: Array[String] = _faults(sink)
	assert_eq(faults.size(), 1, str(faults))
	if faults.size() == 1:
		assert_true(faults[0].contains(stat_name), "the report names %s: %s" % [stat_name, faults[0]])
		assert_true(faults[0].contains(reason), "the report names %s: %s" % [reason, faults[0]])


func _one(row: Dictionary) -> Array[StatDef]:
	return PartyData.stat_defs([row])


# ---- the party's own rows ---------------------------------------------------------------------

func test_the_nine_party_rows_seal_as_stat_defs_and_register_clean() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var defs: Array[StatDef] = PartyData.party_stat_defs()
	# Act
	var party: HeroesAndParty = _made(sink)
	# Assert
	assert_eq(defs.size(), 9)
	assert_eq(party.catalogue_size(), 9)
	assert_eq(_faults(sink), [] as Array[String])
	var brawn: StatDef = party.catalogue_entry(BearerId.Kind.HERO, &"brawn")
	assert_not_null(brawn)
	if brawn != null:
		assert_eq(brawn.stat_name, &"brawn")
		assert_eq(brawn.bearer, &"hero")
		assert_eq(brawn.base, &"natural")
		assert_eq(brawn.tier, 0)
		assert_eq(brawn.lowest_steps, 1)
		assert_eq(brawn.highest_steps, 99)
		assert_true(brawn.is_sealed())
	var limit: StatDef = party.catalogue_entry(BearerId.Kind.HERO, &"max_mana")
	assert_not_null(limit)
	if limit != null:
		assert_eq(limit.base, &"calling")
		assert_eq(limit.tier, 1)
		assert_eq(limit.lowest_steps, 0)


# ---- AC-14: accepted ---------------------------------------------------------------------------

func test_a_tier_2_hero_stat_per_edge_of_aim_is_accepted() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	var row: Dictionary = PartyData.stat_row("t_aim", "hero", "per_edge", 2, {"per_edge": 3, "attribute": "aim"})
	# Act
	party.register_stats(_one(row))
	# Assert
	assert_eq(_faults(sink), [] as Array[String])
	assert_eq(party.catalogue_size(), 10)
	var made: StatDef = party.catalogue_entry(BearerId.Kind.HERO, &"t_aim")
	assert_not_null(made)
	if made != null:
		assert_eq(made.attribute, &"aim")
		assert_eq(made.per_edge_steps, 3)


func test_a_stat_named_on_all_three_bearer_kinds_is_three_entries_each_its_own() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	var rows: Array = [
		PartyData.stat_row("t", "hero", "constant", 2, {"base_value": 3, "highest": 10}),
		PartyData.stat_row("t", "creature", "creature", 2, {"lowest": 1, "highest": 40}),
		PartyData.stat_row("t", "party", "constant", 3, {"base_value": 7.25, "highest": 20, "step": "hundredths"}),
	]
	# Act
	party.register_stats(PartyData.stat_defs(rows))
	# Assert
	assert_eq(_faults(sink), [] as Array[String])
	assert_eq(party.catalogue_size(), 12)
	var hero: StatDef = party.catalogue_entry(BearerId.Kind.HERO, &"t")
	var creature: StatDef = party.catalogue_entry(BearerId.Kind.CREATURE, &"t")
	var whole_party: StatDef = party.catalogue_entry(BearerId.Kind.PARTY, &"t")
	assert_true(hero != null and creature != null and whole_party != null)
	if hero == null or creature == null or whole_party == null:
		return
	assert_eq([hero.base, hero.base_steps, hero.highest_steps, hero.tier], [&"constant", 3, 10, 2])
	assert_eq([creature.base, creature.lowest_steps, creature.highest_steps, creature.tier], [&"creature", 1, 40, 2])
	assert_eq([whole_party.base, whole_party.base_steps, whole_party.highest_steps, whole_party.tier],
			[&"constant", 725, 2000, 3])
	assert_almost_eq(party.stat_value(BearerId.party(), &"t"), 7.25, TOLERANCE,
			"the party's t is read with the party's own base")


func test_t_for_heroes_then_t_for_creatures_are_both_accepted_in_separate_calls() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	# Act
	party.register_stats(_one(PartyData.stat_row("t", "hero", "constant", 2, {"base_value": 4})))
	party.register_stats(_one(PartyData.stat_row("t", "creature", "constant", 2, {"base_value": 6})))
	# Assert
	assert_eq(_faults(sink), [] as Array[String])
	assert_eq(party.catalogue_size(), 11)
	assert_eq(party.catalogue_entry(BearerId.Kind.HERO, &"t").base_steps, 4)
	assert_eq(party.catalogue_entry(BearerId.Kind.CREATURE, &"t").base_steps, 6)


# ---- AC-14: refused ----------------------------------------------------------------------------

func test_a_tier_2_hero_stat_whose_base_reads_a_tier_2_stat_is_refused_as_a_tier_breach() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	party.register_stats(_one(PartyData.stat_row("t2", "hero", "constant", 2, {"base_value": 4})))
	var size: int = party.catalogue_size()
	var row: Dictionary = PartyData.stat_row("t_bad", "hero", "per_edge", 2, {"per_edge": 1, "attribute": "t2"})
	# Act
	party.register_stats(_one(row))
	# Assert
	_one_report_naming(sink, "t_bad", "tier_breach")
	assert_eq(party.catalogue_size(), size, "the catalogue is unchanged")
	assert_null(party.catalogue_entry(BearerId.Kind.HERO, &"t_bad"))


func test_a_second_hero_brawn_is_refused_as_a_repeat_and_the_first_stands() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	var first: StatDef = party.catalogue_entry(BearerId.Kind.HERO, &"brawn")
	# Act
	party.register_stats(_one(PartyData.stat_row("brawn", "hero", "constant", 2, {"base_value": 5})))
	# Assert
	_one_report_naming(sink, "brawn", "repeat")
	assert_eq(party.catalogue_size(), 9)
	assert_true(party.catalogue_entry(BearerId.Kind.HERO, &"brawn") == first, "the first brawn stands")


func test_a_repeat_within_one_call_is_refused_and_the_first_kept() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	var rows: Array = [PartyData.stat_row("t", "party", "constant", 3, {"base_value": 1}),
			PartyData.stat_row("t", "party", "constant", 3, {"base_value": 2})]
	# Act
	party.register_stats(PartyData.stat_defs(rows))
	# Assert
	_one_report_naming(sink, "t", "repeat")
	assert_eq(party.catalogue_size(), 10)
	assert_eq(party.catalogue_entry(BearerId.Kind.PARTY, &"t").base_steps, 1)


func test_any_stat_after_close_catalogue_is_refused_as_catalogue_closed() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	party.close_catalogue()
	# Act
	party.register_stats(_one(PartyData.stat_row("late", "hero", "constant", 2)))
	# Assert
	_one_report_naming(sink, "late", "catalogue_closed")
	assert_eq(party.catalogue_size(), 9)
	assert_true(party.is_catalogue_closed())


func test_each_stat_of_a_list_after_closing_is_refused_with_its_own_report() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	party.close_catalogue()
	var rows: Array = [PartyData.stat_row("late_a", "hero", "constant", 2),
			PartyData.stat_row("late_b", "party", "constant", 3)]
	# Act
	party.register_stats(PartyData.stat_defs(rows))
	# Assert
	var faults: Array[String] = _faults(sink)
	assert_eq(faults.size(), 2, str(faults))
	if faults.size() == 2:
		assert_true(faults[0].contains("late_a") and faults[0].contains("catalogue_closed"), faults[0])
		assert_true(faults[1].contains("late_b") and faults[1].contains("catalogue_closed"), faults[1])
	assert_eq(party.catalogue_size(), 9)


func test_close_catalogue_twice_is_one_fault_and_no_change() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	party.close_catalogue()
	# Act
	party.close_catalogue()
	# Assert
	assert_eq(_faults(sink).size(), 1, str(_faults(sink)))
	assert_true(party.is_catalogue_closed())
	assert_eq(party.catalogue_size(), 9)


func test_a_party_stat_at_tier_2_is_refused_as_a_tier_breach() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	# Act
	party.register_stats(_one(PartyData.stat_row("p2", "party", "constant", 2, {"base_value": 1})))
	# Assert
	_one_report_naming(sink, "p2", "tier_breach")
	assert_eq(party.catalogue_size(), 9)


func test_each_tier_is_the_one_rule_12_gives_its_bearer_and_base() -> void:
	# Rule 12: tier 0 the attributes (natural), tier 1 the two limits (calling), tier 2 every other
	# hero or creature stat, tier 3 the party's stats.
	var cases: Array = [
		["hero", "natural", 1], ["hero", "calling", 0], ["hero", "calling", 2], ["hero", "constant", 1],
		["hero", "constant", 3], ["creature", "constant", 3], ["creature", "creature", 1],
		["party", "constant", 2],
	]
	for case: Array in cases:
		# Arrange
		var sink: RecordingLogSink = RecordingLogSink.new()
		var party: HeroesAndParty = _made(sink)
		# Act
		party.register_stats(_one(PartyData.stat_row("odd", case[0], case[1], case[2])))
		# Assert
		_one_report_naming(sink, "odd", "tier_breach")
		assert_eq(party.catalogue_size(), 9, str(case))


func test_a_base_its_bearer_kind_cannot_have_is_refused_as_bad_base() -> void:
	# A party has no attributes and no calling; a creature's base is `creature` or `constant`;
	# `creature` is a creature's base alone.
	var cases: Array = [
		["party", "natural", 3], ["party", "calling", 3], ["party", "creature", 3],
		["party", "per_edge", 3], ["creature", "natural", 2], ["creature", "calling", 2],
		["creature", "per_edge", 2], ["hero", "creature", 2],
	]
	for case: Array in cases:
		# Arrange
		var sink: RecordingLogSink = RecordingLogSink.new()
		var party: HeroesAndParty = _made(sink)
		# Act
		party.register_stats(_one(PartyData.stat_row("odd", case[0], case[1], case[2], {"attribute": "aim"})))
		# Assert
		_one_report_naming(sink, "odd", "bad_base")
		assert_eq(party.catalogue_size(), 9, str(case))


func test_a_per_edge_base_naming_no_attribute_is_refused_as_unknown_attribute() -> void:
	for attribute: String in ["", "luck", "max_health"]:
		# Arrange
		var sink: RecordingLogSink = RecordingLogSink.new()
		var party: HeroesAndParty = _made(sink)
		var row: Dictionary = PartyData.stat_row("t_edge", "hero", "per_edge", 2, {"per_edge": 1, "attribute": attribute})
		# Act
		party.register_stats(_one(row))
		# Assert
		_one_report_naming(sink, "t_edge", "unknown_attribute")
		assert_eq(party.catalogue_size(), 9, attribute)


# ---- AC-14: asking ----------------------------------------------------------------------------

func test_an_unknown_stat_answers_0_with_one_fault_naming_it_and_list_stat_answers_false() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	party.close_catalogue()
	# Act
	var value: float = party.stat_value(BearerId.party(), &"party_swim_speed")
	# Assert
	assert_eq(value, 0.0)
	_one_report_naming(sink, "party_swim_speed", "party_swim_speed")
	var listing: StatListing = StatListing.new()
	assert_false(party.list_stat(BearerId.party(), &"party_swim_speed", listing))
	assert_eq(listing.stat_name, &"", "the listing is cleared")


func test_a_hero_stat_asked_of_the_party_bearer_is_unknown_on_that_kind() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	# Act
	var value: float = party.stat_value(BearerId.party(), &"brawn")
	# Assert
	assert_eq(value, 0.0)
	_one_report_naming(sink, "brawn", "brawn")


func test_a_hero_bearer_in_no_party_answers_0_with_one_fault() -> void:
	# Arrange: lead ruling 1: only the party bearer is there in No party.
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	# Act
	var value: float = party.stat_value(BearerId.hero(0), &"brawn")
	# Assert
	assert_eq(value, 0.0)
	assert_eq(_faults(sink).size(), 1, str(_faults(sink)))
	assert_eq(party.party_state(), PartyStats.PartyState.NO_PARTY)


func test_party_walk_speed_from_movements_row_answers_5_in_no_party() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	var rows: Array[StatDef] = _one(WALK_ROW)
	party.register_stats(rows)
	party.close_catalogue()
	var values: MovementStatValues = MovementStatValues.new(rows, Log.new(sink))
	# Act
	var speed: float = party.stat_value(BearerId.party(), WALK)
	# Assert
	assert_almost_eq(speed, 5.0, TOLERANCE)
	assert_almost_eq(values.base_of(WALK), 5.0, TOLERANCE, "MovementStatValues reads the same rows")
	assert_eq(party.party_state(), PartyStats.PartyState.NO_PARTY)
	assert_eq(_faults(sink), [] as Array[String])


func test_party_walk_speed_is_listed_with_its_base_limits_step_and_final() -> void:
	# Arrange
	var party: HeroesAndParty = _made(RecordingLogSink.new())
	party.register_stats(_one(WALK_ROW))
	var listing: StatListing = StatListing.new()
	# Act
	var listed: bool = party.list_stat(BearerId.party(), WALK, listing)
	# Assert
	assert_true(listed)
	assert_eq(listing.stat_name, WALK)
	assert_true(listing.bearer.equals(BearerId.party()))
	assert_almost_eq(listing.base, 5.0, TOLERANCE)
	assert_almost_eq(listing.stat_min, 1.5, TOLERANCE)
	assert_almost_eq(listing.stat_max, 9.0, TOLERANCE)
	assert_almost_eq(listing.step, 0.01, TOLERANCE)
	assert_almost_eq(listing.final_value, 5.0, TOLERANCE)
	assert_eq(listing.entries.size(), 0, "no modifiers yet")


func test_a_constant_base_is_held_to_its_limits() -> void:
	# Arrange: rows a schema would refuse, sealed directly.
	var party: HeroesAndParty = _made(RecordingLogSink.new())
	var rows: Array = [
		PartyData.stat_row("high", "party", "constant", 3, {"base_value": 12, "lowest": 1, "highest": 9}),
		PartyData.stat_row("low", "party", "constant", 3, {"base_value": 0.5, "lowest": 1.5, "highest": 9, "step": "hundredths"}),
	]
	party.register_stats(PartyData.stat_defs(rows))
	# Act and assert
	assert_eq(party.stat_value(BearerId.party(), &"high"), 9.0)
	assert_almost_eq(party.stat_value(BearerId.party(), &"low"), 1.5, TOLERANCE)


func test_a_hundredths_base_of_half_a_hundredth_rounds_up_once_at_sealing() -> void:
	# Formula 1: a hundredths stat is held as whole hundredths; 5.005 is a true half and rounds up.
	var row: Dictionary = WALK_ROW.duplicate()
	row["base_value"] = 5.005
	var defs: Array[StatDef] = _one(row)
	var party: HeroesAndParty = _made(RecordingLogSink.new())
	# Act
	party.register_stats(defs)
	# Assert
	assert_eq(defs[0].base_steps, 501)
	assert_almost_eq(party.stat_value(BearerId.party(), WALK), 5.01, TOLERANCE)


func test_to_steps_rounds_a_true_half_up_for_every_written_hundredth() -> void:
	# Values whose product by 100 lands a hair under the half in floating point.
	for case: Array in [[0.285, 29], [1.005, 101], [2.675, 268], [5.005, 501], [0.284, 28], [1.0, 100]]:
		assert_eq(StatDef.to_steps(case[0], StatDef.HUNDREDTHS), case[1], str(case))
	assert_eq(StatDef.to_steps(7.0, StatDef.WHOLE), 7)


func test_a_stat_def_is_sealed() -> void:
	var def: StatDef = _one(WALK_ROW)[0]

	assert_true(def.is_sealed())
	assert_eq(def.stat_name, WALK)
	assert_almost_eq(def.step_size(), 0.01, TOLERANCE)
	assert_eq(def.value_of(650), 6.5)


# ---- the other queries in No party -------------------------------------------------------------

func test_in_no_party_apply_is_refused_with_no_party_and_nothing_announces() -> void:
	# Arrange
	var party: HeroesAndParty = _made(RecordingLogSink.new())
	var change: ModifierChange = ModifierChange.new()
	change.bearer = BearerId.party()
	change.stat_name = WALK
	change.value = 1.0
	change.label = &"test.label"
	var changes: Array[ModifierChange] = [change]
	var answer: ChangeAnswer = ChangeAnswer.new()
	# Act
	var accepted: bool = party.apply(changes, answer)
	# Assert
	assert_false(accepted)
	assert_false(answer.accepted)
	assert_eq(answer.failed_index, 0)
	assert_eq(answer.reason, &"no_party")
	assert_false(party.is_announcing())


func test_in_no_party_every_hero_query_answers_neutral_with_one_fault_each() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var party: HeroesAndParty = _made(sink)
	var record: HeroRecord = HeroRecord.new()
	# Act
	var answers: Array = [party.edge_of(0, &"brawn"), party.natural_of(0, &"brawn"),
			party.health_of(0), party.mana_of(0), party.band_of(0), party.is_down(0),
			party.hero_of(0, record)]
	# Assert
	assert_eq(answers, [0, 0, 0, 0, PartyStats.Band.WHOLE, false, false])
	assert_eq(_faults(sink).size(), 7, str(_faults(sink)))

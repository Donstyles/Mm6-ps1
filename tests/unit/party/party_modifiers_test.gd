## Heroes and party story 006: modifiers on the book (GDD rules 13 and 16, single changes; Edge
## Cases "Modifiers"; ADR-0018 Decisions 1 and 3, Guideline 7). A source adds, replaces and takes
## away flat and percent modifiers through `apply`; every bad modifier is refused at its index with
## rule 13's word and nothing changes; `max_modifiers_per_bearer` holds and its breach is reported.
## AC-04, AC-15, AC-16 (last clause). Every change list is built by the test's own code, typed
## (Guideline 3).
extends "res://tests/support/test_case.gd"

const BRAWN: StringName = &"brawn"
const GRIT: StringName = &"grit"
const WALK: StringName = &"party_walk_speed"
const SYSTEM: StringName = &"test_gear"
const OTHER_SYSTEM: StringName = &"test_spells"
const RING: StringName = &"ring_1"
const LABEL: StringName = &"party.test.ring"
const FLAT: ModifierChange.Kind = ModifierChange.Kind.FLAT
const PERCENT: ModifierChange.Kind = ModifierChange.Kind.PERCENT
const ADD: ModifierChange.Op = ModifierChange.Op.ADD
const REMOVE: ModifierChange.Op = ModifierChange.Op.REMOVE
const REMOVE_ALL: ModifierChange.Op = ModifierChange.Op.REMOVE_ALL_OF_SOURCE
const TOLERANCE: float = 0.000001
# Aldith the Warden's natural Brawn (rule 3's spread, rule 22).
const ALDITH_BRAWN: int = 14
# A test calling whose spread puts natural Brawn at 50, the natural limit (AC-04); adds to 84.
const STRONGARM_SPREAD: Array = [50, 6, 6, 6, 6, 5, 5]


# ---- fixtures ---------------------------------------------------------------------------------

# Movement's walk speed as a party row: hundredths, tier 3, base 5.00 (Movement's file shape).
func _walk_row() -> Array[StatDef]:
	return PartyData.stat_defs([PartyData.stat_row(String(WALK), "party", "constant", 3,
			{"base_value": 5, "lowest": 0, "highest": 20, "step": "hundredths", "owner": "movement"})])


func _live_rig() -> PartyRig:
	var rig: PartyRig = PartyRig.new([] as Array[FirstHeroDef], _walk_row())
	rig.build_live()
	rig.forget()
	return rig


# A Live party whose first hero is a Strongarm at natural Brawn 50.
func _strongarm_rig() -> PartyRig:
	var callings: Array = PartyData.calling_rows()
	callings.append({
		"id": "strongarm", "base_health": 30, "health_per_grit": 3, "casting": "", "base_mana": 0,
		"mana_per_point": 0, "spread": PartyData.spread(STRONGARM_SPREAD), "default_hero_name": "Strongarm",
	})
	var heroes: Array[FirstHeroDef] = PartyData.party_of(["strongarm", "hewer", "outrider", "scrivener"])
	var rig: PartyRig = PartyRig.new(heroes, _walk_row(), {"callings": callings})
	rig.build_live()
	rig.forget()
	return rig


func _change(op: ModifierChange.Op, bearer: BearerId, stat_name: StringName, kind: ModifierChange.Kind,
		value: float, source_system: StringName = SYSTEM, source_item: StringName = RING,
		label: StringName = LABEL) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = op
	change.bearer = bearer
	change.stat_name = stat_name
	change.kind = kind
	change.value = value
	change.source_system = source_system
	change.source_item = source_item
	change.label = label
	return change


# Applies `change` alone, as a list of one; the answer.
func _apply_one(rig: PartyRig, change: ModifierChange) -> ChangeAnswer:
	var changes: Array[ModifierChange] = [change]
	var answer: ChangeAnswer = ChangeAnswer.new()
	var accepted: bool = rig.party.apply(changes, answer)
	assert_eq(accepted, answer.accepted, "apply's answer and out.accepted agree")
	return answer


func _add(rig: PartyRig, bearer: BearerId, stat_name: StringName, kind: ModifierChange.Kind, value: float,
		source_system: StringName = SYSTEM, source_item: StringName = RING) -> ChangeAnswer:
	return _apply_one(rig, _change(ADD, bearer, stat_name, kind, value, source_system, source_item))


func _brawn(rig: PartyRig, slot: int) -> float:
	return rig.party.stat_value(BearerId.hero(slot), BRAWN)


func _assert_accepted(answer: ChangeAnswer, what: String) -> void:
	assert_true(answer.accepted, "%s accepted (got %s at %d)" % [what, answer.reason, answer.failed_index])
	assert_eq(answer.failed_index, -1, what)
	assert_eq(answer.reason, &"", what)


func _assert_refused(answer: ChangeAnswer, index: int, reason: StringName, what: String) -> void:
	assert_false(answer.accepted, "%s refused" % what)
	assert_eq(answer.failed_index, index, what)
	assert_eq(answer.reason, reason, what)


# ---- AC-15: every bad ADD refused with its word, nothing changed --------------------------------

func test_each_bad_add_is_refused_at_index_0_with_its_rule_13_word_and_nothing_changes() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	var party: BearerId = BearerId.party()
	var no_label: ModifierChange = _change(ADD, hero, BRAWN, FLAT, 3.0)
	no_label.label = &""
	var cases: Array = [
		["value 0", _change(ADD, hero, BRAWN, FLAT, 0.0), &"zero_value"],
		["flat 1,000", _change(ADD, hero, BRAWN, FLAT, 1000.0), &"out_of_limits"],
		["percent -101", _change(ADD, hero, BRAWN, PERCENT, -101.0), &"out_of_limits"],
		["percent 501", _change(ADD, hero, BRAWN, PERCENT, 501.0), &"out_of_limits"],
		["a stat that does not exist", _change(ADD, hero, &"no_such_stat", FLAT, 3.0), &"unknown_stat"],
		["the party's walk speed on a hero", _change(ADD, hero, WALK, FLAT, 1.0), &"not_on_bearer"],
		["a hero stat on the party", _change(ADD, party, BRAWN, FLAT, 3.0), &"not_on_bearer"],
		["an empty label", no_label, &"no_label"],
		["NaN", _change(ADD, hero, BRAWN, FLAT, NAN), &"not_a_number"],
		["an infinity", _change(ADD, hero, BRAWN, PERCENT, INF), &"not_a_number"],
		["a negative infinity", _change(ADD, hero, BRAWN, FLAT, -INF), &"not_a_number"],
	]
	for case: Array in cases:
		# Act
		var answer: ChangeAnswer = _apply_one(rig, case[1] as ModifierChange)
		# Assert
		_assert_refused(answer, 0, case[2] as StringName, case[0] as String)
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), ALDITH_BRAWN, TOLERANCE, "Brawn unchanged")
	assert_almost_eq(rig.party.stat_value(party, WALK), 5.0, TOLERANCE, "walk speed unchanged")
	assert_eq(rig.party.modifier_count(hero), 0, "the hero holds nothing")
	assert_eq(rig.party.modifier_count(party), 0, "the party holds nothing")
	assert_eq(rig.heard, [], "nothing announced")
	assert_eq(rig.faults(), [] as Array[String], "a refusal is the answer, not a report")


func test_the_limits_exactly_minus_999_999_minus_100_and_500_are_accepted() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	var knobs: Dictionary = PartyData.knobs()
	var cases: Array = [
		[FLAT, float(knobs["flat_limit_low"]), &"a"],
		[FLAT, float(knobs["flat_limit_high"]), &"b"],
		[PERCENT, float(knobs["pct_limit_low"]), &"c"],
		[PERCENT, float(knobs["pct_limit_high"]), &"d"],
	]
	for case: Array in cases:
		# Act
		var answer: ChangeAnswer = _add(rig, hero, BRAWN, case[0] as ModifierChange.Kind, case[1] as float,
				SYSTEM, case[2] as StringName)
		# Assert
		_assert_accepted(answer, "value %s" % case[1])
	assert_eq(rig.party.modifier_count(hero), 4)


func test_a_null_bearer_and_a_creature_never_made_are_unknown_bearer() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var nobody: ChangeAnswer = _add(rig, null, BRAWN, FLAT, 3.0)
	var creature: ChangeAnswer = _add(rig, BearerId.for_creature(7), &"max_health", FLAT, 3.0)
	# Assert
	_assert_refused(nobody, 0, &"unknown_bearer", "a null bearer")
	_assert_refused(creature, 0, &"unknown_bearer", "a creature never made")


func test_an_add_with_no_source_system_is_refused_no_source() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: ChangeAnswer = _add(rig, BearerId.hero(PartyRig.ALDITH), BRAWN, FLAT, 3.0, &"", RING)
	# Assert
	_assert_refused(answer, 0, &"no_source", "no source system")
	assert_eq(rig.party.modifier_count(BearerId.hero(PartyRig.ALDITH)), 0)


# ---- AC-15: one source, one modifier of each kind; replace; remove all ------------------------

func test_adding_again_from_one_source_replaces_the_value() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	# Act
	_assert_accepted(_add(rig, hero, BRAWN, FLAT, 3.0), "+3")
	_assert_accepted(_add(rig, hero, BRAWN, FLAT, 5.0), "+5")
	# Assert
	assert_eq(rig.party.modifier_count(hero), 1, "one such modifier")
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), ALDITH_BRAWN + 5, TOLERANCE, "natural + 5")
	assert_eq(rig.party.natural_of(PartyRig.ALDITH, BRAWN), ALDITH_BRAWN, "natural unchanged")


func test_remove_all_of_source_takes_every_modifier_of_that_source_and_leaves_the_rest() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	_add(rig, hero, BRAWN, FLAT, 3.0)
	_add(rig, hero, BRAWN, FLAT, 5.0)
	_add(rig, hero, BRAWN, PERCENT, 10.0)
	_add(rig, hero, GRIT, FLAT, 2.0)
	_add(rig, hero, GRIT, FLAT, 1.0, OTHER_SYSTEM, RING)
	# Act
	var answer: ChangeAnswer = _apply_one(rig, _change(REMOVE_ALL, hero, &"", FLAT, 0.0, SYSTEM, RING, &""))
	# Assert
	_assert_accepted(answer, "remove all of the source")
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), ALDITH_BRAWN, TOLERANCE, "final Brawn is natural Brawn")
	assert_eq(rig.party.modifier_count(hero), 1, "the other system's modifier stays")
	assert_almost_eq(rig.party.stat_value(hero, GRIT), 17.0, TOLERANCE, "Grit 16 + 1 from the other source")


func test_remove_all_of_a_source_that_holds_nothing_is_accepted_and_changes_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	_add(rig, hero, BRAWN, FLAT, 3.0, OTHER_SYSTEM, RING)
	# Act
	var answer: ChangeAnswer = _apply_one(rig, _change(REMOVE_ALL, hero, &"", FLAT, 0.0, SYSTEM, RING, &""))
	# Assert
	_assert_accepted(answer, "nothing to remove")
	assert_eq(rig.party.modifier_count(hero), 1)


func test_a_flat_and_a_percent_from_one_source_on_one_stat_are_two_modifiers() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	# Act
	_add(rig, hero, BRAWN, FLAT, 6.0)
	_add(rig, hero, BRAWN, PERCENT, 50.0)
	# Assert: (14 + 6) x 1.5 = 30 (formula 1).
	assert_eq(rig.party.modifier_count(hero), 2)
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), 30.0, TOLERANCE)


func test_two_sources_with_the_same_item_name_are_two_modifiers() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	# Act
	_add(rig, hero, BRAWN, FLAT, 3.0, SYSTEM, RING)
	_add(rig, hero, BRAWN, FLAT, 3.0, OTHER_SYSTEM, RING)
	# Assert
	assert_eq(rig.party.modifier_count(hero), 2)
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), ALDITH_BRAWN + 6, TOLERANCE)


func test_remove_takes_one_modifier_away_whatever_value_and_label_it_names() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	_add(rig, hero, BRAWN, FLAT, 3.0)
	_add(rig, hero, BRAWN, PERCENT, 50.0)
	# Act
	var answer: ChangeAnswer = _apply_one(rig, _change(REMOVE, hero, BRAWN, FLAT, 0.0, SYSTEM, RING, &""))
	# Assert: the percent stays: 14 x 1.5 = 21.
	_assert_accepted(answer, "remove the flat")
	assert_eq(rig.party.modifier_count(hero), 1)
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), 21.0, TOLERANCE)


func test_a_remove_of_a_modifier_not_held_is_refused_not_held() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	_add(rig, hero, BRAWN, FLAT, 3.0)
	# Act: the same source's percent, and another source's flat, are not held.
	var other_kind: ChangeAnswer = _apply_one(rig, _change(REMOVE, hero, BRAWN, PERCENT, 0.0))
	var other_source: ChangeAnswer = _apply_one(rig, _change(REMOVE, hero, BRAWN, FLAT, 0.0, OTHER_SYSTEM))
	# Assert
	_assert_refused(other_kind, 0, &"not_held", "another kind")
	_assert_refused(other_source, 0, &"not_held", "another source")
	assert_eq(rig.party.modifier_count(hero), 1)
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), ALDITH_BRAWN + 3, TOLERANCE)


# ---- AC-04: the limits of a final attribute ----------------------------------------------------

func test_a_flat_plus_80_on_natural_brawn_50_is_99_and_replaced_by_minus_80_is_1() -> void:
	# Arrange
	var rig: PartyRig = _strongarm_rig()
	var hero: BearerId = BearerId.hero(0)
	assert_eq(rig.party.natural_of(0, BRAWN), 50, "natural Brawn 50")
	# Act
	_assert_accepted(_add(rig, hero, BRAWN, FLAT, 80.0), "+80")
	var raised: float = _brawn(rig, 0)
	_assert_accepted(_add(rig, hero, BRAWN, FLAT, -80.0), "-80 replaces it")
	var lowered: float = _brawn(rig, 0)
	# Assert
	assert_almost_eq(raised, 99.0, TOLERANCE, "held at 99")
	assert_almost_eq(lowered, 1.0, TOLERANCE, "held at 1")
	assert_eq(rig.party.natural_of(0, BRAWN), 50, "natural Brawn still 50")
	assert_eq(rig.party.modifier_count(hero), 1)


# ---- AC-16 last clause: the domain of a value -------------------------------------------------

func test_half_a_point_flat_and_twelve_and_a_half_percent_on_a_whole_stat_are_not_in_step() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	# Act
	var half_flat: ChangeAnswer = _add(rig, hero, BRAWN, FLAT, 0.5)
	var half_pct: ChangeAnswer = _add(rig, hero, BRAWN, PERCENT, 12.5)
	var hundredth_pct: ChangeAnswer = _add(rig, BearerId.party(), WALK, PERCENT, 0.25)
	# Assert
	_assert_refused(half_flat, 0, &"not_in_step", "flat +0.5 on Brawn")
	_assert_refused(half_pct, 0, &"not_in_step", "percent +12.5 on Brawn")
	_assert_refused(hundredth_pct, 0, &"not_in_step", "a percent is whole on a hundredths stat too")
	assert_eq(rig.party.modifier_count(hero), 0)


func test_a_hundredths_stat_takes_a_flat_0_25_and_refuses_0_255() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var party: BearerId = BearerId.party()
	# Act
	var fine: ChangeAnswer = _add(rig, party, WALK, FLAT, 0.25)
	var too_fine: ChangeAnswer = _add(rig, party, WALK, FLAT, 0.255, SYSTEM, &"ring_2")
	# Assert
	_assert_accepted(fine, "+0.25")
	_assert_refused(too_fine, 0, &"not_in_step", "+0.255")
	assert_almost_eq(rig.party.stat_value(party, WALK), 5.25, TOLERANCE)
	assert_eq(rig.party.modifier_count(party), 1)


func test_a_hundredths_flat_that_floats_cannot_hold_exactly_is_still_in_step() -> void:
	# Arrange: 0.29 x 100 is 28.999999999999996 in a float.
	var rig: PartyRig = _live_rig()
	# Act
	var answer: ChangeAnswer = _add(rig, BearerId.party(), WALK, FLAT, 0.29)
	# Assert
	_assert_accepted(answer, "+0.29")
	assert_almost_eq(rig.party.stat_value(BearerId.party(), WALK), 5.29, TOLERANCE)


# ---- max_modifiers_per_bearer -----------------------------------------------------------------

# Fills `hero` to the knob with flat +1 Grit modifiers, each its own item; true when all took.
func _fill(rig: PartyRig, hero: BearerId) -> bool:
	var most: int = int(PartyData.knobs()["max_modifiers_per_bearer"])
	var all_taken: bool = true
	for i: int in most:
		var answer: ChangeAnswer = _add(rig, hero, GRIT, FLAT, 1.0, SYSTEM, StringName("item_%d" % i))
		all_taken = all_taken and answer.accepted
	return all_taken


func test_the_modifier_beyond_the_most_a_bearer_holds_is_refused_bearer_full_with_one_report() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	assert_true(_fill(rig, hero), "the first 128 are taken")
	var most: int = int(PartyData.knobs()["max_modifiers_per_bearer"])
	assert_eq(rig.party.modifier_count(hero), most)
	var grit_before: float = rig.party.stat_value(hero, GRIT)
	rig.forget()
	# Act
	var answer: ChangeAnswer = _add(rig, hero, BRAWN, FLAT, 1.0, SYSTEM, &"one_more")
	# Assert
	_assert_refused(answer, 0, &"bearer_full", "the 129th")
	assert_eq(rig.party.modifier_count(hero), most)
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), ALDITH_BRAWN, TOLERANCE)
	assert_almost_eq(rig.party.stat_value(hero, GRIT), grit_before, TOLERANCE)
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 1, str(faults))
	if faults.size() == 1:
		assert_true(faults[0].contains("hero 0"), "the report names the bearer: " + faults[0])
		assert_true(faults[0].contains("bearer_full"), faults[0])
	assert_eq(rig.heard, [], "nothing announced")


func test_a_replace_on_a_full_bearer_is_accepted() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	_fill(rig, hero)
	rig.forget()
	# Act
	var answer: ChangeAnswer = _add(rig, hero, GRIT, FLAT, 2.0, SYSTEM, &"item_0")
	# Assert
	_assert_accepted(answer, "a replace adds nothing")
	assert_eq(rig.faults(), [] as Array[String])


func test_the_most_a_bearer_holds_is_per_bearer() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_fill(rig, BearerId.hero(PartyRig.ALDITH))
	# Act
	var answer: ChangeAnswer = _add(rig, BearerId.hero(PartyRig.CORM), BRAWN, FLAT, 1.0)
	# Assert
	_assert_accepted(answer, "another hero is not full")


# ---- the single-change path in the party's states ----------------------------------------------

func test_a_list_of_two_changes_is_made_whole() -> void:
	# Arrange (story 008 replaced the `not_built` stopgap; party_apply_test.gd tests the list)
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	var changes: Array[ModifierChange] = [_change(ADD, hero, BRAWN, FLAT, 3.0), _change(ADD, hero, GRIT, FLAT, 3.0)]
	var answer: ChangeAnswer = ChangeAnswer.new()
	# Act
	var accepted: bool = rig.party.apply(changes, answer)
	# Assert
	assert_true(accepted)
	_assert_accepted(answer, "a list of two")
	assert_eq(rig.party.modifier_count(hero), 2, "both made")


func test_a_list_whose_first_change_is_bad_names_index_0() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	var changes: Array[ModifierChange] = [_change(ADD, hero, BRAWN, FLAT, 0.0), _change(ADD, hero, GRIT, FLAT, 3.0)]
	var answer: ChangeAnswer = ChangeAnswer.new()
	# Act
	rig.party.apply(changes, answer)
	# Assert
	_assert_refused(answer, 0, &"zero_value", "the first is judged first")


func test_an_empty_list_is_accepted_and_changes_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var changes: Array[ModifierChange] = []
	var answer: ChangeAnswer = ChangeAnswer.new()
	# Act
	var accepted: bool = rig.party.apply(changes, answer)
	# Assert
	assert_true(accepted)
	_assert_accepted(answer, "an empty list")
	assert_eq(rig.heard, [])


func test_a_party_modifier_moves_the_walk_speed_and_is_dropped_with_the_party() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var party: BearerId = BearerId.party()
	_assert_accepted(_add(rig, party, WALK, PERCENT, 30.0), "+30%")
	var walk_live: float = rig.party.stat_value(party, WALK)
	# Act
	rig.party.drop_party()
	# Assert: 500 x 130 / 100 = 650 hundredths (formula 1's example).
	assert_almost_eq(walk_live, 6.5, TOLERANCE)
	assert_almost_eq(rig.party.stat_value(party, WALK), 5.0, TOLERANCE, "the party's modifiers go with it")
	assert_eq(rig.party.modifier_count(party), 0)


func test_in_no_party_an_add_to_the_party_bearer_is_refused_no_party() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new([] as Array[FirstHeroDef], _walk_row())
	# Act
	var answer: ChangeAnswer = _add(rig, BearerId.party(), WALK, FLAT, 1.0)
	# Assert
	_assert_refused(answer, 0, &"no_party", "No party")
	assert_almost_eq(rig.party.stat_value(BearerId.party(), WALK), 5.0, TOLERANCE)


func test_a_modifier_added_while_building_counts_once_live() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new([] as Array[FirstHeroDef], _walk_row())
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	task.run_slice(rig.clocks)
	assert_eq(rig.party.party_state(), PartyStats.PartyState.BUILDING)
	# Act
	var answer: ChangeAnswer = _add(rig, BearerId.hero(PartyRig.ALDITH), GRIT, FLAT, 2.0)
	var status: int = LoadingTask.Status.PROGRESSED
	for i: int in PartyRig.SLICE_LIMIT:
		status = task.run_slice(rig.clocks)
		if status == LoadingTask.Status.DONE or status == LoadingTask.Status.FAILED:
			break
	# Assert: the limit reads final Grit 18: 44 + 18 x 4 = 116, and the pool is filled to it.
	_assert_accepted(answer, "added while Building (Edge Cases)")
	assert_eq(status, LoadingTask.Status.DONE)
	assert_almost_eq(rig.party.stat_value(BearerId.hero(PartyRig.ALDITH), &"max_health"), 116.0, TOLERANCE)
	assert_eq(rig.party.health_of(PartyRig.ALDITH), 116)


func test_apply_while_announcing_is_refused_announcing() -> void:
	# Arrange: a listener of party_ready that applies a change at once (it should defer).
	var rig: PartyRig = PartyRig.new([] as Array[FirstHeroDef], _walk_row())
	var answers: Array[ChangeAnswer] = []
	var listener: Callable = func() -> void:
		answers.append(_add(rig, BearerId.hero(PartyRig.ALDITH), BRAWN, FLAT, 3.0))
	rig.party.party_ready.connect(listener)
	# Act
	rig.build_live()
	rig.party.party_ready.disconnect(listener)
	# Assert
	assert_eq(answers.size(), 1)
	if answers.size() == 1:
		_assert_refused(answers[0], 0, &"announcing", "inside the burst")
	assert_almost_eq(_brawn(rig, PartyRig.ALDITH), ALDITH_BRAWN, TOLERANCE)


func test_an_accepted_change_announces_the_stat_it_moved() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, BearerId.hero(PartyRig.ALDITH), BRAWN, FLAT, 3.0)
	# Assert (story 008's burst; Brawn feeds no limit)
	assert_eq(rig.heard, [[&"stat_changed", "hero 0", BRAWN, float(ALDITH_BRAWN), float(ALDITH_BRAWN + 3)]])
	assert_eq(rig.faults(), [] as Array[String])


# ---- AC-02 first half (story 005): modifiers leave the records alone -----------------------------

func test_twenty_modifiers_on_each_hero_leave_slot_name_calling_and_sets_unchanged() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var before: Array = []
	for slot: int in BearerId.HERO_SLOTS:
		var out: HeroRecord = HeroRecord.new()
		rig.party.hero_of(slot, out)
		before.append([out.slot, out.name_text, out.calling, out.portrait_set, out.voice_set])
	# Act
	var taken: int = 0
	for slot: int in BearerId.HERO_SLOTS:
		for i: int in 20:
			var kind: ModifierChange.Kind = FLAT if i % 2 == 0 else PERCENT
			var stat_name: StringName = PartyData.ATTRIBUTES[i % PartyData.ATTRIBUTES.size()]
			if _add(rig, BearerId.hero(slot), stat_name, kind, 5.0, SYSTEM, StringName("item_%d" % i)).accepted:
				taken += 1
	# Assert
	assert_eq(taken, 80)
	for slot: int in BearerId.HERO_SLOTS:
		var out: HeroRecord = HeroRecord.new()
		rig.party.hero_of(slot, out)
		assert_eq([out.slot, out.name_text, out.calling, out.portrait_set, out.voice_set], before[slot])
		assert_eq(rig.party.modifier_count(BearerId.hero(slot)), 20)

## Heroes and party story 009: nothing hidden (GDD rule 17; AC-19; ADR-0018 Decision 3 item 4, Key
## Interfaces `StatListing`, Validation 3). `list_stat` clears and fills the caller's listing with
## the stat's base, limits, step and final value and every modifier on it in the order added, each
## a copy carrying its label, value, source, stack key and whether rule 15 counts it. A query: it
## announces nothing; an unknown stat or bearer answers false with one fault and a cleared listing.
extends "res://tests/support/test_case.gd"

const BRAWN: StringName = &"brawn"
const GRIT: StringName = &"grit"
const MIGHT: StringName = &"t_might"
const MAX_HEALTH: StringName = &"max_health"
const WALK: StringName = &"party_walk_speed"
const BLESSING: StringName = &"blessing"
const FLAT: ModifierChange.Kind = ModifierChange.Kind.FLAT
const PERCENT: ModifierChange.Kind = ModifierChange.Kind.PERCENT
const ADD: ModifierChange.Op = ModifierChange.Op.ADD
const REMOVE: ModifierChange.Op = ModifierChange.Op.REMOVE
const TOLERANCE: float = 0.000001
# Corm the Hewer's natural Brawn (rule 3's spread, rule 22; Formula 1's example).
const CORM_BRAWN: float = 18.0
# Aldith the Warden's health limit: 44 + Grit 16 x 4 (formula 3).
const ALDITH_HEALTH: float = 108.0


# ---- fixtures ---------------------------------------------------------------------------------

# Movement's walk speed as a party row (hundredths, tier 3, base 5.00) and a hero stat whose base
# is 2 per point of Brawn's edge (tier 2, a `per_edge` base).
func _extra_rows() -> Array[StatDef]:
	return PartyData.stat_defs([
		PartyData.stat_row(String(WALK), "party", "constant", 3,
				{"base_value": 5, "lowest": 0, "highest": 20, "step": "hundredths", "owner": "movement"}),
		PartyData.stat_row(String(MIGHT), "hero", "per_edge", 2, {"per_edge": 2, "attribute": "brawn"}),
	])


func _rig() -> PartyRig:
	return PartyRig.new([] as Array[FirstHeroDef], _extra_rows())


func _live_rig() -> PartyRig:
	var rig: PartyRig = _rig()
	rig.build_live()
	rig.forget()
	return rig


func _change(op: ModifierChange.Op, bearer: BearerId, stat_name: StringName, kind: ModifierChange.Kind,
		value: float, source_system: StringName, source_item: StringName, stack_key: StringName,
		label: StringName) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = op
	change.bearer = bearer
	change.stat_name = stat_name
	change.kind = kind
	change.value = value
	change.source_system = source_system
	change.source_item = source_item
	change.stack_key = stack_key
	change.label = label
	return change


func _apply(rig: PartyRig, change: ModifierChange) -> ChangeAnswer:
	var changes: Array[ModifierChange] = [change]
	var answer: ChangeAnswer = ChangeAnswer.new()
	rig.party.apply(changes, answer)
	return answer


func _add(rig: PartyRig, slot: int, stat_name: StringName, kind: ModifierChange.Kind, value: float,
		source_item: StringName, stack_key: StringName = &"", label: StringName = &"party.test.ring") -> void:
	var answer: ChangeAnswer = _apply(rig, _change(ADD, BearerId.hero(slot), stat_name, kind, value, &"gear",
			source_item, stack_key, label))
	assert_true(answer.accepted, "%s %s accepted (got %s)" % [stat_name, source_item, answer.reason])


# Corm with formula 1's four modifiers (story 007's first criterion), in this order.
func _corm_rig() -> PartyRig:
	var rig: PartyRig = _live_rig()
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 3.0, &"ring", &"", &"party.test.ring")
	_add(rig, PartyRig.CORM, BRAWN, PERCENT, 10.0, &"cast_a", BLESSING, &"party.test.blessing_a")
	_add(rig, PartyRig.CORM, BRAWN, PERCENT, 15.0, &"cast_b", BLESSING, &"party.test.blessing_b")
	_add(rig, PartyRig.CORM, BRAWN, PERCENT, -25.0, &"weak", &"", &"party.test.weakness")
	rig.forget()
	return rig


func _rows(listing: StatListing) -> Array:
	var rows: Array = []
	for entry: ModifierEntry in listing.entries:
		rows.append([entry.stat_name, entry.kind, entry.value, entry.source_system, entry.source_item,
				entry.stack_key, entry.label, entry.counted])
	return rows


# ---- AC-19: the full listing --------------------------------------------------------------------

func test_corms_brawn_lists_base_18_four_entries_in_order_the_plus_10_ignored_and_final_19() -> void:
	# Arrange
	var rig: PartyRig = _corm_rig()
	var listing: StatListing = StatListing.new()
	# Act
	var found: bool = rig.party.list_stat(BearerId.hero(PartyRig.CORM), BRAWN, listing)
	# Assert: (18 + 3) x (1 + (15 - 25) / 100) = 18.9, 19 (formula 1).
	assert_true(found)
	assert_true(listing.bearer.equals(BearerId.hero(PartyRig.CORM)))
	assert_eq(listing.stat_name, BRAWN)
	assert_eq([listing.base, listing.stat_min, listing.stat_max, listing.step, listing.final_value],
			[CORM_BRAWN, 1.0, 99.0, 1.0, 19.0])
	assert_eq(_rows(listing), [
		[BRAWN, FLAT, 3.0, &"gear", &"ring", &"", &"party.test.ring", true],
		[BRAWN, PERCENT, 10.0, &"gear", &"cast_a", BLESSING, &"party.test.blessing_a", false],
		[BRAWN, PERCENT, 15.0, &"gear", &"cast_b", BLESSING, &"party.test.blessing_b", true],
		[BRAWN, PERCENT, -25.0, &"gear", &"weak", &"", &"party.test.weakness", true],
	])
	assert_eq(rig.heard, [], "a query announces nothing")
	assert_eq(rig.faults(), [] as Array[String])


func test_a_stat_with_no_modifiers_lists_its_base_no_entries_and_its_final() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var listing: StatListing = StatListing.new()
	# Act
	var found: bool = rig.party.list_stat(BearerId.hero(PartyRig.ALDITH), MAX_HEALTH, listing)
	# Assert: a limit's base is formula 3.
	assert_true(found)
	assert_eq([listing.base, listing.stat_min, listing.stat_max, listing.final_value],
			[ALDITH_HEALTH, 1.0, 999.0, ALDITH_HEALTH])
	assert_eq(listing.entries.size(), 0)


func test_a_limits_base_reads_the_final_grit_and_lists_only_its_own_entries() -> void:
	# Arrange: +2 Grit and a flat -8 on the limit itself.
	var rig: PartyRig = _live_rig()
	_add(rig, PartyRig.ALDITH, GRIT, FLAT, 2.0, &"ring")
	_add(rig, PartyRig.ALDITH, MAX_HEALTH, FLAT, -8.0, &"curse")
	var listing: StatListing = StatListing.new()
	# Act
	rig.party.list_stat(BearerId.hero(PartyRig.ALDITH), MAX_HEALTH, listing)
	# Assert: base 44 + 18 x 4 = 116; final 108; the Grit ring is Grit's entry, not the limit's.
	assert_eq([listing.base, listing.final_value], [116.0, 108.0])
	assert_eq(_rows(listing), [[MAX_HEALTH, FLAT, -8.0, &"gear", &"curse", &"", &"party.test.ring", true]])


func test_a_per_edge_stats_base_is_per_edge_times_the_edge_of_the_final_attribute() -> void:
	# Arrange: Corm's final Brawn 19 has edge 2 (formula 2), so the base is 2 x 2.
	var rig: PartyRig = _corm_rig()
	var listing: StatListing = StatListing.new()
	# Act
	rig.party.list_stat(BearerId.hero(PartyRig.CORM), MIGHT, listing)
	# Assert
	assert_eq([listing.base, listing.final_value], [4.0, 4.0])


# ---- reuse, refusals and states ----------------------------------------------------------------

func test_a_listing_reused_for_grit_holds_only_grits_entries() -> void:
	# Arrange
	var rig: PartyRig = _corm_rig()
	_add(rig, PartyRig.CORM, GRIT, FLAT, 1.0, &"belt")
	var listing: StatListing = StatListing.new()
	rig.party.list_stat(BearerId.hero(PartyRig.CORM), BRAWN, listing)
	# Act
	var found: bool = rig.party.list_stat(BearerId.hero(PartyRig.CORM), GRIT, listing)
	# Assert: Corm's natural Grit is 14.
	assert_true(found)
	assert_eq(listing.stat_name, GRIT)
	assert_eq(_rows(listing), [[GRIT, FLAT, 1.0, &"gear", &"belt", &"", &"party.test.ring", true]])
	assert_eq([listing.base, listing.final_value], [14.0, 15.0])


func test_an_unknown_stat_answers_false_with_one_fault_and_a_cleared_listing() -> void:
	# Arrange
	var rig: PartyRig = _corm_rig()
	var listing: StatListing = StatListing.new()
	rig.party.list_stat(BearerId.hero(PartyRig.CORM), BRAWN, listing)
	# Act
	var found: bool = rig.party.list_stat(BearerId.hero(PartyRig.CORM), &"no_such_stat", listing)
	# Assert
	assert_false(found)
	_assert_cleared(listing)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))


func test_a_creature_that_is_not_a_bearer_answers_false_with_one_fault_and_a_cleared_listing() -> void:
	# Arrange: creature 7 was never made (or was removed: the same to the book, story 015).
	var rig: PartyRig = _corm_rig()
	var listing: StatListing = StatListing.new()
	rig.party.list_stat(BearerId.hero(PartyRig.CORM), BRAWN, listing)
	# Act
	var found: bool = rig.party.list_stat(BearerId.for_creature(7), BRAWN, listing)
	# Assert
	assert_false(found)
	_assert_cleared(listing)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))


func test_in_no_party_a_hero_answers_false_with_one_fault_and_the_party_bearer_is_listed() -> void:
	# Arrange
	var rig: PartyRig = _rig()
	var hero_listing: StatListing = StatListing.new()
	var party_listing: StatListing = StatListing.new()
	# Act
	var hero_found: bool = rig.party.list_stat(BearerId.hero(PartyRig.ALDITH), BRAWN, hero_listing)
	var party_found: bool = rig.party.list_stat(BearerId.party(), WALK, party_listing)
	# Assert
	assert_false(hero_found)
	_assert_cleared(hero_listing)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_true(party_found, "the party bearer answers in every state (epic lead ruling 1)")
	assert_eq([party_listing.base, party_listing.final_value], [5.0, 5.0])


# ---- a hundredths stat --------------------------------------------------------------------------

func test_a_hundredths_stat_lists_base_5_the_entry_30_and_final_6_5_as_shown_values() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var answer: ChangeAnswer = _apply(rig, _change(ADD, BearerId.party(), WALK, PERCENT, 30.0, &"actions",
			&"haste", &"", &"party.test.haste"))
	assert_true(answer.accepted)
	var listing: StatListing = StatListing.new()
	# Act
	rig.party.list_stat(BearerId.party(), WALK, listing)
	# Assert: 500 x 130 / 100 = 650 hundredths, shown 6.5.
	assert_almost_eq(listing.base, 5.0, TOLERANCE)
	assert_almost_eq(listing.step, 0.01, TOLERANCE)
	assert_almost_eq(listing.final_value, 6.5, TOLERANCE)
	assert_eq(_rows(listing), [[WALK, PERCENT, 30.0, &"actions", &"haste", &"", &"party.test.haste", true]])


# ---- copies, and AC-19's second half -------------------------------------------------------------

func test_a_kept_listing_does_not_change_when_the_book_does_and_writing_it_does_not_change_the_book() -> void:
	# Arrange
	var rig: PartyRig = _corm_rig()
	var listing: StatListing = StatListing.new()
	rig.party.list_stat(BearerId.hero(PartyRig.CORM), BRAWN, listing)
	var kept: Array = _rows(listing)
	# Act: the listing is written; then the ring is replaced by +5 and the weakness taken away.
	listing.entries[0].value = 50.0
	listing.entries[3].counted = false
	var after_write: float = rig.party.stat_value(BearerId.hero(PartyRig.CORM), BRAWN)
	var fresh: StatListing = StatListing.new()
	rig.party.list_stat(BearerId.hero(PartyRig.CORM), BRAWN, fresh)
	var fresh_rows: Array = _rows(fresh)
	var kept_after_write: Array = _rows(fresh)
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 5.0, &"ring")
	_apply(rig, _change(REMOVE, BearerId.hero(PartyRig.CORM), BRAWN, PERCENT, 0.0, &"gear", &"weak", &"", &""))
	# Assert: writing the listing changed nothing in the book (still 19); the listing kept from
	# before the change is unchanged by it; the book is (18 + 5) x 1.15 = 26.45, 26.
	assert_almost_eq(after_write, 19.0, TOLERANCE, "the book's entries are not the listing's")
	assert_eq(fresh_rows, kept, "a fresh listing shows the book's values")
	assert_eq(_rows(fresh), kept_after_write, "the kept listing is unchanged by the book changing")
	assert_almost_eq(rig.party.stat_value(BearerId.hero(PartyRig.CORM), BRAWN), 26.0, TOLERANCE)


func test_an_add_with_an_empty_label_is_refused_and_never_listed() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: ChangeAnswer = _apply(rig, _change(ADD, BearerId.hero(PartyRig.ALDITH), BRAWN, FLAT, 3.0,
			&"gear", &"ring", &"", &""))
	var listing: StatListing = StatListing.new()
	rig.party.list_stat(BearerId.hero(PartyRig.ALDITH), BRAWN, listing)
	# Assert
	assert_false(answer.accepted)
	assert_eq(answer.reason, &"no_label")
	assert_eq(listing.entries.size(), 0)


func _assert_cleared(listing: StatListing) -> void:
	assert_true(listing.bearer == null, "bearer cleared")
	assert_eq(listing.stat_name, &"")
	assert_eq([listing.base, listing.stat_min, listing.stat_max, listing.step, listing.final_value],
			[0.0, 0.0, 0.0, 0.0, 0.0])
	assert_eq(listing.entries.size(), 0)

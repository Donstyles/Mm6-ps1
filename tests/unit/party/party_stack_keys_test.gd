## Heroes and party story 007: stack keys and the combining rule (GDD rules 14 and 15; Formula 1;
## Edge Cases "Modifiers"; ADR-0018 Key Interfaces `PartyRules.mark_counted`). Among modifiers on
## one bearer, one stat and one kind sharing a key, only the largest bonus and the largest penalty
## count (the first added on a tie); percents add; the final value is the same in every order; the
## limits read the final attributes a tier below. AC-16, AC-17, AC-07 and AC-08 (boundary halves).
extends "res://tests/support/test_case.gd"

const BRAWN: StringName = &"brawn"
const GRIT: StringName = &"grit"
const WITS: StringName = &"wits"
const MAX_HEALTH: StringName = &"max_health"
const MAX_MANA: StringName = &"max_mana"
const BLESSING: StringName = &"blessing"
const FLAT: ModifierChange.Kind = ModifierChange.Kind.FLAT
const PERCENT: ModifierChange.Kind = ModifierChange.Kind.PERCENT
const ADD: ModifierChange.Op = ModifierChange.Op.ADD
const REMOVE: ModifierChange.Op = ModifierChange.Op.REMOVE
const TOLERANCE: float = 0.000001
const LABEL: StringName = &"party.test.label"
# Corm the Hewer's natural Brawn (rule 3's spread, rule 22; Formula 1's example).
const CORM_BRAWN: int = 18
# What every calling's spread adds up to (`start_attr_total`, PartyData.knobs()).
const SPREAD_TOTAL: int = 84


# ---- fixtures ---------------------------------------------------------------------------------

func _live_rig() -> PartyRig:
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	rig.forget()
	return rig


# A Live party whose first hero is a test calling at natural Brawn `brawn`, the rest of the spread
# shared out so it adds to `start_attr_total`.
func _rig_with_brawn(brawn: int) -> PartyRig:
	var values: Array = [brawn]
	var rest: int = SPREAD_TOTAL - brawn
	for i: int in 6:
		values.append(rest / 6 + (1 if i < rest % 6 else 0))
	var callings: Array = PartyData.calling_rows()
	callings.append({
		"id": "tester", "base_health": 30, "health_per_grit": 3, "casting": "", "base_mana": 0,
		"mana_per_point": 0, "spread": PartyData.spread(values), "default_hero_name": "Tester",
	})
	var heroes: Array[FirstHeroDef] = PartyData.party_of(["tester", "hewer", "outrider", "scrivener"])
	var rig: PartyRig = PartyRig.new(heroes, [] as Array[StatDef], {"callings": callings})
	rig.build_live()
	rig.forget()
	return rig


func _change(op: ModifierChange.Op, slot: int, stat_name: StringName, kind: ModifierChange.Kind, value: float,
		source_system: StringName, source_item: StringName, stack_key: StringName = &"") -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = op
	change.bearer = BearerId.hero(slot)
	change.stat_name = stat_name
	change.kind = kind
	change.value = value
	change.source_system = source_system
	change.source_item = source_item
	change.stack_key = stack_key
	change.label = LABEL
	return change


func _apply(rig: PartyRig, change: ModifierChange) -> bool:
	var changes: Array[ModifierChange] = [change]
	var answer: ChangeAnswer = ChangeAnswer.new()
	var accepted: bool = rig.party.apply(changes, answer)
	assert_true(accepted, "%s %s %s accepted (got %s)" % [change.stat_name, change.value, change.source_item, answer.reason])
	return accepted


func _add(rig: PartyRig, slot: int, stat_name: StringName, kind: ModifierChange.Kind, value: float,
		source_item: StringName, stack_key: StringName = &"", source_system: StringName = &"test") -> bool:
	return _apply(rig, _change(ADD, slot, stat_name, kind, value, source_system, source_item, stack_key))


func _remove(rig: PartyRig, slot: int, stat_name: StringName, kind: ModifierChange.Kind, source_item: StringName,
		source_system: StringName = &"test") -> bool:
	return _apply(rig, _change(REMOVE, slot, stat_name, kind, 0.0, source_system, source_item))


func _final(rig: PartyRig, slot: int, stat_name: StringName) -> float:
	return rig.party.stat_value(BearerId.hero(slot), stat_name)


func _entry(stat_name: StringName, kind: ModifierChange.Kind, value: float, stack_key: StringName,
		source_item: StringName) -> ModifierEntry:
	var entry: ModifierEntry = ModifierEntry.new()
	entry.stat_name = stat_name
	entry.kind = kind
	entry.value = value
	entry.stack_key = stack_key
	entry.source_system = &"test"
	entry.source_item = source_item
	entry.label = LABEL
	return entry


func _counted(entries: Array[ModifierEntry]) -> Array[bool]:
	var flags: Array[bool] = []
	for entry: ModifierEntry in entries:
		flags.append(entry.counted)
	return flags


# Every order of `items`, each an Array.
func _orders(items: Array) -> Array:
	if items.size() <= 1:
		return [items.duplicate()]
	var made: Array = []
	for i: int in items.size():
		var rest: Array = items.duplicate()
		var first: Variant = rest.pop_at(i)
		for tail: Array in _orders(rest):
			var order: Array = [first]
			order.append_array(tail)
			made.append(order)
	return made


# ---- AC-16: Formula 1's example, the same in all 24 orders ---------------------------------------

func test_formula_1s_example_is_brawn_19_in_all_24_orders() -> void:
	# Arrange: Corm, natural Brawn 18; a ring +3 (no key), one blessing cast twice (+10 and +15 on
	# one key), a weakening -25% (no key). (18 + 3) x (1 + (15 - 25) / 100) = 18.9, rounds to 19.
	var rig: PartyRig = _live_rig()
	var four: Array = [
		[BRAWN, FLAT, 3.0, &"ring", &""],
		[BRAWN, PERCENT, 10.0, &"cast_a", BLESSING],
		[BRAWN, PERCENT, 15.0, &"cast_b", BLESSING],
		[BRAWN, PERCENT, -25.0, &"weak", &""],
	]
	var orders: Array = _orders(four)
	assert_eq(orders.size(), 24)
	var finals: Array[float] = []
	for order: Array in orders:
		rig.party.drop_party()
		rig.build_live()
		# Act
		for spec: Array in order:
			_add(rig, PartyRig.CORM, spec[0], spec[1], spec[2], spec[3], spec[4])
		finals.append(_final(rig, PartyRig.CORM, BRAWN))
	# Assert
	for i: int in finals.size():
		assert_almost_eq(finals[i], 19.0, TOLERANCE, "order %d: %s" % [i, str(orders[i])])


# ---- AC-16: the boundaries of formula 1 ---------------------------------------------------------

func test_percents_adding_up_to_minus_100_hold_brawn_at_1() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, PartyRig.CORM, BRAWN, PERCENT, -60.0, &"a")
	_add(rig, PartyRig.CORM, BRAWN, PERCENT, -40.0, &"b")
	# Assert
	assert_almost_eq(_final(rig, PartyRig.CORM, BRAWN), 1.0, TOLERANCE)


func test_natural_brawn_5_a_flat_minus_9_and_percents_of_minus_250_is_1() -> void:
	# Arrange
	var rig: PartyRig = _rig_with_brawn(5)
	assert_eq(rig.party.natural_of(0, BRAWN), 5)
	# Act
	_add(rig, 0, BRAWN, FLAT, -9.0, &"curse")
	_add(rig, 0, BRAWN, PERCENT, -100.0, &"a")
	_add(rig, 0, BRAWN, PERCENT, -100.0, &"b")
	_add(rig, 0, BRAWN, PERCENT, -50.0, &"c")
	# Assert: the multiplier is held at 0, so a negative sum does not come out positive.
	assert_almost_eq(_final(rig, 0, BRAWN), 1.0, TOLERANCE)


func test_natural_brawn_37_at_minus_50_percent_is_19() -> void:
	# Arrange: 37 x 0.5 = 18.5, a true half step, rounded up.
	var rig: PartyRig = _rig_with_brawn(37)
	assert_eq(rig.party.natural_of(0, BRAWN), 37)
	# Act
	_add(rig, 0, BRAWN, PERCENT, -50.0, &"weak")
	# Assert
	assert_almost_eq(_final(rig, 0, BRAWN), 19.0, TOLERANCE)


# ---- AC-17: stack keys, through the rule ----------------------------------------------------------

func test_two_keyed_percents_count_only_the_larger_and_total_15() -> void:
	# Arrange
	var entries: Array[ModifierEntry] = [
		_entry(BRAWN, PERCENT, 10.0, BLESSING, &"cast_a"),
		_entry(BRAWN, PERCENT, 15.0, BLESSING, &"cast_b"),
	]
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(_counted(entries), [false, true] as Array[bool])
	assert_eq(PartyRules.counted_total(entries, BRAWN, PERCENT, 1), 15)


func test_a_bonus_and_a_penalty_sharing_a_key_both_count() -> void:
	# Arrange
	var entries: Array[ModifierEntry] = [
		_entry(BRAWN, FLAT, 5.0, BLESSING, &"a"),
		_entry(BRAWN, FLAT, -3.0, BLESSING, &"b"),
	]
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(_counted(entries), [true, true] as Array[bool])
	assert_eq(PartyRules.counted_total(entries, BRAWN, FLAT, 1), 2)


func test_two_flats_with_no_key_both_count_and_total_6() -> void:
	# Arrange
	var entries: Array[ModifierEntry] = [
		_entry(BRAWN, FLAT, 3.0, &"", &"ring_1"),
		_entry(BRAWN, FLAT, 3.0, &"", &"ring_2"),
	]
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(_counted(entries), [true, true] as Array[bool])
	assert_eq(PartyRules.counted_total(entries, BRAWN, FLAT, 1), 6)


func test_two_equal_keyed_flats_total_4_and_the_first_added_counts() -> void:
	# Arrange
	var entries: Array[ModifierEntry] = [
		_entry(BRAWN, FLAT, 4.0, BLESSING, &"first"),
		_entry(BRAWN, FLAT, 4.0, BLESSING, &"second"),
	]
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(_counted(entries), [true, false] as Array[bool])
	assert_eq(PartyRules.counted_total(entries, BRAWN, FLAT, 1), 4)


func test_two_equal_keyed_penalties_count_the_first_added() -> void:
	# Arrange
	var entries: Array[ModifierEntry] = [
		_entry(BRAWN, FLAT, -2.0, BLESSING, &"a"),
		_entry(BRAWN, FLAT, -4.0, BLESSING, &"b"),
		_entry(BRAWN, FLAT, -4.0, BLESSING, &"c"),
	]
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(_counted(entries), [false, true, false] as Array[bool])


func test_one_key_on_a_flat_and_a_percent_is_two_groups() -> void:
	# Arrange
	var entries: Array[ModifierEntry] = [
		_entry(BRAWN, FLAT, 3.0, BLESSING, &"a"),
		_entry(BRAWN, PERCENT, 10.0, BLESSING, &"b"),
	]
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(_counted(entries), [true, true] as Array[bool])


func test_one_key_on_two_stats_is_two_groups() -> void:
	# Arrange
	var entries: Array[ModifierEntry] = [
		_entry(BRAWN, FLAT, 3.0, BLESSING, &"a"),
		_entry(GRIT, FLAT, 2.0, BLESSING, &"a"),
	]
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(_counted(entries), [true, true] as Array[bool])


func test_entries_with_no_key_always_count_beside_a_keyed_group() -> void:
	# Arrange: every entry starts ignored; the rule sets each one.
	var entries: Array[ModifierEntry] = [
		_entry(BRAWN, FLAT, 1.0, &"", &"a"),
		_entry(BRAWN, FLAT, 3.0, BLESSING, &"b"),
		_entry(BRAWN, FLAT, 9.0, BLESSING, &"c"),
		_entry(BRAWN, FLAT, 1.0, &"", &"d"),
	]
	for entry: ModifierEntry in entries:
		entry.counted = false
	entries[1].counted = true
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(_counted(entries), [true, false, true, true] as Array[bool])


func test_mark_counted_on_no_entries_does_nothing() -> void:
	# Arrange
	var entries: Array[ModifierEntry] = []
	# Act
	PartyRules.mark_counted(entries)
	# Assert
	assert_eq(entries.size(), 0)


# ---- AC-17: stack keys, through the module --------------------------------------------------------

func test_two_keyed_percents_give_brawn_21_and_20_once_the_15_is_removed() -> void:
	# Arrange: 18 x 1.15 = 20.7, rounds to 21; 18 x 1.10 = 19.8, rounds to 20.
	var rig: PartyRig = _live_rig()
	_add(rig, PartyRig.CORM, BRAWN, PERCENT, 10.0, &"cast_a", BLESSING)
	_add(rig, PartyRig.CORM, BRAWN, PERCENT, 15.0, &"cast_b", BLESSING)
	var both: float = _final(rig, PartyRig.CORM, BRAWN)
	# Act
	_remove(rig, PartyRig.CORM, BRAWN, PERCENT, &"cast_b")
	# Assert
	assert_almost_eq(both, 21.0, TOLERANCE, "only +15 counts")
	assert_almost_eq(_final(rig, PartyRig.CORM, BRAWN), 20.0, TOLERANCE, "+10 counts at once")


func test_keyed_flats_plus_5_and_minus_3_both_count_on_the_hero() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 5.0, &"a", BLESSING)
	_add(rig, PartyRig.CORM, BRAWN, FLAT, -3.0, &"b", BLESSING)
	# Assert
	assert_almost_eq(_final(rig, PartyRig.CORM, BRAWN), CORM_BRAWN + 2, TOLERANCE)


func test_two_unkeyed_flats_plus_3_from_two_sources_add_6() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 3.0, &"ring_1")
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 3.0, &"ring_2")
	# Assert
	assert_almost_eq(_final(rig, PartyRig.CORM, BRAWN), CORM_BRAWN + 6, TOLERANCE)


func test_two_keyed_flats_plus_4_from_two_sources_add_4() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 4.0, &"cast_a", BLESSING, &"spells")
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 4.0, &"cast_b", BLESSING, &"prayers")
	# Assert
	assert_almost_eq(_final(rig, PartyRig.CORM, BRAWN), CORM_BRAWN + 4, TOLERANCE)


func test_removing_the_only_counted_of_three_promotes_the_larger_ignored_one() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 3.0, &"a", BLESSING)
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 5.0, &"b", BLESSING)
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 4.0, &"c", BLESSING)
	var three: float = _final(rig, PartyRig.CORM, BRAWN)
	# Act
	_remove(rig, PartyRig.CORM, BRAWN, FLAT, &"b")
	# Assert
	assert_almost_eq(three, CORM_BRAWN + 5, TOLERANCE, "+5 counts")
	assert_almost_eq(_final(rig, PartyRig.CORM, BRAWN), CORM_BRAWN + 4, TOLERANCE, "+4 counts next")


func test_replacing_the_counted_keyed_value_with_a_smaller_one_lets_the_other_count() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 3.0, &"a", BLESSING)
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 5.0, &"b", BLESSING)
	# Act: b's +5 replaced by +1, so a's +3 is now the largest bonus of the key.
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 1.0, &"b", BLESSING)
	# Assert
	assert_almost_eq(_final(rig, PartyRig.CORM, BRAWN), CORM_BRAWN + 3, TOLERANCE)


func test_one_key_on_two_heroes_counts_on_each() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, PartyRig.CORM, BRAWN, FLAT, 4.0, &"a", BLESSING)
	_add(rig, PartyRig.ALDITH, BRAWN, FLAT, 4.0, &"a", BLESSING)
	# Assert: Aldith's natural Brawn is 14.
	assert_almost_eq(_final(rig, PartyRig.CORM, BRAWN), CORM_BRAWN + 4, TOLERANCE)
	assert_almost_eq(_final(rig, PartyRig.ALDITH, BRAWN), 18.0, TOLERANCE)


# ---- AC-07, AC-08: the limits at the boundaries --------------------------------------------------

func test_a_warden_at_final_grit_1_has_a_health_limit_of_48_and_at_99_of_440() -> void:
	# Arrange: Aldith the Warden, Grit 16; formula 3: 44 + Grit x 4.
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, PartyRig.ALDITH, GRIT, FLAT, -15.0, &"curse")
	var at_1: float = _final(rig, PartyRig.ALDITH, MAX_HEALTH)
	var grit_1: float = _final(rig, PartyRig.ALDITH, GRIT)
	_add(rig, PartyRig.ALDITH, GRIT, FLAT, 83.0, &"curse")
	var at_99: float = _final(rig, PartyRig.ALDITH, MAX_HEALTH)
	# Assert
	assert_almost_eq(grit_1, 1.0, TOLERANCE)
	assert_almost_eq(at_1, 48.0, TOLERANCE)
	assert_almost_eq(_final(rig, PartyRig.ALDITH, GRIT), 99.0, TOLERANCE)
	assert_almost_eq(at_99, 440.0, TOLERANCE)


func test_a_flat_minus_500_on_a_limit_of_440_is_1_and_a_flat_plus_900_is_999() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_add(rig, PartyRig.ALDITH, GRIT, FLAT, 83.0, &"belt")
	# Act
	_add(rig, PartyRig.ALDITH, MAX_HEALTH, FLAT, -500.0, &"curse")
	var low: float = _final(rig, PartyRig.ALDITH, MAX_HEALTH)
	_remove(rig, PartyRig.ALDITH, MAX_HEALTH, FLAT, &"curse")
	_add(rig, PartyRig.ALDITH, MAX_HEALTH, FLAT, 900.0, &"charm")
	# Assert
	assert_almost_eq(low, 1.0, TOLERANCE, "never below 1")
	assert_almost_eq(_final(rig, PartyRig.ALDITH, MAX_HEALTH), 999.0, TOLERANCE, "held at 999")


func test_a_scrivener_at_final_wits_1_has_a_mana_limit_of_15_and_at_99_of_309() -> void:
	# Arrange: Tobin the Scrivener, Wits 18; formula 4: 12 + Wits x 3.
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, PartyRig.TOBIN, WITS, PERCENT, -100.0, &"curse")
	var at_1: float = _final(rig, PartyRig.TOBIN, MAX_MANA)
	_remove(rig, PartyRig.TOBIN, WITS, PERCENT, &"curse")
	_add(rig, PartyRig.TOBIN, WITS, FLAT, 81.0, &"tome")
	var at_99: float = _final(rig, PartyRig.TOBIN, MAX_MANA)
	# Assert
	assert_almost_eq(at_1, 15.0, TOLERANCE)
	assert_almost_eq(at_99, 309.0, TOLERANCE)


func test_a_hewer_with_a_percent_plus_50_on_mana_has_0_and_with_a_flat_plus_10_has_15() -> void:
	# Arrange: Corm the Hewer does not cast; his mana base is 0.
	var rig: PartyRig = _live_rig()
	# Act
	_add(rig, PartyRig.CORM, MAX_MANA, PERCENT, 50.0, &"charm")
	var pct_only: float = _final(rig, PartyRig.CORM, MAX_MANA)
	_add(rig, PartyRig.CORM, MAX_MANA, FLAT, 10.0, &"charm")
	# Assert: (0 + 10) x 1.5 = 15.
	assert_almost_eq(pct_only, 0.0, TOLERANCE, "a percent of nothing is nothing")
	assert_almost_eq(_final(rig, PartyRig.CORM, MAX_MANA), 15.0, TOLERANCE)

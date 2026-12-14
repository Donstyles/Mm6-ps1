## Heroes and party story 008: a list of changes applied whole or not at all (GDD rule 16, rulings
## R86 and R91; Edge Cases "Health, mana and falling" on limits; AC-18; ADR-0018 Decision 3 item 1
## and Validation 2; ADR-0006 Decision 6). Each change is judged against the state the earlier ones
## leave; a refusal names the first failing index and changes nothing; an accepted list is worked
## out once, pools are cut once, and one burst announces each stat that ended different (lowest
## tier first, then bearer order, then catalogue order), then each hero's cut pools and band by
## slot. A change and its undoing in one list is silent. Every change list is built typed by this
## suite (Guideline 3).
extends "res://tests/support/test_case.gd"

const BRAWN: StringName = &"brawn"
const GRIT: StringName = &"grit"
const WITS: StringName = &"wits"
const MAX_HEALTH: StringName = &"max_health"
const MAX_MANA: StringName = &"max_mana"
const WALK: StringName = &"party_walk_speed"
const GEAR: StringName = &"test_gear"
const RING_2: StringName = &"ring_plus_2"
const RING_3: StringName = &"ring_plus_3"
const LABEL: StringName = &"party.test.ring"
const LIMIT: StringName = &"limit"
const HEAL: StringName = &"item"
const FLAT: ModifierChange.Kind = ModifierChange.Kind.FLAT
const PERCENT: ModifierChange.Kind = ModifierChange.Kind.PERCENT
const ADD: ModifierChange.Op = ModifierChange.Op.ADD
const REMOVE: ModifierChange.Op = ModifierChange.Op.REMOVE
const WHOLE: int = PartyStats.Band.WHOLE
const HURT: int = PartyStats.Band.HURT
const GRAVE: int = PartyStats.Band.GRAVE
const DOWN: int = PartyStats.Band.DOWN
# Rule 22's first party at its starting spreads: Aldith the Warden, Grit 16, limit 44 + 16 x 4.
const ALDITH_GRIT: float = 16.0
const ALDITH_HEALTH: int = 108
# Corm the Hewer, Grit 14: 36 + 14 x 4.
const CORM_GRIT: float = 14.0
const CORM_HEALTH: int = 92
# Tobin the Scrivener, Wits 18: 12 + 18 x 3.
const TOBIN_WITS: float = 18.0
const TOBIN_MANA: int = 66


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


func _change(op: ModifierChange.Op, bearer: BearerId, stat_name: StringName, value: float,
		source_item: StringName, kind: ModifierChange.Kind = FLAT) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = op
	change.bearer = bearer
	change.stat_name = stat_name
	change.kind = kind
	change.value = value
	change.source_system = GEAR
	change.source_item = source_item
	change.label = LABEL
	return change


func _apply(rig: PartyRig, changes: Array[ModifierChange]) -> ChangeAnswer:
	var answer: ChangeAnswer = ChangeAnswer.new()
	var accepted: bool = rig.party.apply(changes, answer)
	assert_eq(accepted, answer.accepted, "apply's answer and out.accepted agree")
	return answer


func _hero(slot: int) -> BearerId:
	return BearerId.hero(slot)


func _ring(rig: PartyRig, slot: int, op: ModifierChange.Op, value: float, item: StringName) -> ChangeAnswer:
	var changes: Array[ModifierChange] = [_change(op, _hero(slot), GRIT, value, item)]
	return _apply(rig, changes)


func _health(rig: PartyRig, slot: int, amount: int) -> void:
	var answer: PoolAnswer = PoolAnswer.new()
	rig.party.party_pools().change_health(slot, amount, HEAL, answer)


func _health_to(rig: PartyRig, slot: int, health: int) -> void:
	var now: int = rig.party.health_of(slot)
	if now != health:
		_health(rig, slot, health - now)
	rig.forget()


func _stat(slot: int, stat_name: StringName, old: float, new: float) -> Array:
	return [&"stat_changed", _hero(slot).describe(), stat_name, old, new]


func _final(rig: PartyRig, slot: int, stat_name: StringName) -> float:
	return rig.party.stat_value(_hero(slot), stat_name)


func _assert_accepted(answer: ChangeAnswer, what: String) -> void:
	assert_true(answer.accepted, "%s accepted (got %s at %d)" % [what, answer.reason, answer.failed_index])
	assert_eq(answer.failed_index, -1, what)


func _assert_refused(answer: ChangeAnswer, index: int, reason: StringName, what: String) -> void:
	assert_false(answer.accepted, "%s refused" % what)
	assert_eq(answer.failed_index, index, what)
	assert_eq(answer.reason, reason, what)


# ---- AC-18: a ring on, off and on again --------------------------------------------------------

func test_a_ring_of_plus_2_grit_on_a_full_warden_raises_the_limit_to_116_and_leaves_health_108() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: ChangeAnswer = _ring(rig, PartyRig.ALDITH, ADD, 2.0, RING_2)
	# Assert: grit (tier 0) before max_health (tier 1), and nothing else (a rising limit never heals).
	_assert_accepted(answer, "the ring")
	assert_almost_eq(_final(rig, PartyRig.ALDITH, MAX_HEALTH), 116.0, 0.0)
	assert_eq(rig.party.health_of(PartyRig.ALDITH), ALDITH_HEALTH)
	assert_eq(rig.heard, [
		_stat(PartyRig.ALDITH, GRIT, ALDITH_GRIT, 18.0),
		_stat(PartyRig.ALDITH, MAX_HEALTH, 108.0, 116.0),
	])


func test_the_ring_taken_off_at_116_cuts_health_to_108_with_reason_limit_and_put_back_does_not_heal() -> void:
	# Arrange: the ring on, healed to the new limit.
	var rig: PartyRig = _live_rig()
	_ring(rig, PartyRig.ALDITH, ADD, 2.0, RING_2)
	_health_to(rig, PartyRig.ALDITH, 116)
	# Act
	var off: ChangeAnswer = _ring(rig, PartyRig.ALDITH, REMOVE, 2.0, RING_2)
	var heard_off: Array = rig.heard.duplicate()
	rig.forget()
	var on: ChangeAnswer = _ring(rig, PartyRig.ALDITH, ADD, 2.0, RING_2)
	# Assert: both stat_changed, then health_changed (limit); 108 of 108 is Whole as 116 of 116 was.
	_assert_accepted(off, "off")
	_assert_accepted(on, "on again")
	assert_eq(heard_off, [
		_stat(PartyRig.ALDITH, GRIT, 18.0, ALDITH_GRIT),
		_stat(PartyRig.ALDITH, MAX_HEALTH, 116.0, 108.0),
		[&"health_changed", PartyRig.ALDITH, 116, 108, -8, LIMIT],
	])
	assert_eq(rig.party.health_of(PartyRig.ALDITH), ALDITH_HEALTH, "the cut health is not given back")
	assert_eq(rig.heard_names(), [&"stat_changed", &"stat_changed"] as Array[StringName])


func test_a_limit_cut_from_hurt_to_whole_announces_band_changed_after_health_changed() -> void:
	# Arrange: 50 of 108 is Hurt (5,000 is not above 5,400).
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.ALDITH, 50)
	# Act: a flat -68 takes the limit to 40, below health.
	var answer: ChangeAnswer = _apply(rig, [_change(ADD, _hero(PartyRig.ALDITH), MAX_HEALTH, -68.0, &"curse")]
			as Array[ModifierChange])
	# Assert: band_of reads the cut health on the cut limit: 40 of 40 is Whole.
	_assert_accepted(answer, "the curse")
	assert_eq(rig.heard, [
		_stat(PartyRig.ALDITH, MAX_HEALTH, 108.0, 40.0),
		[&"health_changed", PartyRig.ALDITH, 50, 40, -10, LIMIT],
		[&"band_changed", PartyRig.ALDITH, HURT, WHOLE],
	])
	assert_eq(rig.party.band_of(PartyRig.ALDITH), WHOLE)


func test_a_limit_moving_a_band_without_a_cut_announces_band_changed_alone() -> void:
	# Arrange: 54 of 108 is Hurt; 30 of 108 is Hurt too.
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.ALDITH, 54)
	_health_to(rig, PartyRig.CORM, 30)
	# Act: Aldith's limit falls to 100 (54 of 100 is Whole); Corm's rises to 125 (30 of 125 is
	# Grave: 3,000 is not above 3,125).
	var changes: Array[ModifierChange] = [
		_change(ADD, _hero(PartyRig.ALDITH), MAX_HEALTH, -8.0, &"curse"),
		_change(ADD, _hero(PartyRig.CORM), MAX_HEALTH, 33.0, &"charm"),
	]
	var answer: ChangeAnswer = _apply(rig, changes)
	# Assert
	_assert_accepted(answer, "both")
	assert_eq(rig.heard, [
		_stat(PartyRig.ALDITH, MAX_HEALTH, 108.0, 100.0),
		_stat(PartyRig.CORM, MAX_HEALTH, float(CORM_HEALTH), 125.0),
		[&"band_changed", PartyRig.ALDITH, HURT, WHOLE],
		[&"band_changed", PartyRig.CORM, HURT, GRAVE],
	])


# ---- AC-18, R86, R91: one list, one burst; refused whole ---------------------------------------

func test_one_list_swapping_the_plus_2_ring_for_a_plus_3_announces_grit_once_and_max_health_once() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_ring(rig, PartyRig.ALDITH, ADD, 2.0, RING_2)
	rig.forget()
	var changes: Array[ModifierChange] = [
		_change(REMOVE, _hero(PartyRig.ALDITH), GRIT, 2.0, RING_2),
		_change(ADD, _hero(PartyRig.ALDITH), GRIT, 3.0, RING_3),
	]
	# Act
	var answer: ChangeAnswer = _apply(rig, changes)
	# Assert: nothing for the +2 coming off alone; no pool cut (the limit rose).
	_assert_accepted(answer, "the swap")
	assert_eq(rig.heard, [
		_stat(PartyRig.ALDITH, GRIT, 18.0, 19.0),
		_stat(PartyRig.ALDITH, MAX_HEALTH, 116.0, 120.0),
	])
	assert_eq(rig.party.health_of(PartyRig.ALDITH), ALDITH_HEALTH)
	assert_eq(rig.party.modifier_count(_hero(PartyRig.ALDITH)), 1)


func test_a_list_taking_the_plus_3_ring_away_and_adding_a_flat_of_0_is_refused_whole_at_index_1() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_ring(rig, PartyRig.ALDITH, ADD, 3.0, RING_3)
	rig.forget()
	var changes: Array[ModifierChange] = [
		_change(REMOVE, _hero(PartyRig.ALDITH), GRIT, 3.0, RING_3),
		_change(ADD, _hero(PartyRig.ALDITH), GRIT, 0.0, RING_2),
	]
	# Act
	var answer: ChangeAnswer = _apply(rig, changes)
	# Assert
	_assert_refused(answer, 1, &"zero_value", "the flat of 0")
	assert_almost_eq(_final(rig, PartyRig.ALDITH, GRIT), 19.0, 0.0, "the +3 ring is still on")
	assert_eq(rig.party.modifier_count(_hero(PartyRig.ALDITH)), 1)
	assert_eq(rig.heard, [])


# ---- Validation 2 ------------------------------------------------------------------------------

func test_a_remove_then_an_add_on_a_full_bearer_is_accepted_and_the_add_then_remove_is_not() -> void:
	# Arrange: Aldith holds max_modifiers_per_bearer flats.
	var rig: PartyRig = _live_rig()
	var hero: BearerId = _hero(PartyRig.ALDITH)
	var most: int = int(PartyData.knobs()["max_modifiers_per_bearer"])
	for i: int in most:
		_apply(rig, [_change(ADD, hero, BRAWN, 1.0, StringName("item_%d" % i))] as Array[ModifierChange])
	assert_eq(rig.party.modifier_count(hero), most, "full")
	var add_first: Array[ModifierChange] = [
		_change(ADD, hero, BRAWN, 1.0, &"new_item"),
		_change(REMOVE, hero, BRAWN, 1.0, &"item_0"),
	]
	var remove_first: Array[ModifierChange] = [
		_change(REMOVE, hero, BRAWN, 1.0, &"item_0"),
		_change(ADD, hero, BRAWN, 1.0, &"new_item"),
	]
	rig.forget()
	# Act
	var refused: ChangeAnswer = _apply(rig, add_first)
	var accepted: ChangeAnswer = _apply(rig, remove_first)
	# Assert
	_assert_refused(refused, 0, &"bearer_full", "the add first")
	_assert_accepted(accepted, "the remove first (R91)")
	assert_eq(rig.party.modifier_count(hero), most)


func test_a_three_change_list_whose_third_is_refused_changes_nothing_and_names_index_2() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var changes: Array[ModifierChange] = [
		_change(ADD, _hero(PartyRig.ALDITH), GRIT, 2.0, RING_2),
		_change(ADD, _hero(PartyRig.CORM), BRAWN, 3.0, RING_3),
		_change(ADD, _hero(PartyRig.WENNA), &"no_such_stat", 1.0, RING_2),
	]
	# Act
	var answer: ChangeAnswer = _apply(rig, changes)
	# Assert
	_assert_refused(answer, 2, &"unknown_stat", "the third")
	assert_eq(rig.party.modifier_count(_hero(PartyRig.ALDITH)), 0)
	assert_eq(rig.party.modifier_count(_hero(PartyRig.CORM)), 0)
	assert_almost_eq(_final(rig, PartyRig.ALDITH, GRIT), ALDITH_GRIT, 0.0)
	assert_eq(rig.heard, [])
	assert_eq(rig.faults(), [] as Array[String])


func test_a_list_that_adds_plus_2_and_then_removes_it_is_accepted_and_announces_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var changes: Array[ModifierChange] = [
		_change(ADD, _hero(PartyRig.ALDITH), GRIT, 2.0, RING_2),
		_change(REMOVE, _hero(PartyRig.ALDITH), GRIT, 2.0, RING_2),
	]
	# Act
	var answer: ChangeAnswer = _apply(rig, changes)
	# Assert
	_assert_accepted(answer, "changed and changed back")
	assert_eq(rig.heard, [])
	assert_eq(rig.party.modifier_count(_hero(PartyRig.ALDITH)), 0)


func test_a_remove_of_a_modifier_an_earlier_change_removed_is_not_held_at_index_1() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_ring(rig, PartyRig.ALDITH, ADD, 2.0, RING_2)
	rig.forget()
	var changes: Array[ModifierChange] = [
		_change(REMOVE, _hero(PartyRig.ALDITH), GRIT, 2.0, RING_2),
		_change(REMOVE, _hero(PartyRig.ALDITH), GRIT, 2.0, RING_2),
	]
	# Act
	var answer: ChangeAnswer = _apply(rig, changes)
	# Assert: judged against the state the first leaves.
	_assert_refused(answer, 1, &"not_held", "the second remove")
	assert_eq(rig.party.modifier_count(_hero(PartyRig.ALDITH)), 1, "the first was not made either")
	assert_eq(rig.heard, [])


func test_an_empty_list_is_accepted_and_announces_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: ChangeAnswer = _apply(rig, [] as Array[ModifierChange])
	# Assert
	_assert_accepted(answer, "an empty list")
	assert_eq(rig.heard, [])


# ---- the order of one list's burst across bearers ----------------------------------------------

func test_a_list_naming_three_bearers_announces_by_tier_then_bearer_then_pools_by_slot() -> void:
	# Arrange: the party and Tobin are named first, Corm before Aldith; the walk speed is tier 3.
	# Grit falling cuts both full health pools; Tobin's Wits falling cuts his full mana.
	var rig: PartyRig = _live_rig()
	var changes: Array[ModifierChange] = [
		_change(ADD, BearerId.party(), WALK, 30.0, &"boots", PERCENT),
		_change(ADD, _hero(PartyRig.TOBIN), WITS, -2.0, &"curse"),
		_change(ADD, _hero(PartyRig.CORM), GRIT, -1.0, &"curse"),
		_change(ADD, _hero(PartyRig.ALDITH), GRIT, -1.0, &"curse"),
	]
	# Act
	var answer: ChangeAnswer = _apply(rig, changes)
	# Assert: tier 0 (grit, grit, wits by slot), tier 1 (limits by slot), tier 3 (the party), then
	# each hero's cut pools by slot: Aldith 108 to 104, Corm 92 to 88, Tobin's mana 66 to 60.
	_assert_accepted(answer, "the list")
	assert_eq(rig.heard, [
		_stat(PartyRig.ALDITH, GRIT, ALDITH_GRIT, 15.0),
		_stat(PartyRig.CORM, GRIT, CORM_GRIT, 13.0),
		_stat(PartyRig.TOBIN, WITS, TOBIN_WITS, 16.0),
		_stat(PartyRig.ALDITH, MAX_HEALTH, 108.0, 104.0),
		_stat(PartyRig.CORM, MAX_HEALTH, float(CORM_HEALTH), 88.0),
		_stat(PartyRig.TOBIN, MAX_MANA, float(TOBIN_MANA), 60.0),
		[&"stat_changed", BearerId.party().describe(), WALK, 5.0, 6.5],
		[&"health_changed", PartyRig.ALDITH, ALDITH_HEALTH, 104, -4, LIMIT],
		[&"health_changed", PartyRig.CORM, CORM_HEALTH, 88, -4, LIMIT],
		[&"mana_changed", PartyRig.TOBIN, TOBIN_MANA, 60, -6, LIMIT],
	])


# ---- Edge Cases: Down and the floor of 1 -------------------------------------------------------

func test_a_down_hero_whose_limit_falls_stays_at_0_and_hears_no_health_changed() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.ALDITH, 0)
	# Act
	var answer: ChangeAnswer = _apply(rig, [_change(ADD, _hero(PartyRig.ALDITH), MAX_HEALTH, -50.0, &"curse")]
			as Array[ModifierChange])
	# Assert
	_assert_accepted(answer, "the curse")
	assert_eq(rig.party.health_of(PartyRig.ALDITH), 0)
	assert_true(rig.party.is_down(PartyRig.ALDITH))
	assert_eq(rig.heard, [_stat(PartyRig.ALDITH, MAX_HEALTH, 108.0, 58.0)])


func test_a_limit_taken_to_0_or_below_is_1_and_a_standing_hero_keeps_1_health() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: ChangeAnswer = _apply(rig, [_change(ADD, _hero(PartyRig.ALDITH), MAX_HEALTH, -500.0, &"curse")]
			as Array[ModifierChange])
	# Assert: a limit never puts a hero Down; 1 of 1 is Whole as 108 of 108 was.
	_assert_accepted(answer, "the curse")
	assert_almost_eq(_final(rig, PartyRig.ALDITH, MAX_HEALTH), 1.0, 0.0)
	assert_eq(rig.party.health_of(PartyRig.ALDITH), 1)
	assert_false(rig.party.is_down(PartyRig.ALDITH))
	assert_eq(rig.heard, [
		_stat(PartyRig.ALDITH, MAX_HEALTH, 108.0, 1.0),
		[&"health_changed", PartyRig.ALDITH, ALDITH_HEALTH, 1, -107, LIMIT],
	])


# ---- re-entry and the silent build -------------------------------------------------------------

func test_apply_from_inside_the_burst_is_refused_announcing_with_one_fault_and_the_burst_completes() -> void:
	# Arrange: a test listener that breaks ADR-0006 D5 by applying at once.
	var rig: PartyRig = _live_rig()
	var answers: Array[ChangeAnswer] = []
	var listener: Callable = func(_bearer: BearerId, _stat_name: StringName, _old: float, _new: float) -> void:
		answers.append(_apply(rig, [_change(ADD, _hero(PartyRig.CORM), BRAWN, 1.0, RING_3)] as Array[ModifierChange]))
	rig.party.stat_changed.connect(listener)
	# Act
	_ring(rig, PartyRig.ALDITH, ADD, 2.0, RING_2)
	rig.party.stat_changed.disconnect(listener)
	# Assert: one refusal (and one fault) per stat_changed heard; nothing made on Corm.
	assert_eq(answers.size(), 2)
	for refused: ChangeAnswer in answers:
		_assert_refused(refused, 0, &"announcing", "inside the burst")
	assert_eq(rig.faults().size(), 2, "one fault per refused command")
	assert_eq(rig.party.modifier_count(_hero(PartyRig.CORM)), 0)
	assert_eq(rig.heard_names(), [&"stat_changed", &"stat_changed"] as Array[StringName])
	assert_false(rig.party.is_announcing())


func test_a_list_applied_while_building_is_made_and_announces_nothing() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new([] as Array[FirstHeroDef], _walk_row())
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	task.run_slice(rig.clocks)
	assert_eq(rig.party.party_state(), PartyStats.PartyState.BUILDING)
	# Act
	var answer: ChangeAnswer = _ring(rig, PartyRig.ALDITH, ADD, 2.0, RING_2)
	# Assert (rule 20: nothing is announced while building; story 017 tests the state whole)
	_assert_accepted(answer, "while Building")
	assert_eq(rig.heard, [])
	assert_almost_eq(_final(rig, PartyRig.ALDITH, MAX_HEALTH), 116.0, 0.0)


# ---- PartyRules.check_list, pure (ADR-0018 Decision 1) -----------------------------------------

func test_check_list_judges_on_copies_and_leaves_the_book_untouched() -> void:
	# Arrange: a book with one hero bearer holding the +2 ring; the hero catalogue holds Grit.
	var book: ModifierBook = ModifierBook.new()
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	book.add_bearer(hero)
	var held: ModifierEntry = ModifierEntry.new()
	held.stat_name = GRIT
	held.value = 2.0
	held.source_system = GEAR
	held.source_item = RING_2
	held.label = LABEL
	book.add_entry(hero, held)
	var hero_stats: Dictionary[StringName, StatDef] = {}
	for def: StatDef in PartyData.party_stat_defs():
		hero_stats[def.stat_name] = def
	var none: Dictionary[StringName, StatDef] = {}
	var catalogue: Array[Dictionary] = [none, hero_stats, none]
	var tuning: PartyTuning = PartyData.load_files(PartyData.files()).catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning
	var changes: Array[ModifierChange] = [
		_change(ADD, hero, GRIT, 5.0, RING_2),
		_change(ADD, hero, GRIT, 3.0, RING_3),
	]
	var answer: ChangeAnswer = ChangeAnswer.new()
	# Act
	var scratch: Dictionary[int, Array] = PartyRules.check_list(book, changes, catalogue, true, tuning, answer)
	# Assert: the scratch holds the replaced +5 and the new +3; the book's entry is still +2.
	_assert_accepted(answer, "the list")
	var copies: Array = scratch.get(ModifierBook.key_of(hero), [])
	assert_eq(copies.size(), 2)
	if copies.size() == 2:
		assert_eq([copies[0].value, copies[0].source_item, copies[1].value, copies[1].source_item],
				[5.0, RING_2, 3.0, RING_3])
		assert_false(copies[0] == held, "a copy, not the book's entry")
	assert_eq(book.entry_count(hero), 1)
	assert_eq(held.value, 2.0)
	# Act: in No party the hero is refused.
	var refused: Dictionary[int, Array] = PartyRules.check_list(book, changes, catalogue, false, tuning, answer)
	# Assert
	_assert_refused(answer, 0, &"no_party", "no party")
	assert_true(refused.is_empty())


# ---- story 023: entries made, counted where made; the index kept up to date ------------------

var _made: int = 0


func _count_made() -> void:
	_made += 1


func _book_with(hero: BearerId, rows: Array) -> ModifierBook:
	var book: ModifierBook = ModifierBook.new()
	book.add_bearer(hero)
	for row: Array in rows:
		var entry: ModifierEntry = ModifierEntry.new()
		entry.stat_name = row[0]
		entry.value = row[1]
		entry.source_system = GEAR
		entry.source_item = row[2]
		entry.label = LABEL
		book.add_entry(hero, entry)
	return book


func _hero_catalogue() -> Array[Dictionary]:
	var hero_stats: Dictionary[StringName, StatDef] = {}
	for def: StatDef in PartyData.party_stat_defs():
		hero_stats[def.stat_name] = def
	var none: Dictionary[StringName, StatDef] = {}
	var catalogue: Array[Dictionary] = [none, hero_stats, none]
	return catalogue


func _tuning() -> PartyTuning:
	return PartyData.load_files(PartyData.files()).catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning


func test_check_list_reports_one_entry_made_per_add_and_none_for_a_remove() -> void:
	# Arrange: the hero holds the +2 ring; the list replaces it, adds the +3 ring, then removes the +2.
	var hero: BearerId = _hero(PartyRig.ALDITH)
	var book: ModifierBook = _book_with(hero, [[GRIT, 2.0, RING_2]])
	var changes: Array[ModifierChange] = [
		_change(ADD, hero, GRIT, 5.0, RING_2),
		_change(ADD, hero, GRIT, 3.0, RING_3),
		_change(REMOVE, hero, GRIT, 0.0, RING_2),
	]
	var answer: ChangeAnswer = ChangeAnswer.new()
	_made = 0
	# Act
	PartyRules.check_list(book, changes, _hero_catalogue(), true, _tuning(), answer, _count_made)
	# Assert: the replacing copy and the new entry; the book's own entry is shared, not copied.
	_assert_accepted(answer, "the list")
	assert_eq(_made, 2, "one ModifierEntry per ADD, reported where it is made")


func test_replace_entries_keeps_the_index_for_kept_replaced_removed_and_added_entries() -> void:
	# Arrange: +2 and +3 rings on Grit and a ring on Brawn. The list removes the +2, replaces the
	# +3, takes the Brawn ring off and puts it back (appended) and adds a new ring on Wits.
	var hero: BearerId = _hero(PartyRig.ALDITH)
	var brawn_ring: StringName = &"ring_brawn"
	var wits_ring: StringName = &"ring_wits"
	var book: ModifierBook = _book_with(hero, [[GRIT, 2.0, RING_2], [GRIT, 3.0, RING_3],
			[BRAWN, 1.0, brawn_ring]])
	var changes: Array[ModifierChange] = [
		_change(REMOVE, hero, GRIT, 0.0, RING_2),
		_change(ADD, hero, GRIT, 4.0, RING_3),
		_change(REMOVE, hero, BRAWN, 0.0, brawn_ring),
		_change(ADD, hero, BRAWN, 2.0, brawn_ring),
		_change(ADD, hero, WITS, 1.0, wits_ring),
	]
	var answer: ChangeAnswer = ChangeAnswer.new()
	var scratch: Dictionary[int, Array] = PartyRules.check_list(book, changes, _hero_catalogue(), true,
			_tuning(), answer)
	_assert_accepted(answer, "the list")
	var after: Array[ModifierEntry] = []
	after.assign(scratch[ModifierBook.key_of(hero)])
	# Act
	book.replace_entries(hero, after)
	# Assert: every entry after the list is found by its key, and the removed one is not.
	assert_eq(book.entry_count(hero), 3)
	assert_eq(book.find_entry(hero, GRIT, FLAT, GEAR, RING_2), null, "the removed +2 is gone")
	var found: Array = [book.find_entry(hero, GRIT, FLAT, GEAR, RING_3),
			book.find_entry(hero, BRAWN, FLAT, GEAR, brawn_ring), book.find_entry(hero, WITS, FLAT, GEAR, wits_ring)]
	assert_eq(found, [after[0], after[1], after[2]], "each kept, replaced or added entry, by its key")
	assert_eq([after[0].value, after[1].value, after[2].value], [4.0, 2.0, 1.0])


# ---- story 024: the held index found once and handed over ----------------------------------------

const REMOVE_ALL: ModifierChange.Op = ModifierChange.Op.REMOVE_ALL_OF_SOURCE


# A list of one bearer's entries from rows of [stat, value, source item], each new.
func _held_list(rows: Array) -> Array[ModifierEntry]:
	var held: Array[ModifierEntry] = []
	for row: Array in rows:
		var entry: ModifierEntry = ModifierEntry.new()
		entry.stat_name = row[0]
		entry.value = row[1]
		entry.source_system = GEAR
		entry.source_item = row[2]
		entry.label = LABEL
		held.append(entry)
	return held


# Each entry's stat, kind, value and source item, to compare two lists by value.
func _fields_of(entries: Array[ModifierEntry]) -> Array:
	var fields: Array = []
	for entry: ModifierEntry in entries:
		fields.append([entry.stat_name, entry.kind, entry.value, entry.source_item])
	return fields


# The +2 ring on Grit and a ring on Brawn from the same source, and the +3 ring on Wits.
const HELD_ROWS: Array = [[GRIT, 2.0, RING_2], [BRAWN, 1.0, RING_2], [WITS, 1.0, RING_3]]


# An ADD that replaces, an ADD that is new, a REMOVE of a held entry, a REMOVE of nothing and a
# REMOVE_ALL_OF_SOURCE (which names a source, not a stat, as its callers send it).
func _handed_cases(hero: BearerId) -> Array[ModifierChange]:
	var all_of_source: ModifierChange = _change(REMOVE_ALL, hero, &"", 0.0, RING_2)
	var cases: Array[ModifierChange] = [
		_change(ADD, hero, GRIT, 5.0, RING_2),
		_change(ADD, hero, GRIT, 3.0, RING_3),
		_change(REMOVE, hero, WITS, 0.0, RING_3),
		_change(REMOVE, hero, BRAWN, 0.0, RING_3),
		all_of_source,
	]
	return cases


func test_the_index_handed_over_is_the_one_held_index_finds_for_each_kind_of_change() -> void:
	# Arrange
	var hero: BearerId = _hero(PartyRig.ALDITH)
	var held: Array[ModifierEntry] = _held_list(HELD_ROWS)
	var handed: Array[int] = []
	# Act
	for change: ModifierChange in _handed_cases(hero):
		var at: int = PartyRules.change_index(held, change)
		handed.append(at)
		# Assert: the same index a search of the list finds for that change.
		assert_eq(at, PartyRules.held_index(held, change.stat_name, change.kind, change.source_system,
				change.source_item), "op %d on %s from %s" % [change.op, change.stat_name, change.source_item])
	# Assert: replaced at 0, new, removed at 2, a REMOVE of nothing, and no index for a whole source.
	assert_eq(handed, [0, -1, 2, -1, -1] as Array[int])


func test_a_change_judged_and_made_with_the_handed_index_ends_as_one_that_searches_again() -> void:
	# Arrange
	var hero: BearerId = _hero(PartyRig.ALDITH)
	var hero_stats: Dictionary = _hero_catalogue()[BearerId.Kind.HERO]
	var tuning: PartyTuning = _tuning()
	for change: ModifierChange in _handed_cases(hero):
		var what: String = "op %d on %s from %s" % [change.op, change.stat_name, change.source_item]
		var def: StatDef = hero_stats.get(change.stat_name, null)
		var handed_list: Array[ModifierEntry] = _held_list(HELD_ROWS)
		var searched_list: Array[ModifierEntry] = _held_list(HELD_ROWS)
		var at: int = PartyRules.change_index(handed_list, change)
		# Act
		var handed_reason: StringName = PartyRules.check_change(handed_list, change, def, false, tuning, at)
		var searched_reason: StringName = PartyRules.check_change(searched_list, change, def, false, tuning)
		if handed_reason == &"":
			PartyRules.make_change(handed_list, change, Callable(), at)
		if searched_reason == &"":
			PartyRules.make_change(searched_list, change, Callable())
		# Assert
		assert_eq(handed_reason, searched_reason, what)
		assert_eq(_fields_of(handed_list), _fields_of(searched_list), what)
	# Assert: the REMOVE of nothing is refused either way.
	var nothing: ModifierChange = _handed_cases(hero)[3]
	var list: Array[ModifierEntry] = _held_list(HELD_ROWS)
	assert_eq(PartyRules.check_change(list, nothing, hero_stats[BRAWN], false, tuning,
			PartyRules.change_index(list, nothing)), PartyRules.NOT_HELD)


func test_make_change_works_at_the_index_handed_and_does_not_search_for_it_again() -> void:
	# Arrange: the ADD and the REMOVE name the +2 ring at 0, but are handed index 1.
	var hero: BearerId = _hero(PartyRig.ALDITH)
	var replaced: Array[ModifierEntry] = _held_list(HELD_ROWS)
	var removed: Array[ModifierEntry] = _held_list(HELD_ROWS)
	# Act
	PartyRules.make_change(replaced, _change(ADD, hero, GRIT, 5.0, RING_2), Callable(), 1)
	PartyRules.make_change(removed, _change(REMOVE, hero, GRIT, 0.0, RING_2), Callable(), 1)
	# Assert: the entry at 1 took the new value, and was the one removed; 0 is untouched.
	assert_eq(_fields_of(replaced), [[GRIT, FLAT, 2.0, RING_2], [BRAWN, FLAT, 5.0, RING_2],
			[WITS, FLAT, 1.0, RING_3]], "the handed index, not a search")
	assert_eq(_fields_of(removed), [[GRIT, FLAT, 2.0, RING_2], [WITS, FLAT, 1.0, RING_3]])


# ---- story 024: the integer bearer key ---------------------------------------------------------

func test_a_hero_and_a_creature_with_the_same_number_have_two_keys_and_two_lists() -> void:
	# Arrange: hero 1 and creature 1 in one book, each with its own ring.
	var hero: BearerId = _hero(1)
	var creature: BearerId = BearerId.for_creature(1)
	var book: ModifierBook = _book_with(hero, [[GRIT, 2.0, RING_2]])
	book.add_bearer(creature)
	var held: ModifierEntry = ModifierEntry.new()
	held.stat_name = GRIT
	held.value = 3.0
	held.source_system = GEAR
	held.source_item = RING_3
	held.label = LABEL
	book.add_entry(creature, held)
	# Act
	var keys: Array[int] = [ModifierBook.key_of(BearerId.party()), ModifierBook.key_of(hero),
			ModifierBook.key_of(creature), ModifierBook.key_of(BearerId.for_creature(0))]
	# Assert: four bearers, four keys; the same bearer made again has the same key.
	assert_eq(keys, [-4, 5, 6, 2] as Array[int], "number x KEY_KINDS + kind")
	assert_eq(ModifierBook.key_of(BearerId.hero(1)), keys[1], "another instance of hero 1")
	assert_eq(book.bearer_count(), 2)
	assert_eq(_fields_of(book.entries_of(hero)), [[GRIT, FLAT, 2.0, RING_2]])
	assert_eq(_fields_of(book.entries_of(creature)), [[GRIT, FLAT, 3.0, RING_3]])
	assert_false(book.finals_of(hero) == book.finals_of(creature), "each its own finals")


func test_check_list_keys_its_scratch_by_the_integer_key_for_a_hero_and_a_creature_of_one_number() -> void:
	# Arrange: hero 1 and creature 1 each change a ring on a stat of their own kind.
	var hero: BearerId = _hero(1)
	var creature: BearerId = BearerId.for_creature(1)
	var book: ModifierBook = _book_with(hero, [[GRIT, 2.0, RING_2]])
	book.add_bearer(creature)
	var creature_def: StatDef = PartyData.stat_defs([PartyData.stat_row("busy_ground", "creature",
			"creature", 2, {"lowest": 0, "highest": 100, "step": "whole", "owner": "creatures"})])[0]
	var catalogue: Array[Dictionary] = _hero_catalogue()
	var creature_stats: Dictionary[StringName, StatDef] = {creature_def.stat_name: creature_def}
	catalogue[BearerId.Kind.CREATURE] = creature_stats
	var changes: Array[ModifierChange] = [
		_change(ADD, hero, GRIT, 5.0, RING_2),
		_change(ADD, creature, creature_def.stat_name, 3.0, RING_3),
	]
	var answer: ChangeAnswer = ChangeAnswer.new()
	# Act
	var scratch: Dictionary[int, Array] = PartyRules.check_list(book, changes, catalogue, true, _tuning(), answer)
	# Assert
	_assert_accepted(answer, "the list")
	assert_eq(scratch.size(), 2, "two bearers, two keys")
	var hero_after: Array[ModifierEntry] = []
	hero_after.assign(scratch.get(ModifierBook.key_of(hero), []))
	var creature_after: Array[ModifierEntry] = []
	creature_after.assign(scratch.get(ModifierBook.key_of(creature), []))
	assert_eq(_fields_of(hero_after), [[GRIT, FLAT, 5.0, RING_2]])
	assert_eq(_fields_of(creature_after), [[creature_def.stat_name, FLAT, 3.0, RING_3]])


func test_a_bearer_dropped_and_added_again_comes_back_under_its_key_with_nothing_held() -> void:
	# Arrange
	var creature: BearerId = BearerId.for_creature(7)
	var book: ModifierBook = ModifierBook.new()
	book.add_bearer(creature)
	var held: ModifierEntry = ModifierEntry.new()
	held.stat_name = GRIT
	held.value = 3.0
	held.source_system = GEAR
	held.source_item = RING_3
	held.label = LABEL
	book.add_entry(creature, held)
	var finals_before: BearerFinals = book.finals_of(creature)
	var key: int = ModifierBook.key_of(creature)
	# Act
	var dropped: bool = book.remove_bearer(creature)
	var gone: bool = not book.has_key(key)
	var added: bool = book.add_bearer(BearerId.for_creature(7))
	# Assert
	assert_true(dropped and gone and added)
	assert_true(book.has_key(key), "kept under the same key")
	assert_eq(book.entry_count(creature), 0, "its old modifiers went with it")
	assert_eq(book.find_entry(creature, GRIT, FLAT, GEAR, RING_3), null)
	assert_false(book.finals_of(creature) == finals_before, "new finals, not the old")

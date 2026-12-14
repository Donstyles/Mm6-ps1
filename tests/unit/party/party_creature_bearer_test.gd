## Heroes and party story 015: creature bearers (GDD rules 12, 12a, 19; Edge Cases "a creature
## bearer given to a hero call", "a removed bearer named", "a modifier on a creature bearer in No
## party"; AC-31; ruling R68; ADR-0018 Decision 3 item 3, Decision 12).
##
## `add_creature_bearer(id, bases)` makes a bearer whose finals are worked out at once and announces
## nothing; `remove_creature_bearer(id)` drops it with every modifier, silent; both in every party
## state. For a creature bearer only `stat_changed` is announced, in every state, Building
## included. A hero or the party given to remove: false, `not_a_creature_bearer`. A call about
## health, mana, Down, standing or restoring given a creature: `creature_bearer`
## (`PartyRules.hero_call_refusal`, which stories 016 and 018 route through).
extends "res://tests/support/test_case.gd"

const T: StringName = &"t"
## AC-31's base and modifier.
const T_BASE: float = 40.0
const T_BONUS: float = 10.0
## A second creature stat with a `creature` base, lowest 3, and one with a `constant` base of 6.
const U: StringName = &"u"
const U_LOWEST: float = 3.0
const K: StringName = &"k"
const K_CONSTANT: float = 6.0
const SYSTEM: StringName = &"test_conditions"
const LABEL: StringName = &"party.test.creature"
## The default `max_modifiers_per_bearer` (Tuning Knobs).
const MAX_MODIFIERS: int = 128
## Story 023's set-up: 32 creature bearers with 8 modifiers each.
const MANY_CREATURES: int = 32
const EACH_HOLDS: int = 8


# ---- fixtures ---------------------------------------------------------------------------------

# AC-31's test creature stat `t`: tier 2, whole, lowest 1, highest 1,000, base `creature`.
func _t_row() -> Dictionary:
	return PartyData.stat_row(String(T), "creature", "creature", 2, {"lowest": 1, "highest": 1000})


func _rig(with_more: bool = false) -> PartyRig:
	var rows: Array = [_t_row()]
	if with_more:
		rows.append(PartyData.stat_row(String(U), "creature", "creature", 2, {"lowest": U_LOWEST, "highest": 50}))
		rows.append(PartyData.stat_row(String(K), "creature", "constant", 2, {"base_value": K_CONSTANT}))
	return PartyRig.new([], PartyData.stat_defs(rows))


func _live(with_more: bool = false) -> PartyRig:
	var rig: PartyRig = _rig(with_more)
	rig.build_live()
	rig.forget()
	return rig


func _bases(value: float = T_BASE) -> Dictionary[StringName, float]:
	var bases: Dictionary[StringName, float] = {T: value}
	return bases


func _change(op: ModifierChange.Op, bearer: BearerId, stat_name: StringName, value: float, item: StringName) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = op
	change.bearer = bearer
	change.stat_name = stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = value
	change.source_system = SYSTEM
	change.source_item = item
	change.label = LABEL
	return change


func _add_flat(rig: PartyRig, bearer: BearerId, value: float = T_BONUS, item: StringName = &"curse",
		stat_name: StringName = T) -> ChangeAnswer:
	var answer: ChangeAnswer = ChangeAnswer.new()
	var changes: Array[ModifierChange] = [_change(ModifierChange.Op.ADD, bearer, stat_name, value, item)]
	rig.party.apply(changes, answer)
	return answer


func _warnings(rig: PartyRig) -> Array[String]:
	var found: Array[String] = []
	for entry: Array in rig.sink.entries:
		if entry[0] == Log.Level.WARN:
			found.append(String(entry[2]))
	return found


func _building(rig: PartyRig) -> LoadingTask:
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	task.run_slice(rig.clocks)
	return task


# ---- AC-31: made in Live, a modifier, only stat_changed ----------------------------------------

func test_a_creature_bearer_added_in_live_answers_true_with_t_40_and_announces_nothing() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)

	var made: bool = rig.party.add_creature_bearer(c, _bases())

	assert_true(made)
	assert_eq(rig.party.stat_value(c, T), T_BASE)
	assert_eq(rig.heard, [], "nothing announced")
	assert_eq(rig.faults(), [] as Array[String])


func test_a_flat_10_on_the_creature_gives_50_and_announces_only_stat_changed_carrying_it() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())
	var carried: Array[BearerId] = []
	var listener: Callable = func(bearer: BearerId, _stat: StringName, _old: float, _new: float) -> void:
		carried.append(bearer)
	rig.party.stat_changed.connect(listener)

	var answer: ChangeAnswer = _add_flat(rig, c)
	rig.party.stat_changed.disconnect(listener)

	assert_true(answer.accepted, str(answer.reason))
	assert_eq(rig.party.stat_value(c, T), T_BASE + T_BONUS)
	assert_eq(rig.heard, [[&"stat_changed", c.describe(), T, T_BASE, T_BASE + T_BONUS]])
	assert_eq(carried.size(), 1)
	if carried.size() == 1:
		assert_true(carried[0].equals(c), "the bearer carried is creature 5")
	assert_eq(rig.faults(), [] as Array[String])


func test_the_creatures_listing_shows_base_40_the_modifier_and_final_50() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())
	_add_flat(rig, c)
	var listing: StatListing = StatListing.new()

	var found: bool = rig.party.list_stat(c, T, listing)

	assert_true(found)
	assert_eq([listing.base, listing.final_value, listing.entries.size(), listing.stat_min, listing.stat_max],
			[T_BASE, T_BASE + T_BONUS, 1, 1.0, 1000.0])


# ---- AC-31: hero calls refused with creature_bearer ---------------------------------------------

func test_every_hero_call_given_a_creature_is_refused_with_creature_bearer() -> void:
	var c: BearerId = BearerId.for_creature(5)

	for method: StringName in [&"change_health", &"change_mana", &"spend_mana", &"restore_hero", &"is_down"]:
		assert_eq(PartyRules.hero_call_refusal(c), PartyRules.CREATURE_BEARER, String(method))
	assert_eq(PartyRules.hero_call_refusal(BearerId.hero(0)), &"", "a hero is a hero")
	assert_eq(PartyRules.hero_call_refusal(BearerId.party()), PartyRules.UNKNOWN_BEARER)
	assert_eq(PartyRules.hero_call_refusal(null), PartyRules.UNKNOWN_BEARER)


func test_a_creatures_slot_reaches_no_pool_and_nothing_is_announced() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())
	var answer: PoolAnswer = PoolAnswer.new()

	rig.party.party_pools().change_health(c.slot, -5, &"blow", answer)

	assert_eq(answer.refused, PartyRules.BAD_SLOT, "a creature has no hero slot")
	assert_eq(rig.heard, [])
	assert_eq(rig.faults().size(), 1)


# ---- AC-31: removing --------------------------------------------------------------------------

func test_remove_announces_nothing_and_a_later_modifier_naming_it_is_refused() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())
	_add_flat(rig, c)
	rig.forget()

	var removed: bool = rig.party.remove_creature_bearer(c)
	var answer: ChangeAnswer = _add_flat(rig, c, 2.0, &"later")

	assert_true(removed)
	assert_eq(rig.heard, [], "nothing announced")
	assert_false(answer.accepted)
	assert_eq(answer.reason, PartyRules.UNKNOWN_BEARER)
	assert_eq(rig.faults(), [] as Array[String])


func test_a_made_then_removed_creature_is_not_listed_and_its_value_is_0_with_one_fault() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())
	rig.party.remove_creature_bearer(c)
	var listing: StatListing = StatListing.new()

	var found: bool = rig.party.list_stat(c, T, listing)
	var value: float = rig.party.stat_value(c, T)

	assert_false(found)
	assert_eq(listing.stat_name, &"", "listing left cleared")
	assert_eq(value, 0.0)
	assert_eq(rig.faults().size(), 2, str(rig.faults()))


func test_remove_given_slot_1s_hero_or_the_party_is_false_with_not_a_creature_bearer() -> void:
	var rig: PartyRig = _live()

	var hero: bool = rig.party.remove_creature_bearer(BearerId.hero(0))
	var party: bool = rig.party.remove_creature_bearer(BearerId.party())

	assert_false(hero)
	assert_false(party)
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 2, str(faults))
	for text: String in faults:
		assert_true(text.contains(String(PartyRules.NOT_A_CREATURE_BEARER)), text)
	assert_eq(rig.party.health_of(0), 108, "slot 1's hero untouched")


func test_removing_a_creature_twice_the_second_is_false_with_one_fault() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())

	var first: bool = rig.party.remove_creature_bearer(c)
	var second: bool = rig.party.remove_creature_bearer(c)

	assert_true(first)
	assert_false(second)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))


func test_a_number_removed_can_be_made_again_from_its_new_bases() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())
	_add_flat(rig, c)
	rig.party.remove_creature_bearer(c)

	var again: bool = rig.party.add_creature_bearer(c, _bases(7.0))

	assert_true(again)
	assert_eq(rig.party.stat_value(c, T), 7.0, "no modifier survived the removal")


# ---- AC-31, R68: No party and Building ---------------------------------------------------------

func test_in_no_party_add_modify_and_remove_are_accepted_and_stat_changed_is_announced_once() -> void:
	var rig: PartyRig = _rig()
	var c: BearerId = BearerId.for_creature(2)
	assert_eq(rig.party.party_state(), PartyStats.PartyState.NO_PARTY)

	var made: bool = rig.party.add_creature_bearer(c, _bases())
	var answer: ChangeAnswer = _add_flat(rig, c)
	var final_value: float = rig.party.stat_value(c, T)
	var removed: bool = rig.party.remove_creature_bearer(c)

	assert_eq([made, answer.accepted, final_value, removed], [true, true, T_BASE + T_BONUS, true])
	assert_eq(rig.heard, [[&"stat_changed", c.describe(), T, T_BASE, T_BASE + T_BONUS]])
	assert_eq(rig.faults(), [] as Array[String])


func test_while_building_add_modify_and_remove_are_accepted_and_stat_changed_is_announced_once() -> void:
	var rig: PartyRig = _rig()
	_building(rig)
	assert_eq(rig.party.party_state(), PartyStats.PartyState.BUILDING)
	var c: BearerId = BearerId.for_creature(2)

	var made: bool = rig.party.add_creature_bearer(c, _bases())
	var answer: ChangeAnswer = _add_flat(rig, c)
	var final_value: float = rig.party.stat_value(c, T)
	var removed: bool = rig.party.remove_creature_bearer(c)

	assert_eq([made, answer.accepted, final_value, removed], [true, true, T_BASE + T_BONUS, true])
	assert_eq(rig.heard, [[&"stat_changed", c.describe(), T, T_BASE, T_BASE + T_BONUS]])
	assert_eq(rig.faults(), [] as Array[String])


func test_while_building_a_list_naming_a_hero_and_a_creature_announces_only_the_creatures() -> void:
	var rig: PartyRig = _rig()
	_building(rig)
	var c: BearerId = BearerId.for_creature(2)
	rig.party.add_creature_bearer(c, _bases())
	var changes: Array[ModifierChange] = [
		_change(ModifierChange.Op.ADD, BearerId.hero(0), &"brawn", 2.0, &"ring"),
		_change(ModifierChange.Op.ADD, c, T, T_BONUS, &"curse"),
	]

	var accepted: bool = rig.party.apply(changes, ChangeAnswer.new())

	assert_true(accepted)
	assert_eq(rig.heard, [[&"stat_changed", c.describe(), T, T_BASE, T_BASE + T_BONUS]],
			"the hero's change is silent while Building (rule 20)")


func test_a_list_in_no_party_naming_a_hero_is_refused_whole_and_the_creature_is_unchanged() -> void:
	var rig: PartyRig = _rig()
	var c: BearerId = BearerId.for_creature(2)
	rig.party.add_creature_bearer(c, _bases())
	var answer: ChangeAnswer = ChangeAnswer.new()
	var changes: Array[ModifierChange] = [
		_change(ModifierChange.Op.ADD, c, T, T_BONUS, &"curse"),
		_change(ModifierChange.Op.ADD, BearerId.hero(0), &"brawn", 2.0, &"ring"),
	]

	rig.party.apply(changes, answer)

	assert_eq([answer.accepted, answer.failed_index, answer.reason], [false, 1, PartyRules.NO_PARTY])
	assert_eq(rig.party.stat_value(c, T), T_BASE)
	assert_eq(rig.heard, [])


func test_dropping_and_building_the_party_never_touch_a_creature_bearer() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(3)
	rig.party.add_creature_bearer(c, _bases())
	_add_flat(rig, c)

	rig.party.drop_party()
	var after_drop: float = rig.party.stat_value(c, T)
	rig.build_live()

	assert_eq(after_drop, T_BASE + T_BONUS)
	assert_eq(rig.party.stat_value(c, T), T_BASE + T_BONUS)
	assert_eq(rig.party.modifier_count(c), 1)


# ---- refusals at add, and bases not given ------------------------------------------------------

func test_add_with_a_hero_id_or_the_party_id_is_false_with_one_fault_each() -> void:
	var rig: PartyRig = _live()

	var hero: bool = rig.party.add_creature_bearer(BearerId.hero(1), _bases())
	var party: bool = rig.party.add_creature_bearer(BearerId.party(), _bases())

	assert_false(hero)
	assert_false(party)
	assert_eq(rig.faults().size(), 2, str(rig.faults()))
	assert_eq(rig.party.stat_value(BearerId.hero(1), &"brawn"), 18.0, "Corm (a hewer, Brawn 18) untouched")


func test_add_with_an_id_in_use_is_false_with_one_fault_and_the_first_is_kept() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())

	var again: bool = rig.party.add_creature_bearer(BearerId.for_creature(5), _bases(9.0))

	assert_false(again)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_eq(rig.party.stat_value(c, T), T_BASE, "the first bearer's base kept")


func test_add_with_a_base_the_creature_catalogue_lacks_is_false_with_one_fault_and_nothing_made() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	var hero_stat: Dictionary[StringName, float] = {T: T_BASE, &"brawn": 3.0}
	var unknown: Dictionary[StringName, float] = {&"zzz": 1.0}

	var with_hero_stat: bool = rig.party.add_creature_bearer(c, hero_stat)
	var with_unknown: bool = rig.party.add_creature_bearer(c, unknown)

	assert_false(with_hero_stat)
	assert_false(with_unknown)
	assert_eq(rig.faults().size(), 2, str(rig.faults()))
	rig.forget()
	assert_true(rig.party.add_creature_bearer(c, _bases()), "nothing was made: the number is free")
	assert_eq(rig.faults(), [] as Array[String])


func test_add_with_a_base_that_is_not_a_number_is_false_with_one_fault() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)

	var made: bool = rig.party.add_creature_bearer(c, _bases(NAN))

	assert_false(made)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))


func test_a_null_id_is_false_with_one_fault_for_add_and_remove() -> void:
	var rig: PartyRig = _live()

	var added: bool = rig.party.add_creature_bearer(null, _bases())
	var removed: bool = rig.party.remove_creature_bearer(null)

	assert_false(added)
	assert_false(removed)
	assert_eq(rig.faults().size(), 2, str(rig.faults()))


func test_a_creature_stat_with_no_base_given_takes_its_rows_lowest_or_constant_with_one_report() -> void:
	var rig: PartyRig = _live(true)
	var c: BearerId = BearerId.for_creature(5)

	var made: bool = rig.party.add_creature_bearer(c, _bases())

	assert_true(made)
	assert_eq([rig.party.stat_value(c, T), rig.party.stat_value(c, U), rig.party.stat_value(c, K)],
			[T_BASE, U_LOWEST, K_CONSTANT])
	var warnings: Array[String] = _warnings(rig)
	assert_eq(warnings.size(), 1, str(warnings))
	if warnings.size() == 1:
		assert_true(warnings[0].contains(String(U)), warnings[0])
	assert_eq(rig.faults(), [] as Array[String])


func test_a_base_given_for_a_constant_stat_is_not_used_and_is_reported_once() -> void:
	var rig: PartyRig = _live(true)
	var c: BearerId = BearerId.for_creature(5)
	var bases: Dictionary[StringName, float] = {T: T_BASE, U: 9.0, K: 20.0}

	var made: bool = rig.party.add_creature_bearer(c, bases)

	assert_true(made)
	assert_eq([rig.party.stat_value(c, U), rig.party.stat_value(c, K)], [9.0, K_CONSTANT])
	var warnings: Array[String] = _warnings(rig)
	assert_eq(warnings.size(), 1, str(warnings))
	if warnings.size() == 1:
		assert_true(warnings[0].contains(String(K)), warnings[0])


# ---- rule 13 per creature bearer; the many-creatures set-up ------------------------------------

func test_a_creature_at_128_modifiers_refuses_the_next_on_its_own_and_a_hero_is_unaffected() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())
	var changes: Array[ModifierChange] = []
	for i: int in MAX_MODIFIERS:
		changes.append(_change(ModifierChange.Op.ADD, c, T, 1.0, StringName("item_%d" % i)))
	assert_true(rig.party.apply(changes, ChangeAnswer.new()), "128 held")

	var refused: ChangeAnswer = _add_flat(rig, c, 1.0, &"one_more")
	var hero: ChangeAnswer = _add_flat(rig, BearerId.hero(0), 1.0, &"ring", &"brawn")

	assert_false(refused.accepted)
	assert_eq(refused.reason, PartyRules.BEARER_FULL)
	assert_eq(rig.faults().size(), 1, "bearer_full is reported (a leak)")
	assert_true(hero.accepted, "a hero is unaffected")
	assert_eq(rig.party.modifier_count(c), MAX_MODIFIERS)


func test_32_creature_bearers_with_8_modifiers_each_hold() -> void:
	var rig: PartyRig = _live()
	var changes: Array[ModifierChange] = []
	for n: int in MANY_CREATURES:
		var c: BearerId = BearerId.for_creature(n + 1)
		assert_true(rig.party.add_creature_bearer(c, _bases()))
		for i: int in EACH_HOLDS:
			changes.append(_change(ModifierChange.Op.ADD, c, T, 1.0, StringName("item_%d" % i)))

	var accepted: bool = rig.party.apply(changes, ChangeAnswer.new())

	assert_true(accepted)
	assert_eq(rig.party.stat_value(BearerId.for_creature(MANY_CREATURES), T), T_BASE + EACH_HOLDS)
	assert_eq(rig.heard.size(), MANY_CREATURES, "one stat_changed per creature")
	assert_eq(rig.faults(), [] as Array[String])


# ---- re-entry (ADR-0006 Decision 6) ------------------------------------------------------------

func test_add_and_remove_from_inside_a_burst_are_refused_with_one_fault_each() -> void:
	var rig: PartyRig = _live()
	var c: BearerId = BearerId.for_creature(5)
	rig.party.add_creature_bearer(c, _bases())
	var tried: Array[bool] = []
	var listener: Callable = func(_bearer: BearerId, _stat: StringName, _old: float, _new: float) -> void:
		tried.append(rig.party.add_creature_bearer(BearerId.for_creature(6), _bases()))
		tried.append(rig.party.remove_creature_bearer(c))
	rig.party.stat_changed.connect(listener)

	_add_flat(rig, c)
	rig.party.stat_changed.disconnect(listener)

	assert_eq(tried, [false, false] as Array[bool])
	assert_eq(rig.faults().size(), 2, str(rig.faults()))
	assert_eq(rig.party.stat_value(c, T), T_BASE + T_BONUS, "creature 5 still there")

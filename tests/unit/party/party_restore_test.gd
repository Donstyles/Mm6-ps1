## Heroes and party story 016: `restore_hero` and `restore_party` (GDD rule 21; Edge Cases
## "restore hero" on a full Standing hero; States and Transitions; AC-24; ADR-0018 Decision 3 and
## Key Interfaces). A restore fills one hero's health and mana to their limits, which raises a Down
## hero; it is one burst per hero, in slot order, in rule 19's order (health, mana, band, raised;
## the story's ruling); nothing is announced for a pool already full; no modifier is taken away.
## Refused with one fault in No party, while Building, for a slot outside 0 to 3 (a creature's
## slot is -1) and while announcing. A raise puts the party-down mark Up, as `change_health` does.
extends "res://tests/support/test_case.gd"

const REST: StringName = &"rest"
const BLOW: StringName = &"blow"
const SPELL: StringName = &"spell"
const SYSTEM: StringName = &"test_gear"
const LABEL: StringName = &"party.test.ring"
const WHOLE: int = PartyStats.Band.WHOLE
const HURT: int = PartyStats.Band.HURT
const DOWN: int = PartyStats.Band.DOWN
# Rule 22's first party at its starting spreads (story 005; AC-25).
const ALDITH_HEALTH: int = 108
const CORM_HEALTH: int = 92
const WENNA_HEALTH: int = 63
const TOBIN_HEALTH: int = 36
const TOBIN_MANA: int = 66
# Three modifiers on each hero, on stats no limit reads (formulas 3 and 4 read Grit and the
# casting attribute, Wits for Tobin).
const MODIFIED: Array[StringName] = [&"brawn", &"aim", &"quickness"]


# ---- fixtures ---------------------------------------------------------------------------------

func _live_rig() -> PartyRig:
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	rig.forget()
	return rig


func _health(rig: PartyRig, slot: int, amount: int, reason: StringName = BLOW) -> PoolAnswer:
	var answer: PoolAnswer = PoolAnswer.new()
	rig.party.party_pools().change_health(slot, amount, reason, answer)
	return answer


func _mana(rig: PartyRig, slot: int, amount: int, reason: StringName = SPELL) -> PoolAnswer:
	var answer: PoolAnswer = PoolAnswer.new()
	rig.party.party_pools().change_mana(slot, amount, reason, answer)
	return answer


func _add_flat(rig: PartyRig, slot: int, stat_name: StringName, value: float, item: StringName) -> bool:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = BearerId.hero(slot)
	change.stat_name = stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = value
	change.source_system = SYSTEM
	change.source_item = item
	change.label = LABEL
	var changes: Array[ModifierChange] = [change]
	return rig.party.apply(changes, ChangeAnswer.new())


func _pools_of(rig: PartyRig) -> Array:
	var pools: Array = []
	for slot: int in BearerId.HERO_SLOTS:
		pools.append([rig.party.health_of(slot), rig.party.mana_of(slot)])
	return pools


func _counts_of(rig: PartyRig) -> Array[int]:
	var counts: Array[int] = []
	for slot: int in BearerId.HERO_SLOTS:
		counts.append(rig.party.modifier_count(BearerId.hero(slot)))
	return counts


# AC-24's party: slot 1 Down, slot 2 at 46 of 92 (Hurt), slot 3 full, slot 4 full health with 10
# of 66 mana, three modifiers on each hero.
func _ac24_rig() -> PartyRig:
	var rig: PartyRig = _live_rig()
	for slot: int in BearerId.HERO_SLOTS:
		for stat_name: StringName in MODIFIED:
			assert_true(_add_flat(rig, slot, stat_name, 1.0, StringName("ring_%s" % stat_name)), "modifier")
	_health(rig, PartyRig.ALDITH, -ALDITH_HEALTH)
	_health(rig, PartyRig.CORM, -46)
	_mana(rig, PartyRig.TOBIN, -56)
	rig.forget()
	return rig


# ---- AC-24: restore party ----------------------------------------------------------------------

func test_restore_party_fills_every_pool_and_announces_only_what_changed_in_slot_order() -> void:
	# Arrange
	var rig: PartyRig = _ac24_rig()
	assert_eq(rig.party.band_of(PartyRig.CORM), HURT, "46 of 92 is Hurt")
	# Act
	rig.party.restore_party(REST)
	# Assert
	assert_eq(_pools_of(rig), [[ALDITH_HEALTH, 0], [CORM_HEALTH, 0], [WENNA_HEALTH, 0],
			[TOBIN_HEALTH, TOBIN_MANA]], "every pool at its limit")
	assert_eq(rig.heard, [
		[&"health_changed", PartyRig.ALDITH, 0, ALDITH_HEALTH, ALDITH_HEALTH, REST],
		[&"band_changed", PartyRig.ALDITH, DOWN, WHOLE],
		[&"hero_raised", PartyRig.ALDITH, REST],
		[&"health_changed", PartyRig.CORM, 46, CORM_HEALTH, 46, REST],
		[&"band_changed", PartyRig.CORM, HURT, WHOLE],
		[&"mana_changed", PartyRig.TOBIN, 10, TOBIN_MANA, 56, REST],
	], "AC-24's announcements, nothing for slot 3")
	assert_eq(_counts_of(rig), [3, 3, 3, 3] as Array[int], "every modifier remains")
	assert_false(rig.party.is_down(PartyRig.ALDITH), "Aldith raised")
	assert_eq(rig.faults(), [] as Array[String])


func test_restore_hero_with_both_pools_short_announces_health_mana_band_then_raised() -> void:
	# Arrange: Tobin Down with 10 of 66 mana.
	var rig: PartyRig = _live_rig()
	_mana(rig, PartyRig.TOBIN, -56)
	_health(rig, PartyRig.TOBIN, -TOBIN_HEALTH)
	rig.forget()
	# Act
	rig.party.restore_hero(PartyRig.TOBIN, REST)
	# Assert
	assert_eq([rig.party.health_of(PartyRig.TOBIN), rig.party.mana_of(PartyRig.TOBIN)], [TOBIN_HEALTH, TOBIN_MANA])
	assert_eq(rig.heard, [
		[&"health_changed", PartyRig.TOBIN, 0, TOBIN_HEALTH, TOBIN_HEALTH, REST],
		[&"mana_changed", PartyRig.TOBIN, 10, TOBIN_MANA, 56, REST],
		[&"band_changed", PartyRig.TOBIN, DOWN, WHOLE],
		[&"hero_raised", PartyRig.TOBIN, REST],
	], "rule 19's order, health before mana")
	assert_eq(rig.faults(), [] as Array[String])


func test_restore_hero_touches_only_its_own_slot() -> void:
	# Arrange
	var rig: PartyRig = _ac24_rig()
	# Act
	rig.party.restore_hero(PartyRig.CORM, REST)
	# Assert
	assert_eq(_pools_of(rig), [[0, 0], [CORM_HEALTH, 0], [WENNA_HEALTH, 0], [TOBIN_HEALTH, 10]])
	assert_eq(rig.heard, [
		[&"health_changed", PartyRig.CORM, 46, CORM_HEALTH, 46, REST],
		[&"band_changed", PartyRig.CORM, HURT, WHOLE],
	])


func test_a_mana_limit_of_0_announces_no_mana_change() -> void:
	# Arrange: Aldith (a Warden, mana limit 0) at 100 of 108.
	var rig: PartyRig = _live_rig()
	_health(rig, PartyRig.ALDITH, -8)
	rig.forget()
	# Act
	rig.party.restore_hero(PartyRig.ALDITH, REST)
	# Assert
	assert_eq(rig.heard, [[&"health_changed", PartyRig.ALDITH, 100, ALDITH_HEALTH, 8, REST]], "health alone")
	assert_eq(rig.party.mana_of(PartyRig.ALDITH), 0)


# ---- Edge Cases: a full Standing hero ----------------------------------------------------------

func test_restore_hero_on_a_full_standing_hero_changes_and_announces_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var before: Array = _pools_of(rig)
	# Act
	rig.party.restore_hero(PartyRig.WENNA, REST)
	rig.party.restore_party(REST)
	# Assert
	assert_eq(_pools_of(rig), before, "nothing changed")
	assert_eq(rig.heard, [], "nothing announced")
	assert_eq(rig.faults(), [] as Array[String], "not a fault")


# ---- refusals ----------------------------------------------------------------------------------

func test_in_no_party_both_are_refused_with_one_fault_each() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	rig.party.restore_hero(PartyRig.ALDITH, REST)
	rig.party.restore_party(REST)
	# Assert
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 2, str(faults))
	for fault: String in faults:
		assert_true(fault.contains(String(PartyRules.NO_PARTY)), fault)
	assert_eq(rig.heard, [], "nothing announced")


func test_while_building_both_are_refused_with_one_fault_each() -> void:
	# Arrange: step 1 run, so the party is Building.
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	task.run_slice(rig.clocks)
	assert_eq(rig.party.party_state(), PartyStats.PartyState.BUILDING)
	# Act
	rig.party.restore_hero(PartyRig.ALDITH, REST)
	rig.party.restore_party(REST)
	# Assert
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 2, str(faults))
	for fault: String in faults:
		assert_true(fault.contains(String(HeroesAndParty.BUILDING)), fault)
	assert_eq(rig.heard, [], "nothing announced")
	task.abandon()


func test_slot_4_and_a_creature_slot_are_refused_with_one_fault_each() -> void:
	# Arrange: Corm short, so a stray restore would show.
	var rig: PartyRig = _live_rig()
	_health(rig, PartyRig.CORM, -10)
	rig.forget()
	# Act
	rig.party.restore_hero(4, REST)
	rig.party.restore_hero(BearerId.for_creature(5).slot, REST)
	# Assert
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 2, str(faults))
	for fault: String in faults:
		assert_true(fault.contains(String(PartyRules.BAD_SLOT)), fault)
	assert_eq(rig.party.health_of(PartyRig.CORM), CORM_HEALTH - 10, "nothing restored")
	assert_eq(rig.heard, [], "nothing announced")


func test_a_restore_from_inside_a_burst_is_refused_with_one_fault() -> void:
	# Arrange: a listener of health_changed that restores at once (it should defer).
	var rig: PartyRig = _live_rig()
	var listener: Callable = func(_slot: int, _old: int, _new: int, _applied: int, _reason: StringName) -> void:
		rig.party.restore_hero(PartyRig.CORM, REST)
		rig.party.restore_party(REST)
	rig.party.health_changed.connect(listener)
	# Act
	_health(rig, PartyRig.CORM, -10)
	rig.party.health_changed.disconnect(listener)
	# Assert
	assert_eq(rig.party.health_of(PartyRig.CORM), CORM_HEALTH - 10, "the harm stands")
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 2, str(faults))
	for fault: String in faults:
		assert_true(fault.contains("announcing"), fault)
	assert_eq(rig.heard_names(), [&"health_changed"] as Array[StringName], "only the harm's burst")


# ---- the party-down mark -----------------------------------------------------------------------

func test_restore_party_after_party_down_puts_the_mark_up_and_no_party_down_follows() -> void:
	# Arrange: all four Down, counted at F5.
	var rig: PartyRig = _live_rig()
	for slot: int in BearerId.HERO_SLOTS:
		_health(rig, slot, -999)
	rig.party.end_frame(rig.clocks)
	assert_true(rig.party.is_party_down(), "the mark is Down")
	rig.forget()
	# Act
	rig.party.restore_party(REST)
	var mark_after_restore: bool = rig.party.is_party_down()
	rig.party.end_frame(rig.clocks)
	# Assert
	assert_false(mark_after_restore, "the mark is Up")
	assert_eq(rig.heard_names().count(&"hero_raised"), 4, "four raised")
	assert_false(rig.heard_names().has(&"party_down"), "no party_down at F5")
	assert_false(rig.party.is_party_down())


func test_a_restored_hero_falling_again_gives_party_down_once_more() -> void:
	# Arrange: the party down, Tobin alone restored.
	var rig: PartyRig = _live_rig()
	for slot: int in BearerId.HERO_SLOTS:
		_health(rig, slot, -999)
	rig.party.end_frame(rig.clocks)
	rig.party.restore_hero(PartyRig.TOBIN, REST)
	rig.party.end_frame(rig.clocks)
	rig.forget()
	# Act
	_health(rig, PartyRig.TOBIN, -999)
	rig.party.end_frame(rig.clocks)
	# Assert
	assert_eq(rig.heard_names().count(&"party_down"), 1, "party_down once more")

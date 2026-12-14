## Heroes and party story 012: Standing and Down read from health, the four health bands, and one
## change's announcements in rule 19's order (GDD rules 9, 11, 19; Formula 5; States and
## Transitions, one hero; Edge Cases "Health, mana and falling"; ADR-0018 Decision 3; ADR-0006
## Decisions 6 and 11). A health change is one burst: `health_changed`, then `band_changed` if the
## band moved, then `hero_down` or `hero_raised`; a command made from inside the burst is refused
## with one fault and the burst completes. AC-11, AC-13 (announcement half).
extends "res://tests/support/test_case.gd"

const BLOW: StringName = &"blow"
const HEAL: StringName = &"item"
const SPELL: StringName = &"spell"
const SYSTEM: StringName = &"test_gear"
const LABEL: StringName = &"party.test.ring"
const WHOLE: int = PartyStats.Band.WHOLE
const HURT: int = PartyStats.Band.HURT
const GRAVE: int = PartyStats.Band.GRAVE
const DOWN: int = PartyStats.Band.DOWN
# Rule 22's first party at its starting spreads (story 005).
const ALDITH_HEALTH: int = 108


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


# Sets the hero's health to `health` by one change, then forgets what that said.
func _health_to(rig: PartyRig, slot: int, health: int) -> void:
	var now: int = rig.party.health_of(slot)
	if now != health:
		_health(rig, slot, health - now)
	rig.forget()


func _mana_to(rig: PartyRig, slot: int, mana: int) -> void:
	var now: int = rig.party.mana_of(slot)
	if now != mana:
		_mana(rig, slot, mana - now)
	rig.forget()


# Adds a flat modifier from `item` (a list of one change); true when accepted.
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


# ---- AC-11: falling, staying Down, raised ------------------------------------------------------

# Tobin at health 30, mana 12, holding two modifiers.
func _tobin_rig() -> PartyRig:
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.TOBIN, 30)
	_mana_to(rig, PartyRig.TOBIN, 12)
	assert_true(_add_flat(rig, PartyRig.TOBIN, &"brawn", 1.0, &"ring_1"), "first modifier")
	assert_true(_add_flat(rig, PartyRig.TOBIN, &"aim", 2.0, &"ring_2"), "second modifier")
	rig.forget()
	return rig


func test_a_harm_beyond_the_health_goes_down_announcing_health_band_then_hero_down() -> void:
	# Arrange
	var rig: PartyRig = _tobin_rig()
	var band_before: int = rig.party.band_of(PartyRig.TOBIN)
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.TOBIN, -45)
	# Assert
	assert_eq([answer.applied, answer.went_down, answer.refused], [-30, true, &""], "the answer")
	assert_eq(rig.party.health_of(PartyRig.TOBIN), 0)
	assert_true(rig.party.is_down(PartyRig.TOBIN), "Down")
	assert_eq(rig.heard, [
		[&"health_changed", PartyRig.TOBIN, 30, 0, -30, BLOW],
		[&"band_changed", PartyRig.TOBIN, band_before, DOWN],
		[&"hero_down", PartyRig.TOBIN, BLOW],
	], "rule 19's order")
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 12, "mana kept")
	assert_eq(rig.party.modifier_count(BearerId.hero(PartyRig.TOBIN)), 2, "both modifiers kept")
	assert_eq(rig.faults(), [] as Array[String])


func test_a_down_hero_harmed_applies_0_and_mana_still_changes_alone() -> void:
	# Arrange
	var rig: PartyRig = _tobin_rig()
	_health(rig, PartyRig.TOBIN, -45)
	rig.forget()
	# Act
	var harm: PoolAnswer = _health(rig, PartyRig.TOBIN, -10)
	var heard_after_harm: Array = rig.heard.duplicate()
	var mana: PoolAnswer = _mana(rig, PartyRig.TOBIN, -2)
	# Assert
	assert_eq([harm.applied, harm.went_down, harm.refused], [0, false, &""], "harm on a Down hero")
	assert_eq(heard_after_harm, [], "nothing announced for the harm")
	assert_eq(mana.applied, -2)
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 10)
	assert_eq(rig.heard, [[&"mana_changed", PartyRig.TOBIN, 12, 10, -2, SPELL]], "only mana_changed")
	assert_true(rig.party.is_down(PartyRig.TOBIN), "still Down")


func test_a_heal_of_1_raises_a_down_hero_with_hero_raised_last() -> void:
	# Arrange
	var rig: PartyRig = _tobin_rig()
	_health(rig, PartyRig.TOBIN, -45)
	rig.forget()
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.TOBIN, 1, HEAL)
	# Assert
	assert_eq([answer.applied, answer.went_down], [1, false], "the answer")
	assert_eq(rig.party.health_of(PartyRig.TOBIN), 1)
	assert_false(rig.party.is_down(PartyRig.TOBIN), "Standing")
	assert_eq(rig.heard, [
		[&"health_changed", PartyRig.TOBIN, 0, 1, 1, HEAL],
		[&"band_changed", PartyRig.TOBIN, DOWN, GRAVE],
		[&"hero_raised", PartyRig.TOBIN, HEAL],
	], "rule 19's order, hero_raised last")


func test_a_heal_of_exactly_the_limit_on_a_down_hero_announces_down_to_whole() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.ALDITH, 0)
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.ALDITH, ALDITH_HEALTH, HEAL)
	# Assert
	assert_eq(answer.applied, ALDITH_HEALTH)
	assert_eq(rig.heard, [
		[&"health_changed", PartyRig.ALDITH, 0, ALDITH_HEALTH, ALDITH_HEALTH, HEAL],
		[&"band_changed", PartyRig.ALDITH, DOWN, WHOLE],
		[&"hero_raised", PartyRig.ALDITH, HEAL],
	])


func test_a_standing_hero_harmed_but_left_above_0_announces_no_down() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.ALDITH, -107)
	# Assert
	assert_false(answer.went_down, "1 health is Standing")
	assert_eq(rig.heard_names(), [&"health_changed", &"band_changed"] as Array[StringName])


# ---- AC-13: the bands, and band_changed only when the band moves --------------------------------

func test_health_108_55_54_28_27_0_reads_whole_whole_hurt_hurt_grave_down() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var steps: Array[int] = [55, 54, 28, 27, 0]
	var bands: Array[int] = [rig.party.band_of(PartyRig.ALDITH)]
	var changed_at: Array[int] = []
	# Act
	for health: int in steps:
		rig.forget()
		_health(rig, PartyRig.ALDITH, health - rig.party.health_of(PartyRig.ALDITH))
		bands.append(rig.party.band_of(PartyRig.ALDITH))
		if rig.heard_names().has(&"band_changed"):
			changed_at.append(health)
	# Assert
	assert_eq(bands, [WHOLE, WHOLE, HURT, HURT, GRAVE, DOWN] as Array[int], "band_of")
	assert_eq(changed_at, [54, 27, 0] as Array[int], "band_changed only where the band moved")


func test_each_band_change_carries_the_old_and_new_band() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	for health: int in [54, 27, 0]:
		_health(rig, PartyRig.ALDITH, health - rig.party.health_of(PartyRig.ALDITH))
	# Assert
	var told: Array = rig.heard.filter(func(entry: Array) -> bool: return entry[0] == &"band_changed")
	assert_eq(told, [
		[&"band_changed", PartyRig.ALDITH, WHOLE, HURT],
		[&"band_changed", PartyRig.ALDITH, HURT, GRAVE],
		[&"band_changed", PartyRig.ALDITH, GRAVE, DOWN],
	])


func test_a_limit_of_3_or_2_never_reports_grave() -> void:
	# Arrange: Aldith's limit cut to 3, then to 2, by flat modifiers on max_health.
	var rig: PartyRig = _live_rig()
	var seen: Array[int] = []
	for limit: int in [3, 2]:
		assert_true(_add_flat(rig, PartyRig.ALDITH, &"max_health", float(limit - ALDITH_HEALTH), &"cut"),
				"limit %d" % limit)
		assert_eq(int(rig.party.stat_value(BearerId.hero(PartyRig.ALDITH), &"max_health")), limit)
		_health_to(rig, PartyRig.ALDITH, limit)
		# Act
		for health: int in range(limit, 0, -1):
			_health_to(rig, PartyRig.ALDITH, health)
			seen.append(rig.party.band_of(PartyRig.ALDITH))
		_health_to(rig, PartyRig.ALDITH, 0)
		seen.append(rig.party.band_of(PartyRig.ALDITH))
		_health_to(rig, PartyRig.ALDITH, limit)
	# Assert: 3, 2, 1, 0 of 3 then 2, 1, 0 of 2 (formula 5's boundaries).
	assert_eq(seen, [WHOLE, WHOLE, HURT, DOWN, WHOLE, HURT, DOWN] as Array[int])
	assert_false(seen.has(GRAVE), "no Grave band")


func test_band_of_reads_the_current_limit() -> void:
	# Arrange: 54 of 108 is Hurt.
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.ALDITH, 54)
	var before: int = rig.party.band_of(PartyRig.ALDITH)
	# Act: the limit falls to 100 (story 008 cuts pools; 54 is under 100 either way).
	assert_true(_add_flat(rig, PartyRig.ALDITH, &"max_health", -8.0, &"cut"), "limit 100")
	# Assert
	assert_eq(before, HURT)
	assert_eq(rig.party.band_of(PartyRig.ALDITH), WHOLE, "5,400 is above 100 x 50")


# ---- re-entry (ADR-0006 Decision 6) ------------------------------------------------------------

func test_change_health_from_a_hero_down_handler_is_refused_with_one_fault_and_the_burst_completes() -> void:
	# Arrange: a test listener that breaks ADR-0006 D5 by calling a command at once.
	var rig: PartyRig = _live_rig()
	var answers: Array[PoolAnswer] = []
	var listener: Callable = func(slot: int, _reason: StringName) -> void:
		answers.append(_health(rig, slot, 5, HEAL))
	rig.party.hero_down.connect(listener)
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.WENNA, -100)
	rig.party.hero_down.disconnect(listener)
	# Assert
	assert_true(answer.went_down, "the change itself went through")
	assert_eq(answers.size(), 1)
	if answers.size() == 1:
		assert_eq([answers[0].applied, answers[0].refused], [0, &"announcing"], "the re-entry refused")
	assert_eq(rig.party.health_of(PartyRig.WENNA), 0, "still Down")
	assert_eq(rig.heard_names(), [&"health_changed", &"band_changed", &"hero_down"] as Array[StringName])
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 1, str(faults))
	if faults.size() == 1:
		assert_true(faults[0].contains("Heroes and party"), faults[0])
		assert_true(faults[0].contains("change_health"), faults[0])
	assert_false(rig.party.is_announcing(), "the burst ended")


func test_commands_from_a_health_changed_handler_are_refused_and_the_rest_of_the_burst_follows() -> void:
	# Arrange: inside the first emit of the burst, every pool command is tried.
	var rig: PartyRig = _live_rig()
	var tried: Array = []
	var listener: Callable = func(slot: int, _old: int, _new: int, _applied: int, _reason: StringName) -> void:
		tried.append(rig.party.is_announcing())
		tried.append(_mana(rig, PartyRig.TOBIN, -1).refused)
		tried.append(rig.party.party_pools().spend_mana(PartyRig.TOBIN, 1, SPELL))
		tried.append(_health(rig, slot, 1, HEAL).refused)
	rig.party.health_changed.connect(listener)
	# Act
	_health(rig, PartyRig.CORM, -92)
	rig.party.health_changed.disconnect(listener)
	# Assert
	assert_eq(tried, [true, &"announcing", false, &"announcing"])
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 66, "nothing taken")
	assert_eq(rig.party.health_of(PartyRig.CORM), 0)
	assert_eq(rig.heard_names(), [&"health_changed", &"band_changed", &"hero_down"] as Array[StringName])
	assert_eq(rig.faults().size(), 3, str(rig.faults()))

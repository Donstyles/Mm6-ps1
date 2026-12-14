## Heroes and party story 011: the pools (GDD rules 7 and 8; Formula 6; Edge Cases "Health, mana and
## falling"; ADR-0018 Decision 3 item 2, Key Interfaces `PartyPools`, `PoolAnswer`, Guideline 4).
## `change_health` and `change_mana` apply formula 6 and answer the amount really applied;
## `spend_mana` takes all or nothing; a 0 amount and a negative cost are refused. AC-09, AC-10,
## AC-30. Every call goes through `party_pools()`, the `PartyPools` adapter (Guideline 9: callers
## run through the base). Bands, Down and raised announcements are story 012's suite.
extends "res://tests/support/test_case.gd"

const REASON: StringName = &"blow"
const HEAL: StringName = &"item"
const SPELL: StringName = &"spell"
# Rule 22's first party at its starting spreads (story 005): health limits and mana limits.
const ALDITH_HEALTH: int = 108
const TOBIN_HEALTH: int = 36
const TOBIN_MANA: int = 66
# Far beyond any pool (QA edge cases): formula 6 holds the result between 0 and the limit.
const HUGE: int = 999999


# ---- fixtures ---------------------------------------------------------------------------------

func _live_rig() -> PartyRig:
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	rig.forget()
	return rig


func _pools(rig: PartyRig) -> PartyPools:
	return rig.party.party_pools()


func _health(rig: PartyRig, slot: int, amount: int, reason: StringName = REASON) -> PoolAnswer:
	var answer: PoolAnswer = PoolAnswer.new()
	_pools(rig).change_health(slot, amount, reason, answer)
	return answer


func _mana(rig: PartyRig, slot: int, amount: int, reason: StringName = SPELL) -> PoolAnswer:
	var answer: PoolAnswer = PoolAnswer.new()
	_pools(rig).change_mana(slot, amount, reason, answer)
	return answer


# Sets the hero's health to `health` from full by one change, then forgets what that said.
func _health_to(rig: PartyRig, slot: int, health: int) -> void:
	var now: int = rig.party.health_of(slot)
	if now != health:
		_health(rig, slot, health - now)
	rig.forget()


# Sets the hero's mana to `mana` by one change, then forgets what that said.
func _mana_to(rig: PartyRig, slot: int, mana: int) -> void:
	var now: int = rig.party.mana_of(slot)
	if now != mana:
		_mana(rig, slot, mana - now)
	rig.forget()


func _assert_answer(answer: PoolAnswer, applied: int, went_down: bool, refused: StringName, what: String) -> void:
	assert_eq(answer.applied, applied, "%s: applied" % what)
	assert_eq(answer.went_down, went_down, "%s: went_down" % what)
	assert_eq(answer.refused, refused, "%s: refused" % what)


# ---- AC-09: change health, formula 6 ----------------------------------------------------------

func test_health_30_of_108_healed_by_100_applies_78_and_announces_health_changed_once() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.ALDITH, 30)
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.ALDITH, 100, HEAL)
	# Assert
	_assert_answer(answer, 78, false, &"", "healed by 100")
	assert_eq(rig.party.health_of(PartyRig.ALDITH), ALDITH_HEALTH)
	var told: Array = rig.heard.filter(func(entry: Array) -> bool: return entry[0] == &"health_changed")
	assert_eq(told, [[&"health_changed", PartyRig.ALDITH, 30, 108, 78, HEAL]], "health_changed once")
	assert_eq(rig.faults(), [] as Array[String])


func test_a_heal_on_full_health_applies_0_and_announces_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.ALDITH, 5, HEAL)
	# Assert
	_assert_answer(answer, 0, false, &"", "healed by 5 at full")
	assert_eq(rig.party.health_of(PartyRig.ALDITH), ALDITH_HEALTH)
	assert_eq(rig.heard, [], "nothing announced")


func test_an_amount_of_0_is_refused_zero_amount_and_nothing_changes() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.ALDITH, 30)
	# Act
	var health_answer: PoolAnswer = _health(rig, PartyRig.ALDITH, 0)
	var mana_answer: PoolAnswer = _mana(rig, PartyRig.TOBIN, 0)
	# Assert
	_assert_answer(health_answer, 0, false, &"zero_amount", "change_health by 0")
	_assert_answer(mana_answer, 0, false, &"zero_amount", "change_mana by 0")
	assert_eq(rig.party.health_of(PartyRig.ALDITH), 30)
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), TOBIN_MANA)
	assert_eq(rig.heard, [], "nothing announced")


func test_minus_999999_on_full_health_applies_exactly_minus_the_health() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.WENNA, -HUGE)
	# Assert
	_assert_answer(answer, -63, true, &"", "harm of 999,999")
	assert_eq(rig.party.health_of(PartyRig.WENNA), 0)


func test_plus_999999_applies_exactly_the_limit_minus_the_health() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.CORM, 1)
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.CORM, HUGE, HEAL)
	# Assert
	_assert_answer(answer, 91, false, &"", "heal of 999,999")
	assert_eq(rig.party.health_of(PartyRig.CORM), 92)


func test_a_harm_announces_health_changed_with_old_new_applied_and_reason() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var answer: PoolAnswer = _health(rig, PartyRig.CORM, -14)
	# Assert
	_assert_answer(answer, -14, false, &"", "harm of 14")
	assert_eq(rig.party.health_of(PartyRig.CORM), 78)
	assert_eq(rig.heard, [[&"health_changed", PartyRig.CORM, 92, 78, -14, REASON]])


# ---- AC-10: spend mana, all or nothing ----------------------------------------------------------

func test_spending_more_than_the_mana_is_refused_and_nothing_is_taken() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_mana_to(rig, PartyRig.TOBIN, 20)
	# Act
	var taken: bool = _pools(rig).spend_mana(PartyRig.TOBIN, 21, SPELL)
	# Assert
	assert_false(taken, "21 of 20 refused")
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 20)
	assert_eq(rig.heard, [], "nothing announced")


func test_spending_exactly_the_mana_takes_it_all_and_announces_mana_changed() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_mana_to(rig, PartyRig.TOBIN, 20)
	# Act
	var taken: bool = _pools(rig).spend_mana(PartyRig.TOBIN, 20, SPELL)
	# Assert
	assert_true(taken, "20 of 20 taken")
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 0)
	assert_eq(rig.heard, [[&"mana_changed", PartyRig.TOBIN, 20, 0, -20, SPELL]])


func test_spending_0_on_a_standing_hero_answers_true_and_announces_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_mana_to(rig, PartyRig.TOBIN, 20)
	# Act
	var taken: bool = _pools(rig).spend_mana(PartyRig.TOBIN, 0, SPELL)
	# Assert
	assert_true(taken, "0 is always taken from a Standing hero")
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 20)
	assert_eq(rig.heard, [], "nothing announced")


func test_a_negative_cost_is_refused_and_never_adds_mana() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_mana_to(rig, PartyRig.TOBIN, 20)
	# Act
	var taken: bool = _pools(rig).spend_mana(PartyRig.TOBIN, -1, SPELL)
	# Assert
	assert_false(taken, "-1 refused")
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 20)
	assert_eq(rig.heard, [], "nothing announced")


func test_spending_the_whole_pool_on_a_hero_with_1_health_is_accepted() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_health_to(rig, PartyRig.TOBIN, 1)
	# Act
	var taken: bool = _pools(rig).spend_mana(PartyRig.TOBIN, TOBIN_MANA, SPELL)
	# Assert
	assert_true(taken, "66 of 66 at 1 health")
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 0)
	assert_eq(rig.party.health_of(PartyRig.TOBIN), 1)


# ---- AC-10, AC-30: a Down hero's mana -------------------------------------------------------------

func test_a_down_hero_cannot_spend_mana() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_mana_to(rig, PartyRig.TOBIN, 20)
	_health_to(rig, PartyRig.TOBIN, 0)
	# Act
	var taken: bool = _pools(rig).spend_mana(PartyRig.TOBIN, 1, SPELL)
	var nothing: bool = _pools(rig).spend_mana(PartyRig.TOBIN, 0, SPELL)
	# Assert
	assert_false(taken, "1 refused while Down")
	assert_false(nothing, "even 0 is refused while Down (rule 9)")
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 20)
	assert_eq(rig.heard, [], "nothing announced")


func test_a_down_scrivener_with_20_of_66_mana_gains_10_and_stays_down() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_mana_to(rig, PartyRig.TOBIN, 20)
	_health_to(rig, PartyRig.TOBIN, 0)
	# Act
	var answer: PoolAnswer = _mana(rig, PartyRig.TOBIN, 10, &"rest")
	# Assert
	_assert_answer(answer, 10, false, &"", "change_mana by 10 while Down")
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 30)
	assert_eq(rig.party.health_of(PartyRig.TOBIN), 0)
	assert_true(rig.party.is_down(PartyRig.TOBIN), "still Down")
	assert_eq(rig.heard, [[&"mana_changed", PartyRig.TOBIN, 20, 30, 10, &"rest"]])


# ---- mana limit 0; the answer reused --------------------------------------------------------------

func test_a_mana_limit_of_0_applies_0_and_announces_nothing() -> void:
	# Arrange: Aldith the Warden does not cast (formula 4: limit 0).
	var rig: PartyRig = _live_rig()
	# Act
	var answer: PoolAnswer = _mana(rig, PartyRig.ALDITH, 5)
	# Assert
	_assert_answer(answer, 0, false, &"", "change_mana by 5 at limit 0")
	assert_eq(rig.party.mana_of(PartyRig.ALDITH), 0)
	assert_eq(rig.heard, [], "nothing announced")


func test_an_answer_filled_by_a_refusal_is_cleared_when_reused_for_an_accepted_change() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var answer: PoolAnswer = PoolAnswer.new()
	_pools(rig).change_health(PartyRig.CORM, 0, REASON, answer)
	assert_eq(answer.refused, &"zero_amount", "first refused")
	# Act
	_pools(rig).change_health(PartyRig.CORM, -2, REASON, answer)
	# Assert
	_assert_answer(answer, -2, false, &"", "the same answer reused")


func test_an_answer_that_went_down_is_cleared_when_reused() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var answer: PoolAnswer = PoolAnswer.new()
	_pools(rig).change_health(PartyRig.WENNA, -HUGE, REASON, answer)
	assert_true(answer.went_down, "first went down")
	# Act
	_pools(rig).change_mana(PartyRig.TOBIN, -1, SPELL, answer)
	# Assert
	_assert_answer(answer, -1, false, &"", "reused for mana")


func test_an_answer_that_went_down_reused_for_harm_on_the_down_hero_or_a_refusal_is_cleared() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var answer: PoolAnswer = PoolAnswer.new()
	_pools(rig).change_health(PartyRig.WENNA, -HUGE, REASON, answer)
	assert_true(answer.went_down, "first went down")
	# Act: harm to a Down hero applies 0 (rule 9), then a refused 0.
	_pools(rig).change_health(PartyRig.WENNA, -10, REASON, answer)
	var after_harm: Array = [answer.applied, answer.went_down, answer.refused]
	answer.applied = 7
	answer.went_down = true
	_pools(rig).change_health(PartyRig.WENNA, 0, REASON, answer)
	# Assert
	assert_eq(after_harm, [0, false, &""], "harm on the Down hero: nothing applied, not went down")
	_assert_answer(answer, 0, false, &"zero_amount", "a refusal clears what the answer held")


# ---- the adapter and the refusals this story makes ----------------------------------------------

func test_party_pools_is_one_adapter_made_once() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var first: PartyPools = rig.party.party_pools()
	var second: PartyPools = rig.party.party_pools()
	# Assert
	assert_true(first != null, "an adapter")
	assert_true(is_same(first, second), "the same adapter both times")


func test_a_slot_outside_0_to_3_is_refused_bad_slot_with_one_fault() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var low: PoolAnswer = _health(rig, -1, -5)
	var high: PoolAnswer = _mana(rig, 4, 5)
	var spent: bool = _pools(rig).spend_mana(4, 1, SPELL)
	# Assert
	_assert_answer(low, 0, false, &"bad_slot", "slot -1")
	_assert_answer(high, 0, false, &"bad_slot", "slot 4")
	assert_false(spent, "spend in slot 4")
	assert_eq(rig.faults().size(), 3, str(rig.faults()))
	assert_eq(rig.heard, [], "nothing announced")


func test_in_no_party_every_pool_call_is_refused_no_party() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	var health_answer: PoolAnswer = _health(rig, PartyRig.ALDITH, -5)
	var mana_answer: PoolAnswer = _mana(rig, PartyRig.TOBIN, 5)
	var spent: bool = _pools(rig).spend_mana(PartyRig.TOBIN, 0, SPELL)
	# Assert
	_assert_answer(health_answer, 0, false, &"no_party", "change_health")
	_assert_answer(mana_answer, 0, false, &"no_party", "change_mana")
	assert_false(spent, "spend_mana")
	assert_eq(rig.heard, [], "nothing announced")


func test_a_pool_call_while_announcing_is_refused_with_one_fault_naming_the_command() -> void:
	# Arrange: a listener of party_ready that changes health at once (it should defer).
	var rig: PartyRig = PartyRig.new()
	var answers: Array[PoolAnswer] = []
	var listener: Callable = func() -> void:
		answers.append(_health(rig, PartyRig.ALDITH, -5))
	rig.party.party_ready.connect(listener)
	# Act
	rig.build_live()
	rig.party.party_ready.disconnect(listener)
	# Assert
	assert_eq(answers.size(), 1)
	if answers.size() == 1:
		_assert_answer(answers[0], 0, false, &"announcing", "inside the burst")
	assert_eq(rig.party.health_of(PartyRig.ALDITH), ALDITH_HEALTH)
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 1, str(faults))
	if faults.size() == 1:
		assert_true(faults[0].contains("change_health"), faults[0])
		assert_true(faults[0].contains("Heroes and party"), faults[0])


func test_the_adapter_does_not_keep_the_module_and_answers_no_party_with_a_fault_once_it_is_gone() -> void:
	# Arrange: hold only the adapter and the log; the rig, and so the module, go.
	var rig: PartyRig = PartyRig.new()
	var sink: RecordingLogSink = rig.sink
	var pools: PartyPools = rig.party.party_pools()
	rig = null
	var answer: PoolAnswer = PoolAnswer.new()
	answer.applied = 7
	# Act
	pools.change_health(PartyRig.ALDITH, -5, REASON, answer)
	var spent: bool = pools.spend_mana(PartyRig.TOBIN, 0, SPELL)
	# Assert
	_assert_answer(answer, 0, false, &"no_party", "change_health after the module is gone")
	assert_false(spent, "spend_mana after the module is gone")
	var faults: int = 0
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.FAULT and String(entry[2]).contains("was freed"):
			faults += 1
	assert_eq(faults, 2, "one fault per call, so the module really was freed")

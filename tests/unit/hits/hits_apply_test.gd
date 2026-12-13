## Hits story 007 (TR-hits-011, TR-hits-001, TR-hits-020): every hit of a strike is worked out
## first, then applied through `HarmReceivers` in the order taken; the answer shows harm worked
## out, harm taken and went down; a blow on `all` lands on the four heroes in slot order; "strike
## resolved" once, then the issuer's one answer (GDD rules 1, 2, 14, 20, 26; AC-30, AC-19;
## ADR-0018 Decisions 2, 4, 5; ADR-0010 Decision 11; ADR-0006 Decision 6).
## Driven by direct strikes (rule 10): no world is asked.
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const CORM: int = HitsRig.CORM
const WENNA: int = HitsRig.WENNA
const TOBIN: int = HitsRig.TOBIN
## The stand-in creature's number.
const WOLF: int = 1
## AC-30's stand-in creature's health.
const WOLF_HEALTH: int = 5
## Enough health that no hero goes down in AC-19.
const HERO_HEALTH: int = 30
## AC-19's harm, 10 to 10.
const HARM_10: int = 10

## Every rig a test made, released after it (listeners that hold a rig would leak otherwise).
var _rigs: Array[HitsRig] = []


func after_each() -> void:
	for rig: HitsRig in _rigs:
		rig.release()
	_rigs.clear()


## A rig kept for `after_each` to release.
func _rig() -> HitsRig:
	var rig: HitsRig = HitsRig.new()
	_rigs.append(rig)
	return rig


func _wolf() -> BearerId:
	return BearerId.for_creature(WOLF)


func _named(ids: Array) -> Array[BearerId]:
	var out: Array[BearerId] = []
	out.assign(ids)
	return out


## AC-19's blow: from a creature, on the party, harm 10 to 10, no quality roll.
func _blow_on_party(issuer: StrikeIssuer, falls_on: Strike.FallsOn) -> Strike:
	var blow: Strike = HitsStrikes.direct(_named([BearerId.party()]), issuer, _wolf())
	blow.side = &"hostile"
	blow.harms_sides.assign([&"party"])
	blow.rolls_quality = false
	blow.falls_on = falls_on
	return blow


## AC-25's first case as AC-30's blow worked out at 19: Corm (might 4) with a maul of 14 to 22
## that uses might, on armour 2, roll 17, no quality roll.
func _maul_on_wolf(rig: HitsRig, issuer: StrikeIssuer) -> Strike:
	rig.stats.set_stat(BearerId.hero(CORM), Hits.STAT_MIGHT, 4)
	rig.stats.set_stat(_wolf(), Hits.STAT_ARMOUR, 2)
	rig.chance.ints.assign([17])
	var blow: Strike = HitsStrikes.direct(_named([_wolf()]), issuer, BearerId.hero(CORM))
	blow.harm_low = 14
	blow.harm_high = 22
	blow.uses_might = true
	blow.rolls_quality = false
	return blow


func _harm_line(call: Array) -> String:
	return "%s %d %s" % [(call[0] as BearerId).describe(), call[1], call[2]]


func test_ac30_a_creature_with_5_health_shows_19_worked_out_5_taken_and_went_down() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), WOLF_HEALTH)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(_maul_on_wolf(rig, issuer))
	assert_eq(rig.log_sink.fault_count(), 0, "no fault: %s" % [rig.faults()])
	assert_eq(issuer.answers.size(), 1, "answered once")
	if issuer.answers.size() != 1:
		return
	var answer: StrikeAnswer = issuer.answers[0]
	assert_true(answer.touched)
	assert_eq(answer.hits.size(), 1)
	if answer.hits.size() != 1:
		return
	var hit: HitResult = answer.hits[0]
	assert_true(hit.receiver.equals(_wolf()))
	assert_eq(hit.harm_worked, 19, "harm worked out")
	assert_eq(hit.harm_taken, WOLF_HEALTH, "harm taken")
	assert_true(hit.went_down, "went down")
	assert_eq(rig.receivers.harm_calls.size(), 1, "one take_harm")
	assert_eq(_harm_line(rig.receivers.harm_calls[0]), "creature 1 19 blow", "the amount and reason")


func test_ac19_a_blow_on_one_falls_on_the_hero_supplied_and_no_other() -> void:
	var rig: HitsRig = _rig()
	rig.first_party(HERO_HEALTH)
	rig.chance.ints.assign([WENNA, HARM_10])
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(_blow_on_party(issuer, Strike.FallsOn.ONE))
	assert_eq(rig.receivers.harm_calls.size(), 1, "one hero hit")
	if rig.receivers.harm_calls.size() == 1:
		assert_eq(_harm_line(rig.receivers.harm_calls[0]), "hero 2 8 blow", "Wenna, armour 2")
	assert_eq(rig.chance.ints_drawn, 2, "the choice, then harm; no quality roll")
	assert_eq(issuer.answers.size(), 1)
	if issuer.answers.size() == 1:
		assert_eq(issuer.answers[0].hits.size(), 1)
		assert_eq(issuer.answers[0].hits[0].receiver.slot, WENNA)


func test_ac19_a_blow_on_all_lands_on_the_four_in_slot_order() -> void:
	var rig: HitsRig = _rig()
	rig.first_party(HERO_HEALTH)
	rig.chance.ints.assign([HARM_10])
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(_blow_on_party(issuer, Strike.FallsOn.ALL))
	var lines: PackedStringArray = PackedStringArray()
	for call: Array in rig.receivers.harm_calls:
		lines.append(_harm_line(call))
	assert_eq(lines, PackedStringArray(["hero 0 6 blow", "hero 1 7 blow", "hero 2 8 blow",
			"hero 3 10 blow"]), "Aldith 6, Corm 7, Wenna 8, Tobin 10, in that order")
	assert_eq(rig.receivers.health_of(BearerId.hero(TOBIN)), HERO_HEALTH - HARM_10)
	assert_eq(rig.cover.asks, 0, "cover is not asked for `all`")
	if issuer.answers.size() == 1:
		assert_eq(issuer.answers[0].hits.size(), 4)
		var takens: Array[int] = []
		for hit: HitResult in issuer.answers[0].hits:
			takens.append(hit.harm_taken)
		assert_eq(takens, [6, 7, 8, 10] as Array[int], "the answer lists each hero's harm taken")


func test_every_hit_is_worked_out_before_the_first_is_applied() -> void:
	var rig: HitsRig = _rig()
	rig.first_party(HERO_HEALTH)
	rig.chance.ints.assign([50, HARM_10])
	var blow: Strike = _blow_on_party(RecordingStrikeIssuer.new(), Strike.FallsOn.ALL)
	blow.rolls_quality = true
	rig.hits.strike(blow)
	var last_worked: int = -1
	var first_applied: int = -1
	for at: int in rig.receivers.calls.size():
		var line: String = rig.receivers.calls[at]
		if line.begins_with("fortune_edge"):
			last_worked = at
		if line.begins_with("take_harm") and first_applied == -1:
			first_applied = at
	assert_ne(last_worked, -1, "the lean asked each hero's Fortune edge")
	assert_ne(first_applied, -1, "harm was applied")
	assert_true(last_worked < first_applied, "the fourth hero's hit was worked out before the first was applied: %s" % [rig.receivers.calls])
	assert_eq(rig.chance.ints_drawn, 8, "quality then harm for each of four heroes")


func test_draws_per_hit_are_hero_pick_then_quality_then_harm() -> void:
	var rig: HitsRig = _rig()
	rig.first_party(HERO_HEALTH)
	rig.chance.ints.assign([CORM, 60, HARM_10])
	var blow: Strike = _blow_on_party(RecordingStrikeIssuer.new(), Strike.FallsOn.ONE)
	blow.rolls_quality = true
	var accounts: Array[BlowAccount] = []
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void: accounts.append(report))
	rig.hits.strike(blow)
	assert_eq(accounts.size(), 1)
	if accounts.size() != 1 or accounts[0].accounts.size() != 1:
		return
	var account: HitAccount = accounts[0].accounts[0]
	assert_eq(account.receiver.slot, CORM, "the first number chose Corm")
	assert_eq(account.quality_roll, 60, "the second was the quality roll")
	assert_eq(account.harm_rolled, HARM_10, "the third was the harm")
	assert_almost_eq(account.hero_odds, 0.25, 0.0001, "formula 2's odds for four Standing")


func test_strike_resolved_is_announced_once_before_the_one_answer() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), WOLF_HEALTH)
	var order: PackedStringArray = PackedStringArray()
	var reports: Array[BlowAccount] = []
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	issuer.on_answered = func(_answer: StrikeAnswer) -> void:
		order.append("answered announcing=%s" % rig.hits.is_announcing())
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void:
		order.append("resolved announcing=%s" % rig.hits.is_announcing())
		reports.append(report))
	var blow: Strike = _maul_on_wolf(rig, issuer)
	blow.ticket = 41
	rig.hits.strike(blow)
	assert_eq(order, PackedStringArray(["resolved announcing=true", "answered announcing=false"]))
	assert_false(rig.hits.is_announcing())
	if reports.size() != 1 or issuer.answers.size() != 1:
		return
	var report: BlowAccount = reports[0]
	var answer: StrikeAnswer = issuer.answers[0]
	assert_eq(answer.ticket, 41, "the issuer's ticket")
	assert_eq(report.shape, Strike.Shape.DIRECT)
	assert_eq(report.kind_id, HitsStrikes.KIND)
	assert_eq(report.reason, &"blow")
	assert_eq(report.label, HitsStrikes.LABEL)
	assert_true(report.striker.equals(BearerId.hero(CORM)))
	assert_eq(report.hits.size(), 1)
	assert_eq(report.accounts.size(), 1)
	assert_true(is_same(report.hits[0], answer.hits[0]), "the answer shares the announced hit")
	assert_false(is_same(report.hits, answer.hits), "two lists, so neither reader can change the other's")
	assert_eq(report.accounts[0].harm_worked, 19)
	assert_eq(report.accounts[0].harm_taken, WOLF_HEALTH, "the account shows harm taken")


func test_a_strike_made_while_a_strike_is_in_progress_is_refused() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), 50)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	issuer.on_answered = func(_answer: StrikeAnswer) -> void:
		rig.hits.strike(HitsStrikes.direct(_named([_wolf()]), null))
	rig.hits.strike(HitsStrikes.direct(_named([_wolf()]), issuer))
	assert_eq(rig.log_sink.fault_count(), 1, "one fault")
	if rig.log_sink.fault_count() == 1:
		assert_true(rig.faults()[0].contains(String(Hits.FAULT_STRIKE_IN_PROGRESS)), rig.faults()[0])
	assert_eq(rig.receivers.harm_calls.size(), 1, "the inner strike touched nothing")
	rig.hits.strike(HitsStrikes.direct(_named([_wolf()]), null))
	assert_eq(rig.receivers.harm_calls.size(), 2, "after the return a strike is taken again")


func test_a_strike_from_a_strike_resolved_listener_is_refused() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), 50)
	rig.hits.strike_resolved.connect(func(_report: BlowAccount) -> void:
		rig.hits.strike(HitsStrikes.direct(_named([_wolf()]), null)))
	rig.hits.strike(HitsStrikes.direct(_named([_wolf()]), null))
	assert_eq(rig.log_sink.fault_count(), 1)
	assert_eq(rig.receivers.harm_calls.size(), 1)


func test_a_strike_handed_twice_in_one_frame_is_refused_as_reused() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), 50)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.direct(_named([_wolf()]), issuer)
	rig.hits.strike(blow)
	rig.hits.strike(blow)
	assert_eq(rig.log_sink.fault_count(), 1, "one fault")
	if rig.log_sink.fault_count() == 1:
		assert_true(rig.faults()[0].contains(String(Hits.FAULT_STRIKE_REUSED)), rig.faults()[0])
	assert_eq(rig.receivers.harm_calls.size(), 1, "the second touched nothing")
	assert_eq(issuer.answers.size(), 1, "and was not answered")
	rig.hits.strike(HitsStrikes.direct(_named([_wolf()]), issuer))
	assert_eq(rig.receivers.harm_calls.size(), 2, "a new Strike in the same frame is taken")


func test_the_frame_list_of_strikes_is_emptied_when_the_frame_moves_on() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), 50)
	var blow: Strike = HitsStrikes.direct(_named([_wolf()]), null)
	rig.hits.strike(blow)
	rig.next_frame()
	rig.hits.strike(blow)
	assert_eq(rig.log_sink.fault_count(), 0, "ADR-0018 Decision 2: kept for one frame index only")
	assert_eq(rig.receivers.harm_calls.size(), 2)


func test_a_strike_of_no_harm_lands_without_calling_take_harm() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), WOLF_HEALTH)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var shove: Strike = HitsStrikes.direct(_named([_wolf()]), issuer)
	shove.harm_low = 0
	shove.harm_high = 0
	rig.hits.strike(shove)
	assert_eq(rig.receivers.harm_calls.size(), 0, "nothing to take (rule 17; lead ruling 1)")
	assert_eq(issuer.answers.size(), 1)
	if issuer.answers.size() == 1:
		assert_true(issuer.answers[0].touched, "it still landed")
		assert_eq(issuer.answers[0].hits.size(), 1)


func test_a_named_receiver_that_cannot_be_harmed_is_not_called() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(BearerId.for_creature(2), 0)
	rig.receivers.set_health(_wolf(), 50)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(HitsStrikes.direct(_named([BearerId.for_creature(2), _wolf()]), issuer))
	assert_eq(rig.receivers.harm_calls.size(), 1)
	if rig.receivers.harm_calls.size() == 1:
		assert_true((rig.receivers.harm_calls[0][0] as BearerId).equals(_wolf()))


func test_a_direct_strike_touching_nobody_is_answered_and_not_announced() -> void:
	var rig: HitsRig = _rig()
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var told: Array[String] = []
	rig.hits.strike_resolved.connect(func(_report: BlowAccount) -> void: told.append("resolved"))
	rig.hits.whiffed.connect(func(_blow: Strike) -> void: told.append("whiffed"))
	rig.hits.strike(HitsStrikes.direct(_named([_wolf()]), issuer))
	assert_eq(told.size(), 0, "rule 26: a whiff is a reach or burst that touched nothing")
	assert_eq(issuer.answers.size(), 1)
	if issuer.answers.size() == 1:
		assert_false(issuer.answers[0].touched, "touched nothing")


func test_a_shape_not_built_yet_is_refused_and_reported() -> void:
	var rig: HitsRig = _rig()
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var burst: Strike = HitsStrikes.reach(issuer)
	burst.shape = Strike.Shape.BURST
	rig.hits.strike(burst)
	assert_eq(rig.log_sink.fault_count(), 1, "a burst waits for story 014")
	assert_eq(issuer.answers.size(), 0)


func test_the_router_sends_heroes_and_creatures_to_their_own_receivers() -> void:
	var heroes: RecordingReceivers = RecordingReceivers.new()
	var creatures: RecordingReceivers = RecordingReceivers.new()
	var sink: RecordingLogSink = RecordingLogSink.new()
	var router: Receivers = Receivers.new(heroes, creatures, Log.new(sink))
	heroes.set_health(BearerId.hero(TOBIN), 9)
	creatures.set_health(_wolf(), 4)
	creatures.set_fortune_edge(_wolf(), 2)
	var taken: HarmTaken = HarmTaken.new()
	router.take_harm(BearerId.hero(TOBIN), 3, &"blow", taken)
	assert_eq(taken.taken, 3)
	router.take_harm(_wolf(), 6, &"blow", taken)
	assert_eq(taken.taken, 4)
	assert_true(taken.went_down)
	assert_eq(router.fortune_edge(_wolf()), 2)
	assert_true(router.can_be_harmed(BearerId.hero(TOBIN)))
	assert_eq(heroes.harm_calls.size(), 1, "the hero's call went to the heroes")
	assert_eq(creatures.harm_calls.size(), 1, "the creature's call went to the creatures")
	assert_eq(sink.fault_count(), 0)


func test_the_router_answers_the_party_with_one_fault_and_the_neutral_answer() -> void:
	var heroes: RecordingReceivers = RecordingReceivers.new()
	var creatures: RecordingReceivers = RecordingReceivers.new()
	var sink: RecordingLogSink = RecordingLogSink.new()
	var router: Receivers = Receivers.new(heroes, creatures, Log.new(sink))
	var taken: HarmTaken = HarmTaken.new()
	taken.taken = 7
	taken.went_down = true
	router.take_harm(BearerId.party(), 5, &"blow", taken)
	assert_eq(sink.fault_count(), 1, "the party is never a receiver (Hits rule 4)")
	assert_eq(taken.taken, 0, "the out record is cleared")
	assert_false(taken.went_down)
	assert_false(router.can_be_harmed(BearerId.party()))
	assert_eq(router.side_of(BearerId.party()), &"")
	assert_eq(router.fortune_edge(BearerId.party()), 0)
	assert_eq(sink.fault_count(), 4, "one fault per call")
	assert_eq(heroes.calls.size() + creatures.calls.size(), 0, "nothing reached either receiver")

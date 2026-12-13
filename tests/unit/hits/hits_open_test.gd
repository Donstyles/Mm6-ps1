## Hits story 008 (TR-hits-010): a blow that rolls quality on an open creature is telling and draws
## nothing, whatever the lean; a strike that does not roll quality is solid even on an open
## creature; a hero is never open: the mark is refused and reported, and the blow rolls as on any
## other hero (GDD rules 15, 16; formulas 3, 4; AC-22; ADR-0018 Decisions 5 and 6). Also
## `bind_actors`: before it, a strike that needs the open source logs one fault and does nothing;
## a second call logs one fault and changes nothing (ADR-0005 Decision 3).
extends "res://tests/support/test_case.gd"

## The striking hero's slot (AC-22's striker).
const STRIKER_SLOT: int = HitsRig.ALDITH
## The hero a creature strikes in the hero-marked-open case.
const STRUCK_SLOT: int = HitsRig.CORM
## The stand-in creature's number.
const WOLF: int = 1
## Enough health that nobody goes down.
const HEALTH: int = 100
## The default strike's harm, 10 to 10: the one draw left when quality draws none.
const HARM: int = HitsStrikes.HARM


func _wolf() -> BearerId:
	return BearerId.for_creature(WOLF)


## A rig with the wolf standing, AC-22's `keenness` 4 on the striker and `slip` 8 on the wolf.
func _rig(keenness: int = 4) -> HitsRig:
	var rig: HitsRig = HitsRig.new()
	rig.receivers.set_health(_wolf(), HEALTH)
	rig.stats.set_stat(BearerId.hero(STRIKER_SLOT), Hits.STAT_KEENNESS, keenness)
	rig.stats.set_stat(_wolf(), Hits.STAT_SLIP, 8)
	return rig


## A hero's direct blow on the wolf that rolls quality (rule 10: no world is asked).
func _blow_on_wolf(strike_lean: int = 0) -> Strike:
	var named: Array[BearerId] = [_wolf()]
	var blow: Strike = HitsStrikes.direct(named, null, BearerId.hero(STRIKER_SLOT))
	blow.lean = strike_lean
	return blow


## Strikes and returns the one hit's account, or null when nothing was announced.
func _account_of(rig: HitsRig, blow: Strike) -> HitAccount:
	var reports: Array[BlowAccount] = []
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void: reports.append(report))
	rig.hits.strike(rig.stand_striker(blow))
	if reports.size() != 1 or reports[0].accounts.size() != 1:
		return null
	return reports[0].accounts[0]


## Strikes and returns the one hit, or null when the issuer was not answered with one.
func _hit_of(rig: HitsRig, blow: Strike) -> HitResult:
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	blow.issuer = issuer
	rig.hits.strike(rig.stand_striker(blow))
	if issuer.answers.size() != 1 or issuer.answers[0].hits.size() != 1:
		return null
	return issuer.answers[0].hits[0]


func test_ac22_lean_minus_4_makes_24_glancing_25_and_99_solid_100_telling() -> void:
	var cases: Array[Array] = [
		[24, HitResult.Quality.GLANCING], [25, HitResult.Quality.SOLID],
		[99, HitResult.Quality.SOLID], [100, HitResult.Quality.TELLING],
	]
	for case: Array in cases:
		var rig: HitsRig = _rig()
		rig.chance.ints.assign([case[0], HARM])
		var hit: HitResult = _hit_of(rig, _blow_on_wolf())
		assert_not_null(hit, "roll %d answered" % case[0])
		if hit != null:
			assert_eq(hit.quality, case[1], "roll %d" % case[0])
		assert_eq(rig.open.asks, 1, "the open source was asked once for roll %d" % case[0])


func test_ac22_an_open_creature_takes_a_telling_blow_and_no_number_is_drawn_for_quality() -> void:
	var rig: HitsRig = _rig()
	rig.open.mark_open(_wolf())
	rig.chance.ints.assign([HARM])
	var blow: Strike = _blow_on_wolf()
	var account: HitAccount = _account_of(rig, blow)
	assert_not_null(account)
	if account == null:
		return
	assert_true(account.was_open, "the account says open")
	assert_eq(account.quality_roll, 0, "no quality roll")
	assert_eq(rig.chance.ints_drawn, 1, "the one draw is harm's")
	assert_eq(account.harm_rolled, HARM, "so harm took the first number")
	assert_almost_eq(account.quality_mult, HitsStrikes.tuning().telling_mult, 0.0001, "telling")


func test_ac22_open_is_telling_whatever_the_lean() -> void:
	var rig: HitsRig = _rig(-100)
	rig.open.mark_open(_wolf())
	rig.chance.ints.assign([HARM])
	var hit: HitResult = _hit_of(rig, _blow_on_wolf(-Strike.LEAN_LIMIT))
	assert_not_null(hit)
	if hit != null:
		assert_eq(hit.quality, HitResult.Quality.TELLING, "keenness -100 and lean -40 change nothing")
	assert_eq(rig.chance.ints_drawn, 1, "no number drawn for quality")
	assert_eq(rig.log_sink.fault_count(), 0)


func test_ac22_an_open_creature_struck_by_a_strike_that_does_not_roll_quality_is_solid() -> void:
	var rig: HitsRig = _rig()
	rig.open.mark_open(_wolf())
	rig.chance.ints.assign([HARM])
	var blow: Strike = _blow_on_wolf()
	blow.rolls_quality = false
	var hit: HitResult = _hit_of(rig, blow)
	assert_not_null(hit)
	if hit != null:
		assert_eq(hit.quality, HitResult.Quality.SOLID, "rule 16: a poison's burn is solid even on an open creature")
	assert_eq(rig.chance.ints_drawn, 1, "no number drawn for quality")


func test_ac22_a_hero_marked_open_is_refused_and_reported_and_the_blow_rolls() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(BearerId.hero(STRUCK_SLOT), HEALTH)
	rig.open.mark_open(BearerId.hero(STRUCK_SLOT))
	rig.chance.ints.assign([10, HARM])
	var named: Array[BearerId] = [BearerId.hero(STRUCK_SLOT)]
	var blow: Strike = HitsStrikes.direct(named, null, _wolf())
	var account: HitAccount = _account_of(rig, blow)
	assert_eq(rig.log_sink.fault_count(), 1, "the mark is refused and reported once")
	if rig.log_sink.fault_count() == 1:
		assert_true(rig.faults()[0].contains(String(Hits.FAULT_HERO_MARKED_OPEN)), rig.faults()[0])
		assert_true(rig.faults()[0].contains("hero %d" % STRUCK_SLOT), "names the hero: %s" % rig.faults()[0])
	assert_not_null(account)
	if account == null:
		return
	assert_false(account.was_open, "the mark is ignored")
	assert_eq(account.quality_roll, 10, "the blow rolled for quality as on any other hero")
	assert_almost_eq(account.quality_mult, HitsStrikes.tuning().glance_mult, 0.0001, "10 glances")
	assert_eq(rig.chance.ints_drawn, 2, "quality, then harm")


func test_a_strike_that_needs_the_open_source_before_bind_actors_logs_one_fault_and_does_nothing() -> void:
	var rig: HitsRig = HitsRig.new(false)
	rig.receivers.set_health(_wolf(), HEALTH)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = _blow_on_wolf()
	blow.issuer = issuer
	rig.hits.strike(rig.stand_striker(blow))
	assert_eq(rig.log_sink.fault_count(), 1, "one fault")
	if rig.log_sink.fault_count() == 1:
		assert_true(rig.faults()[0].contains(String(Hits.FAULT_ACTORS_NOT_BOUND)), rig.faults()[0])
	assert_eq(rig.receivers.harm_calls.size(), 0, "nothing touched")
	assert_eq(rig.chance.ints_drawn, 0, "nothing drawn")
	assert_eq(issuer.answers.size(), 0, "not answered")


func test_a_strike_that_needs_no_actor_resolves_before_bind_actors() -> void:
	var rig: HitsRig = HitsRig.new(false)
	rig.receivers.set_health(_wolf(), HEALTH)
	var blow: Strike = _blow_on_wolf()
	blow.rolls_quality = false
	rig.hits.strike(rig.stand_striker(blow))
	assert_eq(rig.log_sink.fault_count(), 0)
	assert_eq(rig.receivers.harm_calls.size(), 1)


func test_a_second_bind_actors_logs_one_fault_and_keeps_the_first() -> void:
	var rig: HitsRig = _rig()
	var second: FixedOpen = FixedOpen.new()
	second.mark_open(_wolf())
	rig.hits.bind_actors(rig.cover, second, rig.party_push, rig.creature_push)
	assert_eq(rig.log_sink.fault_count(), 1, "one fault")
	rig.chance.ints.assign([50, HARM])
	var hit: HitResult = _hit_of(rig, _blow_on_wolf())
	assert_eq(second.asks, 0, "the second open source is never asked")
	assert_eq(rig.open.asks, 1, "the first still is")
	if hit != null:
		assert_eq(hit.quality, HitResult.Quality.SOLID, "the wolf is not open by the first source")

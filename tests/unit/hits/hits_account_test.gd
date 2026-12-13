## Hits story 010 (TR-hits-015, TR-hits-008): every hit leaves a new `HitAccount` naming each
## part; the last `account_keep` are kept, oldest first, and read with `accounts(out)`; Hits
## empties them in its own `party_ready` answer; the same start of Hits' one chance stream and
## the same strikes give the same fight (GDD rules 12, 25; AC-39, AC-40; ADR-0018 Decisions 2, 5,
## 9; ADR-0005 Decision 7). Rule 12 and AC-09: there is no roll to hit; a reach (formula 1 on
## `MoverRegistry` cylinders, sight by one world-only ray) that touches lands, one that does not
## never does (ADR-0010 Decisions 8 and 10).
extends "res://tests/support/test_case.gd"

const CORM: int = HitsRig.CORM
## The stand-in creature's number.
const WOLF: int = 1
## A second stand-in creature, with little health, so some runs put it down.
const PUP: int = 2
## AC-25's first case: Corm's might, the maul's harm, the wolf's armour and the harm roll.
const MIGHT: int = 4
const MAUL_LOW: int = 14
const MAUL_HIGH: int = 22
const ARMOUR: int = 2
const ROLL_HARM: int = 17
## A solid quality roll with this test's lean (8): 50 + 8 is above 20 and not above 95.
const ROLL_SOLID: int = 50
## Formula 3's parts, each different so each is told apart by name.
const KEENNESS: int = 5
const SLIP: int = 2
const FORTUNE_EDGE: int = 1
const STRIKE_LEAN: int = 3
## The jolt and the footing it is set against.
const JOLT: int = 30
const FOOTING: int = 20
## Enough health that nobody goes down.
const HEALTH: int = 1000
## The fixed start of the seeded stream (ADR-0005 Decision 7: `refill` takes the stream's seed).
const SEED: int = 20261213
const OTHER_SEED: int = 7
## The strikes of the AC-40 sequence.
const SEQUENCE_LENGTH: int = 24
## AC-09: how many strikes are resolved.
const STRIKES_1000: int = 1000
## Formula 1's example: the wolf 1.9 m from the party's middle, a gap of 1.15 m.
const IN_REACH: float = 1.9
## AC-09: 0.05 m beyond the reach's edge (gap 1.45 against range 1.4).
const BEYOND_REACH: float = HitsStrikes.PARTY_BODY_RADIUS + HitsStrikes.STAND_IN_RADIUS \
		+ HitsStrikes.REACH_RANGE + 0.05
## The party's body height (Party movement and camera, rule 1).
const PARTY_HEIGHT: float = 1.8

var _rigs: Array[HitsRig] = []


func after_each() -> void:
	for rig: HitsRig in _rigs:
		rig.release()
	_rigs.clear()


func _rig(tuning: HitsTuning = HitsStrikes.tuning(), source: ChanceSource = null) -> HitsRig:
	var rig: HitsRig = HitsRig.new(true, tuning, null, source)
	_rigs.append(rig)
	return rig


func _wolf() -> BearerId:
	return BearerId.for_creature(WOLF)


func _named(ids: Array) -> Array[BearerId]:
	var out: Array[BearerId] = []
	out.assign(ids)
	return out


## AC-25's first case as AC-39's blow: Corm's maul of 14 to 22 that uses might on the wolf
## (armour 2), rolled solid, with every lean part set and a jolt against the wolf's footing.
func _maul(rig: HitsRig) -> Strike:
	var corm: BearerId = BearerId.hero(CORM)
	rig.receivers.set_health(_wolf(), HEALTH)
	rig.stats.set_stat(corm, Hits.STAT_MIGHT, MIGHT)
	rig.stats.set_stat(corm, Hits.STAT_KEENNESS, KEENNESS)
	rig.receivers.set_fortune_edge(corm, FORTUNE_EDGE)
	rig.stats.set_stat(_wolf(), Hits.STAT_ARMOUR, ARMOUR)
	rig.stats.set_stat(_wolf(), Hits.STAT_SLIP, SLIP)
	rig.stats.set_stat(_wolf(), Hits.STAT_FOOTING, FOOTING)
	rig.chance.ints.assign([ROLL_SOLID, ROLL_HARM])
	var blow: Strike = HitsStrikes.direct(_named([_wolf()]), null, corm)
	blow.harm_low = MAUL_LOW
	blow.harm_high = MAUL_HIGH
	blow.uses_might = true
	blow.lean = STRIKE_LEAN
	blow.jolt = JOLT
	blow.label_slot = CORM
	return blow


func _kept(rig: HitsRig) -> Array[HitAccount]:
	var out: Array[HitAccount] = []
	rig.hits.accounts(out)
	return out


# ---- AC-39: every part by name ----

func test_ac39_the_account_holds_every_part_of_ac25s_first_blow() -> void:
	var rig: HitsRig = _rig()
	rig.hits.strike(rig.stand_striker(_maul(rig)))
	assert_eq(rig.log_sink.fault_count(), 0, "no fault: %s" % [rig.faults()])
	var kept: Array[HitAccount] = _kept(rig)
	if not assert_eq(kept.size(), 1, "one hit, one account"):
		return
	var account: HitAccount = kept[0]
	assert_eq(account.label, HitsStrikes.LABEL, "the label")
	assert_eq(account.label_slot, CORM, "the hero named before it")
	assert_true(account.striker.equals(BearerId.hero(CORM)), "the striker")
	assert_true(account.receiver.equals(_wolf()), "the receiver")
	assert_almost_eq(account.hero_odds, 0.0, 0.0001, "no hero odds for a creature")
	assert_false(account.was_open, "not open")
	assert_eq(account.quality_roll, ROLL_SOLID, "the quality roll")
	assert_eq(account.lean_keenness, KEENNESS, "keenness")
	assert_eq(account.lean_slip, SLIP, "slip")
	assert_eq(account.lean_fortune, 2 * FORTUNE_EDGE, "Fortune, fortune_lean 2 x (1 - 0)")
	assert_eq(account.lean_strike, STRIKE_LEAN, "the strike's own lean")
	assert_eq(account.harm_rolled, ROLL_HARM, "17")
	assert_eq(account.harm_low, MAUL_LOW, "of 14")
	assert_eq(account.harm_high, MAUL_HIGH, "to 22")
	assert_eq(account.might_added, MIGHT, "might 4")
	assert_almost_eq(account.quality_mult, 1.0, 0.0001, "the multiplier 1")
	assert_almost_eq(account.armour_taken, float(ARMOUR), 0.0001, "armour 2")
	assert_false(account.leak_applied, "the leak not applied")
	assert_eq(account.ward_stat, &"ward_bodily", "the ward read")
	assert_eq(account.ward_pct, 0, "ward 0")
	assert_eq(account.harm_worked, 19, "harm 19")
	assert_eq(account.harm_taken, 19, "taken 19")
	assert_eq(account.jolt_worked, JOLT, "the jolt")
	assert_eq(account.footing, FOOTING, "against the footing")
	assert_true(account.staggered, "30 meets 20")
	assert_almost_eq(account.push_speed, 0.0, 0.0001, "the push: none given")


func test_the_kept_account_is_the_one_announced() -> void:
	var rig: HitsRig = _rig()
	var reports: Array[BlowAccount] = []
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void: reports.append(report))
	rig.hits.strike(rig.stand_striker(_maul(rig)))
	var kept: Array[HitAccount] = _kept(rig)
	if reports.size() == 1 and reports[0].accounts.size() == 1 and kept.size() == 1:
		assert_true(is_same(kept[0], reports[0].accounts[0]), "made once, kept as announced")


func test_the_kept_accounts_are_readable_from_a_strike_resolved_listener() -> void:
	var rig: HitsRig = _rig()
	var seen: Array[int] = []
	rig.hits.strike_resolved.connect(func(_report: BlowAccount) -> void: seen.append(_kept(rig).size()))
	rig.hits.strike(rig.stand_striker(_maul(rig)))
	assert_eq(seen, [1] as Array[int], "kept before it is announced")


func test_a_blow_on_all_keeps_one_account_per_hero_in_slot_order() -> void:
	var rig: HitsRig = _rig()
	rig.first_party(HEALTH)
	var blow: Strike = HitsStrikes.direct(_named([BearerId.party()]), null, _wolf())
	blow.rolls_quality = false
	blow.falls_on = Strike.FallsOn.ALL
	rig.hits.strike(rig.stand_striker(blow))
	var slots: Array[int] = []
	for account: HitAccount in _kept(rig):
		slots.append(account.receiver.slot)
	assert_eq(slots, [0, 1, 2, 3] as Array[int])


func test_a_direct_strike_touching_nobody_keeps_no_account() -> void:
	var rig: HitsRig = _rig()
	rig.hits.strike(rig.stand_striker(HitsStrikes.direct(_named([_wolf()]), null)))
	assert_eq(_kept(rig).size(), 0)


# ---- AC-39: the last account_keep ----

func test_ac39_after_33_hits_32_are_kept_and_the_first_is_gone() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), HEALTH)
	var made: Array[HitAccount] = []
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void: made.append_array(report.accounts))
	for at: int in 33:
		rig.hits.strike(rig.stand_striker(HitsStrikes.direct(_named([_wolf()]), null)))
	assert_eq(made.size(), 33, "33 hits")
	var kept: Array[HitAccount] = _kept(rig)
	if not assert_eq(kept.size(), 32, "account_keep 32"):
		return
	assert_false(kept.has(made[0]), "the first is gone")
	for at: int in 32:
		assert_true(is_same(kept[at], made[at + 1]), "oldest first: kept %d is hit %d" % [at, at + 1])


func test_accounts_appends_to_out_and_never_clears_it() -> void:
	var rig: HitsRig = _rig()
	rig.hits.strike(rig.stand_striker(_maul(rig)))
	var out: Array[HitAccount] = [HitAccount.new()]
	rig.hits.accounts(out)
	assert_eq(out.size(), 2, "ADR-0018 Decision 5: appends")


func test_account_keep_is_read_from_the_knobs() -> void:
	var rig: HitsRig = _rig(HitsStrikes.tuning({"account_keep": 8}))
	rig.receivers.set_health(_wolf(), HEALTH)
	var made: Array[HitAccount] = []
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void: made.append_array(report.accounts))
	for at: int in 11:
		rig.hits.strike(rig.stand_striker(HitsStrikes.direct(_named([_wolf()]), null)))
	var kept: Array[HitAccount] = _kept(rig)
	assert_eq(kept.size(), 8)
	if kept.size() == 8:
		assert_true(is_same(kept[0], made[3]), "the oldest of the last 8")
		assert_true(is_same(kept[7], made[10]), "the newest last")


func test_kept_accounts_are_emptied_in_hits_own_party_ready_answer() -> void:
	var rig: HitsRig = _rig()
	rig.hits.strike(rig.stand_striker(_maul(rig)))
	rig.hits._on_party_ready()
	assert_eq(_kept(rig).size(), 1, "a D handler only defers (ADR-0006)")
	rig.deferrer.drain()
	assert_eq(_kept(rig).size(), 0, "emptied at the drain (ADR-0018 Decision 9)")
	assert_eq(rig.log_sink.fault_count(), 0, "no fault: %s" % [rig.faults()])


# ---- AC-40: the same start gives the same fight ----

## Rule 25's account of one hit as a line, every part, and its `HitResult`.
func _line(account: HitAccount, hit: HitResult) -> String:
	return "%s>%s odds=%.4f open=%s q=%d lean=%d/%d/%d/%d harm=%d(%d..%d)+%d x%.2f armour=%.3f leak=%s %s=%d worked=%d taken=%d jolt=%d/%d stag=%s push=%.2f | %d %d %d down=%s stag=%s turned=%s" % [
			account.striker.describe() if account.striker != null else "world",
			account.receiver.describe(), account.hero_odds, account.was_open, account.quality_roll,
			account.lean_keenness, account.lean_slip, account.lean_fortune, account.lean_strike,
			account.harm_rolled, account.harm_low, account.harm_high, account.might_added,
			account.quality_mult, account.armour_taken, account.leak_applied, account.ward_stat,
			account.ward_pct, account.harm_worked, account.harm_taken, account.jolt_worked,
			account.footing, account.staggered, account.push_speed, hit.quality, hit.harm_worked,
			hit.harm_taken, hit.went_down, hit.staggered, hit.turned]


## Runs AC-40's sequence on a rig over a `SeededChance` started at `seed_value`: blows on `one`
## and on `all` of the party, and quality-rolled blows of a range on two creatures, one of which
## goes down; returns every hit as a line, in order.
func _fight(seed_value: int) -> PackedStringArray:
	var stream: SeededChance = SeededChance.new(Log.new(RecordingLogSink.new()))
	stream.refill(seed_value)
	var rig: HitsRig = _rig(HitsStrikes.tuning(), stream)
	rig.first_party(HEALTH)
	var pup: BearerId = BearerId.for_creature(PUP)
	rig.receivers.set_health(_wolf(), HEALTH)
	rig.receivers.set_health(pup, 40)
	for slot: int in BearerId.HERO_SLOTS:
		rig.stats.set_stat(BearerId.hero(slot), Hits.STAT_FOOTING, FOOTING + slot * 5)
		rig.stats.set_stat(BearerId.hero(slot), Hits.STAT_MIGHT, slot)
		rig.stats.set_stat(BearerId.hero(slot), Hits.STAT_KEENNESS, KEENNESS)
	rig.stats.set_stat(_wolf(), Hits.STAT_ARMOUR, ARMOUR)
	rig.stats.set_stat(_wolf(), Hits.STAT_FOOTING, FOOTING)
	rig.stats.set_stat(pup, Hits.STAT_SLIP, SLIP)
	var lines: PackedStringArray = PackedStringArray()
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void:
		for at: int in report.hits.size():
			lines.append(_line(report.accounts[at], report.hits[at])))
	for at: int in SEQUENCE_LENGTH:
		var blow: Strike
		match at % 4:
			0, 1:
				blow = HitsStrikes.direct(_named([BearerId.party()]), null, _wolf())
				blow.side = &"hostile"
				blow.harms_sides.assign([&"party"])
				blow.falls_on = Strike.FallsOn.ONE if at % 4 == 0 else Strike.FallsOn.ALL
				blow.harm_low = 4
				blow.harm_high = 12
				blow.jolt = JOLT
			_:
				blow = HitsStrikes.direct(_named([_wolf(), pup]), null, BearerId.hero(at % 4))
				blow.harm_low = MAUL_LOW
				blow.harm_high = MAUL_HIGH
				blow.uses_might = true
				blow.most_receivers = 2
				blow.jolt = JOLT
		rig.hits.strike(rig.stand_striker(blow))
	assert_eq(rig.log_sink.fault_count(), 0, "no fault: %s" % [rig.faults()])
	return lines


func test_ac40_the_same_start_and_strikes_give_identical_hits() -> void:
	var first: PackedStringArray = _fight(SEED)
	var second: PackedStringArray = _fight(SEED)
	assert_true(first.size() > SEQUENCE_LENGTH, "more hits than strikes: %d" % first.size())
	assert_eq(second, first, "every hit identical")


func test_ac40_the_sequence_really_draws_from_the_stream() -> void:
	var first: PackedStringArray = _fight(SEED)
	var other: PackedStringArray = _fight(OTHER_SEED)
	assert_ne(other, first, "another start gives another fight, so the hits come from the stream")
	var went_down: bool = false
	for line: String in first:
		if line.contains("down=true"):
			went_down = true
	assert_true(went_down, "the sequence puts a creature down, so harm taken is compared too")


# ---- rule 12, AC-09: no roll to hit ----

## The party's body at the origin and the wolf `distance` m away, `bearing_deg` to the right of
## the party's facing (facing 0 looks along -Z; right is +X), its feet `rise` m up.
func _place(rig: HitsRig, creature: BearerId, distance: float, bearing_deg: float = 0.0,
		rise: float = 0.0) -> void:
	rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	var bearing: float = deg_to_rad(bearing_deg)
	var feet: Vector3 = Vector3(distance * sin(bearing), rise, -distance * cos(bearing))
	rig.registry.set_body(creature, feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	rig.receivers.set_health(creature, HEALTH * HEALTH)
	rig.receivers.set_side(creature, &"hostile")


## Corm's default reach from the party's body, facing 0 (AC preamble's default strike).
func _reach(issuer: StrikeIssuer) -> Strike:
	var blow: Strike = HitsStrikes.reach(issuer)
	blow.striker = BearerId.hero(CORM)
	blow.feet = Vector3.ZERO
	blow.facing = 0.0
	return blow


## Resolves `count` reaches from a `SeededChance` at a fixed start; answers how many landed.
func _landed_of(rig: HitsRig, count: int) -> int:
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	for at: int in count:
		rig.hits.strike(rig.stand_striker(_reach(issuer)))
	var landed: int = 0
	for answer: StrikeAnswer in issuer.answers:
		if answer.touched and answer.hits.size() == 1 and answer.hits[0].receiver.equals(_wolf()):
			landed += 1
	assert_eq(issuer.answers.size(), count, "every strike answered")
	return landed


func _seeded_rig() -> HitsRig:
	var stream: SeededChance = SeededChance.new(Log.new(RecordingLogSink.new()))
	stream.refill(SEED)
	return _rig(HitsStrikes.tuning(), stream)


func test_ac09_a_creature_in_reach_is_landed_on_by_1000_strikes_of_1000() -> void:
	var rig: HitsRig = _seeded_rig()
	_place(rig, _wolf(), IN_REACH)
	var whiffs: Array[Strike] = []
	rig.hits.whiffed.connect(func(blow: Strike) -> void: whiffs.append(blow))
	assert_eq(_landed_of(rig, STRIKES_1000), STRIKES_1000, "1,000 land")
	assert_eq(whiffs.size(), 0, "no whiff")
	assert_eq(rig.receivers.harm_calls.size(), STRIKES_1000, "each one harmed the wolf")
	assert_eq(rig.log_sink.fault_count(), 0, "no fault: %s" % [rig.faults()])


func test_ac09_a_creature_005_m_beyond_reach_is_landed_on_by_none_of_1000() -> void:
	var rig: HitsRig = _seeded_rig()
	_place(rig, _wolf(), BEYOND_REACH)
	var whiffs: Array[Strike] = []
	rig.hits.whiffed.connect(func(blow: Strike) -> void: whiffs.append(blow))
	assert_eq(_landed_of(rig, STRIKES_1000), 0, "none lands")
	assert_eq(whiffs.size(), STRIKES_1000, "each is a whiff (rule 26)")
	assert_eq(rig.receivers.harm_calls.size(), 0, "nothing harmed")
	assert_eq(rig.log_sink.fault_count(), 0, "no fault: %s" % [rig.faults()])


func test_formula_1s_example_the_wolf_30_degrees_right_is_touched_and_50_is_not() -> void:
	var at_30: HitsRig = _rig()
	_place(at_30, _wolf(), IN_REACH, 30.0)
	assert_eq(_landed_of(at_30, 1), 1, "off-angle 19.4 within 35")
	var at_50: HitsRig = _rig()
	_place(at_50, _wolf(), IN_REACH, -50.0)
	assert_eq(_landed_of(at_50, 1), 0, "off-angle 39.4 beyond 35, either side")


func test_a_reach_never_touches_its_own_strikers_body() -> void:
	var rig: HitsRig = _rig()
	rig.first_party(HEALTH)
	_place(rig, _wolf(), IN_REACH)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = _reach(issuer)
	blow.most_receivers = 2
	rig.hits.strike(rig.stand_striker(blow))
	assert_eq(issuer.answers[0].hits.size(), 1, "the party's body is Corm's own (rule 3)")
	assert_eq(rig.cover.asks, 0, "the party was not touched")


func test_a_reach_takes_the_smallest_angle_first() -> void:
	var rig: HitsRig = _rig()
	var near_angle: BearerId = BearerId.for_creature(PUP)
	_place(rig, _wolf(), 1.5, 25.0)
	_place(rig, near_angle, IN_REACH, -5.0)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(rig.stand_striker(_reach(issuer)))
	if assert_eq(issuer.answers[0].hits.size(), 1):
		assert_true(issuer.answers[0].hits[0].receiver.equals(near_angle), "rule 13: angle before gap")


func test_a_reach_does_not_touch_through_a_wall_nor_above_its_band() -> void:
	var walled: HitsRig = _rig()
	_place(walled, _wolf(), IN_REACH)
	walled.world.add_box(AABB(Vector3(-1.0, 0.0, -1.2), Vector3(2.0, 3.0, 0.1)))
	assert_eq(_landed_of(walled, 1), 0, "rule 11: the world blocks sight")
	assert_eq(walled.world.rays, 1, "one sight ray for the one candidate")
	var high: HitsRig = _rig()
	_place(high, _wolf(), IN_REACH, 0.0, HitsStrikes.BAND_HIGH + 0.1)
	assert_eq(_landed_of(high, 1), 0, "rule 7: above the band")
	assert_eq(high.world.rays, 0, "no ray for a candidate that failed the band")


func test_a_reach_leaves_out_an_untouchable_creature() -> void:
	var rig: HitsRig = _rig()
	_place(rig, _wolf(), IN_REACH)
	rig.receivers.set_untouchable(_wolf())
	assert_eq(_landed_of(rig, 1), 0, "rule 2")

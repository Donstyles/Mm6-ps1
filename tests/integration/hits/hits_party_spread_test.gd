## Hits story 022 (TR-hits-009): a stand-in creature 1 m from the party lands thousands of blows of
## harm 0 to 0 that fall on `one`; with the source of chance started at a fixed number, each
## Standing hero takes an even share, from in front of the party or from directly behind (no
## formation), and none falls on a hero who is Down. With all four Down the party is not touched
## and the strike goes on to its other receivers (GDD rules 4, 14; formula 2; AC-18, AC-20; ADR-0018
## Decision 5; ADR-0005 Decision 7).
##
## Hits runs over a real `SeededChance` (fixed seed), a real `MoverRegistry` and `FakeWorldQuery`
## (open ground: every sight ray is clear). Shares are counted from the answers' hit lists, not
## from health calls (story 022's notes): a blow of harm 0 lands and calls no "take harm". Down is a
## hero whose `RecordingReceivers` health is 0 (ADR-0018 Decision 4: `can_be_harmed` false).
##
## The bounds are the GDD's. With the seed fixed the run is the same every time, so it cannot flake;
## the bounds are also wide for any seed: at 4,000 blows and odds 1/4 one standard deviation of a
## share is 0.68 points, so 22% to 28% is 4.4 deviations each side; at 3,000 blows and odds 1/3 it is
## 0.86 points, so 29% to 38% is 5.0 deviations below and 5.4 above.
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const CORM: int = HitsRig.CORM
const WENNA: int = HitsRig.WENNA
const TOBIN: int = HitsRig.TOBIN
## The fixed start of Hits' stream (any number; this one is the test's).
const SEED: int = 22022
## The striking stand-in's number.
const WOLF: int = 1
const STAND_IN_HEALTH: int = 100
const HERO_HEALTH: int = 30
## The party's body height (Party movement and camera, rule 1).
const PARTY_HEIGHT: float = 1.8
## AC-18: the stand-in's distance from the party, middle to middle, metres.
const ONE_METRE: float = 1.0
## AC-18: blows from each side; AC-20: blows with Aldith Down.
const AC18_BLOWS: int = 4000
const AC20_BLOWS: int = 3000
## AC-18's share bounds for each of four Standing heroes.
const AC18_LOW: float = 0.22
const AC18_HIGH: float = 0.28
## AC-20's share bounds for each of three Standing heroes.
const AC20_LOW: float = 0.29
const AC20_HIGH: float = 0.38
## Facing 0 looks along -Z (north); facing PI looks along +Z (south). The party stands at the
## origin facing north, so "in front" is north of it and "behind" south.
const FACE_SOUTH: float = PI
const FACE_NORTH: float = 0.0

var _rig: HitsRig
var _issuer: RecordingStrikeIssuer
var _wolf: BearerId


func before_each() -> void:
	var seeded: SeededChance = SeededChance.new(Log.new(RecordingLogSink.new()))
	seeded.refill(SEED)
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, seeded)
	_rig.first_party(HERO_HEALTH)
	_rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	_wolf = BearerId.for_creature(WOLF)
	_rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	_issuer = RecordingStrikeIssuer.new()


func after_each() -> void:
	_rig.release()
	_rig = null


## Puts the stand-in `north` metres north of the party (negative: south) and lands `blows` reaches
## of harm 0 to 0 on `one`, each in its own frame, facing the party. Returns the blows each slot
## took, by the answers' hit lists, and counts any answer that touched nobody in the last entry.
func _land(blows: int, north: float, facing: float) -> PackedInt32Array:
	var feet: Vector3 = Vector3(0.0, 0.0, -north)
	_rig.registry.set_body(_wolf, feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	var taken: PackedInt32Array = PackedInt32Array()
	taken.resize(BearerId.HERO_SLOTS + 1)
	for blow_at: int in blows:
		_rig.next_frame()
		var blow: Strike = HitsStrikes.reach(_issuer)
		blow.striker = _wolf
		HitsStrikes.sides_for(blow)
		blow.striker_radius = HitsStrikes.STAND_IN_RADIUS
		blow.feet = feet
		blow.facing = facing
		blow.harm_low = 0
		blow.harm_high = 0
		blow.falls_on = Strike.FallsOn.ONE
		_rig.hits.strike(blow)
		var answer: StrikeAnswer = _issuer.answers.pop_back() if _issuer.answers.size() == 1 else null
		_issuer.answers.clear()
		if answer == null or answer.hits.size() != 1:
			taken[BearerId.HERO_SLOTS] += 1
			continue
		taken[answer.hits[0].receiver.slot] += 1
	return taken


func _assert_shares(taken: PackedInt32Array, blows: int, standing: Array[int], low: float,
		high: float, side: String) -> void:
	assert_eq(taken[BearerId.HERO_SLOTS], 0, "%s: every blow fell on one hero" % side)
	for slot: int in BearerId.HERO_SLOTS:
		var share: float = float(taken[slot]) / blows
		if standing.has(slot):
			assert_ge(share, low, "%s: slot %d took %.4f" % [side, slot, share])
			assert_le(share, high, "%s: slot %d took %.4f" % [side, slot, share])
		else:
			assert_eq(taken[slot], 0, "%s: none falls on slot %d, Down" % [side, slot])


# ---- AC-18 (rule 14): an even share from in front or behind ----

func test_ac18_from_in_front_each_hero_takes_22_to_28_percent() -> void:
	var taken: PackedInt32Array = _land(AC18_BLOWS, ONE_METRE, FACE_SOUTH)

	var all_four: Array[int] = [ALDITH, CORM, WENNA, TOBIN]
	_assert_shares(taken, AC18_BLOWS, all_four, AC18_LOW, AC18_HIGH, "in front")
	assert_eq(_rig.receivers.harm_calls.size(), 0, "harm 0 calls no take harm")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac18_from_directly_behind_each_hero_takes_22_to_28_percent() -> void:
	var taken: PackedInt32Array = _land(AC18_BLOWS, -ONE_METRE, FACE_NORTH)

	var all_four: Array[int] = [ALDITH, CORM, WENNA, TOBIN]
	_assert_shares(taken, AC18_BLOWS, all_four, AC18_LOW, AC18_HIGH, "behind")
	assert_eq(_rig.receivers.harm_calls.size(), 0, "harm 0 calls no take harm")
	assert_eq(_rig.faults(), PackedStringArray())


# ---- AC-20 (rule 14, formula 2): none falls on the Down ----

func test_ac20_with_aldith_down_none_falls_on_her_and_the_others_take_29_to_38_percent() -> void:
	_rig.receivers.set_health(BearerId.hero(ALDITH), 0)

	var taken: PackedInt32Array = _land(AC20_BLOWS, ONE_METRE, FACE_SOUTH)

	var three: Array[int] = [CORM, WENNA, TOBIN]
	_assert_shares(taken, AC20_BLOWS, three, AC20_LOW, AC20_HIGH, "Aldith Down")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac20_with_three_heroes_down_every_blow_falls_on_the_fourth() -> void:
	for slot: int in [ALDITH, CORM, TOBIN]:
		_rig.receivers.set_health(BearerId.hero(slot), 0)

	var taken: PackedInt32Array = _land(AC20_BLOWS, ONE_METRE, FACE_SOUTH)

	assert_eq(taken[WENNA], AC20_BLOWS, "every blow on Wenna")
	assert_eq(taken[BearerId.HERO_SLOTS], 0, "no blow touched nobody")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac20_with_all_four_down_the_party_is_not_touched_and_the_strike_goes_on() -> void:
	var rig: HitsRig = HitsRig.new()
	rig.first_party(0)
	rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var named: Array[BearerId] = [BearerId.party(), _wolf]
	var blow: Strike = HitsStrikes.direct(named, issuer)
	blow.harm_low = 0
	blow.harm_high = 0
	blow.falls_on = Strike.FallsOn.ONE

	rig.hits.strike(blow)

	if assert_eq(issuer.answers.size(), 1, "one answer"):
		var answer: StrikeAnswer = issuer.answers[0]
		assert_true(answer.touched, "the stand-in was touched")
		if assert_eq(answer.hits.size(), 1, "the party is not touched"):
			assert_eq(answer.hits[0].receiver.describe(), _wolf.describe(), "the strike goes on to the stand-in")
	assert_eq(rig.cover.asks, 0, "no hero can be chosen: cover is not asked")
	assert_eq(rig.chance.ints_drawn, 1, "only the stand-in's quality roll: no pick is drawn (rule 14)")
	assert_eq(rig.faults(), PackedStringArray())
	rig.release()


# ---- Lead ruling 2 (2026-12-14) on story 022: a party with no Standing hero takes no place ----
# Rule 14: "If no hero is Standing the party is not touched at all", so with `most_receivers` 1 a
# reach or a burst passes over that party and takes the creature behind it. The world strikes
# (rule 3: it harms both sides). The party stands at the origin, the stand-in 1 m north of it.

func test_ruling_2_a_reach_passes_over_a_party_with_nobody_standing_and_takes_the_creature_behind() -> void:
	var rig: HitsRig = _all_down_rig()
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.reach(issuer)
	HitsStrikes.sides_for(blow)
	blow.feet = Vector3(0.0, 0.0, ONE_METRE)
	blow.facing = FACE_NORTH
	blow.most_receivers = 1

	rig.hits.strike(blow)

	_assert_only_the_creature(rig, issuer, "reach")
	rig.release()


func test_ruling_2_a_burst_passes_over_a_party_with_nobody_standing_and_takes_the_creature_behind() -> void:
	var rig: HitsRig = _all_down_rig()
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.burst(Vector3(0.0, 1.0, 0.5), 2.0 * ONE_METRE, issuer)
	blow.most_receivers = 1

	rig.hits.strike(blow)

	_assert_only_the_creature(rig, issuer, "burst")
	rig.release()


func _all_down_rig() -> HitsRig:
	var rig: HitsRig = HitsRig.new()
	rig.first_party(0)
	rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	rig.registry.set_body(_wolf, Vector3(0.0, 0.0, -ONE_METRE), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	return rig


func _assert_only_the_creature(rig: HitsRig, issuer: RecordingStrikeIssuer, shape: String) -> void:
	if assert_eq(issuer.answers.size(), 1, "%s: one answer" % shape):
		var answer: StrikeAnswer = issuer.answers[0]
		assert_true(answer.touched, "%s: the creature behind was touched" % shape)
		if assert_eq(answer.hits.size(), 1, "%s: one hit" % shape):
			assert_eq(answer.hits[0].receiver.describe(), _wolf.describe(),
					"%s: the creature is taken, not the party" % shape)
	assert_eq(rig.cover.asks, 0, "%s: no hero can be chosen: cover is not asked" % shape)
	assert_eq(rig.faults(), PackedStringArray())

## Hits story 023 (TR-hits-012): a solid blow pushes the party once, away from the striker, and a
## blow of no harm still jolts and pushes (GDD rules 17, 21, 22; AC-33, AC-27; ADR-0010 Decision
## 11: a push is `PushSink.push(bearer, direction, speed)`; ADR-0018 Decision 6: `party_push` is
## handed in by `bind_actors`).
##
## Hits runs over a real `MoverRegistry` and `FakeWorldQuery` (open ground). Party movement and
## camera is not built, so its push receiver is the `RecordingPushSink` the rig binds: what Hits
## hands it, in order, is Hits' half of rule 22. How the party is then carried (Movement's rule 15:
## the faster push stands, an equal one replaces) is Movement's, and is noted as a lead ruling in
## the story. Chance is `FixedChance`: draws run hero pick, quality, harm (ADR-0018 Decision 5).
extends "res://tests/support/test_case.gd"

const CORM: int = HitsRig.CORM
## The striking stand-ins' numbers.
const WOLF: int = 1
const SECOND_WOLF: int = 2
const STAND_IN_HEALTH: int = 100
const HERO_HEALTH: int = 30
## The party's body height (Party movement and camera, rule 1).
const PARTY_HEIGHT: float = 1.8
## The stand-in's distance due north of the party, middle to middle, metres.
const NORTH: float = 1.0
## AC-33's pushes, m/s.
const PUSH_6: float = 6.0
const PUSH_3: float = 3.0
## AC-27's push, m/s, and jolt.
const PUSH_4: float = 4.0
const JOLT_50: int = 50
## The engine notes' tolerance on a push's direction, degrees.
const DIRECTION_TOLERANCE_DEG: float = 1.0
## Quality rolls against the starting `glance_line` 20 and `telling_line` 95 (rule 15).
const ROLL_SOLID: int = 50
const ROLL_GLANCING: int = 1
## The default strike's harm roll (HitsStrikes.HARM).
const HARM_ROLL: int = HitsStrikes.HARM
## Facing PI looks along +Z (south). The party stands at the origin; north is -Z.
const FACE_SOUTH: float = PI
## Due south, flat: away from a striker due north.
const SOUTH: Vector3 = Vector3(0.0, 0.0, 1.0)
## One world step for a shot, seconds.
const STEP: float = 1.0 / 60.0

var _rig: HitsRig
var _issuer: RecordingStrikeIssuer
var _wolf: BearerId


func before_each() -> void:
	_rig = HitsRig.new()
	_rig.first_party(HERO_HEALTH)
	for slot: int in BearerId.HERO_SLOTS:
		_rig.stats.set_stat(BearerId.hero(slot), Hits.STAT_FOOTING, HitsStrikes.tuning().hero_footing)
	_rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	_wolf = BearerId.for_creature(WOLF)
	_rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	_rig.registry.set_body(_wolf, Vector3(0.0, 0.0, -NORTH), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	_issuer = RecordingStrikeIssuer.new()


func after_each() -> void:
	_rig.release()
	_rig = null


## The stand-in `striker`'s reach on the party: at its feet in the registry, facing south.
func _creature_reach(striker: BearerId, push: float) -> Strike:
	var blow: Strike = HitsStrikes.reach(_issuer)
	blow.striker = striker
	HitsStrikes.sides_for(blow)
	blow.striker_radius = HitsStrikes.STAND_IN_RADIUS
	blow.feet = _rig.registry.feet_of(striker)
	blow.facing = FACE_SOUTH
	blow.push = push
	return blow


## Asserts the push at `at` is the party's, flat, due south to within 1 degree, at `speed`.
func _assert_party_push(at: int, speed: float, what: String) -> void:
	var push: Array = _rig.party_push.pushes[at]
	var bearer: BearerId = push[0]
	var direction: Vector3 = push[1]
	assert_eq(bearer.describe(), BearerId.party().describe(), "%s: the party's body is pushed" % what)
	assert_almost_eq(direction.y, 0.0, 0.0001, "%s: flat along the ground" % what)
	assert_almost_eq(direction.length(), 1.0, 0.0001, "%s: unit length" % what)
	assert_le(rad_to_deg(direction.angle_to(SOUTH)), DIRECTION_TOLERANCE_DEG,
			"%s: due south, away from the striker" % what)
	assert_almost_eq(push[2], speed, 0.0001, "%s: the strike's push speed" % what)


# ---- AC-33 (rule 22): one push, away from the striker; none when glancing; one for four ----

func test_ac33_a_solid_blow_from_due_north_pushes_the_party_once_due_south_at_6() -> void:
	_rig.chance.ints.assign([CORM, ROLL_SOLID, HARM_ROLL])

	_rig.hits.strike(_creature_reach(_wolf, PUSH_6))

	if assert_eq(_rig.party_push.pushes.size(), 1, "one push"):
		_assert_party_push(0, PUSH_6, "solid")
	if assert_eq(_issuer.answers.size(), 1) and assert_eq(_issuer.answers[0].hits.size(), 1):
		var hit: HitResult = _issuer.answers[0].hits[0]
		assert_eq(hit.quality, HitResult.Quality.SOLID)
		assert_true(hit.pushed, "the hit reports the push")
	var kept: Array[HitAccount] = []
	_rig.hits.accounts(kept)
	if assert_eq(kept.size(), 1):
		assert_almost_eq(kept[0].push_speed, PUSH_6, 0.0001, "the account shows the push given")
	assert_eq(_rig.creature_push.pushes.size(), 0, "no creature is pushed")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac33_a_glancing_blow_does_not_push() -> void:
	_rig.chance.ints.assign([CORM, ROLL_GLANCING, HARM_ROLL])

	_rig.hits.strike(_creature_reach(_wolf, PUSH_6))

	assert_eq(_rig.party_push.pushes.size(), 0, "glancing: none")
	if assert_eq(_issuer.answers.size(), 1) and assert_eq(_issuer.answers[0].hits.size(), 1):
		var hit: HitResult = _issuer.answers[0].hits[0]
		assert_eq(hit.quality, HitResult.Quality.GLANCING)
		assert_false(hit.pushed, "the hit reports no push")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac33_a_blow_on_all_that_lands_on_four_heroes_pushes_the_party_once() -> void:
	var blow: Strike = _creature_reach(_wolf, PUSH_6)
	blow.falls_on = Strike.FallsOn.ALL
	_rig.chance.ints.assign([ROLL_SOLID, HARM_ROLL, ROLL_SOLID, HARM_ROLL, ROLL_SOLID, HARM_ROLL,
			ROLL_SOLID, HARM_ROLL])

	_rig.hits.strike(blow)

	if assert_eq(_issuer.answers.size(), 1):
		var hits: Array[HitResult] = _issuer.answers[0].hits
		assert_eq(hits.size(), BearerId.HERO_SLOTS, "four heroes take the blow")
		for hit: HitResult in hits:
			assert_eq(hit.quality, HitResult.Quality.SOLID)
			assert_true(hit.pushed, "each hero's hit reports the party's push")
	if assert_eq(_rig.party_push.pushes.size(), 1, "one push on the party's one body"):
		_assert_party_push(0, PUSH_6, "all")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac33_two_solid_strikes_in_one_frame_hand_both_pushes_in_order() -> void:
	var second: BearerId = BearerId.for_creature(SECOND_WOLF)
	_rig.receivers.set_health(second, STAND_IN_HEALTH)
	_rig.registry.set_body(second, Vector3(0.0, 0.0, -NORTH * 2.0), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	var far: Strike = _creature_reach(second, PUSH_3)
	far.reach_range = HitsStrikes.REACH_RANGE + NORTH
	_rig.chance.ints.assign([CORM, ROLL_SOLID, HARM_ROLL, CORM, ROLL_SOLID, HARM_ROLL])

	_rig.hits.strike(_creature_reach(_wolf, PUSH_6))
	_rig.hits.strike(far)

	if assert_eq(_rig.party_push.pushes.size(), 2, "both pushes reach Movement"):
		_assert_party_push(0, PUSH_6, "first")
		_assert_party_push(1, PUSH_3, "second, after the first")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac33_a_second_push_of_6_is_handed_after_the_first() -> void:
	_rig.chance.ints.assign([CORM, ROLL_SOLID, HARM_ROLL, CORM, ROLL_SOLID, HARM_ROLL])

	_rig.hits.strike(_creature_reach(_wolf, PUSH_6))
	_rig.hits.strike(_creature_reach(_wolf, PUSH_6))

	if assert_eq(_rig.party_push.pushes.size(), 2, "both pushes reach Movement, in order"):
		_assert_party_push(0, PUSH_6, "first")
		_assert_party_push(1, PUSH_6, "second")
	assert_eq(_rig.faults(), PackedStringArray())


# ---- AC-27 (rules 17 and 21): no harm, still jolts and pushes ----

func test_ac27_a_blow_of_high_harm_0_calls_no_take_harm_but_staggers_corm_and_pushes() -> void:
	var blow: Strike = _creature_reach(_wolf, PUSH_4)
	blow.harm_low = 0
	blow.harm_high = 0
	blow.jolt = JOLT_50
	_rig.chance.ints.assign([CORM, ROLL_SOLID, 0])
	var staggered: Array[String] = []
	_rig.hits.staggered.connect(func(receiver: BearerId) -> void: staggered.append(receiver.describe()))

	_rig.hits.strike(blow)

	assert_eq(_rig.receivers.harm_calls.size(), 0, "\"change health\" is not called")
	assert_eq(staggered, [BearerId.hero(CORM).describe()] as Array[String], "Corm is staggered")
	if assert_eq(_rig.party_push.pushes.size(), 1, "the party is pushed"):
		_assert_party_push(0, PUSH_4, "harm 0")
	if assert_eq(_issuer.answers.size(), 1) and assert_eq(_issuer.answers[0].hits.size(), 1):
		var hit: HitResult = _issuer.answers[0].hits[0]
		assert_eq(hit.receiver.describe(), BearerId.hero(CORM).describe())
		assert_eq(hit.quality, HitResult.Quality.SOLID)
		assert_eq(hit.harm_worked, 0)
		assert_true(hit.staggered)
		assert_true(hit.pushed)
	assert_eq(_rig.faults(), PackedStringArray())


# ---- Rule 22's sources beyond the ACs: a shot, a creature, and no push ----

func test_a_shot_pushes_the_party_along_the_way_it_flew_in() -> void:
	var start: Vector3 = Vector3(0.0, 1.0, -NORTH * 3.0)
	var blow: Strike = HitsStrikes.shot(start, Vector3(0.0, -0.1, 1.0), _issuer, _wolf)
	blow.push = PUSH_6
	_rig.chance.ints.assign([CORM, ROLL_SOLID, HARM_ROLL])
	_rig.hits.strike(blow)
	var writer: ClockWriter = ClockWriter.new(_rig.clocks)
	var steps: int = 0
	while _issuer.answers.is_empty() and steps < 60:
		writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		_rig.hits.step_shots(_rig.clocks)
		steps += 1

	if assert_eq(_issuer.answers.size(), 1, "the shot lands"):
		assert_eq(_issuer.answers[0].hits.size(), 1, "on the party")
	if assert_eq(_rig.party_push.pushes.size(), 1, "one push"):
		_assert_party_push(0, PUSH_6, "shot")
	assert_eq(_rig.faults(), PackedStringArray())


func test_a_heros_reach_pushes_the_creature_away_from_the_party() -> void:
	var blow: Strike = HitsStrikes.reach(_issuer)
	blow.striker = BearerId.hero(CORM)
	HitsStrikes.sides_for(blow)
	blow.feet = Vector3.ZERO
	blow.facing = 0.0
	blow.push = PUSH_3
	_rig.chance.ints.assign([ROLL_SOLID, HARM_ROLL])

	_rig.hits.strike(blow)

	assert_eq(_rig.party_push.pushes.size(), 0, "the party is not pushed by its own blow")
	if assert_eq(_rig.creature_push.pushes.size(), 1, "Creature behaviour is told"):
		var push: Array = _rig.creature_push.pushes[0]
		assert_eq((push[0] as BearerId).describe(), _wolf.describe())
		assert_le(rad_to_deg((push[1] as Vector3).angle_to(-SOUTH)), DIRECTION_TOLERANCE_DEG, "due north")
		assert_almost_eq(push[2], PUSH_3, 0.0001)
	assert_eq(_rig.faults(), PackedStringArray())


func test_a_strike_with_push_0_pushes_nothing() -> void:
	_rig.chance.ints.assign([CORM, ROLL_SOLID, HARM_ROLL])

	_rig.hits.strike(_creature_reach(_wolf, 0.0))

	assert_eq(_rig.party_push.pushes.size(), 0)
	if assert_eq(_issuer.answers.size(), 1) and assert_eq(_issuer.answers[0].hits.size(), 1):
		assert_false(_issuer.answers[0].hits[0].pushed)
	assert_eq(_rig.faults(), PackedStringArray())

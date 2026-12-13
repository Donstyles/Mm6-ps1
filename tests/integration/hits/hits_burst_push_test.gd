## Hits story 028 (TR-hits-012): a burst pushes what it lands on from its centre toward the
## receiver's middle, flat, and not at all with the centre within `bearing_dead_zone` of that middle
## (GDD rule 22; AC-51; ADR-0010 Decision 11: a push is `PushSink.push(bearer, direction, speed)`;
## ADR-0018 Decision 6: `creature_push` and `party_push` are handed by `bind_actors`).
##
## Creature behaviour and Party movement are not built: their push sinks are the rig's
## `RecordingPushSink`s, and "reported" is what they receive. Story 023's lead ruling 3: the party
## is covered as well as a creature. The dead zone is measured flat (see the story's notes).
extends "res://tests/support/test_case.gd"

const WOLF: int = 1
const STAND_IN_HEALTH: int = 100
const HERO_HEALTH: int = 30
## The party body's height, metres.
const PARTY_HEIGHT: float = 1.8
## AC-51's push, m/s.
const PUSH_4: float = 4.0
## AC-51's two distances from the middle, metres: inside and outside `bearing_dead_zone` (0.2).
const INSIDE: float = 0.1
const OUTSIDE: float = 0.3
## How far past the knob the just-inside and just-outside cases sit, metres.
const NEAR_EDGE: float = 0.01
## A burst wide enough to take the receiver whatever the offset.
const RADIUS: float = 2.0
## The flat way from the centre to the middle in the off-axis cases (a 3-4-5 triangle).
const WAY: Vector3 = Vector3(0.6, 0.0, 0.8)
const ROLL_SOLID: int = 50
const HARM_ROLL: int = HitsStrikes.HARM
const PICK_FIRST: int = 0
const DIRECTION_TOLERANCE: float = 0.0001
## Where the creature stands, and where the party does.
const WOLF_FEET: Vector3 = Vector3(1.0, 0.0, -2.0)
const PARTY_FEET: Vector3 = Vector3(-1.0, 0.0, 2.0)
## The striker of a burst on the party, far from it.
const FAR: Vector3 = Vector3(20.0, 0.0, 20.0)

var _rig: HitsRig
var _wolf: BearerId


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_rig.first_party(HERO_HEALTH)
	_wolf = BearerId.for_creature(WOLF)
	_rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	_rig.receivers.set_side(_wolf, HitsStrikes.SIDE_HOSTILE)


func after_each() -> void:
	_rig.release()
	_rig = null
	super()


func _wolf_middle() -> Vector3:
	return WOLF_FEET + Vector3.UP * HitsStrikes.STAND_IN_HEIGHT * 0.5


func _party_middle() -> Vector3:
	return PARTY_FEET + Vector3.UP * PARTY_HEIGHT * 0.5


# A hero's burst on the creature with the centre `offset` from its middle.
func _burst_on_wolf(offset: Vector3) -> HitResult:
	_rig.registry.set_body(_wolf, WOLF_FEET, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.chance.ints.assign([ROLL_SOLID, HARM_ROLL])
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.burst(_wolf_middle() + offset, RADIUS, issuer, BearerId.hero(HitsRig.ALDITH))
	blow.push = PUSH_4
	_rig.hits.strike(blow)
	if assert_eq(issuer.answers.size(), 1, "one answer") and assert_eq(issuer.answers[0].hits.size(), 1, "one hit"):
		var hit: HitResult = issuer.answers[0].hits[0]
		assert_eq(hit.quality, HitResult.Quality.SOLID, "it lands solid")
		return hit
	return null


# A creature's burst on the party (`falls_on`), the centre `offset` from the party body's middle.
func _burst_on_party(offset: Vector3, falls_on: Strike.FallsOn) -> Array[HitResult]:
	_rig.registry.set_body(BearerId.party(), PARTY_FEET, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	_rig.registry.set_body(_wolf, FAR, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	if falls_on == Strike.FallsOn.ONE:
		_rig.chance.ints.assign([PICK_FIRST, ROLL_SOLID, HARM_ROLL])
	else:
		# `all`: each Standing hero rolls its own quality and harm, in slot order.
		_rig.chance.ints.clear()
		for slot: int in BearerId.HERO_SLOTS:
			_rig.chance.ints.append_array([ROLL_SOLID, HARM_ROLL])
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.burst(_party_middle() + offset, RADIUS, issuer, _wolf)
	blow.push = PUSH_4
	blow.falls_on = falls_on
	_rig.hits.strike(blow)
	var hits: Array[HitResult] = []
	if assert_eq(issuer.answers.size(), 1, "one answer"):
		hits.assign(issuer.answers[0].hits)
	return hits


func _assert_one_push(sink: RecordingPushSink, bearer: BearerId, way: Vector3, what: String) -> void:
	if assert_eq(sink.pushes.size(), 1, "%s: one push reported" % what):
		var push: Array = sink.pushes[0]
		assert_eq((push[0] as BearerId).describe(), bearer.describe(), "%s: on %s" % [what, bearer.describe()])
		var direction: Vector3 = push[1]
		assert_le(direction.distance_to(way), DIRECTION_TOLERANCE,
				"%s: from the centre to the middle %s, got %s" % [what, way, direction])
		assert_almost_eq(push[2], PUSH_4, DIRECTION_TOLERANCE, "%s: at 4 m/s" % what)


func assert_gt_zero(value: int) -> void:
	assert_ge(value, 1, "the harm taken is more than 0")


# ---- AC-51 (rule 22): a creature ----

func test_ac51_a_burst_centred_0_1_m_from_a_creature_middle_pushes_nothing() -> void:
	var hit: HitResult = _burst_on_wolf(Vector3(INSIDE, 0.0, 0.0))
	assert_eq(_rig.creature_push.pushes.size(), 0, "no push is reported")
	if hit != null:
		assert_false(hit.pushed, "the hit reports no push")
		assert_eq(hit.harm_taken, HARM_ROLL, "the blow still harms")


func test_ac51_a_burst_centred_0_3_m_from_a_creature_middle_pushes_it_from_the_centre() -> void:
	var hit: HitResult = _burst_on_wolf(-WAY * OUTSIDE)
	_assert_one_push(_rig.creature_push, _wolf, WAY, "0.3 m")
	if hit != null:
		assert_true(hit.pushed, "the hit reports the push")
	var kept: Array[HitAccount] = []
	_rig.hits.accounts(kept)
	if assert_eq(kept.size(), 1, "one account"):
		assert_almost_eq(kept[0].push_speed, PUSH_4, DIRECTION_TOLERANCE, "the account shows the push")
	assert_eq(_rig.party_push.pushes.size(), 0, "the party is not pushed")


func test_just_inside_the_dead_zone_knob_pushes_nothing() -> void:
	_burst_on_wolf(-WAY * (HitsStrikes.tuning().bearing_dead_zone - NEAR_EDGE))
	assert_eq(_rig.creature_push.pushes.size(), 0, "just inside: no push")


func test_just_outside_the_dead_zone_knob_pushes() -> void:
	_burst_on_wolf(-WAY * (HitsStrikes.tuning().bearing_dead_zone + NEAR_EDGE))
	_assert_one_push(_rig.creature_push, _wolf, WAY, "just outside")


func test_a_burst_straight_above_the_middle_is_measured_flat_and_pushes_nothing() -> void:
	_burst_on_wolf(Vector3(INSIDE, OUTSIDE, 0.0))
	assert_eq(_rig.creature_push.pushes.size(), 0, "0.1 m off flat, 0.3 m up: no push")


# ---- Story 023's ruling 3: the party ----

func test_a_burst_centred_0_1_m_from_the_party_body_middle_pushes_nothing() -> void:
	var hits: Array[HitResult] = _burst_on_party(Vector3(0.0, 0.0, INSIDE), Strike.FallsOn.ONE)
	assert_eq(_rig.party_push.pushes.size(), 0, "no push on the party")
	if assert_eq(hits.size(), 1, "one hero hit"):
		assert_false(hits[0].pushed, "the hit reports no push")
		assert_eq(_rig.receivers.harm_calls.size(), 1, "the hero is still harmed")
		assert_gt_zero(hits[0].harm_taken)


func test_a_burst_centred_0_3_m_from_the_party_body_middle_pushes_the_party_once() -> void:
	var hits: Array[HitResult] = _burst_on_party(-WAY * OUTSIDE, Strike.FallsOn.ALL)
	_assert_one_push(_rig.party_push, BearerId.party(), WAY, "the party")
	if assert_eq(hits.size(), 4, "four hero hits"):
		for hit: HitResult in hits:
			assert_true(hit.pushed, "%s's hit reports the push" % hit.receiver.describe())
	assert_eq(_rig.creature_push.pushes.size(), 0, "no creature is pushed")

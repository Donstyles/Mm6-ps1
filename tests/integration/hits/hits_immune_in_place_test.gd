## Hits story 016 (TR-hits-011): in a test place a hero's blow with jolt 100 and push 8 m/s lands on
## a stand-in immune to `bodily`; it is reported landed and immune with harm 0, "take harm" is not
## called, the stand-in is neither staggered nor pushed, and no whiff is announced (GDD rule 18;
## AC-28; ADR-0018 Decision 4; ADR-0010 Decision 11: "not pushed" is no `PushSink.push` call).
## Hits runs over a real `PhysicsWorldQuery` and `MoverRegistry` in `HitsTestPlace`; Corm strikes
## with the AC preamble's default reach from the party's body at the open station, facing north.
extends "res://tests/support/test_case.gd"

const CORM: int = HitsRig.CORM
const WOLF: int = 1
const STAND_IN_HEALTH: int = 100
const HERO_HEALTH: int = 30
const PARTY_HEIGHT: float = 1.8
## The stand-in 1 m ahead, within reach.
const ONE_METRE: float = 1.0
## AC-28: the blow's jolt and push.
const JOLT: int = 100
const PUSH: float = 8.0
## The stand-in's footing: under the jolt, so the blow would stagger it were it not immune.
const FOOTING: int = 10
## A solid quality roll, then the harm, for the control.
const QUALITY_SOLID: int = 50

var _place: HitsTestPlace
var _rig: HitsRig
var _issuer: RecordingStrikeIssuer
var _wolf: BearerId
var _whiffs: Array[Strike] = []
var _staggered: Array[BearerId] = []


func before_each() -> void:
	_place = HitsTestPlace.new()
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, _place.query)
	_place.setup(_rig.registry, Log.new(_rig.log_sink))
	_rig.first_party(HERO_HEALTH)
	_rig.next_frame()
	_rig.chance.ints.assign([QUALITY_SOLID, HitsStrikes.HARM])
	_rig.registry.set_body(BearerId.party(), HitsTestPlace.OPEN, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	_wolf = BearerId.for_creature(WOLF)
	_rig.registry.set_body(_wolf, HitsTestPlace.at(HitsTestPlace.OPEN, ONE_METRE),
			HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	_rig.stats.set_stat(_wolf, Hits.STAT_FOOTING, FOOTING)
	_issuer = RecordingStrikeIssuer.new()
	_whiffs.clear()
	_staggered.clear()
	_rig.hits.whiffed.connect(_on_whiffed)
	_rig.hits.staggered.connect(_on_staggered)


func after_each() -> void:
	_rig.release()
	_rig = null
	_place.free_all()
	_place = null


func _on_whiffed(blow: Strike) -> void:
	_whiffs.append(blow)


func _on_staggered(receiver: BearerId) -> void:
	_staggered.append(receiver)


func _strike() -> StrikeAnswer:
	var blow: Strike = HitsStrikes.reach(_issuer)
	blow.striker = BearerId.hero(CORM)
	blow.feet = HitsTestPlace.OPEN
	blow.facing = 0.0
	blow.jolt = JOLT
	blow.push = PUSH
	_rig.hits.strike(blow)
	if not assert_eq(_issuer.answers.size(), 1, "one answer"):
		return StrikeAnswer.new()
	return _issuer.answers[0]


func test_ac28_a_blow_on_a_stand_in_immune_to_bodily_lands_for_nothing() -> void:
	_rig.receivers.set_immune(_wolf, HitsStrikes.KIND)

	var answer: StrikeAnswer = _strike()

	assert_true(answer.touched, "landed")
	if assert_eq(answer.hits.size(), 1):
		var hit: HitResult = answer.hits[0]
		assert_eq(hit.receiver.describe(), _wolf.describe())
		assert_true(hit.immune, "reported immune")
		assert_eq(hit.harm_worked, 0)
		assert_eq(hit.harm_taken, 0)
		assert_false(hit.staggered)
		assert_false(hit.pushed)
	assert_eq(_rig.receivers.harm_calls.size(), 0, "take harm is not called")
	assert_eq(_staggered.size(), 0, "not staggered")
	assert_eq(_rig.creature_push.pushes.size(), 0, "not pushed")
	assert_eq(_whiffs.size(), 0, "no whiff")
	assert_eq(_rig.faults(), PackedStringArray())


func test_the_same_blow_on_a_stand_in_not_immune_harms_and_staggers_it() -> void:
	var answer: StrikeAnswer = _strike()

	assert_false(answer.hits[0].immune)
	assert_eq(_rig.receivers.harm_calls.size(), 1, "the control: take harm is called")
	assert_eq(_staggered.size(), 1, "the control: jolt 100 over footing 10 staggers")

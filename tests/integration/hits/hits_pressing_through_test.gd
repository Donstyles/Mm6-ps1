## Hits story 024 (TR-hits-003): when the party presses through a stand-in creature, so that their
## middles are 0.3 m apart, a hero's reach hits it whichever way the party faces, directly away
## included (GDD rule 7; formula 1: "A striker standing inside the receiver's body passes the
## distance and angle tests whatever its facing"; AC-08; ADR-0010 Decision 8: bodies may overlap
## in the registry while the party presses through).
## Hits runs over a real `PhysicsWorldQuery` and `MoverRegistry` in `HitsTestPlace`'s open station.
## How the party comes to press through is Movement's (`clip_move` with `shove_factor`), not built
## yet, so the bodies are set overlapping in the registry, which is the state that pressing through
## leaves.
extends "res://tests/support/test_case.gd"

## The striking hero.
const CORM: int = HitsRig.CORM
## The stand-in's number.
const WOLF: int = 1
## AC preamble: a stand-in creature's health.
const STAND_IN_HEALTH: int = 100
## Enough health that no hero goes down.
const HERO_HEALTH: int = 30
## The party's body height: Party movement and camera's (GDD rule 4).
const PARTY_HEIGHT: float = 1.8
## AC-08: the middles' distance while pressing through, metres.
const PRESSED: float = 0.3
## Bodies that only overlap at their edges (0.4 + 0.35 is 0.75 m): the striker is outside the
## stand-in's body, so formula 1's angle test holds and a creature directly behind is not hit.
const EDGES_OVERLAP: float = 0.7
## Supplied rolls: quality 50 (solid), then harm 10 (the strike's 10 to 10).
const QUALITY_SOLID: int = 50
## The ways the party faces, as eighths of a turn.
const FACINGS: int = 8

var _place: HitsTestPlace
var _rig: HitsRig
var _issuer: RecordingStrikeIssuer
var _wolf: BearerId


func before_each() -> void:
	_place = HitsTestPlace.new()
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, _place.query)
	_place.setup(_rig.registry, Log.new(_rig.log_sink))
	_rig.first_party(HERO_HEALTH)
	_rig.chance.ints.assign([QUALITY_SOLID, HitsStrikes.HARM])
	_rig.registry.set_body(BearerId.party(), HitsTestPlace.OPEN, HitsStrikes.PARTY_BODY_RADIUS,
			PARTY_HEIGHT)
	_wolf = BearerId.for_creature(WOLF)
	_rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	_rig.receivers.set_side(_wolf, &"hostile")
	_issuer = RecordingStrikeIssuer.new()


func after_each() -> void:
	_rig.release()
	_rig = null
	_place.free_all()
	_place = null


## Puts the stand-in `distance` metres from the party's middle, directly behind a party facing
## `facing` (radians; 0 looks north, along -Z), and has Corm strike with the default reach that
## way. Returns the answer.
func _strike_facing_away(facing: float, distance: float) -> StrikeAnswer:
	var forward: Vector3 = Vector3(-sin(facing), 0.0, -cos(facing))
	_rig.registry.set_body(_wolf, HitsTestPlace.OPEN - forward * distance, HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	_issuer.answers.clear()
	_rig.next_frame()
	var blow: Strike = HitsStrikes.reach(_issuer)
	blow.striker = BearerId.hero(CORM)
	blow.feet = HitsTestPlace.OPEN
	blow.facing = facing
	_rig.hits.strike(blow)
	if not assert_eq(_issuer.answers.size(), 1, "one answer"):
		return StrikeAnswer.new()
	return _issuer.answers[0]


func test_ac08_pressing_through_facing_directly_away_the_creature_is_hit() -> void:
	var answer: StrikeAnswer = _strike_facing_away(0.0, PRESSED)

	assert_true(answer.touched, "the creature is hit")
	if assert_eq(answer.hits.size(), 1):
		assert_eq(answer.hits[0].receiver.describe(), _wolf.describe())
		assert_eq(answer.hits[0].quality, HitResult.Quality.SOLID)
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac08_pressing_through_the_creature_is_hit_whichever_way_the_party_faces() -> void:
	for eighth: int in FACINGS:
		var facing: float = TAU * eighth / FACINGS
		var answer: StrikeAnswer = _strike_facing_away(facing, PRESSED)
		assert_true(answer.touched, "facing %d eighths: the creature is hit" % eighth)
	assert_eq(_rig.faults(), PackedStringArray())


func test_bodies_overlapping_only_at_their_edges_keep_the_angle_test_behind() -> void:
	var answer: StrikeAnswer = _strike_facing_away(0.0, EDGES_OVERLAP)

	assert_false(answer.touched, "outside the stand-in's body, a creature behind is not hit")
	assert_eq(_rig.faults(), PackedStringArray())

## Hits story 013 (TR-hits-003, TR-hits-007, TR-hits-001): in a test place a reach misses a
## stand-in above its height band, behind a wall, in a pit and marked untouchable, and one
## stand-in never hides another, because bodies are not in the engine (GDD rules 2, 7, 11; AC-06,
## AC-07, AC-02; Edge Cases, "Touching"; ADR-0010 Decisions 8 and 10; ADR-0018 Decision 4).
## Hits runs over a real `PhysicsWorldQuery` and `MoverRegistry` in `HitsTestPlace`; the party
## stands at a station facing north and Corm strikes with the AC preamble's default reach.
extends "res://tests/support/test_case.gd"

## The striking hero.
const CORM: int = HitsRig.CORM
## The stand-ins' numbers, in bearer order.
const WOLF: int = 1
const PUP: int = 2
## AC preamble: a stand-in creature's health.
const STAND_IN_HEALTH: int = 100
## Enough health that no hero goes down.
const HERO_HEALTH: int = 30
## The party's body height: Party movement and camera's (GDD rule 4).
const PARTY_HEIGHT: float = 1.8
## AC-06 and AC-07: the stand-in's distance on the flat from the party's middle, metres.
const ONE_METRE: float = 1.0
## AC-07's second case: the stand-in behind, metres (formula 1's example distance, in reach),
## so that a second stand-in can stand between at `ONE_METRE`.
const BEHIND: float = 1.9
## The pit's stand-in: 2 m north, inside the pit's opening and within reach on the flat.
const PIT_DISTANCE: float = 2.0
## Supplied rolls per hit, for up to two hits: a quality roll of 50 (solid), then harm 10 (the
## strike's 10 to 10).
const QUALITY_SOLID: int = 50

var _place: HitsTestPlace
var _rig: HitsRig
var _issuer: RecordingStrikeIssuer
var _whiffs: Array[Strike] = []


func before_each() -> void:
	_place = HitsTestPlace.new()
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, _place.query)
	_place.setup(_rig.registry, Log.new(_rig.log_sink))
	_rig.first_party(HERO_HEALTH)
	_rig.chance.ints.assign([QUALITY_SOLID, HitsStrikes.HARM, QUALITY_SOLID, HitsStrikes.HARM])
	_issuer = RecordingStrikeIssuer.new()
	_whiffs.clear()
	_rig.hits.whiffed.connect(_on_whiffed)


func after_each() -> void:
	_rig.release()
	_rig = null
	_place.free_all()
	_place = null


func _on_whiffed(blow: Strike) -> void:
	_whiffs.append(blow)


## The party's body at `station`, facing north.
func _party_at(station: Vector3) -> void:
	_rig.registry.set_body(BearerId.party(), station, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)


## A stand-in creature (AC preamble: radius 0.35, height 1.6, side `hostile`) with its feet at
## `feet`.
func _stand_in(number: int, feet: Vector3) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_rig.registry.set_body(id, feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.receivers.set_health(id, STAND_IN_HEALTH)
	_rig.receivers.set_side(id, &"hostile")
	return id


## Corm's default reach from the party's body at `station`, facing north (facing 0).
func _strike_from(station: Vector3, most: int = 1) -> StrikeAnswer:
	var blow: Strike = HitsStrikes.reach(_issuer)
	blow.striker = BearerId.hero(CORM)
	blow.feet = station
	blow.facing = 0.0
	blow.most_receivers = most
	_place.query.reset_query_counts()
	_rig.hits.strike(blow)
	if not assert_eq(_issuer.answers.size(), 1, "one answer"):
		return StrikeAnswer.new()
	return _issuer.answers[0]


func _hit_ids(answer: StrikeAnswer) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for hit: HitResult in answer.hits:
		out.append(hit.receiver.describe())
	return out


# ---- AC-06 (rule 7): the height band ----

func test_ac06_a_stand_in_whose_feet_are_2_3_m_up_a_ledge_is_not_touched() -> void:
	_party_at(HitsTestPlace.LEDGE_HIGH)
	_stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.LEDGE_HIGH, ONE_METRE, 0.0, HitsTestPlace.LEDGE_HIGH_TOP))

	var answer: StrikeAnswer = _strike_from(HitsTestPlace.LEDGE_HIGH)

	assert_false(answer.touched, "feet 2.3 m up are above the band's 2.2 m")
	assert_eq(_rig.receivers.harm_calls.size(), 0, "nothing harmed")
	assert_eq(_whiffs.size(), 1, "a whiff is announced (rule 26)")
	assert_eq(_place.query.ray_queries, 0, "no sight ray for a body that failed the band")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac06_a_stand_in_whose_feet_are_2_1_m_up_a_ledge_is_touched() -> void:
	_party_at(HitsTestPlace.LEDGE_LOW)
	var wolf: BearerId = _stand_in(WOLF,
			HitsTestPlace.at(HitsTestPlace.LEDGE_LOW, ONE_METRE, 0.0, HitsTestPlace.LEDGE_LOW_TOP))

	var answer: StrikeAnswer = _strike_from(HitsTestPlace.LEDGE_LOW)

	assert_true(answer.touched, "feet 2.1 m up overlap the band, and sight clears the ledge's lip")
	assert_eq(_hit_ids(answer), PackedStringArray([wolf.describe()]))
	assert_eq(_whiffs.size(), 0)
	assert_ge(_place.query.ray_queries, 1, "sight was asked of the real world")
	assert_eq(_rig.faults(), PackedStringArray())


func test_a_stand_in_in_a_pit_whose_top_is_below_the_band_is_not_touched() -> void:
	_party_at(HitsTestPlace.PIT)
	_stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.PIT, PIT_DISTANCE, 0.0, -HitsTestPlace.PIT_DEPTH))

	var answer: StrikeAnswer = _strike_from(HitsTestPlace.PIT)

	assert_false(answer.touched, "its top, 0.4 m below the floor, is under reach_low (Edge Cases)")
	assert_eq(_place.query.ray_queries, 0, "the band failed before sight")


func test_the_same_stand_in_on_the_floor_at_the_pits_distance_is_touched() -> void:
	_party_at(HitsTestPlace.OPEN)
	_stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, PIT_DISTANCE))

	assert_true(_strike_from(HitsTestPlace.OPEN).touched, "within reach on the flat")


# ---- AC-07 (rule 11): only the world blocks sight ----

func test_ac07_a_wall_between_cuts_sight_and_the_stand_in_is_not_touched() -> void:
	_party_at(HitsTestPlace.WALL)
	_stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.WALL, ONE_METRE))

	var answer: StrikeAnswer = _strike_from(HitsTestPlace.WALL)

	assert_false(answer.touched, "the wall cuts the line, middle of the band to the body's middle")
	assert_eq(_rig.receivers.harm_calls.size(), 0)
	assert_eq(_whiffs.size(), 1)
	assert_ge(_place.query.ray_queries, 1, "distance, angle and height passed; sight was asked")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac07_with_no_wall_the_stand_in_between_does_not_hide_the_one_behind_and_both_are_hit() -> void:
	_party_at(HitsTestPlace.OPEN)
	var behind: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, BEHIND))
	var between: BearerId = _stand_in(PUP, HitsTestPlace.at(HitsTestPlace.OPEN, ONE_METRE))

	var answer: StrikeAnswer = _strike_from(HitsTestPlace.OPEN, 2)

	assert_eq(_hit_ids(answer), PackedStringArray([between.describe(), behind.describe()]),
			"both hit, the nearer first by gap at the same angle (rule 13); a body never blocks sight")
	assert_eq(_rig.receivers.harm_calls.size(), 2)
	assert_eq(_place.query.ray_queries, 2, "one sight ray per candidate (ADR-0010 Decision 10)")
	assert_eq(_rig.faults(), PackedStringArray())


# ---- AC-02 (rule 2): untouchable ----

func test_ac02_an_untouchable_stand_in_is_answered_touched_nothing_and_a_whiff_is_announced() -> void:
	_party_at(HitsTestPlace.OPEN)
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, ONE_METRE))
	_rig.receivers.set_untouchable(wolf)

	var answer: StrikeAnswer = _strike_from(HitsTestPlace.OPEN)

	assert_false(answer.touched, "touched nothing")
	assert_eq(answer.hits.size(), 0)
	assert_eq(_whiffs.size(), 1, "a whiff is announced")
	assert_eq(_rig.receivers.harm_calls.size(), 0)
	assert_eq(_place.query.ray_queries, 0, "an untouchable body is no candidate: no ray")
	assert_eq(_rig.faults(), PackedStringArray())


func test_the_same_stand_in_not_marked_untouchable_is_hit() -> void:
	_party_at(HitsTestPlace.OPEN)
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, ONE_METRE))

	var answer: StrikeAnswer = _strike_from(HitsTestPlace.OPEN)

	assert_eq(_hit_ids(answer), PackedStringArray([wolf.describe()]))
	assert_eq(_whiffs.size(), 0)

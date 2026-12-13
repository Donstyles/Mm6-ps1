## Hits story 014 (TR-hits-005, TR-hits-001): in a test place strikes harm only the sides they
## name and never their own striker, and a burst reaches the nearest point of a body behind no
## pillar, the nearest first (GDD rules 3, 9, 11, 13; formula 9; AC-03, AC-49, AC-16; ADR-0010
## Decisions 8 and 10; ADR-0018 Decisions 4 and 5). Hits runs over a real `PhysicsWorldQuery` and
## `MoverRegistry` in `HitsTestPlace`; the party stands at a station facing north.
extends "res://tests/support/test_case.gd"

## The striking hero.
const CORM: int = HitsRig.CORM
## AC preamble: a stand-in creature's health.
const STAND_IN_HEALTH: int = 100
## Enough health that no hero goes down.
const HERO_HEALTH: int = 30
## The party's body height: Party movement and camera's (GDD rule 4).
const PARTY_HEIGHT: float = 1.8
## AC-03's burst: radius 5 m, most receivers 8.
const AC03_RADIUS: float = 5.0
## AC-49's and AC-16's bursts: radius 3 m.
const BLAST_RADIUS: float = 3.0
## Rule 5's top of most receivers at its starting value (`max_targets_limit`).
const MOST_8: int = 8
## AC-16: the burst's centre from the party's middle, touched and not.
const NEAR_EDGE: float = 3.2
const PAST_EDGE: float = 3.5
## A stand-in creature's middle above its feet (half of 1.6 m).
const STAND_IN_MIDDLE: float = 0.8
## Supplied rolls, repeated: a hero pick of the first candidate, a quality roll of 50 (solid),
## harm 10 (the strike's 10 to 10). A creature's hit draws no pick, so the pattern is laid per
## hit by `_rolls`.
const PICK_FIRST: int = 0
const QUALITY_SOLID: int = 50

var _place: HitsTestPlace
var _rig: HitsRig
var _issuer: RecordingStrikeIssuer


func before_each() -> void:
	_place = HitsTestPlace.new()
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, _place.query)
	_place.setup(_rig.registry, Log.new(_rig.log_sink))
	_rig.first_party(HERO_HEALTH)
	_issuer = RecordingStrikeIssuer.new()


func after_each() -> void:
	_rig.release()
	_rig = null
	_place.free_all()
	_place = null


## The party's body at `station`.
func _party_at(station: Vector3) -> void:
	_rig.registry.set_body(BearerId.party(), station, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)


## A stand-in (AC preamble) of `side` with its feet at `feet`.
func _stand_in(number: int, feet: Vector3, side: StringName = HitsStrikes.SIDE_HOSTILE) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_rig.registry.set_body(id, feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.receivers.set_health(id, STAND_IN_HEALTH)
	_rig.receivers.set_side(id, side)
	return id


## Lays the supplied rolls: for each entry of `hits_on`, a pick first when it is the party, then
## a solid quality roll and harm 10.
func _rolls(hits_on: Array[BearerId]) -> void:
	var ints: Array[int] = []
	for id: BearerId in hits_on:
		if id.kind == BearerId.Kind.PARTY:
			ints.append(PICK_FIRST)
		ints.append(QUALITY_SOLID)
		ints.append(HitsStrikes.HARM)
	_rig.chance.ints.assign(ints)


func _strike(blow: Strike) -> StrikeAnswer:
	_place.query.reset_query_counts()
	_rig.hits.strike(blow)
	if not assert_eq(_issuer.answers.size(), 1, "one answer"):
		return StrikeAnswer.new()
	return _issuer.answers[0]


## Each hit's receiver, a hero written as `hero`.
func _hit_ids(answer: StrikeAnswer) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for hit: HitResult in answer.hits:
		out.append("hero" if hit.receiver.kind == BearerId.Kind.HERO else hit.receiver.describe())
	return out


# ---- AC-03 (rule 3) ----

func test_ac03_a_heros_burst_on_the_partys_own_body_hits_both_creatures_and_no_hero() -> void:
	var station: Vector3 = HitsTestPlace.OPEN
	_party_at(station)
	var near: BearerId = _stand_in(1, HitsTestPlace.at(station, 1.0))
	var far: BearerId = _stand_in(2, HitsTestPlace.at(station, 0.0, 2.0))
	_rolls([near, far])
	var blow: Strike = HitsStrikes.burst(station + Vector3.UP * PARTY_HEIGHT * 0.5, AC03_RADIUS, _issuer,
			BearerId.hero(CORM))
	blow.most_receivers = MOST_8

	var answer: StrikeAnswer = _strike(blow)

	assert_eq(_hit_ids(answer), PackedStringArray([near.describe(), far.describe()]), "both, nearest first")
	assert_eq(_rig.cover.asks, 0, "no hero: the party's body is the striker's own and not a side it harms")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac03_a_creatures_reach_touching_the_party_and_another_creature_hits_only_the_party() -> void:
	var station: Vector3 = HitsTestPlace.OPEN
	_party_at(station)
	# The striker 1 m north facing south (facing pi looks along +Z); the other creature beside the
	# party, 42 degrees off the striker's facing and within reach.
	var striker: BearerId = _stand_in(1, HitsTestPlace.at(station, 1.0))
	var beside: BearerId = _stand_in(2, HitsTestPlace.at(station, 0.0, 0.9))
	_rolls([BearerId.party()])
	var blow: Strike = HitsStrikes.reach(_issuer)
	blow.striker = striker
	HitsStrikes.sides_for(blow)
	blow.feet = HitsTestPlace.at(station, 1.0)
	blow.facing = PI
	blow.striker_radius = HitsStrikes.STAND_IN_RADIUS
	blow.most_receivers = 2

	var answer: StrikeAnswer = _strike(blow)

	assert_eq(_hit_ids(answer), PackedStringArray(["hero"]), "only the party; %s is of its own side" % [
			beside.describe()])
	for call: Array in _rig.receivers.harm_calls:
		assert_eq((call[0] as BearerId).kind, BearerId.Kind.HERO, "no creature is harmed")
	assert_eq(_rig.faults(), PackedStringArray())


# ---- AC-49 (rule 3) ----

func test_ac49_a_burst_from_the_world_hits_the_party_and_a_creature_but_not_folk() -> void:
	var station: Vector3 = HitsTestPlace.OPEN
	_party_at(station)
	var centre: Vector3 = HitsTestPlace.at(station, 1.5)
	var creature: BearerId = _stand_in(1, HitsTestPlace.at(station, 3.0))
	var folk: BearerId = _stand_in(2, HitsTestPlace.at(station, 1.5, 1.5), HitsStrikes.SIDE_FOLK)
	_rolls([BearerId.party(), creature])
	var blow: Strike = HitsStrikes.burst(centre, BLAST_RADIUS, _issuer)
	blow.most_receivers = MOST_8

	var answer: StrikeAnswer = _strike(blow)

	assert_eq(blow.harms_sides, [HitsStrikes.SIDE_PARTY, HitsStrikes.SIDE_HOSTILE] as Array[StringName],
			"rule 3: the world's strike harms party and hostile")
	var hit: PackedStringArray = _hit_ids(answer)
	assert_true(hit.has("hero"), "the party is hit: %s" % [hit])
	assert_true(hit.has(creature.describe()), "the creature is hit")
	assert_false(hit.has(folk.describe()), "the folk stand-in is not")
	assert_eq(hit.size(), 2)
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac49_a_creatures_burst_on_itself_naming_hostile_hits_the_second_and_not_the_striker() -> void:
	var station: Vector3 = HitsTestPlace.OPEN
	var striker: BearerId = _stand_in(1, station)
	var second: BearerId = _stand_in(2, HitsTestPlace.at(station, 1.0))
	_rolls([second])
	var blow: Strike = HitsStrikes.burst(station + Vector3.UP * STAND_IN_MIDDLE, BLAST_RADIUS, _issuer, striker)
	blow.harms_sides.append(HitsStrikes.SIDE_HOSTILE)
	blow.most_receivers = MOST_8

	var answer: StrikeAnswer = _strike(blow)

	assert_eq(_hit_ids(answer), PackedStringArray([second.describe()]), "the striker is never in its own burst")
	assert_eq(_rig.faults(), PackedStringArray())


# ---- AC-16 (rule 9, formula 9) ----

## A burst from the world on the floor `distance` m north of the party's middle at `station`.
func _blast_north_of(station: Vector3, distance: float) -> StrikeAnswer:
	_party_at(station)
	_rolls([BearerId.party()])
	return _strike(HitsStrikes.burst(HitsTestPlace.at(station, distance), BLAST_RADIUS, _issuer))


func test_ac16_a_burst_3_2_m_from_the_partys_middle_hits_the_party() -> void:
	var answer: StrikeAnswer = _blast_north_of(HitsTestPlace.OPEN, NEAR_EDGE)
	assert_eq(_hit_ids(answer), PackedStringArray(["hero"]), "2.8 m to the body's nearest point, within 3")
	assert_eq(_place.query.ray_queries, 2,
			"one sight ray, clear: from a centre on the floor the start rule re-casts once (ADR-0010 D2)")


func test_ac16_a_burst_3_5_m_from_the_partys_middle_does_not() -> void:
	var answer: StrikeAnswer = _blast_north_of(HitsTestPlace.OPEN, PAST_EDGE)
	assert_false(answer.touched, "3.1 m, beyond 3")
	assert_eq(_place.query.ray_queries, 0, "no ray for a body outside the radius")


func test_ac16_a_burst_3_2_m_away_with_a_pillar_between_does_not() -> void:
	var answer: StrikeAnswer = _blast_north_of(HitsTestPlace.PILLAR, HitsTestPlace.PILLAR_BURST_DISTANCE)
	assert_false(answer.touched, "the pillar cuts the line, centre to middle (rule 11)")
	assert_ge(_place.query.ray_queries, 1, "within the radius; sight was asked")


func test_ac16_nine_creatures_inside_a_burst_with_most_8_the_eight_nearest_its_centre_are_hit() -> void:
	var station: Vector3 = HitsTestPlace.OPEN
	# Creature 1 is the farthest, so bearer order is not distance order: 1.2 m for creature 9 out
	# to 2.0 m for creature 1, 40 degrees apart round the centre.
	var hit_order: Array[BearerId] = []
	var expected: PackedStringArray = PackedStringArray()
	for number: int in range(9, 0, -1):
		var distance: float = 1.2 + 0.1 * (9 - number)
		var turn: float = deg_to_rad(40.0 * number)
		var id: BearerId = _stand_in(number, station + Vector3(sin(turn), 0.0, -cos(turn)) * distance)
		if number != 1:
			hit_order.append(id)
			expected.append(id.describe())
	_rolls(hit_order)
	var blow: Strike = HitsStrikes.burst(station, BLAST_RADIUS, _issuer)
	blow.most_receivers = MOST_8

	var answer: StrikeAnswer = _strike(blow)

	assert_eq(_hit_ids(answer), expected, "the eight nearest, nearest first; creature 1 left out")
	assert_eq(_rig.receivers.harm_calls.size(), MOST_8)
	assert_eq(_rig.faults(), PackedStringArray())

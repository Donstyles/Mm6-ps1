## Hits story 014 (TR-hits-005, TR-hits-001): formula 9 says whether a burst touches, measured to
## the nearest point of a body, both edges included; rule 13 takes a burst's nearest first, ties
## by bearer order; rule 3 lets a strike harm only the sides it names and never its own striker
## (GDD rules 3, 9, 11, 13; formula 9; Edge Cases, "Strikes" and "Touching"; ADR-0018 Decisions 4
## and 5; ADR-0010 Decision 8). The rules run with made-up inputs; the module cases run on
## `HitsRig` with a scripted world. Distances to within 0.02 m.
extends "res://tests/support/test_case.gd"

const DISTANCE_TOLERANCE: float = 0.02
## Formula 9's example: the party's radius and height (Party movement and camera's body).
const PARTY_RADIUS: float = HitsStrikes.PARTY_BODY_RADIUS
const PARTY_HEIGHT: float = 1.8
## Formula 9's example burst radius, metres.
const BLAST_RADIUS: float = 3.0
## A stand-in's health (AC preamble).
const STAND_IN_HEALTH: int = 100
## Enough health that no hero goes down.
const HERO_HEALTH: int = 30
## The stand-ins' numbers.
const WOLF: int = 1
const PUP: int = 2
## A quality roll of 50 (solid).
const QUALITY_SOLID: int = 50
## A hero pick of the first candidate (rule 14).
const PICK_FIRST: int = 0

var _rigs: Array[HitsRig] = []


func after_each() -> void:
	for rig: HitsRig in _rigs:
		rig.release()
	_rigs.clear()


func _rig() -> HitsRig:
	var rig: HitsRig = HitsRig.new()
	rig.first_party(HERO_HEALTH)
	rig.chance.ints.assign([QUALITY_SOLID, HitsStrikes.HARM])
	_rigs.append(rig)
	return rig


# Formula 9 for a body standing on the level of the centre.
func _distance(flat_distance: float, radius: float, centre_height: float, feet: float, height: float) -> float:
	return HitsRules.burst_distance(flat_distance, radius, centre_height, feet, feet + height)


# ---- formula 9 ----

func test_formula_9_worked_example_touches_at_3_2_m_and_not_at_3_5_m() -> void:
	var near: float = _distance(3.2, PARTY_RADIUS, 0.0, 0.0, PARTY_HEIGHT)
	var far: float = _distance(3.5, PARTY_RADIUS, 0.0, 0.0, PARTY_HEIGHT)
	assert_almost_eq(near, 2.8, DISTANCE_TOLERANCE, "flat_part 3.2 - 0.4, up_part 0")
	assert_almost_eq(far, 3.1, DISTANCE_TOLERANCE)
	assert_true(HitsRules.burst_touches(near, BLAST_RADIUS, true), "2.8 within 3: touched")
	assert_false(HitsRules.burst_touches(far, BLAST_RADIUS, true), "3.1 beyond 3: not")


func test_formula_9_measures_up_to_the_nearer_end_of_the_body_when_the_centre_is_above_or_below() -> void:
	assert_almost_eq(_distance(0.0, PARTY_RADIUS, 2.8, 0.0, PARTY_HEIGHT), 1.0, DISTANCE_TOLERANCE,
			"1 m above the top")
	assert_almost_eq(_distance(0.0, PARTY_RADIUS, -0.5, 0.0, PARTY_HEIGHT), 0.5, DISTANCE_TOLERANCE,
			"0.5 m below the feet")
	assert_almost_eq(_distance(3.4, PARTY_RADIUS, 5.8, 0.0, PARTY_HEIGHT), 5.0, DISTANCE_TOLERANCE,
			"3 flat and 4 up make 5")
	assert_almost_eq(_distance(1.4, PARTY_RADIUS, 0.9, 0.0, PARTY_HEIGHT), 1.0, DISTANCE_TOLERANCE,
			"between feet and top, up_part is 0")


func test_formula_9_includes_its_edge_and_needs_sight() -> void:
	assert_true(HitsRules.burst_touches(BLAST_RADIUS, BLAST_RADIUS, true), "exactly the radius touches")
	assert_false(HitsRules.burst_touches(0.0, BLAST_RADIUS, false), "a cut line does not")


func test_a_centre_inside_the_body_is_told_apart_from_one_beside_or_above_it() -> void:
	assert_true(HitsRules.burst_centre_inside(0.2, PARTY_RADIUS, 0.9, 0.0, PARTY_HEIGHT), "inside")
	assert_true(HitsRules.burst_centre_inside(PARTY_RADIUS, PARTY_RADIUS, 0.0, 0.0, PARTY_HEIGHT),
			"on its edge and at its feet")
	assert_false(HitsRules.burst_centre_inside(0.5, PARTY_RADIUS, 0.9, 0.0, PARTY_HEIGHT), "beside")
	assert_false(HitsRules.burst_centre_inside(0.0, PARTY_RADIUS, 2.0, 0.0, PARTY_HEIGHT), "above")


# ---- rule 13 for a burst ----

func test_order_burst_keeps_the_eight_nearest_of_nine_and_ties_go_by_bearer_order() -> void:
	var ids: Array[BearerId] = []
	var distances: PackedFloat32Array = PackedFloat32Array()
	for number: int in range(1, 10):
		ids.append(BearerId.for_creature(number))
		distances.append(2.0 - 0.1 * number if number != 5 else 2.0 - 0.1 * 4)
	var out: Array[BearerId] = [BearerId.party()]
	HitsRules.order_burst(ids, distances, 8, out)
	var taken: PackedStringArray = PackedStringArray()
	for id: BearerId in out:
		taken.append(id.describe())
	assert_eq(taken, PackedStringArray(["creature 9", "creature 8", "creature 7", "creature 6",
			"creature 4", "creature 5", "creature 3", "creature 2"]),
			"nearest first; 4 and 5 tie and go by bearer order; creature 1, the farthest, is left")


# ---- rule 3 ----

func test_a_strike_harms_only_the_sides_it_names() -> void:
	var names: Array[StringName] = [HitsStrikes.SIDE_PARTY, HitsStrikes.SIDE_HOSTILE]
	assert_true(HitsRules.harms_side(names, HitsStrikes.SIDE_PARTY))
	assert_true(HitsRules.harms_side(names, HitsStrikes.SIDE_HOSTILE))
	assert_false(HitsRules.harms_side(names, HitsStrikes.SIDE_FOLK), "folk are not named")
	var none: Array[StringName] = []
	assert_false(HitsRules.harms_side(none, HitsStrikes.SIDE_HOSTILE), "a strike naming no side harms nobody")
	assert_false(HitsRules.harms_side(names, &""), "a receiver with no side")


# ---- the burst in the module (scripted world) ----

func _place(rig: HitsRig, id: BearerId, feet: Vector3) -> void:
	if id.kind == BearerId.Kind.PARTY:
		rig.registry.set_body(id, feet, PARTY_RADIUS, PARTY_HEIGHT)
		return
	rig.registry.set_body(id, feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	rig.receivers.set_health(id, STAND_IN_HEALTH)


func _hit_ids(answer: StrikeAnswer) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for hit: HitResult in answer.hits:
		out.append(hit.receiver.describe())
	return out


func test_a_burst_is_resolved_with_one_sight_ray_per_body_in_its_radius_and_no_fault() -> void:
	var rig: HitsRig = _rig()
	var wolf: BearerId = BearerId.for_creature(WOLF)
	_place(rig, wolf, Vector3(0.0, 0.0, -2.0))
	_place(rig, BearerId.for_creature(PUP), Vector3(0.0, 0.0, -9.0))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(rig.stand_striker(HitsStrikes.burst(Vector3.ZERO, BLAST_RADIUS, issuer, BearerId.hero(HitsRig.CORM))))
	assert_eq(_hit_ids(issuer.answers[0]), PackedStringArray([wolf.describe()]), "the pup is beyond 3 m")
	assert_eq(rig.world.rays, 1, "no ray for a body outside the radius")
	assert_eq(rig.receivers.harm_calls.size(), 1)
	assert_eq(rig.faults(), PackedStringArray())


func test_a_burst_whose_centre_is_inside_a_body_touches_it_with_no_sight_ray() -> void:
	var rig: HitsRig = _rig()
	var wolf: BearerId = BearerId.for_creature(WOLF)
	_place(rig, wolf, Vector3(0.0, 0.0, -2.0))
	# A wall box enclosing the centre would cut every line out of it; none is cast.
	rig.world.add_box(AABB(Vector3(-1.0, 0.0, -2.5), Vector3(2.0, 3.0, 1.0)))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(rig.stand_striker(HitsStrikes.burst(Vector3(0.0, 0.5, -2.0), BLAST_RADIUS, issuer)))
	assert_eq(_hit_ids(issuer.answers[0]), PackedStringArray([wolf.describe()]), "rule 11's exception")
	assert_eq(rig.world.rays, 0)


func test_a_burst_never_touches_its_own_striker_even_when_it_names_the_strikers_side() -> void:
	var rig: HitsRig = _rig()
	var wolf: BearerId = BearerId.for_creature(WOLF)
	var pup: BearerId = BearerId.for_creature(PUP)
	_place(rig, wolf, Vector3.ZERO)
	_place(rig, pup, Vector3(1.0, 0.0, 0.0))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.burst(Vector3(0.0, 0.8, 0.0), BLAST_RADIUS, issuer, wolf)
	blow.harms_sides.append(HitsStrikes.SIDE_HOSTILE)
	blow.most_receivers = 8
	rig.hits.strike(rig.stand_striker(blow))
	assert_eq(_hit_ids(issuer.answers[0]), PackedStringArray([pup.describe()]), "Edge Cases, Strikes")


func test_a_heros_burst_on_the_partys_own_body_touches_no_hero() -> void:
	var rig: HitsRig = _rig()
	_place(rig, BearerId.party(), Vector3.ZERO)
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.burst(Vector3(0.0, 0.9, 0.0), BLAST_RADIUS, issuer, BearerId.hero(HitsRig.CORM))
	blow.harms_sides.append(HitsStrikes.SIDE_PARTY)
	rig.chance.ints.assign([PICK_FIRST, QUALITY_SOLID, HitsStrikes.HARM])
	rig.hits.strike(rig.stand_striker(blow))
	assert_false(issuer.answers[0].touched, "rule 3: no strike harms its own striker; a hero's body is the party's")
	assert_eq(rig.cover.asks, 0, "the party was not touched")


func test_a_burst_that_touches_nothing_whiffs_and_is_answered_touched_nothing() -> void:
	var rig: HitsRig = _rig()
	var whiffs: Array[Strike] = []
	rig.hits.whiffed.connect(func(blow: Strike) -> void: whiffs.append(blow))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(rig.stand_striker(HitsStrikes.burst(Vector3.ZERO, BLAST_RADIUS, issuer)))
	assert_eq(whiffs.size(), 1, "rule 26")
	assert_false(issuer.answers[0].touched)
	assert_eq(rig.faults(), PackedStringArray())


func test_a_direct_strike_does_not_harm_a_named_receiver_whose_side_it_does_not_name() -> void:
	var rig: HitsRig = _rig()
	var wolf: BearerId = BearerId.for_creature(WOLF)
	var pup: BearerId = BearerId.for_creature(PUP)
	rig.receivers.set_health(pup, STAND_IN_HEALTH)
	var named: Array[BearerId] = [pup, BearerId.hero(HitsRig.TOBIN)]
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(rig.stand_striker(HitsStrikes.direct(named, issuer, wolf)))
	assert_eq(_hit_ids(issuer.answers[0]), PackedStringArray([BearerId.hero(HitsRig.TOBIN).describe()]),
			"a hostile creature's strike harms the party, not its own pack (rule 3)")


func test_a_shot_passes_a_receiver_whose_side_it_does_not_name_and_meets_the_next() -> void:
	var rig: HitsRig = _rig()
	var wolf: BearerId = BearerId.for_creature(WOLF)
	var pup: BearerId = BearerId.for_creature(PUP)
	_place(rig, BearerId.party(), Vector3.ZERO)
	_place(rig, pup, Vector3(0.0, 0.0, -2.0))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.shot(Vector3(0.0, 1.0, -4.0), Vector3.BACK, issuer, wolf)
	blow.rolls_quality = false
	rig.chance.ints.assign([PICK_FIRST, HitsStrikes.HARM])
	rig.hits.strike(rig.stand_striker(blow))
	var clocks: ClockView = ClockView.new()
	ClockWriter.new(clocks).write(1.0, 1.0, 0.0, 1.0, ClockView.Level.RUNNING, true)
	rig.hits.step_shots(clocks)
	if assert_eq(issuer.answers.size(), 1, "the shot met something in one step"):
		assert_eq(issuer.answers[0].hits.size(), 1)
		if issuer.answers[0].hits.size() == 1:
			assert_eq(issuer.answers[0].hits[0].receiver.kind, BearerId.Kind.HERO,
					"rule 8: it passes the pup it may not harm and lands on the party")

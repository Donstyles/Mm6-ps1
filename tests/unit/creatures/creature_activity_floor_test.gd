## Creature behaviour story 105: across a floor (ADR-0020 Decisions 6 and 7; Validation 8a; GDD
## rules 6, 7 and 11, formula 1). A creature is across a floor from the party when the line of
## rule 6 is cut and their feet differ in height by more than `floor_gap`. Across a floor footsteps
## never reach it; a loud event reaches it only by its class's route, open edges only, within
## `hear_range` of path, at noise 1 and without `hear_blocked` (the activity step's own search holds
## that route); a cry reaches a pack member only by its route to the crier's piece within
## `cry_range` of path, one search bounded by `cry_range`, at most once a crier per `cry_rest`. An
## archer on a wall with sight of the party and an act that reaches it ranks with the route
## candidates. Every fixture is built here from named figures over `FakeActivityPlace`,
## `FakeActivityCreatures`, `RecordingActivityPaths` and a real registry.
extends "res://tests/support/test_case.gd"

## `activity_settle_max` (story 107) at `place_pieces_max`: more pieces than any fixture here
## reaches, so a recompute job settles whole and cuts in the frame it starts.
const SETTLE_WHOLE: int = CreaturesSchema.PLACE_PIECES_MAX
## One frame of world time at 60 fps.
const STEP: float = 1.0 / 60.0
## The knobs' `floor_gap` (2.5 m) and AC-93's stricter one.
const FLOOR_GAP: float = 2.5
const FLOOR_GAP_HIGH: float = 3.0
## Heights between two pairs of feet: the story's (2.4 m and 2.6 m), AC-93's (2.625 m), one storey
## and a fixture's 10 m.
const UNDER_GAP: float = 2.4
const OVER_GAP: float = 2.6
const AC93_GAP: float = 2.625
const STOREY: float = 3.0
const TEN_BELOW: float = 10.0
## Formula 1's figures: `hear_range` (a profile's, at most 40 m) and `hear_blocked` (0.5).
const HEAR_RANGE: float = 40.0
const HEAR_BLOCKED: float = 0.5
## AC-94 and AC-95's `plodder`: `hear_range` 8 m, a route of 6 m, 8.0 m and 8.125 m.
const PLODDER_HEAR: float = 8.0
const PLODDER_ROUTE: float = 6.0
const PLODDER_ROUTE_AT: float = 8.0
const PLODDER_ROUTE_PAST: float = 8.125
## Validation 8a's stairs: 30 m (within `hear_range` 40 m) and 45 m (past it).
const STAIR_NEAR: float = 30.0
const STAIR_FAR: float = 45.0
const DOOR: int = 0
## The cry: a `plodder`'s `cry_range` (12 m) and `cry_rest` (10 s); B's route 11.5 m, C's 12.5 m.
const CRY_RANGE: float = 12.0
const CRY_REST: float = 10.0
const B_ROUTE: float = 11.5
const C_ROUTE: float = 12.5
const CRIER_TO_PARTY: float = 5.0
## Frames in `cry_rest`, and one short of it.
const REST_FRAMES: int = 600
## The cry search's chain: pieces 5 m apart from the crier's; within 12 m: the crier's and two.
const CHAIN_PIECES: int = 7
const CHAIN_LINK: float = 5.0
const CHAIN_WITHIN: int = 3
## The fixture kind: its size class, body, and `sense_reach` (the largest of its four reaches).
const KIND_CLASS: int = 0
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
const REACH: float = 40.0
const CRY_REACH: float = 12.0
## The party's longest shot (Hits' `shot_range`), past the wall archer's distance.
const SHOT_RANGE: float = 30.0
## Caps small enough that one Active slot is fought over (ADR-0013's are constructor arguments).
const ACTIVE_ONE: int = 1
const STILL_ONE: int = 1
const ACTIVE_MAX: int = 24
const STILL_MAX: int = 24

const A: int = ActivityRules.Tier.ACTIVE
const S: int = ActivityRules.Tier.STILL
const D: int = ActivityRules.Tier.DORMANT

## Two stacked pieces 10 m apart (Validation 4 and 8a): the party above, the creature below.
const UPPER: int = 0
const LOWER: int = 1
const PARTY_FEET: Vector3 = Vector3(0.0, 10.0, 0.0)
const BELOW_FEET: Vector3 = Vector3(0.0, 0.0, 0.0)

## The cry's fixture: the party's piece, the crier's piece beside it, and three pieces one storey
## below the crier's, B, C and D, each member 5 m from the crier in a straight line.
const PARTY_PIECE: int = 0
const CRIER_PIECE: int = 1
const B_PIECE: int = 2
const C_PIECE: int = 3
const D_PIECE: int = 4
const CRY_PARTY_FEET: Vector3 = Vector3(0.0, 10.0, 0.0)
const CRIER_FEET: Vector3 = Vector3(10.0, 10.0, 0.0)
const B_FEET: Vector3 = Vector3(10.0, 7.0, 4.0)
const C_FEET: Vector3 = Vector3(10.0, 7.0, -4.0)
const D_FEET: Vector3 = Vector3(14.0, 7.0, 0.0)

## The wall: the party on the ground, an archer on a wall-walk 6 m up that the party can see and
## no route of its class reaches, and a ground creature by a 40 m route the party cannot see.
const GROUND: int = 0
const WALL: int = 1
const YARD: int = 2
const GROUND_FEET: Vector3 = Vector3(0.0, 0.0, 0.0)
const ARCHER_FEET: Vector3 = Vector3(0.0, 6.0, 20.0)
const YARD_FEET: Vector3 = Vector3(15.0, 0.0, 0.0)
const YARD_ROUTE: float = 40.0

var _clocks: ClockView
var _writer: ClockWriter
var _place: FakeActivityPlace
var _creatures: FakeActivityCreatures
var _paths: RecordingActivityPaths
var _registry: MoverRegistry
var _party: FixedPartyBodyView
var _activity: CreatureActivity
var _log: Array[String] = []


func _knobs(floor_gap: float = FLOOR_GAP) -> ActivityKnobs:
	return ActivityKnobs.from_row({
		"activity_interval": 0.25,
		"activity_margin": 8.0,
		"route_reach_max": 150.0,
		"demote_delay": 2.0,
		"floor_gap": floor_gap,
		"activity_settle_max": SETTLE_WHOLE,
	})


func _build(place: FakeActivityPlace, party_feet: Vector3, active_max: int = ACTIVE_MAX,
		still_max: int = STILL_MAX) -> void:
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_place = place
	_creatures = FakeActivityCreatures.new()
	_paths = RecordingActivityPaths.new(_log)
	_registry = MoverRegistry.new(_clocks, 4.0)
	_party = FixedPartyBodyView.new()
	_party.feet_value = party_feet
	_activity = CreatureActivity.new(_knobs(), active_max, still_max, _place, _party, _creatures,
			_paths, _registry)
	_activity.set_party_shot_range(SHOT_RANGE)


func _add(number: int, feet: Vector3, reach: float = REACH) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_creatures.put(id, feet)
	_activity.add_creature(id, number, KIND_CLASS, reach, RADIUS, HEIGHT)
	return id


func _step(count: int = 1) -> void:
	for index: int in count:
		_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		_activity.step_activity(_clocks)


# Two stacked pieces 10 m apart; `stair` metres of route between them (none when 0), gated by
# `DOOR` when `gated`.
func _stacked(stair: float, gated: bool = false) -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(2)
	place.add_box(UPPER, AABB(Vector3(-5.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(LOWER, AABB(Vector3(-5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	if stair > 0.0:
		place.join(KIND_CLASS, UPPER, LOWER, stair, DOOR if gated else ActivityPlace.NO_GATE)
	return place


# The cry's place: the crier's piece 5 m of route from the party's; B 11.5 m and C 12.5 m of route
# below the crier's (B's gated by `DOOR` when `gated`), D with no route.
func _cry_place(gated: bool = false) -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(5)
	place.add_box(PARTY_PIECE, AABB(Vector3(-5.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(CRIER_PIECE, AABB(Vector3(5.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(B_PIECE, AABB(Vector3(5.0, 5.0, 0.0), Vector3(8.0, 4.0, 10.0)))
	place.add_box(C_PIECE, AABB(Vector3(5.0, 5.0, -10.0), Vector3(8.0, 4.0, 10.0)))
	place.add_box(D_PIECE, AABB(Vector3(13.0, 5.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.join(KIND_CLASS, PARTY_PIECE, CRIER_PIECE, CRIER_TO_PARTY)
	place.join(KIND_CLASS, CRIER_PIECE, B_PIECE, B_ROUTE, DOOR if gated else ActivityPlace.NO_GATE)
	place.join(KIND_CLASS, CRIER_PIECE, C_PIECE, C_ROUTE)
	return place


# The wall's place: the wall-walk seen from the ground, no route to it; the yard by 40 m of route,
# not seen.
func _wall_place() -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(3)
	place.add_box(GROUND, AABB(Vector3(-5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(WALL, AABB(Vector3(-5.0, 5.0, 15.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(YARD, AABB(Vector3(10.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.see(GROUND, WALL)
	place.join(KIND_CLASS, GROUND, YARD, YARD_ROUTE)
	return place


# Formula 1's `hear_reach` for a loud event (noise 1) with the line cut: what `hear_blocked` would
# leave, were it applied across a floor.
func _blocked_reach(hear_range: float) -> float:
	return hear_range * HEAR_BLOCKED


# The cry's pack members across a floor from the crier: the line between their eye points cut
# (every member here is under the crier's floor) and more than `floor_gap` of height between them.
func _across_from(crier: BearerId, pack: Array[BearerId], out: Array[BearerId]) -> void:
	out.clear()
	var knobs: ActivityKnobs = _knobs()
	var crier_y: float = _creatures.feet_of(crier).y
	for member: BearerId in pack:
		if ActivityRules.is_across_floor(false, _creatures.feet_of(member).y - crier_y, knobs):
			out.append(member)


func _has(list: Array[BearerId], id: BearerId) -> bool:
	for member: BearerId in list:
		if member.equals(id):
			return true
	return false


# --- Rule 6: across a floor ----------------------------------------------------------------------

func test_across_a_floor_needs_the_line_cut_and_more_than_floor_gap_of_height() -> void:
	var knobs: ActivityKnobs = _knobs()
	assert_false(ActivityRules.is_across_floor(false, UNDER_GAP, knobs),
			"2.4 m apart, line cut: not across a floor, the flat rules apply")
	assert_true(ActivityRules.is_across_floor(false, OVER_GAP, knobs), "2.6 m apart, line cut: across")
	assert_true(ActivityRules.is_across_floor(false, -OVER_GAP, knobs),
			"the party 2.6 m below the creature: across")
	assert_false(ActivityRules.is_across_floor(false, FLOOR_GAP, knobs),
			"exactly floor_gap is not across a floor (formula 1's boundary)")
	assert_true(ActivityRules.is_across_floor(false, AC93_GAP, knobs), "AC-93: 2.625 m is across")
	assert_false(ActivityRules.is_across_floor(true, TEN_BELOW, knobs),
			"AC-93: a clear line is never across a floor, whatever the height")
	assert_false(ActivityRules.is_across_floor(false, AC93_GAP, _knobs(FLOOR_GAP_HIGH)),
			"AC-93: with floor_gap 3.0, 2.625 m is not across")


# --- Rule 7 and formula 1: hearing across a floor ------------------------------------------------

func test_across_a_floor_footsteps_are_never_heard_and_on_one_floor_they_are() -> void:
	var knobs: ActivityKnobs = _knobs()
	var across: bool = ActivityRules.is_across_floor(false, STOREY, knobs)
	var near: bool = ActivityRules.is_across_floor(false, FLOOR_GAP, knobs)
	assert_false(ActivityRules.heard(across, false, PLODDER_ROUTE, PLODDER_HEAR, 0.0,
			_blocked_reach(PLODDER_HEAR)), "AC-94: 3.0 m below, walking at a loud speed: not heard")
	assert_true(ActivityRules.heard(near, false, ActivityRules.NO_ROUTE, PLODDER_HEAR, 0.0,
			_blocked_reach(PLODDER_HEAR)), "AC-94: 2.5 m below, not across: heard at flat distance 0")


func test_across_a_floor_a_loud_event_is_heard_by_route_within_hear_range_at_noise_one() -> void:
	var across: bool = ActivityRules.is_across_floor(false, STOREY, _knobs())
	var reach: float = _blocked_reach(PLODDER_HEAR)
	assert_true(ActivityRules.heard(across, true, PLODDER_ROUTE_AT, PLODDER_HEAR, 0.0, reach),
			"AC-95: a route of 8.0 m is heard, so hear_blocked's 4 m is not applied")
	assert_false(ActivityRules.heard(across, true, PLODDER_ROUTE_PAST, PLODDER_HEAR, 0.0, reach),
			"AC-95: a route of 8.125 m is not")
	assert_false(ActivityRules.heard(across, true, ActivityRules.NO_ROUTE, PLODDER_HEAR, 0.0, reach),
			"no route: nothing crosses")
	assert_true(ActivityRules.heard_across_floor(true, PLODDER_ROUTE_AT, PLODDER_HEAR),
			"the across-a-floor part alone: a loud event by route within hear_range")
	assert_false(ActivityRules.heard_across_floor(false, PLODDER_ROUTE, PLODDER_HEAR),
			"the across-a-floor part alone: footsteps never")


func test_a_creature_ten_metres_below_with_no_route_hears_neither_footsteps_nor_a_loud_event() -> void:
	_build(_stacked(0.0), PARTY_FEET)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	var across: bool = ActivityRules.is_across_floor(false, PARTY_FEET.y - BELOW_FEET.y, _knobs())
	var route: float = _activity.route_cost_of(below)
	assert_true(across, "10 m below, under a floor: across")
	assert_eq(route, ActivityRules.NO_ROUTE, "the step's search found no route")
	assert_false(ActivityRules.heard(across, false, route, HEAR_RANGE, 0.0,
			_blocked_reach(HEAR_RANGE)), "footsteps: not heard")
	assert_false(ActivityRules.heard(across, true, route, HEAR_RANGE, 0.0,
			_blocked_reach(HEAR_RANGE)), "a loud event: not heard")
	assert_eq(_activity.tier_of(below), D, "no route, no sight: Dormant (Validation 4)")


func test_by_a_thirty_metre_stair_a_loud_event_is_heard_at_noise_one_and_footsteps_never() -> void:
	_build(_stacked(STAIR_NEAR), PARTY_FEET)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	var across: bool = ActivityRules.is_across_floor(false, PARTY_FEET.y - BELOW_FEET.y, _knobs())
	var route: float = _activity.route_cost_of(below)
	var reach: float = _blocked_reach(HEAR_RANGE)
	assert_almost_eq(route, STAIR_NEAR, 0.001, "the step's search holds the 30 m stair")
	assert_true(ActivityRules.heard(across, true, route, HEAR_RANGE, 0.0, reach),
			"a loud event by 30 m of path: heard, though hear_blocked would leave 20 m")
	assert_false(ActivityRules.heard(across, false, route, HEAR_RANGE, 0.0, reach),
			"footsteps: never, at flat distance 0")
	assert_eq(_activity.tier_of(below), A, "a route candidate: Active")


func test_by_a_forty_five_metre_stair_past_hear_range_nothing_is_heard() -> void:
	_build(_stacked(STAIR_FAR), PARTY_FEET)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	var across: bool = ActivityRules.is_across_floor(false, PARTY_FEET.y - BELOW_FEET.y, _knobs())
	var route: float = _activity.route_cost_of(below)
	assert_almost_eq(route, STAIR_FAR, 0.001, "the step's search holds the 45 m stair")
	assert_false(ActivityRules.heard(across, true, route, HEAR_RANGE, 0.0,
			_blocked_reach(HEAR_RANGE)), "a loud event by 45 m of path, past hear_range 40 m: not heard")
	assert_false(ActivityRules.heard(across, false, route, HEAR_RANGE, 0.0,
			_blocked_reach(HEAR_RANGE)), "footsteps: not heard")


func test_a_loud_event_crosses_by_open_ways_only() -> void:
	_build(_stacked(STAIR_NEAR, true), PARTY_FEET)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	var across: bool = ActivityRules.is_across_floor(false, PARTY_FEET.y - BELOW_FEET.y, _knobs())
	var reach: float = _blocked_reach(HEAR_RANGE)
	var shut: bool = ActivityRules.heard(across, true, _activity.route_cost_of(below), HEAR_RANGE,
			0.0, reach)
	_place.set_gate(DOOR, true)
	_step()
	var opened: bool = ActivityRules.heard(across, true, _activity.route_cost_of(below), HEAR_RANGE,
			0.0, reach)
	assert_false(shut, "the stair's door shut: not heard")
	assert_true(opened, "the door opened, the next step's search: heard")


# --- Rule 11: a cry across a floor ---------------------------------------------------------------

func test_a_cry_across_a_floor_reaches_only_members_with_a_route_within_cry_range() -> void:
	_build(_cry_place(), CRY_PARTY_FEET, ACTIVE_ONE, STILL_ONE)
	var crier: BearerId = _add(1, CRIER_FEET, CRY_REACH)
	var b: BearerId = _add(2, B_FEET, CRY_REACH)
	var c: BearerId = _add(3, C_FEET, CRY_REACH)
	var d: BearerId = _add(4, D_FEET, CRY_REACH)
	_step()
	var before: Array[int] = [_activity.tier_of(crier), _activity.tier_of(b), _activity.tier_of(c),
			_activity.tier_of(d)]
	var across: Array[BearerId] = []
	_across_from(crier, [b, c, d] as Array[BearerId], across)
	var reached: Array[BearerId] = []
	_activity.cry_across_floor(_clocks, crier, across, CRY_RANGE, CRY_REST, reached)
	_step(2)
	var after: Array[int] = [_activity.tier_of(crier), _activity.tier_of(b), _activity.tier_of(c),
			_activity.tier_of(d)]
	assert_eq(across.size(), 3, "B, C and D are one storey below the crier: across a floor")
	assert_eq(before, [A, S, D, D] as Array[int], "the fixture: the crier Active, B Still, C and D Dormant")
	assert_eq(reached.size(), 1, "one member reached")
	assert_true(_has(reached, b), "B, by 11.5 m of path: reached")
	assert_false(_has(reached, c), "C, by 12.5 m of path: not reached")
	assert_false(_has(reached, d), "D, with no route: not reached")
	assert_eq(_activity.cry_search_count(), 1, "one search for a pack of one class")
	assert_eq(after, before, "those not reached stay in their tiers and fill no slot")


func test_a_cry_across_a_floor_follows_open_ways_only() -> void:
	_build(_cry_place(true), CRY_PARTY_FEET, ACTIVE_ONE, STILL_ONE)
	var crier: BearerId = _add(1, CRIER_FEET, CRY_REACH)
	var b: BearerId = _add(2, B_FEET, CRY_REACH)
	_step()
	var reached: Array[BearerId] = []
	_activity.cry_across_floor(_clocks, crier, [b] as Array[BearerId], CRY_RANGE, CRY_REST, reached)
	assert_false(_has(reached, b), "B's way shut by its door: not reached")


func test_a_crier_searches_at_most_once_per_cry_rest() -> void:
	_build(_cry_place(), CRY_PARTY_FEET, ACTIVE_ONE, STILL_ONE)
	var crier: BearerId = _add(1, CRIER_FEET, CRY_REACH)
	var b: BearerId = _add(2, B_FEET, CRY_REACH)
	var pack: Array[BearerId] = [b]
	var reached: Array[BearerId] = []
	_step()
	_activity.cry_across_floor(_clocks, crier, pack, CRY_RANGE, CRY_REST, reached)
	var first: int = reached.size()
	_step(REST_FRAMES - 1)
	_activity.cry_across_floor(_clocks, crier, pack, CRY_RANGE, CRY_REST, reached)
	var within_rest: int = _activity.cry_search_count()
	var second: int = reached.size()
	_step()
	_activity.cry_across_floor(_clocks, crier, pack, CRY_RANGE, CRY_REST, reached)
	assert_eq(first, 1, "the first cry reaches B")
	assert_eq(within_rest, 1, "a second cry within cry_rest makes no second search (AC-96)")
	assert_eq(second, 0, "and reaches nobody across a floor")
	assert_eq(_activity.cry_search_count(), 2, "cry_rest passed: a new cry searches again")
	assert_eq(reached.size(), 1, "and reaches B")


func test_the_cry_search_is_bounded_by_cry_range() -> void:
	var place: FakeActivityPlace = FakeActivityPlace.new(CHAIN_PIECES)
	for piece: int in CHAIN_PIECES:
		place.add_box(piece, AABB(Vector3(piece * 10.0 - 5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
		if piece > 0:
			place.join(KIND_CLASS, piece - 1, piece, CHAIN_LINK)
	_build(place, Vector3.ZERO)
	var crier: BearerId = _add(1, Vector3.ZERO, CRY_REACH)
	var far: BearerId = _add(2, Vector3((CHAIN_PIECES - 1) * 10.0, 0.0, 0.0), CRY_REACH)
	_step()
	var reached: Array[BearerId] = []
	_activity.cry_across_floor(_clocks, crier, [far] as Array[BearerId], CRY_RANGE, CRY_REST, reached)
	assert_eq(_activity.cry_pieces_visited(), CHAIN_WITHIN,
			"the search settles only the pieces within cry_range of path")
	assert_eq(reached.size(), 0, "a member 30 m of path away: not reached")


# --- Decision 6: an archer with reach ranks with route candidates --------------------------------

func test_an_archer_on_a_wall_with_reach_takes_an_active_slot_ahead_of_a_ground_creature_with_a_longer_route() -> void:
	_build(_wall_place(), GROUND_FEET, ACTIVE_ONE, STILL_ONE)
	var archer: BearerId = _add(1, ARCHER_FEET)
	var ground: BearerId = _add(2, YARD_FEET)
	_creatures.set_reaches(archer, true)
	_step()
	assert_eq(_activity.route_cost_of(archer), ActivityRules.NO_ROUTE, "no route up the wall")
	assert_almost_eq(_activity.route_cost_of(ground), YARD_ROUTE, 0.001, "40 m of route to the yard")
	assert_eq(_activity.tier_of(archer), A, "the archer, seen and reaching the party: Active")
	assert_eq(_activity.tier_of(ground), S, "the ground creature: the next slot, Still")


func test_an_archer_on_a_wall_without_reach_is_still_and_the_ground_creature_active() -> void:
	_build(_wall_place(), GROUND_FEET, ACTIVE_ONE, STILL_ONE)
	var archer: BearerId = _add(1, ARCHER_FEET)
	var ground: BearerId = _add(2, YARD_FEET)
	_step()
	assert_eq(_activity.tier_of(archer), S, "seen only, no act that reaches: Still (Validation 4)")
	assert_eq(_activity.tier_of(ground), A, "the ground creature by route: Active")

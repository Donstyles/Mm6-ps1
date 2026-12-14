## Creature behaviour story 102: `CreatureActivity`, the activity step of ADR-0020 Decisions 5 and
## 6: a bounded reversed search a size class from the party's piece, candidates by a piece index,
## `ActivityRules`' ranking and cut, and every creature held in one tier of the think ring, the
## path queue and the `MoverRegistry`. ADR-0020 Validation 4; ADR-0010 Decision 13 and its sixth
## amendment; creature-behaviour rules 3 and 4. Every fixture is built here from named figures over
## `FakeActivityPlace`, `FakeActivityCreatures`, `RecordingActivityPaths` and a real registry.
extends "res://tests/support/test_case.gd"

## `activity_settle_max` (story 107) at `place_pieces_max`: more pieces than any fixture here
## reaches, so a recompute job settles whole and cuts in the frame it starts.
const SETTLE_WHOLE: int = CreaturesSchema.PLACE_PIECES_MAX
## ADR-0013's caps, `creatures_active_max` and `creatures_still_max` (ADR-0020 Decision 5).
const ACTIVE_MAX: int = 24
const STILL_MAX: int = 24
## One frame of world time at 60 fps; `activity_interval` 0.25 s is 15 of them.
const STEP: float = 1.0 / 60.0
const INTERVAL_FRAMES: int = 15
## More than `demote_delay` (2.0 s) plus one interval, in frames.
const PAST_DELAY_FRAMES: int = 150
## Validation 4's fixture: two stacked pieces 10 m apart; the party above, the creature below.
const UPPER: int = 0
const LOWER: int = 1
const FAR: int = 2
const SIDE: int = 3
const PARTY_FEET: Vector3 = Vector3(0.0, 10.0, 0.0)
const BELOW_FEET: Vector3 = Vector3(0.0, 0.0, 0.0)
const FAR_FEET: Vector3 = Vector3(500.0, 10.0, 0.0)
const SIDE_FEET: Vector3 = Vector3(12.0, 0.0, 0.0)
## Validation 4's stair, 40 m of path.
const STAIR: float = 40.0
## A fixture kind: its size class, `sense_reach`, radius and height.
const KIND_CLASS: int = 0
const REACH: float = 20.0
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
## The party's longest shot (Hits' `shot_range`), under `REACH` so sight holds by `REACH`.
const SHOT_RANGE: float = 15.0
const GATE: int = 0
## The ring's `think_interval` (GDD rule 3, 0.2 s): a take of one interval thinks every member once.
const THINK_INTERVAL: float = 0.2
## Validation 5's chain: pieces 40 m apart from the party's; `route_reach_max` 150 m reaches 3.
const CHAIN_LENGTH: int = 7
const CHAIN_EDGE: float = 40.0
const CHAIN_SPACING: float = 10.0
const CHAIN_REACHED: int = 4
const CHAIN_REACH: float = 100.0
## The allocation and tier-of fixtures: 40 creatures over 10 pieces in a row.
const CROWD: int = 40
const CROWD_PIECES: int = 10
const WARM_FRAMES: int = 60
const COUNTED_FRAMES: int = 120

const A: int = ActivityRules.Tier.ACTIVE
const S: int = ActivityRules.Tier.STILL
const D: int = ActivityRules.Tier.DORMANT

var _clocks: ClockView
var _writer: ClockWriter
var _place: FakeActivityPlace
var _creatures: FakeActivityCreatures
var _paths: RecordingActivityPaths
var _registry: MoverRegistry
var _party: FixedPartyBodyView
var _activity: CreatureActivity
var _log: Array[String] = []


func _knobs() -> ActivityKnobs:
	return ActivityKnobs.from_row({
		"activity_interval": 0.25,
		"activity_margin": 8.0,
		"route_reach_max": 150.0,
		"demote_delay": 2.0,
		"floor_gap": 2.5,
		"activity_settle_max": SETTLE_WHOLE,
	})


# Validation 4's place: the upper and lower pieces, a far piece and a piece beside the lower one.
func _stacked_place() -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(4)
	place.add_box(UPPER, AABB(Vector3(-5.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(LOWER, AABB(Vector3(-5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(FAR, AABB(Vector3(495.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(SIDE, AABB(Vector3(5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	return place


func _build(place: FakeActivityPlace, active_max: int = ACTIVE_MAX,
		still_max: int = STILL_MAX) -> void:
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_place = place
	_creatures = FakeActivityCreatures.new()
	_paths = RecordingActivityPaths.new(_log)
	_registry = MoverRegistry.new(_clocks, 4.0)
	_party = FixedPartyBodyView.new()
	_party.feet_value = PARTY_FEET
	_activity = CreatureActivity.new(_knobs(), active_max, still_max, _place, _party, _creatures,
			_paths, _registry)
	_activity.set_party_shot_range(SHOT_RANGE)


func _add(number: int, feet: Vector3, reach: float = REACH) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_creatures.put(id, feet)
	_activity.add_creature(id, number, KIND_CLASS, reach, RADIUS, HEIGHT)
	return id


func _step(count: int = 1, world_step: float = STEP) -> void:
	for index: int in count:
		_writer.write(world_step, world_step, STEP, 1.0, ClockView.Level.RUNNING, world_step > 0.0)
		_activity.step_activity(_clocks)


func _in_ring(id: BearerId) -> bool:
	var ring: ThinkRing = _activity.ring()
	for position: int in ring.size():
		if _activity.id_at(ring.entry_at(position)).equals(id):
			return true
	return false


# --- Validation 4: the floor below sleeps ---------------------------------------------------------

func test_the_floor_below_with_no_edge_and_no_sight_is_dormant() -> void:
	_build(_stacked_place())
	var below: BearerId = _add(1, BELOW_FEET)

	_step()

	assert_eq(_activity.tier_of(below), D, "no route, no sight: Dormant")
	assert_false(_registry.has_body(below), "a Dormant creature has no body")
	assert_false(_in_ring(below), "a Dormant creature does not think")


func test_the_floor_below_seen_through_a_grating_is_still() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.see(UPPER, LOWER)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)

	_step()

	assert_eq(_activity.tier_of(below), S, "sight alone: Still")
	assert_true(_registry.has_body(below), "a Still creature has a body to hit")
	assert_false(_in_ring(below), "a Still creature does not think")


func test_the_floor_below_with_a_40_m_edge_is_active() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)

	_step()

	assert_eq(_activity.tier_of(below), A, "a 40 m stair: Active")
	assert_almost_eq(_activity.route_cost_of(below), STAIR, 0.001, "its route cost")
	assert_true(_in_ring(below), "an Active creature thinks")


func test_the_search_crosses_open_edges_only() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR, GATE)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)

	_step()
	var shut: int = _activity.tier_of(below)
	place.set_gate(GATE, true)
	_step(INTERVAL_FRAMES)

	assert_eq(shut, D, "the stair's door shut: no route")
	assert_eq(_activity.tier_of(below), A, "the door open: Active at the next recompute")


# --- When it recomputes ---------------------------------------------------------------------------

func test_it_recomputes_at_once_then_every_activity_interval_and_not_between() -> void:
	_build(_stacked_place())
	_add(1, BELOW_FEET)

	_step()
	var first: int = _activity.recompute_count()
	_step(INTERVAL_FRAMES - 1)
	var between: int = _activity.recompute_count()
	_step()
	var at_interval: int = _activity.recompute_count()
	_step(INTERVAL_FRAMES * 4, 0.0)
	var stopped: int = _activity.recompute_count()

	assert_eq(first, 1, "the first step recomputes")
	assert_eq(between, 1, "14 frames (0.233 s): none")
	assert_eq(at_interval, 2, "15 frames (0.25 s): one")
	assert_eq(stopped, 2, "a stopped world: none")


func test_a_change_of_the_partys_piece_recomputes_in_that_step() -> void:
	_build(_stacked_place())
	_add(1, BELOW_FEET)
	_step()

	_party.feet_value = FAR_FEET
	_step()
	var moved: int = _activity.recompute_count()
	_party.feet_value = Vector3(600.0, 10.0, 0.0)
	_step()
	var no_piece: int = _activity.recompute_count()

	assert_eq(moved, 2, "the party's piece changed: recomputed that step")
	assert_eq(no_piece, 2, "a point in no piece keeps the last piece: no recompute")


# --- Promotion and demotion -----------------------------------------------------------------------

func test_a_promotion_from_dormant_sets_the_body_at_the_kept_place_and_joins_behind_the_cursor() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	place.join(KIND_CLASS, UPPER, SIDE, STAIR, GATE)
	_build(place)
	var first: BearerId = _add(1, BELOW_FEET)
	var second: BearerId = _add(2, Vector3(1.0, 0.0, 1.0))
	var late: BearerId = _add(3, SIDE_FEET)
	_step()
	var before: int = _activity.tier_of(late)
	var taken: PackedInt32Array = PackedInt32Array()
	_activity.ring().take_due(THINK_INTERVAL / 2.0, THINK_INTERVAL, taken)

	place.set_gate(GATE, true)
	_step(INTERVAL_FRAMES)
	var round: PackedInt32Array = PackedInt32Array()
	var count: int = _activity.ring().take_due(THINK_INTERVAL, THINK_INTERVAL, round)

	assert_eq(before, D, "behind a shut door: Dormant")
	assert_eq(_activity.tier_of(late), A, "the door open: Active")
	assert_true(_registry.has_body(late), "its body is in the registry")
	assert_eq(_registry.feet_of(late), SIDE_FEET, "at its kept place")
	assert_eq(count, 3, "one round thinks all three")
	assert_true(_activity.id_at(round[0]).equals(second), "the cursor was at the second")
	assert_true(_activity.id_at(round[1]).equals(first), "then the first")
	assert_true(_activity.id_at(round[2]).equals(late), "the woken one last: just behind the cursor")


func test_a_demotion_leaves_the_ring_is_forgotten_and_a_dormant_body_leaves_the_registry() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	var was: int = _activity.tier_of(below)

	_party.feet_value = FAR_FEET
	_step(PAST_DELAY_FRAMES)

	assert_eq(was, A, "Active by its stair")
	assert_eq(_activity.tier_of(below), D, "out of reach and quiet past demote_delay: Dormant")
	assert_false(_in_ring(below), "it left the ring")
	assert_eq(_paths.forgotten, [1] as Array[int], "the path queue forgot it once")
	assert_false(_registry.has_body(below), "its body left the registry")


func test_a_demotion_waits_demote_delay() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()

	_party.feet_value = FAR_FEET
	_step(INTERVAL_FRAMES * 8)
	var at_175: int = _activity.tier_of(below)
	_step()

	assert_eq(at_175, A, "1.75 s below: still Active")
	assert_eq(_activity.tier_of(below), D, "2.0 s below: Dormant")


func test_a_still_creature_has_a_body_and_is_not_in_the_ring_or_the_queue() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_build(place, 1, 1)
	var near: BearerId = _add(1, BELOW_FEET)
	var next: BearerId = _add(2, Vector3(2.0, 0.0, 0.0))
	var last: BearerId = _add(3, Vector3(4.0, 0.0, 0.0))

	_step()

	assert_eq([_activity.tier_of(near), _activity.tier_of(next), _activity.tier_of(last)],
			[A, S, D], "the cut by distance: Active, Still, Dormant")
	assert_true(_registry.has_body(next), "the Still one stands in the registry")
	assert_false(_in_ring(next), "and does not think")
	assert_false(_registry.has_body(last), "the Dormant one has no body")


func test_a_creature_that_is_not_quiet_is_never_demoted() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	_creatures.set_mind(below, &"hunting")

	_party.feet_value = FAR_FEET
	_step(PAST_DELAY_FRAMES * 2)

	assert_eq(_activity.tier_of(below), A, "Hunting out of reach: kept Active")
	assert_true(_in_ring(below), "still thinking")
	assert_eq(_paths.forgotten.size(), 0, "never forgotten")


func test_a_creature_waiting_in_the_path_queue_is_not_quiet() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	_paths.ask(below)

	_party.feet_value = FAR_FEET
	_step(PAST_DELAY_FRAMES * 2)

	assert_eq(_activity.tier_of(below), A, "a queued path keeps it Active")


func test_a_creature_taken_dormant_and_back_keeps_its_record() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_build(place)
	var below: BearerId = _creatures_put_full(1)
	_step()
	var left_with: Dictionary = _creatures.record_of(below)

	_party.feet_value = FAR_FEET
	_step(PAST_DELAY_FRAMES)
	var away: int = _activity.tier_of(below)
	_party.feet_value = PARTY_FEET
	_step()

	assert_eq(away, D, "taken Dormant")
	assert_eq(_activity.tier_of(below), A, "back to Active the step the party came back")
	assert_eq(_creatures.record_of(below), left_with, "place, facing, mind, meter, hand, health kept")
	assert_eq(_registry.feet_of(below), left_with["feet"], "its body set again at its kept place")


func _creatures_put_full(number: int) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_creatures.put(id, Vector3(1.5, 0.0, -2.0), 2.25, 7.0)
	_activity.add_creature(id, number, KIND_CLASS, REACH, RADIUS, HEIGHT)
	return id


# --- The piece index and the search's bound -------------------------------------------------------

func test_an_active_creature_walking_into_another_piece_moves_in_the_index_that_frame() -> void:
	var place: FakeActivityPlace = _stacked_place()
	place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	var listed: Array[BearerId] = []

	_creatures.set_feet(below, SIDE_FEET)
	_activity.track_pieces()

	assert_eq(_activity.piece_of(below), SIDE, "its piece is the one it walked into")
	_activity.creatures_in_piece(SIDE, listed)
	assert_eq(listed.size(), 1, "listed in the new piece")
	_activity.creatures_in_piece(LOWER, listed)
	assert_eq(listed.size(), 0, "and no longer in the old one")


func test_the_search_visits_no_piece_past_route_reach_max() -> void:
	var place: FakeActivityPlace = FakeActivityPlace.new(CHAIN_LENGTH)
	for piece: int in CHAIN_LENGTH:
		var x: float = piece * CHAIN_SPACING
		place.add_box(piece, AABB(Vector3(x - 5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
		if piece > 0:
			place.join(KIND_CLASS, piece - 1, piece, CHAIN_EDGE)
	_build(place)
	_party.feet_value = Vector3.ZERO
	var inside: BearerId = _add(1, Vector3((CHAIN_REACHED - 1) * CHAIN_SPACING, 0.0, 0.0), CHAIN_REACH)
	var past: BearerId = _add(2, Vector3(CHAIN_REACHED * CHAIN_SPACING, 0.0, 0.0), CHAIN_REACH)

	_step()

	assert_eq(_activity.pieces_visited(), CHAIN_REACHED, "0, 40, 80 and 120 m: four pieces")
	assert_eq(place.edge_asks, CHAIN_REACHED, "edges read for those four only")
	assert_eq(_activity.tier_of(inside), A, "120 m of path: a route")
	assert_eq(_activity.route_cost_of(past), ActivityRules.NO_ROUTE, "160 m: never reached")
	assert_eq(_activity.tier_of(past), D, "and Dormant")


# --- Steady state and every creature's tier -------------------------------------------------------

func _crowd() -> Array[BearerId]:
	var place: FakeActivityPlace = FakeActivityPlace.new(CROWD_PIECES)
	for piece: int in CROWD_PIECES:
		var x: float = piece * CHAIN_SPACING
		place.add_box(piece, AABB(Vector3(x - 5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
		if piece > 0:
			place.join(KIND_CLASS, piece - 1, piece, CHAIN_SPACING)
		place.see(0, piece)
	_build(place)
	_party.feet_value = Vector3.ZERO
	var ids: Array[BearerId] = []
	for number: int in CROWD:
		var piece: int = number % CROWD_PIECES
		ids.append(_add(number, Vector3(piece * CHAIN_SPACING, 0.0, float(number / CROWD_PIECES)),
				CHAIN_REACH))
	return ids


func test_the_step_allocates_nothing_after_its_first_use() -> void:
	_crowd()
	_step(WARM_FRAMES)
	var objects: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var memory: int = int(Performance.get_monitor(Performance.MEMORY_STATIC))
	var recomputes: int = _activity.recompute_count()

	_step(COUNTED_FRAMES)

	assert_eq(_activity.recompute_count() - recomputes, COUNTED_FRAMES / INTERVAL_FRAMES,
			"the counted frames held recomputes")
	assert_eq(int(Performance.get_monitor(Performance.OBJECT_COUNT)), objects, "no object made")
	assert_eq(int(Performance.get_monitor(Performance.MEMORY_STATIC)), memory, "no memory taken")


func test_tier_of_answers_for_every_placed_creature() -> void:
	var ids: Array[BearerId] = _crowd()
	var before: Array[int] = []
	for id: BearerId in ids:
		before.append(_activity.tier_of(id))

	_step()
	var counts: Array[int] = [0, 0, 0]
	for id: BearerId in ids:
		counts[_activity.tier_of(id)] += 1

	assert_eq(before, _all(D, CROWD),
			"before the first step every creature is Dormant")
	assert_eq(counts, [ACTIVE_MAX, CROWD - ACTIVE_MAX, 0] as Array[int],
			"24 Active, 16 Still, none Dormant")
	assert_eq(_activity.tier_of(BearerId.for_creature(CROWD + 1)), D,
			"a creature never placed answers Dormant")


func _all(value: int, count: int) -> Array[int]:
	var out: Array[int] = []
	for index: int in count:
		out.append(value)
	return out

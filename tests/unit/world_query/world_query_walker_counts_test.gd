## World queries story 024: the walker's queries a step are bounded (ADR-0010 Decision 3's counts;
## ADR-0013 Decisions 8 and 10). `CylinderWalker.queries_last_step` counts by Decision 3's rule (a
## ray 1, each gap ray 1, an overlap 1, a sweep that hits 2 and one that misses 1, the up cast
## always 1: lead ruling 2); the fake's tallies are the cross-check. Counted, never timed. Run on a
## `FakeWorldQuery` with a real `MoverRegistry`. Story 024b: the bounds are the capped counted worst,
## derived below from the per-unit counts; one step-up try an air round; `pieces_max` a step.
extends "res://tests/support/test_case.gd"

## Story 024b: the counted worst, derived from the per-unit counts `queries_last_step` keeps
## (story 024): a sweep that hits 2 (cast and rest info), one that misses 1, an up cast 1, a
## `ground_at` at worst its 5 rays, an overlap 1.
const HIT: int = 2
const MISS: int = 1
const UP: int = 1
const GROUND: int = CylinderWalker.GAP_RAYS_WORST
const OVERLAP: int = 1
## A lifted sweep at worst: its `SLIDES_MAX` casts all hitting, the seam retry's back-off cast
## clear, and its casts all hitting again (13).
const LIFTED_WORST: int = CylinderWalker.SLIDES_MAX * HIT + MISS + CylinderWalker.SLIDES_MAX * HIT
## A piece at worst: the up cast, the lifted sweep, a roof edge's unlifted re-sweep (story 018
## ruling 7) as costly, and the ground (32).
const PIECE_WORST: int = UP + LIFTED_WORST + LIFTED_WORST + GROUND
## The one step-up try an air round: failing after its up cast, forward cast and far ground (8);
## holding, a second ground at the body's end (13).
const TRY_FAILS: int = UP + HIT + GROUND
const TRY_HOLDS: int = TRY_FAILS + GROUND
## An air round at worst: its casts all hitting, the first a wall whose try fails, the last a floor
## with no ground under the middle (a lip), then the lip carry's casts all hitting (25). A try that
## holds ends the round at its first cast: HIT + TRY_HOLDS, 15, is under it.
const AIR_ROUND_WORST: int = CylinderWalker.SLIDES_MAX * HIT + TRY_FAILS + GROUND \
		+ CylinderWalker.SLIDES_MAX * HIT
## A step's fixed queries: the stuck overlap, the push overlap and, on a mover, its carry sweep
## (one that hits ends the step) (3).
const FIXED: int = OVERLAP + OVERLAP + MISS
## The counted worst a step, no pushing part: `pieces_max` pieces across all its walk rounds, and
## an air round in each of the other `ROUNDS_MAX - 1` rounds (718). Each pushing part adds HIT.
const FRAME_WORST: int = FIXED + WalkerBodies.PIECES_MAX * PIECE_WORST \
		+ (CylinderWalker.ROUNDS_MAX - 1) * AIR_ROUND_WORST
## The worst scene's speed: run 9 plus push 8, plus the criterion's 2 m/s push, m/s.
const WORST_SPEED: float = 17.0
const WORST_PUSH: float = 2.0
## The worst scene's step, s, and how many steps it runs.
const WORST_DT: float = 0.2
const WORST_STEPS: int = 100
## Creature bodies near the party in criterion 3, and how far out they stand at most, m.
const CROWD: int = 30
const CROWD_REACH: float = 10.0
## Steps of the allocation check (criterion 4).
const ALLOCATION_STEPS: int = 600
## Story 024b's roof edges: the first roof's underside, each next one this much lower (all above
## the unlifted body's top, 1.801), their tops and how far each runs past its front face, m.
const ROOF_FIRST: float = 2.2
const ROOF_DROP: float = 0.015
const ROOF_TOP: float = 3.0
const ROOF_DEPTH: float = 4.0
## Story 024b's walk, air, walk, air: a ledge (top 0) ending at `LEDGE_END`; just past the body's
## reach from there a block (top `BLOCK_TOP`) whose face the falling body meets first and steps up
## onto; on the block a rise (top `RISE_TOP`, from `RISE_FACE`) that stops the try's forward cast
## and is walked onto; both end at the far edge over a pit (`PIT_FLOOR`). A near far edge is left
## within the step's pieces, a far one only past them.
const LEDGE_END: float = 1.0
const BLOCK_FACE: float = 1.405
const BLOCK_TOP: float = 0.2
const RISE_FACE: float = 2.6
const RISE_TOP: float = 0.5
const PIT_FLOOR: float = -5.0
const FAR_NEAR: float = 2.95
const FAR_PAST: float = 3.5
## The ghost contact's normal at the air wall, between the wall's and its side.
const GHOST_NORMAL: Vector3 = Vector3(-1.0, 0.0, -1.0)

var _world: FakeWorldQuery
var _registry: MoverRegistry
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_registry = MoverRegistry.new(ClockView.new(), WalkerBodies.GRID)
	_walker = WalkerBodies.walker(_world, null, _registry)
	_events.clear()


func test_walking_open_floor_at_5_is_5_queries_and_at_9_over_0_1_s_is_29() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(5.0, 0.0, 0.0), 1.0 / 60.0, WorldQuery.MASK_BODY, _events)

	assert_eq(_walker.queries_last_step, 5, "a 1/60 s step at 5 m/s")
	assert_eq([_world.overlaps, _world.up_sweeps(), _world.sweeps - _world.up_sweeps(), _world.grounds,
			_world.ground_rays], [2, 1, 1, 1, 1], "the fake agrees: 2 overlaps, up, lifted, 1 ground of 1 ray")
	_world.clear_log()

	_walker.step(state, Vector3(9.0, 0.0, 0.0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_walker.queries_last_step, 29, "a 0.1 s step at 9 m/s: 2 + 9 pieces of 3")
	assert_eq(_world.overlaps + _world.sweeps + _world.ground_rays, 29, "the fake's tallies sum the same")


func test_a_gap_answered_by_the_along_pair_counts_its_3_rays_as_the_fake_casts_them() -> void:
	# Story 026b: a middle ray missing over a 0.3 m gap, the pair along the move answering, is
	# counted as the 3 rays cast (no longer the worst 5), so the count equals the fake's tallies.
	_world.add_box(AABB(Vector3(-5.0, -1.0, -3.0), Vector3(5.0, 1.0, 6.0)), &"stone")
	_world.add_box(AABB(Vector3(0.3, -1.0, -3.0), Vector3(5.0, 1.0, 6.0)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.5, 0.0, 0.0))

	_walker.step(state, Vector3(5.0, 0.0, 0.0), 0.2, WorldQuery.MASK_BODY, _events)

	assert_true(_world.ground_rays > _world.grounds, "set-up: some ground was asked of the gap pairs")
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND, "set-up: walked over the gap")
	assert_eq(_walker.queries_last_step, _world.overlaps + _world.sweeps + _world.ground_rays,
			"the walker counts what the fake cast")


func test_a_worst_scene_of_seamed_corner_and_gaps_stays_in_every_bound_over_100_steps() -> void:
	# An inner corner (walls facing -X and -Z), the middle line over a gap on every piece (the
	# ground answers by the gap rule, so each ground counts its 5 rays), and a ghost contact at
	# the seam where the party is pressed into the corner.
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.add_box(AABB(Vector3(4.0, 0.0, -10.0), Vector3(1.0, 3.0, 20.0)), &"stone")
	_world.add_box(AABB(Vector3(-10.0, 0.0, 1.0), Vector3(20.0, 3.0, 1.0)), &"stone")
	_world.ground_script = _gap_ground()
	var velocity: Vector3 = Vector3(WORST_SPEED + WORST_PUSH, 0.0, WORST_PUSH)
	var dry: WalkerState = WalkerBodies.on_ground(Vector3(3.3, 0.0, 0.5))
	_walker.step(dry, velocity, WORST_DT, WorldQuery.MASK_BODY, _events)
	var seam: Vector3 = dry.feet + Vector3.UP * (WalkerBodies.collision().skin + WalkerBodies.STEP_HEIGHT)
	_world.add_seam(seam, Vector3(-1.0, 0.0, 0.0))
	var worst: int = 0

	for index: int in WORST_STEPS:
		var state: WalkerState = WalkerBodies.on_ground(Vector3(3.3, 0.0, 0.5))
		_world.clear_log()
		_walker.step(state, velocity, WORST_DT, WorldQuery.MASK_BODY, _events)
		worst = maxi(worst, _walker.queries_last_step)
		assert_true(_walker.piece_queries_max_last_step <= PIECE_WORST,
				"step %d: a piece counted %d" % [index, _walker.piece_queries_max_last_step])
		assert_true(_walker.rounds_last_step <= CylinderWalker.ROUNDS_MAX, "step %d: rounds" % index)
		assert_true(_walker.queries_last_step <= FRAME_WORST,
				"step %d: %d queries" % [index, _walker.queries_last_step])
		assert_true(_walker.queries_last_step >= _world.overlaps + _world.sweeps + _world.ground_rays,
				"step %d: the walker's count is never under the fake's tallies" % index)
		assert_eq(_walker.pieces_undone_last_step, 1, "step %d: the walk ends in the corner" % index)
		assert_true(_world.sweep_starts.has(seam), "step %d: a sweep started at the seam (its ghost)" % index)
	assert_true(worst > 100, "the scene is heavy (%d at worst)" % worst)


func test_two_air_rounds_off_a_ledge_stay_in_every_bound_over_100_steps() -> void:
	# A ledge whose top is at 0 ending at x 0.8, a pit below, and a wall past the pit. Each step:
	# an air round resting on the ledge (a landing), the walk off its edge, then an air round onto
	# the ledge's lip and its carry.
	_world.add_box(AABB(Vector3(-5.0, -1.0, -5.0), Vector3(5.8, 1.0, 10.0)), &"stone")
	_world.add_plane(Plane(Vector3.UP, -5.0), &"stone")
	_world.add_box(AABB(Vector3(1.6, -5.0, -5.0), Vector3(1.0, 11.0, 10.0)), &"stone")
	var velocity: Vector3 = Vector3(WORST_SPEED + WORST_PUSH, 0.0, 0.0)

	for index: int in WORST_STEPS:
		var state: WalkerState = WalkerBodies.on_ground(Vector3(0.3, 0.0005, -0.4 + 0.008 * float(index)))
		state.where = CylinderWalker.Where.IN_AIR
		_world.clear_log()
		_walker.step(state, velocity, WORST_DT, WorldQuery.MASK_BODY, _events)
		assert_eq(_walker.rounds_last_step, 3, "step %d: air, walk, air" % index)
		assert_true(_walker.air_round_queries_max_last_step > 0, "step %d: air rounds counted" % index)
		assert_true(_walker.air_round_queries_max_last_step <= AIR_ROUND_WORST,
				"step %d: an air round counted %d" % [index, _walker.air_round_queries_max_last_step])
		assert_true(_walker.piece_queries_max_last_step <= PIECE_WORST, "step %d: a piece" % index)
		assert_true(_walker.queries_last_step <= FRAME_WORST, "step %d: %d" % [index, _walker.queries_last_step])
		assert_true(_walker.queries_last_step >= _world.overlaps + _world.sweeps + _world.ground_rays,
				"step %d: the walker's count is never under the fake's tallies" % index)


func test_an_air_round_against_a_wall_with_a_step_up_try_stays_in_every_bound_over_100_steps() -> void:
	# A wall too tall to step up, the party falling beside it and moving into it each step.
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.add_box(AABB(Vector3(1.0, 0.0, -10.0), Vector3(1.0, 6.0, 20.0)), &"stone")

	for index: int in WORST_STEPS:
		var state: WalkerState = WalkerBodies.on_ground(Vector3(0.5, 2.0 + 0.02 * float(index), 0.0))
		state.where = CylinderWalker.Where.IN_AIR
		_world.clear_log()
		_walker.step(state, Vector3(WORST_SPEED + WORST_PUSH, 0.0, WORST_PUSH), WORST_DT,
				WorldQuery.MASK_BODY, _events)
		assert_eq(_world.up_sweeps(), 1, "step %d: the step-up try cast up once" % index)
		assert_true(_walker.air_round_queries_max_last_step > 0, "step %d: the air round counted" % index)
		assert_true(_walker.air_round_queries_max_last_step <= AIR_ROUND_WORST,
				"step %d: an air round counted %d" % [index, _walker.air_round_queries_max_last_step])
		assert_true(_walker.rounds_last_step <= CylinderWalker.ROUNDS_MAX, "step %d: rounds" % index)
		assert_true(_walker.queries_last_step <= FRAME_WORST, "step %d: %d" % [index, _walker.queries_last_step])
		assert_true(_walker.queries_last_step >= _world.overlaps + _world.sweeps + _world.ground_rays,
				"step %d: the walker's count is never under the fake's tallies" % index)


func test_a_roof_edge_at_every_piece_re_sweeps_each_piece_unlifted_within_the_counted_worst() -> void:
	# Story 024b: roofs whose front faces stand a piece apart, each underside lower than the last:
	# every piece's lifted sweep meets the next face above the unlifted body's top with no progress
	# (its seam retry too), and the unlifted re-sweep (story 018 ruling 7) walks it under the roof.
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	var skin: float = WalkerBodies.collision().skin
	for index: int in WalkerBodies.PIECES_MAX:
		var face: float = WalkerBodies.RADIUS + skin + WalkerBodies.GROUND_PROBE_STEP * float(index)
		var underside: float = ROOF_FIRST - ROOF_DROP * float(index)
		_world.add_box(AABB(Vector3(face, underside, -5.0), Vector3(ROOF_DEPTH, ROOF_TOP - underside, 10.0)),
				&"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(WORST_SPEED + WORST_PUSH, 0.0, 0.0), WORST_DT, WorldQuery.MASK_BODY, _events)

	var unlifted: int = 0
	for index: int in _world.sweep_starts.size():
		if is_equal_approx(_world.sweep_starts[index].y, skin) and _world.sweep_motions[index].x > 0.0:
			unlifted += 1
	assert_eq(unlifted, WalkerBodies.PIECES_MAX, "every piece was re-swept unlifted")
	assert_eq(_walker.pieces_undone_last_step, 0, "and each re-sweep walked on")
	assert_almost_eq(state.feet.x, WalkerBodies.GROUND_PROBE_STEP * float(WalkerBodies.PIECES_MAX), 0.0001,
			"20 pieces walked under the roofs")
	assert_true(_walker.piece_queries_max_last_step <= PIECE_WORST,
			"a piece counted %d" % _walker.piece_queries_max_last_step)
	assert_true(_walker.queries_last_step <= FRAME_WORST, "%d queries" % _walker.queries_last_step)
	assert_true(_walker.queries_last_step >= _world.overlaps + _world.sweeps + _world.ground_rays,
			"the walker's count is never under the fake's tallies")


func test_an_air_round_with_a_wall_at_every_cast_makes_one_step_up_try_at_the_first() -> void:
	# Story 024b: a wall too tall to step up and, where the falling body first meets it, a scripted
	# ghost contact (normal between the wall's and its side) that stops each slide: every one of the
	# round's casts meets a wall. Only the first is a step-up try.
	_world.add_box(AABB(Vector3(1.0, 0.0, -10.0), Vector3(1.0, 6.0, 20.0)), &"stone")
	var velocity: Vector3 = Vector3(WORST_SPEED + WORST_PUSH, 0.0, WORST_PUSH)
	_walker.step(_falling(), velocity, WORST_DT, WorldQuery.MASK_BODY, _events)
	# The try's up cast starts where the first cast met the wall.
	var met: Vector3 = _world.sweep_starts[1]
	_world.add_seam(met, GHOST_NORMAL)
	_world.clear_log()

	_walker.step(_falling(), velocity, WORST_DT, WorldQuery.MASK_BODY, _events)

	var casts: int = 0
	for index: int in _world.sweep_motions.size():
		var motion: Vector3 = _world.sweep_motions[index]
		if motion.x != 0.0 or motion.z != 0.0:
			casts += 1
			assert_true(_world.sweep_fractions[index] < 1.0, "cast %d met a wall" % casts)
	assert_eq(casts, CylinderWalker.SLIDES_MAX, "the round made all its casts")
	assert_eq(_walker.rounds_last_step, 1, "one air round")
	assert_eq(_world.up_sweeps(), 1, "one step-up try in the round")
	assert_eq(_world.sweep_starts[1], met, "the try is the first wall cast's")
	assert_true(_world.sweep_motions[1].y > 0.0 and _world.sweep_motions[1].x == 0.0, "sweep 2 is its up cast")
	assert_true(_walker.air_round_queries_max_last_step <= AIR_ROUND_WORST,
			"the air round counted %d" % _walker.air_round_queries_max_last_step)
	assert_true(_walker.queries_last_step <= FRAME_WORST, "%d queries" % _walker.queries_last_step)


func test_walk_air_walk_air_stays_within_the_counted_worst() -> void:
	# Story 024b: off the ledge (walk), meeting the block's face in the air and stepping up onto it
	# (air), over the rise to the far edge (walk), and off it (air): 18 pieces, under the cap.
	var state: WalkerState = _ledge_and_block(FAR_NEAR)

	assert_eq(_walker.rounds_last_step, CylinderWalker.ROUNDS_MAX, "walk, air, walk, air")
	assert_eq(_kinds(), [WalkEvent.Kind.LEFT_GROUND, WalkEvent.Kind.LANDED, WalkEvent.Kind.STEPPED_UP,
			WalkEvent.Kind.LEFT_GROUND], "left the ledge, stepped up onto the block, onto the rise, off it")
	assert_eq(state.where, CylinderWalker.Where.IN_AIR, "In the air past the far edge")
	assert_true(_world.up_sweeps() <= WalkerBodies.PIECES_MAX + 1, "%d up casts" % _world.up_sweeps())
	assert_true(_walker.piece_queries_max_last_step <= PIECE_WORST, "a piece")
	assert_true(_walker.air_round_queries_max_last_step <= AIR_ROUND_WORST, "an air round")
	assert_true(_walker.queries_last_step <= FRAME_WORST, "%d queries" % _walker.queries_last_step)
	assert_true(_walker.queries_last_step >= _world.overlaps + _world.sweeps + _world.ground_rays,
			"the walker's count is never under the fake's tallies")


func test_pieces_max_counts_the_pieces_of_every_walk_round_of_a_step() -> void:
	# Story 024b: the same scene with the far edge past the step's pieces: the first walk's pieces
	# and the second's together reach `pieces_max`, the second walk stops there and its rest is
	# carried (story 021), so the step never reaches the second air round.
	var state: WalkerState = _ledge_and_block(FAR_PAST)

	assert_eq(_world.up_sweeps(), WalkerBodies.PIECES_MAX + 1,
			"20 pieces' up casts across both walks, and the air round's one step-up try")
	assert_eq(_walker.rounds_last_step, 3, "walk, air, walk: no air round past the cap")
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND, "still on the rise")
	assert_true(state.carry_over.x > 0.0, "the cut rest is carried into the next step")
	assert_true(_walker.queries_last_step <= FRAME_WORST, "%d queries" % _walker.queries_last_step)


func test_30_creature_bodies_near_the_party_leave_its_step_counts_unchanged() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var bare: Array[int] = _walk_counts()
	for number: int in CROWD:
		var angle: float = TAU * float(number) / float(CROWD)
		var reach: float = 2.0 + (CROWD_REACH - 2.0) * float(number % 5) / 4.0
		_registry.set_body(BearerId.for_creature(number + 1),
				Vector3(-cos(angle) * reach, 0.0, sin(angle) * reach), 0.375, 2.0)

	var crowded: Array[int] = _walk_counts()

	assert_eq(crowded, bare, "bodies are arithmetic, not queries")


func test_600_walking_steps_after_a_warm_up_make_no_new_objects() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	_walker.step(state, Vector3(5.0, 0.0, 0.0), 1.0 / 60.0, WorldQuery.MASK_BODY, _events)
	_world.clear_log()
	var objects: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))

	for index: int in ALLOCATION_STEPS:
		_walker.step(state, Vector3(5.0, 0.0, 0.0), 1.0 / 60.0, WorldQuery.MASK_BODY, _events)
		_world.clear_log()

	assert_eq(int(Performance.get_monitor(Performance.OBJECT_COUNT)), objects, "no record made per step")
	assert_eq(_events.size(), 0, "level walking appends no event")


# A walking step at 5 m/s over 1/60 s and one at 9 m/s over 0.1 s from the origin: each step's
# `queries_last_step` and the fake's overlaps, sweeps and ground rays.
func _walk_counts() -> Array[int]:
	var counts: Array[int] = []
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	for pair: Vector2 in [Vector2(5.0, 1.0 / 60.0), Vector2(9.0, 0.1)]:
		_world.clear_log()
		_walker.step(state, Vector3(pair.x, 0.0, 0.0), pair.y, WorldQuery.MASK_BODY, _events)
		counts.append_array([_walker.queries_last_step, _world.overlaps, _world.sweeps, _world.ground_rays])
	return counts


# Level ground found by the gap rule (the middle ray missed): the walker counts its 5 rays.
func _gap_ground() -> GroundHit:
	var ground: GroundHit = GroundHit.new()
	ground.found = true
	ground.kind = WorldQuery.HitKind.STATIC
	ground.height = 0.0
	ground.normal = Vector3.UP
	ground.ground_kind = &"stone"
	ground.by_gap = true
	return ground


# The party In the air at rest beside the air wall, high above any floor.
func _falling() -> WalkerState:
	var state: WalkerState = WalkerBodies.on_ground(Vector3(0.5, 2.0, 0.0))
	state.where = CylinderWalker.Where.IN_AIR
	return state


# Story 024b's ledge, block, rise and pit with the far edge at `far`; one worst step from the
# ledge's start along +X. Answers the stepped state.
func _ledge_and_block(far: float) -> WalkerState:
	_world.add_box(AABB(Vector3(-5.0, -1.0, -5.0), Vector3(LEDGE_END + 5.0, 1.0, 10.0)), &"stone")
	_world.add_box(AABB(Vector3(BLOCK_FACE, -1.0, -5.0), Vector3(far - BLOCK_FACE, BLOCK_TOP + 1.0, 10.0)),
			&"stone")
	_world.add_box(AABB(Vector3(RISE_FACE, BLOCK_TOP, -5.0), Vector3(far - RISE_FACE, RISE_TOP - BLOCK_TOP, 10.0)),
			&"stone")
	_world.add_plane(Plane(Vector3.UP, PIT_FLOOR), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	_walker.step(state, Vector3(WORST_SPEED + WORST_PUSH, 0.0, 0.0), WORST_DT, WorldQuery.MASK_BODY, _events)
	return state


# The kinds of the events appended so far, in order.
func _kinds() -> Array[WalkEvent.Kind]:
	var kinds: Array[WalkEvent.Kind] = []
	for event: WalkEvent in _events:
		kinds.append(event.kind)
	return kinds

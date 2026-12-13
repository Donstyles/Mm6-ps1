## World queries story 024: the walker's queries a step are bounded (ADR-0010 Decision 3's counts;
## ADR-0013 Decisions 8 and 10). `CylinderWalker.queries_last_step` counts by Decision 3's rule (a
## ray 1, each gap ray 1, an overlap 1, a sweep that hits 2 and one that misses 1, the up cast
## always 1: lead ruling 2); the fake's tallies are the cross-check. Counted, never timed. Run on a
## `FakeWorldQuery` with a real `MoverRegistry`.
extends "res://tests/support/test_case.gd"

## ADR-0010 Decision 3: 3 + 19 x 20 + 2 x 18, with no pushing part.
const FRAME_BOUND: int = 419
## Decision 3's worst piece and worst air round.
const PIECE_BOUND: int = 19
const AIR_ROUND_BOUND: int = 18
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
		assert_true(_walker.piece_queries_max_last_step <= PIECE_BOUND,
				"step %d: a piece counted %d" % [index, _walker.piece_queries_max_last_step])
		assert_true(_walker.rounds_last_step <= CylinderWalker.ROUNDS_MAX, "step %d: rounds" % index)
		assert_true(_walker.queries_last_step <= FRAME_BOUND,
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
		assert_true(_walker.air_round_queries_max_last_step <= AIR_ROUND_BOUND,
				"step %d: an air round counted %d" % [index, _walker.air_round_queries_max_last_step])
		assert_true(_walker.piece_queries_max_last_step <= PIECE_BOUND, "step %d: a piece" % index)
		assert_true(_walker.queries_last_step <= FRAME_BOUND, "step %d: %d" % [index, _walker.queries_last_step])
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
		assert_true(_walker.air_round_queries_max_last_step <= AIR_ROUND_BOUND,
				"step %d: an air round counted %d" % [index, _walker.air_round_queries_max_last_step])
		assert_true(_walker.rounds_last_step <= CylinderWalker.ROUNDS_MAX, "step %d: rounds" % index)
		assert_true(_walker.queries_last_step <= FRAME_BOUND, "step %d: %d" % [index, _walker.queries_last_step])
		assert_true(_walker.queries_last_step >= _world.overlaps + _world.sweeps + _world.ground_rays,
				"step %d: the walker's count is never under the fake's tallies" % index)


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

## Party movement story 014: the work of one step is bounded (GDD
## `design/gdd/party-movement-and-camera.md` AC-39; TR-movement-018; ADR-0010 Decision 3's counts;
## ADR-0013 Decision 10: blocking suites count work, never time). The step's queries are read from
## `FakeWorldQuery`'s logs, counted by Decision 3's rule: a sweep that hit 2 (its cast and rest
## info), one that missed 1, an overlap 1, each ground ray and plain ray 1. Movement's own creature
## arithmetic (`MoverRegistry`) is no query. Thirty stand-in creatures within 10 m, and none.
## Objects are counted with `Performance.OBJECT_COUNT` across 600 steps after the first.
extends "res://tests/support/test_case.gd"

const Recording: GDScript = preload("res://tests/support/fixtures/movement_recorded_input.gd")

## AC-39: per step, the fixed queries (the stuck overlap and the push overlap) and the typical
## per piece (up cast, lifted sweep, ground ray).
const FIXED: int = 2
const PER_PIECE: int = 3
## AC-39's ceiling for any step, with no pushing part (ADR-0010 Decision 3 as the GDD cites it).
const CEILING: int = 718
## The criterion's two worked figures: 5 at 60 steps a second, 29 at 9.0 m/s over 0.10 s.
const AT_60: int = 5
const AT_9_OVER_0_1: int = 29
const FAST_WALK: float = 9.0
const LONG_STEP: float = 0.1
## A step's walk read from float32 feet tens of metres out is full speed within this, m.
const WALK_SLACK: float = 0.001
## The stand-ins (any creature's size): how many, their radius and height, m.
const CROWD: int = 30
const CROWD_RADIUS: float = 0.375
const CROWD_HEIGHT: float = 2.0
## The stand-ins stand in rows either side of the walk, never in its way: their least and most
## distance aside, how far apart, and the rows' distance along it, m.
const CROWD_ASIDE_FIRST: float = 1.5
const CROWD_ASIDE_GAP: float = 1.5
const CROWD_COLUMNS: int = 5
const CROWD_ROW_FIRST: float = 2.0
const CROWD_ROW_GAP: float = 2.0
## Within this of the party, m (AC-39).
const CROWD_REACH: float = 10.0
## Steps walked for the per-step counts, and for the object count after the first.
const WALK_STEPS: int = 60
const ALLOCATION_STEPS: int = 600
const DT: float = 1.0 / 60.0
const FORWARD: Vector2 = Vector2(0.0, -1.0)
const RATES: Array[int] = [30, 60, 144]

var _rig: MovementRig


func after_each() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


func _start(walk_speed: float = MovementRig.WALK_SPEED_BASE) -> MovementRig:
	_rig = MovementRig.new(MovementTestPlace.flat(), Vector3.ZERO, 0.0, walk_speed)
	return _rig


# Stands `CROWD` creatures in rows either side of the walk along -Z from the origin.
func _add_crowd() -> void:
	for number: int in CROWD:
		var side: float = 1.0 if number % 2 == 0 else -1.0
		var aside: float = CROWD_ASIDE_FIRST + CROWD_ASIDE_GAP * float((number / 2) % CROWD_COLUMNS)
		var along: float = CROWD_ROW_FIRST - CROWD_ROW_GAP * float(number / (2 * CROWD_COLUMNS))
		_rig.add_creature(number + 1, Vector3(side * aside, 0.0, along), CROWD_RADIUS, CROWD_HEIGHT)


# The queries the fake logged since its last `clear_log`, by Decision 3's rule.
func _counted() -> int:
	var world: FakeWorldQuery = _rig.world
	var count: int = world.overlaps + world.rays + world.ground_rays
	for fraction: float in world.sweep_fractions:
		count += 2 if fraction < 1.0 else 1
	return count


# The fake's sweeps that hit since its last `clear_log`.
func _sweeps_hit() -> int:
	var hits: int = 0
	for fraction: float in _rig.world.sweep_fractions:
		if fraction < 1.0:
			hits += 1
	return hits


# Walks `steps` steps of `dt` forward; answers each step's counted queries.
func _walk_counts(steps: int, dt: float) -> Array[int]:
	var counts: Array[int] = []
	_rig.input.set_move(FORWARD)
	for index: int in steps:
		_rig.world.clear_log()
		_rig.frame(dt)
		counts.append(_counted())
	return counts


# AC-39's open-ground figure for a step that walked `walked` m: 2 plus 3 a piece.
func _open_ground(walked: float) -> int:
	var probe: float = float(MovementRig.Fixtures.tuning_values()["ground_probe_step"])
	return FIXED + PER_PIECE * maxi(ceili(walked / probe - CylinderWalker.PIECE_COUNT_SLACK), 1)


func test_a_step_on_open_ground_at_60_a_second_makes_5_queries() -> void:
	_start()
	_rig.input.set_move(FORWARD)

	for index: int in WALK_STEPS:
		var from: Vector3 = _rig.movement.feet()
		_rig.world.clear_log()
		_rig.frame(DT)
		var walked: float = from.distance_to(_rig.movement.feet())

		assert_eq(_counted(), _open_ground(walked), "step %d: 2 plus 3 a piece" % index)
		assert_eq(_counted(), AT_60, "step %d: 5 at 60 steps a second" % index)
		assert_eq(_sweeps_hit(), 0, "step %d: nothing met on open ground" % index)


func test_a_0_1_s_step_at_9_m_s_on_open_ground_makes_29_queries() -> void:
	_start(FAST_WALK)
	_rig.input.set_move(FORWARD)
	var full_speed: int = 0

	for index: int in WALK_STEPS:
		var from: Vector3 = _rig.movement.feet()
		_rig.world.clear_log()
		_rig.frame(LONG_STEP)
		var walked: float = from.distance_to(_rig.movement.feet())
		assert_le(_counted(), _open_ground(walked), "step %d: no more than 2 plus 3 a piece" % index)
		if absf(walked - FAST_WALK * LONG_STEP) < WALK_SLACK:
			full_speed += 1
			assert_eq(_counted(), AT_9_OVER_0_1, "step %d: 9 pieces, 29 queries" % index)

	assert_ge(full_speed, WALK_STEPS - 2, "every step past the start was at full speed")


func test_30_creatures_within_10_m_leave_every_step_count_unchanged() -> void:
	_start()
	var bare: Array[int] = _walk_counts(WALK_STEPS, DT)
	_rig.teardown()
	_start()
	_add_crowd()
	var near: int = 0
	for number: int in CROWD:
		var shape: BodyShape = BodyShape.new()
		if _rig.registry.body_shape(BearerId.for_creature(number + 1), shape) \
				and shape.feet.distance_to(_rig.movement.feet()) <= CROWD_REACH:
			near += 1
	assert_eq(near, CROWD, "every stand-in within 10 m at the start")

	var crowded: Array[int] = _walk_counts(WALK_STEPS, DT)

	assert_eq(crowded, bare, "the same count every step with thirty creatures as with none")
	assert_eq(_rig.faults(), 0, "no fault")


func test_no_step_of_the_recording_on_the_course_passes_718() -> void:
	# The course (walls, a stair, a slope, a ledge) at every rate, and with the 0.20 s step.
	for hitch: bool in [false, true]:
		for rate: int in RATES:
			_rig = MovementRig.new(MovementTestPlace.course(), Vector3.ZERO, 0.0,
					MovementRig.WALK_SPEED_BASE, {}, Recording.HITCH if hitch else MovementRig.MAX_WORLD_STEP)
			_rig.use_loop()
			var most: int = 0
			var time: float = 0.0
			for frame_time: float in Recording.schedule(rate, hitch):
				Recording.play(_rig.input, time)
				_rig.world.clear_log()
				_rig.loop_frame(frame_time)
				most = maxi(most, _counted())
				time += frame_time

			assert_le(most, CEILING, "at most 718 a step at %d a second (long step %s)" % [rate, hitch])
			assert_ge(most, AT_60, "the counts were read at %d a second" % rate)
			_rig.teardown()
			_rig = null


func test_600_steps_after_the_first_make_no_new_objects_with_30_creatures() -> void:
	_start()
	_add_crowd()
	_rig.input.set_move(FORWARD)
	_rig.frame(DT)
	_rig.world.clear_log()
	var objects: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))

	for index: int in ALLOCATION_STEPS:
		_rig.frame(DT)
		_rig.world.clear_log()

	assert_eq(int(Performance.get_monitor(Performance.OBJECT_COUNT)), objects,
			"no object made in 600 steps")
	assert_eq(_rig.faults(), 0, "no fault")


func test_600_steps_after_the_first_through_the_loop_make_no_new_objects() -> void:
	_start()
	_rig.use_loop()
	_rig.input.set_move(FORWARD)
	_rig.loop_frame(DT)
	_rig.world.clear_log()
	var objects: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))

	for index: int in ALLOCATION_STEPS:
		_rig.loop_frame(DT)
		_rig.world.clear_log()

	assert_eq(int(Performance.get_monitor(Performance.OBJECT_COUNT)), objects,
			"no object made in 600 looped steps")

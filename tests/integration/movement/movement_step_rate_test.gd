## Party movement story 014: the same at any step rate (GDD `design/gdd/party-movement-and-camera.md`
## rule 24 and rule 3; AC-26, AC-04; ADR-0010 Validation 17; ADR-0004 Decisions 2 and 5: one step a
## frame of `world_step`, the world and interface clocks, `world_speed`). The recording
## (`tests/support/fixtures/movement_recorded_input.gd`) is played through `ScriptedInputActions`
## into `MovementRig`'s stepped `FrameLoop` over a `ManualClockSource`, on
## `MovementTestPlace.course()` (walls, a stair, a slope, a ledge). No machine time is read.
## QA edge cases: one 0.20 s step inside the recording (`max_world_step` at the top of its range),
## and a 0.20 s step whose walk `pieces_max` cuts, the rest carried into the next step (world
## queries story 021).
extends "res://tests/support/test_case.gd"

const Recording: GDScript = preload("res://tests/support/fixtures/movement_recorded_input.gd")

## The three step rates (AC-26).
const RATES: Array[int] = [30, 60, 144]
## AC-26's bounds: one step's walk at 30 frames a second at 5.0 m/s (5.0 / 30), m, and 1 degree.
const PLACE_SPREAD: float = 5.0 / 30.0
const FACING_SPREAD_DEG: float = 1.0
## The GDD's Acceptance Criteria preamble: distances to 0.02 m, angles to 0.1 degree.
const DISTANCE_TOLERANCE: float = 0.02
const ANGLE_TOLERANCE_DEG: float = 0.1
## `max_world_step` at the top of its range (flow schema: 0.05 to 0.2 s).
const MAX_WORLD_STEP_TOP: float = 0.2
## AC-04: the world at half speed, one second of the machine's time at 60 frames a second.
const HALF_SPEED: float = 0.5
const AC04_RATE: int = 60
const AC04_FRAMES: int = 60
## Frames walked at full speed first (any past `accel_time`, 0.12 s).
const RUN_UP_FRAMES: int = 30
## A walk fast enough that a 0.20 s step is more than `pieces_max` pieces (12 x 0.2 = 2.4 m: 24
## pieces of `ground_probe_step` 0.1), m/s.
const FAST_WALK: float = 12.0
## The movement tuning's `pieces_max` (fixed at 20 by its row).
const PIECES_MAX: int = 20
const FORWARD: Vector2 = Vector2(0.0, -1.0)

var _rig: MovementRig
var _pose: ViewPose = ViewPose.new()
# One run's log: each frame's feet, facing and tilt, and Movement's announcements in order.
var _feet_log: PackedVector3Array = PackedVector3Array()
var _turn_log: PackedFloat64Array = PackedFloat64Array()
var _said: PackedStringArray = PackedStringArray()
# The up casts (one a piece) of the 0.20 s step in the last `_walk_fast`, or the most of any step.
var _cut_up_casts: int = 0


func after_each() -> void:
	_end_rig()


func _end_rig() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


# A rig on `place` with its stepped loop, Movement's announcements written to `_said`.
func _start(place: FakeWorldQuery, max_world_step: float = MovementRig.MAX_WORLD_STEP,
		walk_speed: float = MovementRig.WALK_SPEED_BASE) -> MovementRig:
	_end_rig()
	_rig = MovementRig.new(place, Vector3.ZERO, 0.0, walk_speed, {}, max_world_step)
	_rig.use_loop()
	_feet_log.clear()
	_turn_log.clear()
	_said.clear()
	var movement: Movement = _rig.movement
	movement.footfall.connect(func(kind: StringName) -> void: _said.append("footfall %s" % kind))
	movement.left_ground.connect(func() -> void: _said.append("left_ground"))
	movement.landed.connect(func(height: float, speed: float) -> void:
			_said.append("landed %.6f %.6f" % [height, speed]))
	movement.returned.connect(func(cause: StringName) -> void: _said.append("returned %s" % cause))
	return _rig


# Plays the recording on the course at `rate` (with the 0.20 s step when `hitch`); answers
# [final feet, final facing, final tilt, the feet log, the facing log, the announcements, faults].
func _play(rate: int, hitch: bool = false) -> Array:
	var max_step: float = MAX_WORLD_STEP_TOP if hitch else MovementRig.MAX_WORLD_STEP
	var rig: MovementRig = _start(MovementTestPlace.course(), max_step)
	var time: float = 0.0
	for frame_time: float in Recording.schedule(rate, hitch):
		Recording.play(rig.input, time)
		rig.loop_frame(frame_time)
		time += frame_time
		_feet_log.append(rig.movement.feet())
		_turn_log.append(rig.movement.facing())
		_turn_log.append(rig.movement.tilt())
	var made: Array = [rig.movement.feet(), rig.movement.facing(), rig.movement.tilt(),
			_feet_log.duplicate(), _turn_log.duplicate(), _said.duplicate(), rig.faults()]
	_end_rig()
	return made


# The largest flat-and-height distance between any two of `runs`' final feet, m.
func _place_spread(runs: Array) -> float:
	var spread: float = 0.0
	for a: int in runs.size():
		for b: int in range(a + 1, runs.size()):
			spread = maxf(spread, (runs[a][0] as Vector3).distance_to(runs[b][0]))
	return spread


# The largest difference between any two of `runs`' final facings (index 1) or tilts (2), degrees.
func _angle_spread(runs: Array, index: int) -> float:
	var spread: float = 0.0
	for a: int in runs.size():
		for b: int in range(a + 1, runs.size()):
			spread = maxf(spread, absf(rad_to_deg(angle_difference(runs[a][index], runs[b][index]))))
	return spread


func test_the_recording_at_30_60_and_144_ends_within_0_17_m_and_1_deg() -> void:
	var runs: Array = []
	for rate: int in RATES:
		runs.append(_play(rate))

	assert_le(_place_spread(runs), PLACE_SPREAD, "final places within 5.0 / 30 m")
	assert_le(_angle_spread(runs, 1), FACING_SPREAD_DEG, "final facings within 1 degree")
	assert_le(_angle_spread(runs, 2), FACING_SPREAD_DEG, "final tilts within 1 degree")
	for index: int in RATES.size():
		var run: Array = runs[index]
		assert_eq(run[6], 0, "no fault at %d a second" % RATES[index])
		var said: PackedStringArray = run[5]
		assert_true(said.has("left_ground"), "the ledge was walked off at %d a second" % RATES[index])
		assert_almost_eq((run[0] as Vector3).y, MovementTestPlace.COURSE_SLOPE_RISE,
				DISTANCE_TOLERANCE, "the run ends on the slope's top at %d a second" % RATES[index])


func test_the_course_reaches_the_wall_the_stair_the_ledge_and_the_slope() -> void:
	# The recording walks every shape of the course: pressed on the wall, up the stair onto the
	# platform, off its ledge (left ground, landed), and up the slope onto its top.
	var run: Array = _play(60)
	var feet_log: PackedVector3Array = run[3]
	var on_wall: bool = false
	var on_platform: bool = false
	var wall_x: float = MovementTestPlace.COURSE_WALL_X - _body_radius()
	var platform: float = MovementTestPlace.COURSE_RISER * MovementTestPlace.COURSE_RISERS

	for feet: Vector3 in feet_log:
		on_wall = on_wall or feet.x >= wall_x - DISTANCE_TOLERANCE
		on_platform = on_platform or is_equal_approx(feet.y, platform)

	assert_true(on_wall, "the body was pressed against the long wall")
	assert_true(on_platform, "the body stood on the stair's platform")
	var said: PackedStringArray = run[5]
	assert_eq(said.count("left_ground"), 1, "the ledge was walked off once")
	assert_true(said[said.find("left_ground") + 1].begins_with("landed"), "and landed after it")
	assert_almost_eq((run[0] as Vector3).y, MovementTestPlace.COURSE_SLOPE_RISE, DISTANCE_TOLERANCE,
			"on the slope's top")


func test_each_rate_run_twice_gives_identical_logs() -> void:
	for rate: int in RATES:
		var first: Array = _play(rate)
		var second: Array = _play(rate)

		assert_eq(second[3], first[3], "the same feet every frame at %d a second" % rate)
		assert_eq(second[4], first[4], "the same facing and tilt every frame at %d a second" % rate)
		assert_eq(second[5], first[5], "the same announcements at %d a second" % rate)


func test_one_0_20_s_step_inside_the_recording_still_ends_within_0_17_m_and_1_deg() -> void:
	var runs: Array = []
	for rate: int in RATES:
		runs.append(_play(rate))
	for rate: int in RATES:
		runs.append(_play(rate, true))

	assert_le(_place_spread(runs), PLACE_SPREAD, "final places within 5.0 / 30 m, long step or not")
	assert_le(_angle_spread(runs, 1), FACING_SPREAD_DEG, "final facings within 1 degree")
	for index: int in runs.size():
		assert_eq(runs[index][6], 0, "no fault in run %d" % index)


func test_a_0_20_s_step_cut_by_pieces_max_is_made_up_by_the_next_steps() -> void:
	for rate: int in RATES:
		var plain: Vector3 = _walk_fast(rate, false)
		var cut_up_casts: int = _cut_up_casts
		var cut: Vector3 = _walk_fast(rate, true)

		assert_eq(_cut_up_casts, PIECES_MAX, "the long step walked %d pieces at %d a second"
				% [PIECES_MAX, rate])
		assert_true(cut_up_casts < PIECES_MAX, "no plain step is cut at %d a second" % rate)
		assert_almost_eq(cut.distance_to(plain), 0.0, DISTANCE_TOLERANCE,
				"the cut walk is carried: the same place at the end at %d a second" % rate)


# Walks straight forward on the flat at `FAST_WALK` for the recording's length at `rate`, with or
# without the 0.20 s step; answers the final feet and keeps the long step's up casts in
# `_cut_up_casts` (with no long step, the most any step made).
func _walk_fast(rate: int, hitch: bool) -> Vector3:
	var rig: MovementRig = _start(MovementTestPlace.flat(), MAX_WORLD_STEP_TOP, FAST_WALK)
	rig.input.set_move(FORWARD)
	_cut_up_casts = 0
	for frame_time: float in Recording.schedule(rate, hitch):
		rig.world.clear_log()
		rig.loop_frame(frame_time)
		var up_casts: int = rig.world.up_sweeps()
		if hitch and frame_time == Recording.HITCH:
			_cut_up_casts = up_casts
		elif not hitch:
			_cut_up_casts = maxi(_cut_up_casts, up_casts)
	var feet: Vector3 = rig.movement.feet()
	assert_eq(rig.faults(), 0, "no fault walking fast at %d a second" % rate)
	_end_rig()
	return feet


func test_at_144_a_second_walking_the_eye_moves_every_frame() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.input.set_move(FORWARD)
	rig.movement.view_keeper().eye_pose(_pose)
	var before: Vector3 = _pose.origin
	var still_frames: int = 0

	for frame: int in 144:
		rig.loop_frame(1.0 / 144.0)
		rig.movement.view_keeper().eye_pose(_pose)
		if _pose.origin == before:
			still_frames += 1
		before = _pose.origin

	assert_eq(still_frames, 0, "the eye pose's origin differs between every two frames")


func test_at_world_speed_half_the_stick_turns_180_deg_and_the_walk_covers_2_5_m_in_1_s() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	var frame_time: float = 1.0 / float(AC04_RATE)
	rig.input.set_move(FORWARD)
	for frame: int in RUN_UP_FRAMES:
		rig.loop_frame(frame_time)
	var facing_before: float = rig.movement.facing()
	var covered: float = 0.0
	rig.input.set_look(Vector2(1.0, 0.0), Vector2.ZERO)

	for frame: int in AC04_FRAMES:
		var from: Vector3 = rig.movement.feet()
		rig.loop_frame(frame_time, HALF_SPEED)
		covered += from.distance_to(rig.movement.feet())

	var turned: float = rad_to_deg(angle_difference(rig.movement.facing(), facing_before))
	assert_almost_eq(absf(turned), 180.0, ANGLE_TOLERANCE_DEG, "the view turned 180 degrees")
	assert_almost_eq(covered, 2.5, DISTANCE_TOLERANCE, "the walk covered 2.5 m in 1 s at half speed")
	assert_eq(rig.faults(), 0, "no fault")


# The party's radius (the movement tuning's `body_radius`).
func _body_radius() -> float:
	return float(MovementRig.Fixtures.tuning_values()["body_radius"])

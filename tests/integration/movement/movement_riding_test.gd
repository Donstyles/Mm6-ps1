## Party movement story 010: riding movers (GDD rule 16, AC-18; ADR-0010 Decision 6 step 2,
## Decision 7's `MASK_WORLD` on a mover). The party rides a lift, a sliding platform and a turning
## one exactly, its facing turned with the part; walking off a moving platform keeps the part's
## speed In the air until the first touch; a part closing on the party pushes it along the part's
## flat motion where there is room, else `report_blocked` names the part, and no frame ends with the
## party inside anything; a part faster than `platform_speed_max` carries it still and logs one
## fault naming it. Driven a frame at a time by `MovementRig` over a `FakeWorldQuery`, the test
## playing the parts' owner (`frame_moving` moves before Movement's step, `settle` after it).
extends "res://tests/support/test_case.gd"

## One frame at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## Places are compared to 2 cm, speeds to 0.05 m/s, angles to a thousandth of a radian.
const DISTANCE: float = 0.02
const SPEED: float = 0.05
const ANGLE: float = 0.001
## `move` straight forward (screen-shaped: y negative is forward), and to the left.
const FORWARD: Vector2 = Vector2(0.0, -1.0)
const LEFT: Vector2 = Vector2(-1.0, 0.0)
## The stat's starting walk speed, m/s.
const WALK: float = 5.0
## The criteria's movers: a lift rising at 2 m/s, a platform sliding at 3 m/s, one turning at 30
## degrees a second, each for 3 s; a fast platform at 8 m/s (over `platform_speed_max`, 6).
const LIFT_SPEED: float = 2.0
const SLIDE_SPEED: float = 3.0
const TURN_DEG_PER_S: float = 30.0
const RIDE_TIME: float = 3.0
const FAST_SPEED: float = 8.0
const LIFT: StringName = &"lift"
const PLATFORM: StringName = &"platform"
const BLOCK: StringName = &"block"
## A part 30 m square whose top is at its origin (a platform), and a 4 m square lift.
const WIDE: AABB = AABB(Vector3(-15.0, -1.0, -15.0), Vector3(30.0, 1.0, 30.0))
const SMALL: AABB = AABB(Vector3(-2.0, -1.0, -2.0), Vector3(4.0, 1.0, 4.0))
## The closing block: 2 m deep along X, 2 m tall, 8 m across; its leading face at its origin's x.
const BLOCK_BOX: AABB = AABB(Vector3(-2.0, 0.0, -4.0), Vector3(2.0, 2.0, 8.0))
## The wall the block closes on: its face at x = 3, 1 m thick, 3 m tall.
const WALL_FACE: float = 3.0
## The doorway's half width in the wall (free floor beside the closing block), m.
const DOOR_HALF: float = 0.6

var _rig: MovementRig
var _footfalls: int = 0
var _parts: Array[StringName] = []


func before_each() -> void:
	_footfalls = 0
	_parts.clear()


func after_each() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


func _start(place: FakeWorldQuery, feet: Vector3 = Vector3.ZERO) -> MovementRig:
	_rig = MovementRig.new(place, feet, 0.0, WALK)
	_rig.movement.footfall.connect(func(_kind: StringName) -> void: _footfalls += 1)
	return _rig


# True when the party's body overlaps anything (the floor it stands on is touched, not overlapped).
func _inside(rig: MovementRig) -> bool:
	return rig.world.overlap(rig.movement.feet(), rig.knobs.body.radius, rig.knobs.body.height,
			WorldQuery.MASK_BODY, _parts)


# The fault entries logged so far whose text names `part_id`.
func _faults_naming(rig: MovementRig, part_id: StringName) -> int:
	var count: int = 0
	for entry: Array in rig.sink.entries:
		if entry[0] == Log.Level.FAULT and (entry[2] as String).contains(String(part_id)):
			count += 1
	return count


# Rides `part_id` (box `local`, entered at the identity) for `RIDE_TIME`, its transform at time t
# `motion.call(t)`; asserts each frame's end within `DISTANCE` of the carried place of `start`.
func _ride(part_id: StringName, local: AABB, start: Vector3, motion: Callable) -> void:
	var rig: MovementRig = _start(FakeWorldQuery.new(), start)
	rig.add_part(part_id, local, Transform3D.IDENTITY)
	rig.frame(DT)
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_MOVER, "standing on the part")
	var worst: float = 0.0
	for frame: int in range(1, roundi(RIDE_TIME / DT) + 1):
		var now: Transform3D = motion.call(float(frame) * DT)
		rig.frame_moving(DT, {part_id: now})
		worst = maxf(worst, rig.movement.feet().distance_to(now * start))
	assert_true(worst < DISTANCE, "every frame within 2 cm of its place on the part")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_MOVER, "still riding")
	assert_eq(rig.faults(), 0, "a part under platform_speed_max logs no fault")


# ---- AC-18: riding exactly -----------------------------------------------------------------------

func test_a_lift_rising_at_2_carries_the_party_within_2_cm_for_3_s() -> void:
	_ride(LIFT, SMALL, Vector3(0.5, 0.0, 0.3), func(t: float) -> Transform3D:
		return Transform3D(Basis.IDENTITY, Vector3(0.0, LIFT_SPEED * t, 0.0)))
	assert_almost_eq(_rig.movement.feet().y, LIFT_SPEED * RIDE_TIME, DISTANCE, "6 m up")


func test_a_platform_sliding_at_3_carries_the_party_within_2_cm_for_3_s() -> void:
	_ride(PLATFORM, WIDE, Vector3(0.5, 0.0, 0.3), func(t: float) -> Transform3D:
		return Transform3D(Basis.IDENTITY, Vector3(SLIDE_SPEED * t, 0.0, 0.0)))
	assert_almost_eq(_rig.movement.feet().x, 0.5 + SLIDE_SPEED * RIDE_TIME, DISTANCE, "9 m along")


func test_a_platform_turning_at_30_deg_a_second_carries_the_party_and_turns_its_facing_90_deg() -> void:
	_ride(PLATFORM, WIDE, Vector3(2.0, 0.0, 1.0), func(t: float) -> Transform3D:
		return Transform3D(Basis(Vector3.UP, deg_to_rad(TURN_DEG_PER_S) * t), Vector3.ZERO))
	assert_almost_eq(_rig.movement.facing(), PI * 0.5, ANGLE, "the facing turned 90 degrees")


func test_a_walk_against_a_sliding_platform_is_walked_on_it_as_on_still_ground() -> void:
	var rig: MovementRig = _start(FakeWorldQuery.new())
	rig.add_part(PLATFORM, WIDE, Transform3D.IDENTITY)
	rig.frame(DT)
	rig.input.set_move(LEFT)
	for frame: int in range(1, 61):
		rig.frame_moving(DT, {PLATFORM: Transform3D(Basis.IDENTITY,
				Vector3(SLIDE_SPEED * float(frame) * DT, 0.0, 0.0))})
	assert_almost_eq(rig.movement.velocity().x, SLIDE_SPEED - WALK, SPEED,
			"the walk (5 m/s along -X) is kept against the platform's 3 m/s along +X")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_MOVER)


# ---- AC-18: stepping off into the air -------------------------------------------------------------

func test_walking_off_a_sliding_platform_keeps_its_3_m_s_in_the_air_until_the_first_touch() -> void:
	var place: FakeWorldQuery = FakeWorldQuery.new()
	place.add_plane(Plane(Vector3.UP, -3.0), MovementTestPlace.STONE)
	var rig: MovementRig = _start(place)
	rig.add_part(PLATFORM, AABB(Vector3(-8.0, -1.0, -2.0), Vector3(16.0, 1.0, 4.0)),
			Transform3D.IDENTITY)
	rig.frame(DT)
	rig.input.set_move(Vector2(-1.0, -1.0))
	var walk_x: float = -WALK / sqrt(2.0)
	var air_frames: int = 0
	var lip_frames: int = 0
	var landed_frames: int = 0
	for frame: int in range(1, 121):
		var was: CylinderWalker.Where = rig.movement.where()
		rig.frame_moving(DT, {PLATFORM: Transform3D(Basis.IDENTITY,
				Vector3(SLIDE_SPEED * float(frame) * DT, 0.0, 0.0))})
		var now: CylinderWalker.Where = rig.movement.where()
		if was == CylinderWalker.Where.IN_AIR and now == CylinderWalker.Where.IN_AIR \
				and rig.movement.velocity().y < 0.0:
			# Falling.
			air_frames += 1
			assert_almost_eq(rig.movement.velocity().x, walk_x + SLIDE_SPEED, SPEED,
					"frame %d In the air: the walk's x plus the platform's 3 m/s" % frame)
		elif was == CylinderWalker.Where.IN_AIR and now == CylinderWalker.Where.IN_AIR:
			# The foot resting on the platform's lip (the walker's lip carry, no fall speed): it
			# moves by the flat motion, which keeps the platform's speed, as the fall does (world
			# queries story 022b, lead ruling option c).
			lip_frames += 1
			assert_almost_eq(rig.movement.velocity().x, walk_x + SLIDE_SPEED, SPEED,
					"frame %d on the lip: the walk's x plus the platform's 3 m/s" % frame)
		elif was == CylinderWalker.Where.ON_GROUND and now == CylinderWalker.Where.ON_GROUND:
			landed_frames += 1
			assert_almost_eq(rig.movement.velocity().x, walk_x, SPEED,
					"frame %d on still ground: the carried speed is gone" % frame)
	assert_true(air_frames > 10, "the party fell In the air for a while")
	assert_true(lip_frames >= 3, "after resting on the lip for %d frames" % lip_frames)
	assert_true(landed_frames > 5, "and walked on the ground below after the touch")


# ---- AC-18: pushed aside, or the part blocked ----------------------------------------------------

# The block closing on the wall at `SLIDE_SPEED` along +X from its face at x = -0.5, the party
# standing between at the origin; `door` leaves a doorway in the wall on the party's line. The
# owner settles a reported block by putting it back and stops it. Answers the frames (from 1) of
# each report, and fills `out_feet` with the feet at each frame's end.
func _close_on_the_wall(door: bool, out_feet: Array[Vector3]) -> Array[int]:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	if door:
		place.add_box(AABB(Vector3(WALL_FACE, 0.0, -4.0), Vector3(1.0, 3.0, 4.0 - DOOR_HALF)))
		place.add_box(AABB(Vector3(WALL_FACE, 0.0, DOOR_HALF), Vector3(1.0, 3.0, 4.0 - DOOR_HALF)))
	else:
		place.add_box(AABB(Vector3(WALL_FACE, 0.0, -4.0), Vector3(1.0, 3.0, 8.0)))
	var rig: MovementRig = _start(place)
	rig.add_part(BLOCK, BLOCK_BOX, Transform3D(Basis.IDENTITY, Vector3(-0.5, 0.0, 0.0)))
	rig.frame(DT)
	var reports: Array[int] = []
	var face: float = -0.5
	for frame: int in range(1, 121):
		var moves: Dictionary = {}
		if reports.is_empty() and face < WALL_FACE:
			face = minf(face + SLIDE_SPEED * DT, WALL_FACE)
			moves[BLOCK] = Transform3D(Basis.IDENTITY, Vector3(face, 0.0, 0.0))
		rig.frame_moving(DT, moves)
		if rig.settle(BLOCK):
			reports.append(frame)
			face = rig.mover.frame_start_xform(BLOCK).origin.x
		out_feet.append(rig.movement.feet())
		assert_false(_inside(rig), "frame %d: the party is inside nothing at %s"
				% [frame, rig.movement.feet()])
	return reports


func test_a_platform_closing_on_a_wall_with_free_floor_beside_moves_the_party_aside() -> void:
	var feet: Array[Vector3] = []
	var reports: Array[int] = _close_on_the_wall(true, feet)
	assert_eq(reports.size(), 0, "nothing is blocked")
	assert_true(feet[-1].x > WALL_FACE + _rig.knobs.body.radius - DISTANCE,
			"the party was pushed into the doorway, clear of the closing block")
	assert_almost_eq(feet[-1].z, 0.0, DISTANCE, "along the block's flat motion only")
	assert_eq(_rig.faults(), 0)


func test_a_platform_closing_on_a_wall_with_no_free_floor_is_reported_within_one_step_of_touching() -> void:
	var feet: Array[Vector3] = []
	var reports: Array[int] = _close_on_the_wall(false, feet)
	assert_eq(reports.size(), 1, "the block is reported once, then stopped by its owner")
	var radius: float = _rig.knobs.body.radius
	var push: float = SLIDE_SPEED * DT + CylinderWalker.PUSH_CLEARANCE
	var touching: int = -1
	for index: int in feet.size():
		if WALL_FACE - (feet[index].x + radius) <= push:
			touching = index + 1
			break
	assert_true(touching > 0, "the party came within one frame's push of the wall")
	assert_true(reports[0] - touching <= 1 and reports[0] >= touching,
			"reported at frame %d, touching from frame %d" % [reports[0], touching])
	assert_true(feet[-1].x + radius < WALL_FACE, "the party is short of the wall")


func test_the_closing_platform_runs_twice_with_identical_feet_and_logs() -> void:
	var first_feet: Array[Vector3] = []
	var first: Array[int] = _close_on_the_wall(false, first_feet)
	var first_log: Array = _rig.sink.entries.duplicate(true)
	_rig.teardown()
	_rig = null
	var second_feet: Array[Vector3] = []
	var second: Array[int] = _close_on_the_wall(false, second_feet)
	assert_eq(second, first, "the same reports")
	assert_eq(second_feet, first_feet, "the same feet every frame")
	assert_eq(_rig.sink.entries, first_log, "the same log")


func test_a_lift_rising_into_a_roof_with_the_party_on_it_is_reported_and_never_crushes() -> void:
	var place: FakeWorldQuery = FakeWorldQuery.new()
	place.add_plane(Plane(Vector3.DOWN, -2.5), MovementTestPlace.STONE)
	var rig: MovementRig = _start(place)
	rig.add_part(LIFT, SMALL, Transform3D.IDENTITY)
	rig.frame(DT)
	var reports: int = 0
	var top: float = 0.0
	for frame: int in range(1, 61):
		var moves: Dictionary = {}
		if reports == 0:
			top += LIFT_SPEED * DT
			moves[LIFT] = Transform3D(Basis.IDENTITY, Vector3(0.0, top, 0.0))
		rig.frame_moving(DT, moves)
		if rig.settle(LIFT):
			reports += 1
			top = rig.mover.frame_start_xform(LIFT).origin.y
		assert_false(_inside(rig), "frame %d: the party is inside nothing" % frame)
	assert_eq(reports, 1, "the lift is reported once")
	assert_true(rig.movement.feet().y + rig.knobs.body.height < 2.5, "under the roof")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_MOVER, "still on the lift")


func test_two_parts_pushing_at_once_push_in_part_id_order() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.add_part(&"b_block", AABB(Vector3(0.0, 0.0, -1.0), Vector3(1.0, 2.0, 2.0)),
			Transform3D(Basis.IDENTITY, Vector3(0.42, 0.0, 0.0)))
	rig.add_part(&"a_door", AABB(Vector3(-1.0, 0.0, -1.0), Vector3(2.0, 2.0, 1.0)),
			Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.42)))
	rig.frame(DT)
	rig.world.clear_log()
	rig.frame_moving(DT, {&"b_block": Transform3D(Basis.IDENTITY, Vector3(0.37, 0.0, 0.0)),
			&"a_door": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.39))})
	var door: int = rig.world.sweep_motions.find(Vector3(0.0, 0.0, 0.032))
	var block: int = -1
	for index: int in rig.world.sweep_motions.size():
		var motion: Vector3 = rig.world.sweep_motions[index]
		if motion.distance_to(Vector3(-0.052, 0.0, 0.0)) <= 0.0001:
			block = index
		if motion.distance_to(Vector3(0.0, 0.0, 0.032)) <= 0.0001 and door < 0:
			door = index
	assert_true(door >= 0 and block > door, "a_door pushes first, then b_block (%d, %d)"
			% [door, block])
	assert_almost_eq(rig.movement.feet().x, -0.052, 0.0001, "pushed by b_block")
	assert_almost_eq(rig.movement.feet().z, 0.032, 0.0001, "pushed by a_door")
	assert_false(_inside(rig), "inside nothing")


# ---- AC-18: a mover over platform_speed_max ------------------------------------------------------

func test_a_platform_at_8_m_s_keeps_the_party_on_and_one_fault_names_it() -> void:
	var rig: MovementRig = _start(FakeWorldQuery.new())
	rig.add_part(PLATFORM, WIDE, Transform3D.IDENTITY)
	rig.frame(DT)
	for frame: int in range(1, 61):
		rig.frame_moving(DT, {PLATFORM: Transform3D(Basis.IDENTITY,
				Vector3(FAST_SPEED * float(frame) * DT, 0.0, 0.0))})
	assert_almost_eq(rig.movement.feet().x, FAST_SPEED, DISTANCE, "carried 8 m in 1 s")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_MOVER, "still on it")
	assert_eq(rig.faults(), 1, "one fault")
	assert_eq(_faults_naming(rig, PLATFORM), 1, "the fault names the platform")


# ---- footfalls on a mover (story 007 lead ruling 1) ----------------------------------------------

func test_standing_on_a_sliding_platform_hears_no_footfalls() -> void:
	var rig: MovementRig = _start(FakeWorldQuery.new())
	rig.add_part(PLATFORM, WIDE, Transform3D.IDENTITY)
	rig.frame(DT)
	for frame: int in range(1, 121):
		rig.frame_moving(DT, {PLATFORM: Transform3D(Basis.IDENTITY,
				Vector3(SLIDE_SPEED * float(frame) * DT, 0.0, 0.0))})
	assert_eq(_footfalls, 0, "being carried is no walking")


func test_walking_on_a_sliding_platform_counts_the_footfalls_of_the_walk_on_it() -> void:
	var still: MovementRig = MovementRig.new(MovementTestPlace.flat(), Vector3.ZERO, 0.0, WALK)
	var on_still: Array[int] = [0]
	still.movement.footfall.connect(func(_kind: StringName) -> void: on_still[0] += 1)
	still.frame(DT)
	still.input.set_move(FORWARD)
	still.frames(120, DT)
	still.teardown()
	var rig: MovementRig = _start(FakeWorldQuery.new())
	rig.add_part(PLATFORM, WIDE, Transform3D.IDENTITY)
	rig.frame(DT)
	rig.input.set_move(FORWARD)
	for frame: int in range(1, 121):
		rig.frame_moving(DT, {PLATFORM: Transform3D(Basis.IDENTITY,
				Vector3(SLIDE_SPEED * float(frame) * DT, 0.0, 0.0))})
	assert_true(on_still[0] > 0, "the walk on still ground is heard")
	assert_eq(_footfalls, on_still[0], "the same walk on the platform is heard the same")

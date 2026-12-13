## Party movement story 011 (GDD rules 17 and 18; AC-19, AC-20; TR-movement-012, -013, -022):
## safe ground trails one second behind the party on still ground; a return for `fell_out`,
## `cannot_stand` or `stuck` stands the body on safe ground with its facing on the step its cause
## is met, announced with that cause and no landing; `stuck` comes after `stuck_return_time` on
## the world clock; `place_at` stands the party on free ground near the point, or refuses with one
## report naming it. Driven a frame at a time by `MovementRig` over `MovementTestPlace`'s shapes.
extends "res://tests/support/test_case.gd"

## One frame at 60, 30 and 144 steps a second, s.
const DT: float = 1.0 / 60.0
const DT_30: float = 1.0 / 30.0
const DT_144: float = 1.0 / 144.0
## `move` straight forward (screen-shaped: y negative is forward).
const FORWARD: Vector2 = Vector2(0.0, -1.0)
## The place's fall-out height (its lowest point less the margin), m.
const FALL_OUT: float = -10.0
## AC-19's long floor: its edge this far ahead, reached after about 8 s at 5 m/s.
const LONG_EDGE: float = 40.0
## Distances are compared to 1 cm; AC-19's 5.0 m back to 0.1 m; angles to 0.001 rad.
const DISTANCE: float = 0.01
const BACK_TOLERANCE: float = 0.1
const ANGLE: float = 0.001
## The starting knobs the criteria read (movement_tuning.json).
const SAFE_GROUND_TIME: float = 1.0
const RETURN_FADE: float = 0.15
const BODY_RADIUS: float = 0.4
const BODY_HEIGHT: float = 1.8
## A mouse turn of this many units turns the view 30 degrees right (`mouse_degrees` 0.06).
const TURN_DISTANCE: float = 500.0
## The ledge test's floor edge and ledge length, m.
const LEDGE_EDGE: float = 10.0
const LEDGE_LENGTH: float = 4.0
## Frames run at most while waiting for a return.
const WAIT_FRAMES: int = 900

var _rig: MovementRig
var _heard: Array[String] = []
var _returned: Array[StringName] = []
var _parts: Array[StringName] = []


func before_each() -> void:
	_heard.clear()
	_returned.clear()


func after_each() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


func _start(place: FakeWorldQuery, feet: Vector3 = Vector3.ZERO, yaw: float = 0.0) -> MovementRig:
	_rig = _hear(MovementRig.new(place, feet, yaw))
	return _rig


func _hear(rig: MovementRig) -> MovementRig:
	rig.world.fall_out = FALL_OUT
	rig.movement.left_ground.connect(func() -> void: _heard.append("left_ground"))
	rig.movement.landed.connect(func(_height: float, _speed: float) -> void: _heard.append("landed"))
	rig.movement.placed.connect(func() -> void: _heard.append("placed"))
	rig.movement.returned.connect(func(cause: StringName) -> void:
		_heard.append("returned")
		_returned.append(cause))
	return rig


# Runs frames of `dt` until a return is heard (at most WAIT_FRAMES); true when one was.
func _until_returned(rig: MovementRig, dt: float) -> bool:
	for index: int in WAIT_FRAMES:
		rig.frame(dt)
		if not _returned.is_empty():
			return true
	return false


# Walks a fresh rig over the long pit from standing, `first` s at `first_dt` then on at `then_dt`
# until it is returned; answers the feet it was returned to (Vector3.INF when never).
func _walk_into_the_long_pit(first_dt: float, first: float, then_dt: float) -> Vector3:
	var rig: MovementRig = _hear(MovementRig.new(MovementTestPlace.pit(LONG_EDGE)))
	rig.input.set_move(FORWARD)
	rig.frames(roundi(first / first_dt), first_dt)
	var feet: Vector3 = Vector3.INF
	if _until_returned(rig, then_dt):
		feet = rig.movement.feet()
	rig.teardown()
	_returned.clear()
	return feet


func _faults_naming(rig: MovementRig, text: String) -> int:
	var count: int = 0
	for entry: Array in rig.sink.entries:
		if entry[0] == Log.Level.FAULT and (entry[2] as String).contains(text):
			count += 1
	return count


func _inside(rig: MovementRig) -> bool:
	return rig.world.overlap(rig.movement.feet() + Vector3.UP * DISTANCE, BODY_RADIUS,
			BODY_HEIGHT, WorldQuery.MASK_BODY, _parts)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# ---- AC-19: fell_out ------------------------------------------------------------------------------

func test_a_fall_out_returns_the_party_to_where_it_stood_with_that_facing_and_no_landing() -> void:
	# Arrange: 1.5 s standing at A, then a turn of 30 degrees right
	var rig: MovementRig = _start(MovementTestPlace.pit())
	rig.frames(90, DT)
	var a: Vector3 = rig.movement.feet()
	var a_facing: float = rig.movement.facing()
	rig.input.set_look(Vector2.ZERO, Vector2(TURN_DISTANCE, 0.0))
	rig.frame(DT)
	rig.input.set_look(Vector2.ZERO, Vector2.ZERO)
	assert_true(absf(rig.movement.facing() - a_facing) > 0.1, "the party turned")
	# Act: walks the 2 m to the edge and off it
	rig.input.set_move(FORWARD)
	var below: bool = false
	var returned_at: Vector3 = Vector3.INF
	for index: int in WAIT_FRAMES:
		rig.frame(DT)
		if rig.movement.feet().y < FALL_OUT:
			below = true
		if not _returned.is_empty():
			returned_at = rig.movement.feet()
			break
	# Assert
	assert_eq(_returned, [&"fell_out"] as Array[StringName], "returned once with fell_out")
	assert_eq(_heard.count("landed"), 0, "no landing")
	assert_false(below, "never seen below the fall-out height: returned on the step it passed it")
	assert_true(returned_at.distance_to(a) < DISTANCE, "back at A, got %s want %s" % [returned_at, a])
	assert_almost_eq(rig.movement.facing(), a_facing, ANGLE, "with A's facing")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND)
	assert_eq(rig.movement.last_return_frame(), rig.clocks.frame_index(), "the return's frame exposed")
	assert_almost_eq(rig.movement.return_fade(), RETURN_FADE, 0.000001, "return_fade exposed")


func test_a_walk_of_8_s_into_the_pit_returns_to_the_point_one_second_before_the_edge() -> void:
	# Arrange
	var rig: MovementRig = _start(MovementTestPlace.pit(LONG_EDGE))
	rig.input.set_move(FORWARD)
	var trail: Array[Vector3] = []
	var left_at: int = -1
	# Act
	for index: int in WAIT_FRAMES:
		rig.frame(DT)
		if not _returned.is_empty():
			break
		trail.append(rig.movement.feet())
		if left_at < 0 and _heard.has("left_ground"):
			left_at = trail.size() - 1
	# Assert
	var feet: Vector3 = rig.movement.feet()
	assert_eq(_returned, [&"fell_out"] as Array[StringName], "returned with fell_out")
	assert_almost_eq(float(left_at) * DT, 8.0, 0.2, "left the floor after about 8 s")
	if left_at >= 61:
		var passed: Vector3 = trail[left_at - 1 - roundi(SAFE_GROUND_TIME / DT)]
		assert_true(feet.distance_to(passed) < DISTANCE,
				"the point passed 1.0 s before it left the floor: %s, got %s" % [passed, feet])
	assert_almost_eq(feet.z - (-LONG_EDGE), 5.0, BACK_TOLERANCE, "5.0 m back from the edge")
	assert_almost_eq(feet.y, 0.0, DISTANCE, "on the floor")
	assert_almost_eq(rig.movement.facing(), 0.0, ANGLE, "with that facing")


func test_a_step_length_change_mid_walk_returns_to_the_same_point_within_0_1_m() -> void:
	# Arrange, act
	var steady: Vector3 = _walk_into_the_long_pit(DT, 4.0, DT)
	var changed: Vector3 = _walk_into_the_long_pit(DT_30, 4.0, DT_144)
	# Assert
	assert_true(steady != Vector3.INF and changed != Vector3.INF, "both returned")
	assert_le(steady.distance_to(changed), BACK_TOLERANCE,
			"60 a second %s, 30 then 144 %s" % [steady, changed])


func test_a_ledge_crossed_in_half_a_second_on_the_way_to_a_fall_is_not_returned_to() -> void:
	# Arrange: 10 m of floor walked from standing, then a ledge 1 m down and 4 m long (about 0.5 s
	# walked on it after the drop), then the pit
	var rig: MovementRig = _start(MovementTestPlace.ledge_over_pit(1.0, LEDGE_LENGTH, LEDGE_EDGE))
	rig.input.set_move(FORWARD)
	var on_ledge: float = 0.0
	# Act
	for index: int in WAIT_FRAMES:
		rig.frame(DT)
		if not _returned.is_empty():
			break
		if rig.movement.where() == CylinderWalker.Where.ON_GROUND and rig.movement.feet().y < -0.5:
			on_ledge += DT
	# Assert
	var feet: Vector3 = rig.movement.feet()
	assert_eq(_heard.count("landed"), 1, "landed once, on the ledge")
	assert_almost_eq(on_ledge, 0.5, 0.15, "about 0.5 s on the ledge")
	assert_eq(_returned, [&"fell_out"] as Array[StringName])
	assert_almost_eq(feet.y, 0.0, DISTANCE, "on the floor, not the ledge")
	assert_almost_eq(feet.z - (-LEDGE_EDGE), 5.0, BACK_TOLERANCE,
			"1.0 s before it left the floor, 5.0 m back from its edge, got %s" % feet)


func test_a_ride_on_a_mover_sets_the_count_to_0_so_the_mover_is_never_safe_ground() -> void:
	# Arrange: a still raft 0.2 m high and 5 m long beyond the floor's edge at 1 m, then the pit
	var rig: MovementRig = _start(MovementTestPlace.pit(1.0))
	rig.add_part(&"raft", AABB(Vector3(-4.0, -0.8, -5.0), Vector3(8.0, 1.0, 5.0)),
			Transform3D(Basis(), Vector3(0.0, 0.0, -1.0)))
	rig.frames(90, DT)
	var a: Vector3 = rig.movement.feet()
	# Act
	rig.input.set_move(FORWARD)
	var rode: bool = false
	for index: int in WAIT_FRAMES:
		rig.frame(DT)
		rode = rode or rig.movement.where() == CylinderWalker.Where.ON_MOVER
		if not _returned.is_empty():
			break
	# Assert
	assert_true(rode, "rode the raft")
	assert_eq(_returned, [&"fell_out"] as Array[StringName])
	assert_true(rig.movement.feet().distance_to(a) < DISTANCE,
			"back on the floor at A, got %s" % rig.movement.feet())


# ---- AC-19: cannot_stand and stuck ---------------------------------------------------------------

func test_a_fall_onto_deep_water_returns_with_cannot_stand_and_no_landing() -> void:
	# Arrange
	var rig: MovementRig = _start(MovementTestPlace.ledge(3.0, MovementTestPlace.STONE, &"deep_water"),
			Vector3(0.0, 3.0, 0.0))
	rig.frames(90, DT)
	var a: Vector3 = rig.movement.feet()
	# Act
	rig.input.set_move(FORWARD)
	var returned: bool = _until_returned(rig, DT)
	# Assert
	assert_true(returned, "returned")
	assert_eq(_returned, [&"cannot_stand"] as Array[StringName])
	assert_eq(_heard.count("landed"), 0, "no landing")
	assert_true(rig.movement.feet().distance_to(a) < DISTANCE, "on the top at A")


func test_held_inside_a_solid_block_returns_stuck_after_2_s_on_the_world_clock_only() -> void:
	# Arrange: 1.5 s standing, then a solid block closes round the party
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.frames(90, DT)
	rig.world.add_box(AABB(Vector3(-0.5, 0.0, -0.5), Vector3(1.0, 3.0, 1.0)), MovementTestPlace.STONE, 3)
	# Act: 1.0 s, 100 held frames, then 59 more steps: 1.983 s of world time
	rig.frames(60, DT)
	rig.frames(100, DT, ClockView.Level.STAGED)
	rig.frames(59, DT)
	var early: Array[StringName] = _returned.duplicate()
	rig.frame(DT)
	# Assert
	assert_eq(early, [] as Array[StringName], "not before 2.0 s of world time, held frames not counted")
	assert_eq(_returned, [&"stuck"] as Array[StringName], "stuck on the step 2.0 s is reached")
	assert_false(_inside(rig), "stood on the nearest free ground, got %s" % rig.movement.feet())
	assert_le(_flat(rig.movement.feet(), Vector3.ZERO), 2.0, "within place_search")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND)


func test_every_return_names_one_of_the_three_causes() -> void:
	# Arrange
	var causes: Array[StringName] = [&"fell_out", &"cannot_stand", &"stuck"]
	var rig: MovementRig = _start(MovementTestPlace.pit())
	# Act: falls out, then is held in a block until stuck
	rig.input.set_move(FORWARD)
	_until_returned(rig, DT)
	rig.input.set_move(Vector2.ZERO)
	rig.frames(10, DT)
	var at: Vector3 = rig.movement.feet()
	rig.world.add_box(AABB(at + Vector3(-0.5, 0.0, -0.5), Vector3(1.0, 3.0, 1.0)), MovementTestPlace.STONE, 3)
	rig.frames(150, DT)
	# Assert
	assert_eq(_returned.size(), 2, "two returns")
	for cause: StringName in _returned:
		assert_true(causes.has(cause), "a closed cause, got %s" % cause)


# ---- AC-20: place_at ----------------------------------------------------------------------------

func test_placed_while_walking_with_a_push_stands_still_there_facing_that_way() -> void:
	# Arrange: walking forward with a push on the party
	var rig: MovementRig = _start(MovementTestPlace.pit())
	rig.input.set_move(FORWARD)
	rig.frames(10, DT)
	rig.movement.push_sink().push(BearerId.party(), Vector3.RIGHT, 6.0)
	rig.frame(DT)
	var point: Vector3 = Vector3(1.0, 0.0, -1.0)
	# Act
	var placed: bool = rig.movement.place_at(point, 0.4)
	rig.input.set_move(Vector2.ZERO)
	# Assert: there at once, facing that way, still
	assert_true(placed, "placed")
	assert_true(rig.movement.feet().distance_to(point) < DISTANCE, "there, got %s" % rig.movement.feet())
	assert_almost_eq(rig.movement.facing(), 0.4, ANGLE, "faces that way")
	assert_eq(rig.movement.velocity(), Vector3.ZERO, "stands still")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND)
	rig.frames(10, DT)
	assert_true(rig.movement.feet().distance_to(point) < DISTANCE, "no push left: still there")
	assert_eq(_heard.count("placed"), 1, "placed announced once")


func test_a_fall_out_a_moment_after_a_placing_returns_to_the_placed_point() -> void:
	# Arrange
	var rig: MovementRig = _start(MovementTestPlace.pit())
	rig.frames(90, DT)
	var point: Vector3 = Vector3(1.0, 0.0, -1.0)
	rig.movement.place_at(point, 0.4)
	# Act: walks off the edge 1 m ahead at once
	rig.input.set_move(FORWARD)
	var returned: bool = _until_returned(rig, DT)
	# Assert
	assert_true(returned, "returned")
	assert_eq(_returned, [&"fell_out"] as Array[StringName])
	assert_true(rig.movement.feet().distance_to(point) < DISTANCE,
			"at the placed point, got %s" % rig.movement.feet())
	assert_almost_eq(rig.movement.facing(), 0.4, ANGLE, "with the placed facing")


func test_a_placing_ends_a_view_return_at_once() -> void:
	# Arrange: the view lent and given back, returning
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.frame(DT, ClockView.Level.STAGED)
	var holder: Array[StringName] = []
	var lease: ViewLease = rig.movement.view_keeper().lending().borrow(&"talk", &"test", holder)
	assert_not_null(lease, "lent")
	lease.give_back()
	assert_false(rig.movement.view_keeper().at_eyes(), "returning")
	# Act
	rig.movement.place_at(Vector3(2.0, 0.0, 0.0), 0.0)
	# Assert
	assert_true(rig.movement.view_keeper().at_eyes(), "the return ended: at the eyes")


func test_a_return_ends_a_view_return_at_once() -> void:
	# Arrange: walks off the pit's edge and falls to 2 m above the fall-out height
	var rig: MovementRig = _start(MovementTestPlace.pit())
	rig.frames(90, DT)
	rig.input.set_move(FORWARD)
	for index: int in WAIT_FRAMES:
		rig.frame(DT)
		if rig.movement.feet().y < FALL_OUT + 2.0:
			break
	rig.input.set_move(Vector2.ZERO)
	assert_true(_returned.is_empty(), "not yet returned")
	# the view lent and given back there, returning
	rig.frame(DT, ClockView.Level.STAGED)
	var holder: Array[StringName] = []
	var lease: ViewLease = rig.movement.view_keeper().lending().borrow(&"talk", &"test", holder)
	assert_not_null(lease, "lent")
	lease.give_back()
	assert_false(rig.movement.view_keeper().at_eyes(), "returning")
	# Act: falls the last 2 m, in less than the view's return time
	var heard: bool = _until_returned(rig, DT)
	# Assert
	assert_true(heard, "returned")
	assert_true(rig.movement.view_keeper().at_eyes(), "the return ended: at the eyes")


# Story 013b: a frame with the keeper's step_view after Movement's step (last in f4_stage).
func _frame_and_view(rig: MovementRig, dt: float) -> void:
	rig.frame(dt)
	rig.movement.view_keeper().step_view(rig.clocks)


func test_a_return_starts_the_fade_at_1_and_it_clears_over_return_fade() -> void:
	# Arrange: walks off the pit's edge
	var rig: MovementRig = _start(MovementTestPlace.pit())
	rig.frames(90, DT)
	rig.input.set_move(FORWARD)
	var view: PartyViewSource = rig.movement.view_keeper()
	var before: float = view.return_fade_amount()
	# Act
	for index: int in WAIT_FRAMES:
		_frame_and_view(rig, DT)
		if not _returned.is_empty():
			break
	rig.input.set_move(Vector2.ZERO)
	var in_frame: float = view.return_fade_amount()
	var falling: int = int(RETURN_FADE / DT / 2.0)
	for index: int in falling:
		_frame_and_view(rig, DT)
	var part_way: float = view.return_fade_amount()
	for index: int in int(ceil(RETURN_FADE / DT)):
		_frame_and_view(rig, DT)
	# Assert
	assert_eq(_returned, [&"fell_out"] as Array[StringName], "returned once")
	assert_almost_eq(before, 0.0, 0.000001, "no fade before the return")
	assert_almost_eq(in_frame, 1.0, 0.000001, "1.0 in the frame of the return")
	assert_almost_eq(part_way, 1.0 - falling * DT / RETURN_FADE, 0.0001, "linear over return_fade")
	assert_almost_eq(view.return_fade_amount(), 0.0, 0.000001, "cleared after return_fade")


func test_a_placing_starts_no_fade() -> void:
	# Arrange
	var rig: MovementRig = _start(MovementTestPlace.flat())
	_frame_and_view(rig, DT)
	# Act
	var placed: bool = rig.movement.place_at(Vector3(2.0, 0.0, 0.0), 0.0)
	var in_frame: float = rig.movement.view_keeper().return_fade_amount()
	_frame_and_view(rig, DT)
	# Assert
	assert_true(placed, "placed")
	assert_almost_eq(in_frame, 0.0, 0.000001, "no fade on a placing")
	assert_almost_eq(rig.movement.view_keeper().return_fade_amount(), 0.0, 0.000001, "nor after")


func test_a_point_inside_a_pillar_with_free_floor_1_m_away_is_placed_on_that_floor() -> void:
	# Arrange: a pillar 1.2 m across round the point
	var world: FakeWorldQuery = MovementTestPlace.flat()
	var point: Vector3 = Vector3(0.0, 0.0, -5.0)
	world.add_box(AABB(point + Vector3(-0.6, 0.0, -0.6), Vector3(1.2, 3.0, 1.2)), MovementTestPlace.STONE)
	var rig: MovementRig = _start(world)
	# Act
	var placed: bool = rig.movement.place_at(point, 0.0)
	# Assert
	assert_true(placed, "placed")
	assert_almost_eq(rig.movement.feet().y, 0.0, DISTANCE, "on the floor")
	assert_false(_inside(rig), "not inside the pillar, got %s" % rig.movement.feet())
	var away: float = _flat(rig.movement.feet(), point)
	assert_true(away >= 1.0 - DISTANCE and away <= 1.2 + DISTANCE, "about 1 m away, got %.3f" % away)


func test_a_point_with_no_free_floor_within_2_m_is_refused_with_one_report() -> void:
	# Arrange: a pillar 6 m across round the point
	var world: FakeWorldQuery = MovementTestPlace.flat()
	var point: Vector3 = Vector3(0.0, 0.0, -8.0)
	world.add_box(AABB(point + Vector3(-3.0, 0.0, -3.0), Vector3(6.0, 3.0, 6.0)), MovementTestPlace.STONE)
	var rig: MovementRig = _start(world)
	var faults: int = rig.faults()
	# Act
	var placed: bool = rig.movement.place_at(point, 1.0)
	rig.frame(DT)
	# Assert
	assert_false(placed, "refused")
	assert_true(rig.movement.feet().distance_to(Vector3.ZERO) < DISTANCE, "the party did not move")
	assert_almost_eq(rig.movement.facing(), 0.0, ANGLE, "nor turn")
	assert_eq(rig.faults() - faults, 1, "one report")
	assert_eq(_faults_naming(rig, "0.00, 0.00, -8.00"), 1, "naming the point")
	assert_eq(_heard.count("placed"), 0, "nothing placed")


func test_a_point_on_a_moving_part_is_refused_with_one_report() -> void:
	# Arrange: a platform whose top is 0.3 m up at (0, 0.3, -5)
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.add_part(&"lift", AABB(Vector3(-1.0, -0.3, -1.0), Vector3(2.0, 0.6, 2.0)),
			Transform3D(Basis(), Vector3(0.0, 0.0, -5.0)))
	var faults: int = rig.faults()
	# Act
	var placed: bool = rig.movement.place_at(Vector3(0.0, 0.3, -5.0), 0.0)
	rig.frame(DT)
	# Assert
	assert_false(placed, "refused")
	assert_true(rig.movement.feet().distance_to(Vector3.ZERO) < DISTANCE, "the party did not move")
	assert_eq(rig.faults() - faults, 1, "one report")
	assert_eq(_faults_naming(rig, "0.00, 0.30, -5.00"), 1, "naming the point")
	assert_eq(_heard.count("placed"), 0, "nothing placed")

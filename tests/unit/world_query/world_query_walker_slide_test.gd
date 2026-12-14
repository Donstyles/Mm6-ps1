## World queries story 017: a piece's lifted sweep slides at most 3 times (a walkable contact
## turns the rest along the slope keeping its flat length, any other along the wall); a piece
## that makes less than `progress_min` is retried once from `ray_recast_offset` back off the last
## contact, only when that cast is clear; still no progress and the piece is undone and the walk
## ends (ADR-0010 Decision 3 step 2b, Decision 14; Validation 10, the unit share of P1 and P12;
## Validation 2's blocked retry). `seam_retries_last_step` counts the retries taken (story 025).
extends "res://tests/support/test_case.gd"

## The story's tolerance against walls (the radius off the wall, plus at most `skin`).
const WALL_TOLERANCE: float = 0.002
## Flat lengths are compared to a tenth of a millimetre.
const TOLERANCE: float = 0.0001
## `ray_recast_offset`'s shipped value: the back-off cast's length.
const BACK_OFF: float = 0.002
## `skin`'s shipped value: after a wall contact the walker ends a skin off the face (ADR-0010
## amendment of 2026-12-14, seventh), so a retry starts `SKIN + BACK_OFF` off it.
const SKIN: float = 0.001
## The seam retry's scripted ghost (place-pipeline story 085, lead ruling 8): its normal faces back
## along the motion, so it stops the piece outright (a ghost at an angle is now slid along).
const GHOST: Vector3 = Vector3(0, 0, 1)
## The wall plane x = 2, facing -x; the body's middle stops 0.4 m off it.
const WALL: Plane = Plane(Vector3(-1, 0, 0), -2.0)
## Feet touching that wall (half a skin off, as a sweep leaves them).
const AT_WALL: Vector3 = Vector3(1.5995, 0, 0)

var _world: FakeWorldQuery
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_walker = WalkerBodies.walker(_world)
	_events.clear()


func test_a_wall_met_at_30_degrees_is_slid_along_never_stuck() -> void:
	_world.add_plane(WALL)
	var state: WalkerState = WalkerBodies.on_ground(Vector3(1.2, 0, 0))

	_walker.step(state, Vector3(2.5, 0, -4.33), 0.2, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.x, 1.6, WALL_TOLERANCE, "the radius off the wall")
	assert_le(state.feet.x, 1.6, "never past the wall")
	assert_true(state.feet.z < -0.86, "the along-wall part is kept, got z %f" % state.feet.z)
	assert_eq(_walker.pieces_undone_last_step, 0)
	assert_le(_most_lifted_casts_in_a_piece(), 3, "no lifted sweep makes more than 3 casts")


func test_an_inner_corner_stops_the_body_in_it_and_undoes_one_piece() -> void:
	_world.add_plane(WALL)
	_world.add_plane(Plane(Vector3(0, 0, 1), -1.0))
	var state: WalkerState = WalkerBodies.on_ground(Vector3(1, 0, 0))

	_walker.step(state, Vector3(5, 0, -8.66), 0.2, WorldQuery.MASK_BODY, _events)

	assert_true(state.feet.distance_to(Vector3(1.6, 0, -0.6)) <= WALL_TOLERANCE,
			"the feet end in the corner, got %s" % state.feet)
	assert_le(state.feet.x, 1.6, "never past the x wall")
	assert_ge(state.feet.z, -0.6, "never past the z wall")
	assert_eq(_walker.pieces_undone_last_step, 1, "the piece that met the corner is undone")


func test_a_walkable_slope_turns_the_rest_up_it_keeping_its_flat_length() -> void:
	# A 30 degree ramp rising from x 0.41 (walkable: normal y 0.866 >= cos 40), and a roof box over
	# the start lowering the lift to 0.02 m so the lifted body meets the ramp inside the piece.
	var ramp: Vector3 = Vector3(-0.5, 0.8660254, 0)
	_world.add_plane(Plane(ramp, ramp.dot(Vector3(0.41, 0, 0))))
	_world.add_box(AABB(Vector3(-3.0, 1.822, -3.0), Vector3(2.62, 1.0, 6.0)))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(1, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(Vector2(state.feet.x, state.feet.z).length(), 0.1, TOLERANCE,
			"the flat distance covered is the piece's length")
	assert_eq(_lifted_casts(0), 2, "the ramp was met and the rest cast again")
	assert_true(_world.sweep_motions[2].y > 0.0, "the rest is turned up the slope")
	assert_eq(_walker.pieces_undone_last_step, 0)


func test_a_wall_met_head_on_undoes_the_piece_and_ends_the_walk() -> void:
	_world.add_plane(WALL)
	var state: WalkerState = WalkerBodies.on_ground(AT_WALL)

	_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(state.feet, AT_WALL, "the feet stay where the piece started")
	assert_eq(_walker.pieces_undone_last_step, 1)
	assert_eq(_world.up_sweeps(), 1, "the walk ends at the undone piece (5 pieces asked)")


func test_a_ghost_contact_at_a_seam_is_retried_once_from_two_millimetres_back() -> void:
	_world.add_plane(WALL)
	var ghost: Vector3 = GHOST
	_world.add_seam(AT_WALL + Vector3.UP * WalkerBodies.STEP_HEIGHT, ghost)
	var state: WalkerState = WalkerBodies.on_ground(AT_WALL)

	_walker.step(state, Vector3(0, 0, -1), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_back_offs(), 1, "one back-off cast of 0.002 m")
	var back_off: Vector3 = _world.sweep_motions[_back_off_index()]
	assert_true(back_off.normalized().distance_to(ghost) < TOLERANCE,
			"the back-off runs along the contact's flat normal")
	assert_true(-state.feet.z > 0.09, "the retried sweep moves on along the wall, got z %f" % state.feet.z)
	assert_eq(_walker.pieces_undone_last_step, 0)
	assert_eq(_walker.seam_retries_last_step, 1, "one retry taken (story 025's count)")


func test_a_retry_that_meets_a_ghost_again_is_never_retried() -> void:
	_world.add_plane(WALL)
	var ghost: Vector3 = GHOST
	var lifted: Vector3 = AT_WALL + Vector3.UP * WalkerBodies.STEP_HEIGHT
	_world.add_seam(lifted, ghost)
	# Where the retry now starts: a skin off the ghost, then the back-off.
	_world.add_seam(lifted + ghost * (SKIN + BACK_OFF), ghost)
	var state: WalkerState = WalkerBodies.on_ground(AT_WALL)

	_walker.step(state, Vector3(0, 0, -1), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_back_offs(), 1, "one retry a piece; a retry is never retried")
	assert_eq(state.feet, AT_WALL, "no progress after the retry: the piece is undone")
	assert_eq(_walker.pieces_undone_last_step, 1)
	assert_eq(_walker.seam_retries_last_step, 1, "the one retry was taken, and it failed")


func test_a_second_wall_inside_the_back_off_blocks_the_retry_and_the_piece_is_undone() -> void:
	_world.add_plane(WALL)
	var ghost: Vector3 = GHOST
	var lifted: Vector3 = AT_WALL + Vector3.UP * WalkerBodies.STEP_HEIGHT
	_world.add_seam(lifted, ghost)
	# A wall facing the body 0.0015 m behind its side along the ghost's normal: more than the skin
	# the stop rule sets the body out by, inside skin + back-off.
	var behind: Vector3 = lifted + ghost * WalkerBodies.RADIUS
	_world.add_plane(Plane(-ghost, (-ghost).dot(behind) - 0.0015))
	var state: WalkerState = WalkerBodies.on_ground(AT_WALL)

	_walker.step(state, Vector3(0, 0, -1), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_back_offs(), 1, "the back-off cast is made")
	assert_true(_world.sweep_fractions[_back_off_index()] < 1.0, "and is not clear its whole length")
	assert_eq(_world.sweeps, _back_off_index() + 1, "no retried sweep follows a blocked back-off")
	assert_eq(state.feet, AT_WALL, "the piece is undone")
	assert_eq(_walker.pieces_undone_last_step, 1)
	assert_eq(_walker.seam_retries_last_step, 0, "a blocked back-off is no retry taken")


func test_a_ghost_at_30_degrees_is_slid_along_with_no_retry() -> void:
	# Story 085, lead ruling 8: the stop rule sets the body a skin out along the ghost's normal and
	# turns the rest along it, so the piece makes progress and takes no retry. Two pieces (0.2 m),
	# since one piece turned along the ghost's face covers only 0.075 m of z.
	_world.add_plane(WALL)
	var ghost: Vector3 = Vector3(-0.866, 0, 0.5).normalized()
	_world.add_seam(AT_WALL + Vector3.UP * WalkerBodies.STEP_HEIGHT, ghost)
	var state: WalkerState = WalkerBodies.on_ground(AT_WALL)

	_walker.step(state, Vector3(0, 0, -1), 0.2, WorldQuery.MASK_BODY, _events)

	assert_eq(_back_offs(), 0, "no back-off cast")
	assert_eq(_walker.seam_retries_last_step, 0, "no retry taken")
	assert_true(-state.feet.z > 0.09, "slid on along it, got z %f" % state.feet.z)
	assert_eq(_walker.pieces_undone_last_step, 0)


func test_a_piece_needing_all_three_casts_ends_outside_every_face() -> void:
	# A slanted wall ahead, then a wall to the side, then the slanted wall again.
	var slant: Vector3 = Vector3(-1, 0, 1).normalized()
	var support: Vector3 = Vector3(0, 0.4, 0) - slant * WalkerBodies.RADIUS
	_world.add_plane(Plane(slant, slant.dot(support) - 0.7071068 * 0.03))
	_world.add_plane(Plane(Vector3(0, 0, -1), -0.42))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(1, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_lifted_casts(0), 3, "the piece used all 3 casts")
	var parts: Array[StringName] = []
	assert_false(_world.overlap(state.feet + Vector3.UP * 0.01, WalkerBodies.RADIUS,
			WalkerBodies.HEIGHT, WorldQuery.MASK_BODY, parts), "the body ends outside every face")
	assert_true(state.feet.x > 0.03, "it moved, got %s" % state.feet)
	assert_eq(_walker.pieces_undone_last_step, 0)


# Sweeps after piece `piece`'s up cast and before the next (lifted casts, a back-off, a retry).
func _lifted_casts(piece: int) -> int:
	var seen: int = -1
	var count: int = 0
	for motion: Vector3 in _world.sweep_motions:
		if _is_up(motion):
			seen += 1
		elif seen == piece:
			count += 1
	return count


func _most_lifted_casts_in_a_piece() -> int:
	var most: int = 0
	for piece: int in _world.up_sweeps():
		most = maxi(most, _lifted_casts(piece))
	return most


func _back_offs() -> int:
	var count: int = 0
	for motion: Vector3 in _world.sweep_motions:
		if not _is_up(motion) and absf(motion.length() - BACK_OFF) < 0.000001:
			count += 1
	return count


func _back_off_index() -> int:
	for index: int in _world.sweep_motions.size():
		var motion: Vector3 = _world.sweep_motions[index]
		if not _is_up(motion) and absf(motion.length() - BACK_OFF) < 0.000001:
			return index
	return -1


func _is_up(motion: Vector3) -> bool:
	return motion.x == 0.0 and motion.z == 0.0 and motion.y > 0.0


# --- Story 026b: contacts that do not oppose the motion -------------------------------------------

func test_a_part_named_by_a_contact_not_against_the_motion_is_cast_again_without_it_and_the_wall_slid_along() -> void:
	# Amendment 3 on a real space (story 025): with a part still overlapped, the rest info names it
	# (normal +z, along the motion), not the wall that stopped the cast.
	_world.add_plane(WALL)
	_world.add_stale_contact(AABB(Vector3(0.0, -1.0, -1.0), Vector3(3.0, 3.0, 4.0)), Vector3(0, 0, 1),
			&"crate")
	var state: WalkerState = WalkerBodies.on_ground(AT_WALL)
	var velocity: Vector3 = Vector3(1.0, 0.0, 0.577350269).normalized() * 5.0
	var time: float = 0.2

	_walker.step(state, velocity, time, WorldQuery.MASK_BODY, _events)

	var pieces: int = _world.up_sweeps()
	assert_almost_eq(state.feet.x, 1.6, WALL_TOLERANCE, "at the wall")
	assert_almost_eq(state.feet.z, velocity.z * time, WALL_TOLERANCE,
			"the clear wall's slide, got z %f" % state.feet.z)
	assert_eq(_walker.pieces_undone_last_step, 0, "no piece undone")
	assert_le(_world.sweeps - pieces, 3 * pieces, "the cast without the part is one of a piece's 3")


func test_a_static_contact_not_against_the_motion_is_not_turned_along() -> void:
	# No part to leave out: the body moves the cast's safe fraction and the rest goes on unturned.
	_world.add_plane(WALL)
	_world.add_stale_contact(AABB(Vector3(0.0, -1.0, -1.0), Vector3(3.0, 3.0, 4.0)), Vector3(0, 0, 1))
	var state: WalkerState = WalkerBodies.on_ground(AT_WALL)
	var velocity: Vector3 = Vector3(1.0, 0.0, 0.577350269).normalized() * 5.0

	_walker.step(state, velocity, 0.2, WorldQuery.MASK_BODY, _events)

	var flat: PackedVector3Array = PackedVector3Array()
	for motion: Vector3 in _world.sweep_motions:
		if motion.x != 0.0 or motion.z != 0.0:
			flat.append(motion)
	assert_true(flat.size() >= 2 and _world.sweep_fractions[1] < 1.0,
			"set-up: the first piece's cast meets the wall, and a cast follows")
	if flat.size() >= 2:
		var first: Vector3 = flat[0].normalized()
		var second: Vector3 = flat[1].normalized()
		assert_almost_eq(second.dot(first), 1.0, TOLERANCE,
				"the rest after a contact along the motion keeps its way, got %s after %s" % [flat[1], flat[0]])

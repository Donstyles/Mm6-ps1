## Party movement story 017, lead ruling 3: `Movement.blocked_pieces_last_step()` answers the
## walker's `pieces_undone_last_step` for the last `w4_bodies` step (ADR-0010 Validation 20's "0
## blocked pieces"): 0 before any walk, 0 on open floor and along a wall slid at 45 deg, and the
## walker's one undone piece on a step pressed into an inside corner; a held step leaves it as it
## was. Driven a frame at a time by `MovementRig` over the plain-shape `MovementTestPlace` (a
## `FakeWorldQuery`, no file read).
extends "res://tests/support/test_case.gd"

## One frame at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## Frames in 2 s at 60 steps a second: long enough to reach a wall 1 m off and press into it.
const TWO_SECONDS: int = 120
## `move` straight forward (screen-shaped: y negative is forward).
const FORWARD: Vector2 = Vector2(0.0, -1.0)
## The long wall's face and the cross wall's distance ahead, m (the inside-corner test place).
const WALL_X: float = 1.0
const CORNER_NEAR: float = 2.0

var _rig: MovementRig


func after_each() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


func test_before_any_walk_no_piece_is_blocked() -> void:
	# Arrange
	_rig = MovementRig.new(MovementTestPlace.flat())
	# Act
	var before: int = _rig.movement.blocked_pieces_last_step()
	# Assert
	assert_eq(before, 0, "0 before the first step")


func test_walking_on_open_floor_blocks_no_piece() -> void:
	# Arrange
	_rig = MovementRig.new(MovementTestPlace.flat())
	_rig.input.set_move(FORWARD)
	var most: int = 0
	# Act
	for frame: int in TWO_SECONDS:
		_rig.frame(DT)
		most = maxi(most, _rig.movement.blocked_pieces_last_step())
	# Assert
	assert_eq(most, 0, "no step on open floor undoes a piece")
	assert_true(_rig.movement.feet().z < -1.0, "the party did walk, got %s" % _rig.movement.feet())


func test_a_wall_slid_along_at_45_degrees_blocks_no_piece() -> void:
	# Arrange
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_long_wall(place, WALL_X)
	_rig = MovementRig.new(place)
	_rig.input.set_move(Vector2(1.0, -1.0).normalized())
	var most: int = 0
	# Act
	for frame: int in TWO_SECONDS:
		_rig.frame(DT)
		most = maxi(most, _rig.movement.blocked_pieces_last_step())
	# Assert
	assert_eq(most, 0, "a slide along a wall is progress, never an undone piece")


func test_a_step_pressed_into_an_inside_corner_reads_the_walkers_undone_piece() -> void:
	# Arrange: walked into the corner and pressed there
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_corner(place, WALL_X, CORNER_NEAR)
	_rig = MovementRig.new(place)
	_rig.input.set_move(Vector2(1.0, -1.0).normalized())
	_rig.frames(TWO_SECONDS, DT)
	# Act
	_rig.frame(DT)
	var pressed: int = _rig.movement.blocked_pieces_last_step()
	_rig.input.set_move(Vector2.ZERO)
	_rig.frames(TWO_SECONDS, DT)
	var let_go: int = _rig.movement.blocked_pieces_last_step()
	# Assert
	assert_eq(pressed, 1, "the piece that met the corner is undone, as the walker counts it")
	assert_eq(let_go, 0, "standing still undoes nothing")


func test_a_held_step_leaves_the_last_walks_count() -> void:
	# Arrange
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_corner(place, WALL_X, CORNER_NEAR)
	_rig = MovementRig.new(place)
	_rig.input.set_move(Vector2(1.0, -1.0).normalized())
	_rig.frames(TWO_SECONDS, DT)
	var walked: int = _rig.movement.blocked_pieces_last_step()
	# Act
	_rig.frames(3, DT, ClockView.Level.STOPPED)
	var held: int = _rig.movement.blocked_pieces_last_step()
	# Assert
	assert_eq(walked, 1, "pressed into the corner")
	assert_eq(held, walked, "a held step does not walk, so the count is the last walk's")

## World queries story 005: a part is entered through `PartRegistrar`, moved only through the one
## `PartMover` (which sets the server body in the same call), and its motion reads as moved only in
## the frame it moved (ADR-0010 Decision 6, Key Interfaces; Validation 9's `take_part_mover` once
## and `PartMotion.moved` false the frame after a move). The part bodies are server static bodies
## in a scratch space made here and freed in `after_each`; no tree is needed.
extends "res://tests/support/test_case.gd"

## The registry's grid side: `registry_grid`'s default (ADR-0010 Decision 8).
const GRID: float = 4.0
## One world step of the scripted clock (any step: only the frame index is read).
const STEP: float = 1.0 / 60.0
## The frame the AC moves the part in.
const MOVE_FRAME: int = 5
## Half extents of every part's box shape.
const PART_HALF: Vector3 = Vector3(1.0, 0.1, 1.0)
## Transforms are compared to within a millimetre.
const TOLERANCE: float = 0.001
## Part ids, entered out of `part_id` order on purpose.
const DOOR: StringName = &"door_a"
const LIFT: StringName = &"lift_b"
const GATE: StringName = &"gate_c"

var _clocks: ClockView
var _writer: ClockWriter
var _sink: RecordingLogSink
var _registry: MoverRegistry
var _space: RID
var _shape: RID
## Every body made by `_make_body`, freed in `after_each`.
var _bodies: Array[RID] = []
var _motion: PartMotion
var _moved: Array[StringName] = []


func before_each() -> void:
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_sink = RecordingLogSink.new()
	_registry = MoverRegistry.new(_clocks, GRID, Log.new(_sink))
	_space = PhysicsServer3D.space_create()
	_shape = PhysicsServer3D.box_shape_create()
	PhysicsServer3D.shape_set_data(_shape, PART_HALF)
	_bodies.clear()
	_motion = PartMotion.new()
	_moved.clear()


func after_each() -> void:
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()
	PhysicsServer3D.free_rid(_shape)
	PhysicsServer3D.free_rid(_space)


func test_take_part_mover_twice_answers_the_mover_then_null_and_one_fault() -> void:
	var first: PartMover = _registry.take_part_mover()
	var second: PartMover = _registry.take_part_mover()

	assert_not_null(first, "the first take answers the mover")
	assert_null(second, "the second take answers null")
	assert_eq(_sink.fault_count(), 1, "the second take logs one fault")


func test_part_of_answers_the_parts_id_for_its_rid_and_empty_for_any_other() -> void:
	var door_body: RID = _make_body(_at(0.0))
	var loose_body: RID = _make_body(_at(5.0))
	_registry.registrar().add_part(DOOR, door_body, _at(0.0))

	assert_eq(_registry.part_of(door_body), DOOR, "the part's RID")
	assert_eq(_registry.part_of(loose_body), &"", "a body that is not a part's")
	assert_eq(_registry.part_of(_space), &"", "a RID that is not a body")
	assert_eq(_registry.part_of(RID()), &"", "an empty RID")
	assert_eq(_sink.fault_count(), 0, "no fault")


func test_a_part_moved_in_frame_5_reads_moved_with_its_frame_start_and_new_transform() -> void:
	var body: RID = _make_body(_at(0.0))
	_registry.registrar().add_part(LIFT, body, _at(0.0))
	var mover: PartMover = _registry.take_part_mover()
	_advance_to(MOVE_FRAME)

	mover.move_part(LIFT, _at(0.5))

	assert_true(_registry.part_motion(LIFT, _motion), "a part's motion is answered")
	assert_true(_motion.moved, "moved in this frame")
	_assert_xform(_motion.before, _at(0.0), "before is the frame-start transform")
	_assert_xform(_motion.now, _at(0.5), "now is the new transform")
	var server: Transform3D = PhysicsServer3D.body_get_state(body,
			PhysicsServer3D.BODY_STATE_TRANSFORM)
	_assert_xform(server, _at(0.5), "the server body is already where the part now is")
	_registry.moved_parts(_moved)
	assert_eq(_moved, [LIFT] as Array[StringName], "moved_parts lists it")


func test_the_frame_after_a_move_reads_not_moved_and_moved_parts_empty() -> void:
	var body: RID = _make_body(_at(0.0))
	_registry.registrar().add_part(LIFT, body, _at(0.0))
	var mover: PartMover = _registry.take_part_mover()
	_advance_to(MOVE_FRAME)
	mover.move_part(LIFT, _at(0.5))

	_advance_to(MOVE_FRAME + 1)

	assert_true(_registry.part_motion(LIFT, _motion), "a part's motion is answered")
	assert_false(_motion.moved, "not moved in frame 6")
	_assert_xform(_motion.before, _at(0.5), "with no move, before is where it stands")
	_assert_xform(_motion.now, _at(0.5), "and so is now")
	_moved.append(GATE)
	_registry.moved_parts(_moved)
	assert_eq(_moved, [] as Array[StringName], "moved_parts is cleared and empty")


func test_moved_parts_lists_the_parts_moved_this_frame_in_part_id_order() -> void:
	var mover: PartMover = _registry.take_part_mover()
	for id: StringName in [GATE, LIFT, DOOR]:
		_registry.registrar().add_part(id, _make_body(_at(0.0)), _at(0.0))
	_advance_to(MOVE_FRAME)

	mover.move_part(GATE, _at(0.2))
	mover.move_part(DOOR, _at(0.3))

	_registry.moved_parts(_moved)
	assert_eq(_moved, [DOOR, GATE] as Array[StringName], "part_id order, the unmoved lift left out")


func test_two_moves_in_one_frame_keep_the_frame_start_transform() -> void:
	var body: RID = _make_body(_at(0.0))
	_registry.registrar().add_part(LIFT, body, _at(0.0))
	var mover: PartMover = _registry.take_part_mover()
	_advance_to(MOVE_FRAME)
	mover.move_part(LIFT, _at(0.5))

	mover.move_part(LIFT, _at(0.8))

	_assert_xform(mover.frame_start_xform(LIFT), _at(0.0), "the frame's start, not the first move")
	assert_true(_registry.part_motion(LIFT, _motion), "a part's motion is answered")
	_assert_xform(_motion.before, _at(0.0), "before is the frame's start")
	_assert_xform(_motion.now, _at(0.8), "now is the last move")
	_advance_to(MOVE_FRAME + 1)
	_assert_xform(mover.frame_start_xform(LIFT), _at(0.8), "next frame starts where it stood")
	mover.move_part(LIFT, _at(1.0))
	_assert_xform(mover.frame_start_xform(LIFT), _at(0.8), "recorded on the frame's first move")


func test_a_removed_part_is_no_part_and_a_move_of_an_unknown_part_is_one_fault() -> void:
	var body: RID = _make_body(_at(0.0))
	_registry.registrar().add_part(DOOR, body, _at(0.0))
	var mover: PartMover = _registry.take_part_mover()

	_registry.registrar().remove_part(DOOR)
	mover.move_part(DOOR, _at(2.0))

	assert_eq(_registry.part_of(body), &"", "its RID is no part's")
	assert_false(_registry.part_motion(DOOR, _motion), "no motion for it")
	var server: Transform3D = PhysicsServer3D.body_get_state(body,
			PhysicsServer3D.BODY_STATE_TRANSFORM)
	_assert_xform(server, _at(0.0), "its body is not moved")
	assert_eq(_sink.fault_count(), 1, "moving a part that is not entered is one fault")


func test_a_part_id_or_body_entered_twice_is_refused_with_a_fault() -> void:
	var body: RID = _make_body(_at(0.0))
	var other: RID = _make_body(_at(3.0))
	_registry.registrar().add_part(DOOR, body, _at(0.0))

	_registry.registrar().add_part(DOOR, other, _at(3.0))
	_registry.registrar().add_part(LIFT, body, _at(0.0))

	assert_eq(_registry.part_of(body), DOOR, "the first entry stands")
	assert_eq(_registry.part_of(other), &"", "the second body under the same id is refused")
	assert_false(_registry.part_motion(LIFT, _motion), "the same body under a second id is refused")
	assert_eq(_sink.fault_count(), 2, "one fault each")


func test_move_count_rises_with_every_move_part_call_a_refused_one_too() -> void:
	# Arrange
	_registry.registrar().add_part(DOOR, _make_body(_at(0.0)), _at(0.0))
	var mover: PartMover = _registry.take_part_mover()
	var before: int = mover.move_count()
	# Act
	mover.move_part(DOOR, _at(1.0))
	_advance_to(MOVE_FRAME)
	mover.move_part(DOOR, _at(2.0))
	mover.move_part(LIFT, _at(3.0))
	# Assert
	assert_eq(before, 0, "none before any move")
	assert_eq(mover.move_count(), 3, "every call counts, the refused one too")
	assert_eq(_sink.fault_count(), 1, "only the move of a part not entered is a fault")


func test_last_move_to_answers_the_last_move_or_otherwise_and_logs_nothing() -> void:
	# Arrange
	var body: RID = _make_body(_at(0.0))
	_registry.registrar().add_part(DOOR, body, _at(0.0))
	var mover: PartMover = _registry.take_part_mover()
	_assert_xform(mover.last_move_to(DOOR, _at(9.0)), _at(9.0), "never moved: otherwise")
	# Act
	mover.move_part(DOOR, _at(1.0))
	_advance_to(MOVE_FRAME)
	mover.move_part(DOOR, _at(2.0))
	# Assert
	_assert_xform(mover.last_move_to(DOOR, _at(9.0)), _at(2.0), "the last move")
	var server: Transform3D = PhysicsServer3D.body_get_state(body,
			PhysicsServer3D.BODY_STATE_TRANSFORM)
	_assert_xform(server, mover.last_move_to(DOOR, _at(9.0)), "where its body stands")
	_assert_xform(mover.last_move_to(GATE, _at(9.0)), _at(9.0), "a part not entered: otherwise")
	assert_eq(_sink.fault_count(), 0, "a read logs nothing")


func test_registrar_answers_the_same_object_on_every_call() -> void:
	assert_true(_registry.registrar() == _registry.registrar(), "made once")


# A static body on the parts' layer in the scratch space, standing at `xform`.
func _make_body(xform: Transform3D) -> RID:
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_collision_layer(body, WorldQuery.MASK_PARTS)
	PhysicsServer3D.body_add_shape(body, _shape)
	PhysicsServer3D.body_set_space(body, _space)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, xform)
	_bodies.append(body)
	return body


# A part standing `height` m up, turned by `height` radians about up, so each test place differs
# in both origin and basis.
static func _at(height: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, height), Vector3(2.0, height, -1.0))


# Writes the clock until its frame index is `frame`.
func _advance_to(frame: int) -> void:
	while _clocks.frame_index() < frame:
		_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)


func _assert_xform(actual: Transform3D, expected: Transform3D, message: String) -> void:
	assert_true(actual.is_equal_approx(expected) or _near(actual, expected),
			"%s: expected %s, got %s" % [message, expected, actual])


static func _near(a: Transform3D, b: Transform3D) -> bool:
	return (a.origin.distance_to(b.origin) <= TOLERANCE
			and a.basis.x.distance_to(b.basis.x) <= TOLERANCE
			and a.basis.y.distance_to(b.basis.y) <= TOLERANCE
			and a.basis.z.distance_to(b.basis.z) <= TOLERANCE)

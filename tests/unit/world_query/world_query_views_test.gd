## World queries story 006: a blocked part is reported through `BlockReporter` and taken once
## through `PartMover.take_blocked`; each body's last ground hit is kept by `set_last_ground` and
## read, copied, through `BodyGroundView` (ADR-0010 Decisions 6 and 8, Key Interfaces; Validation
## 9's views, `report_blocked` and `take_blocked`). The views are each made once (ADR-0005).
extends "res://tests/support/test_case.gd"

## The registry's grid side: `registry_grid`'s default (ADR-0010 Decision 8).
const GRID: float = 4.0
## A body's radius and height for these tests.
const RADIUS: float = 0.35
const HEIGHT: float = 1.8
## Part ids.
const DOOR: StringName = &"door_a"
const LIFT: StringName = &"lift_b"
## Every field of a ground hit, each away from its default so a missed copy shows.
const HIT_POINT: Vector3 = Vector3(1.5, 0.25, -2.0)
const HIT_HEIGHT: float = 0.25
const HIT_NORMAL: Vector3 = Vector3(0.0, 0.8, 0.6)
const HIT_GROUND_KIND: StringName = &"stone"
const HIT_FACE: int = 7

var _sink: RecordingLogSink
var _registry: MoverRegistry
var _mover: PartMover
## Bodies made for parts (no space: no engine call is made on them here), freed in `after_each`.
var _bodies: Array[RID] = []
var _hit: GroundHit
var _out: GroundHit


func before_each() -> void:
	_sink = RecordingLogSink.new()
	_registry = MoverRegistry.new(ClockView.new(), GRID, Log.new(_sink))
	_mover = _registry.take_part_mover()
	_bodies.clear()
	for id: StringName in [DOOR, LIFT]:
		var body: RID = PhysicsServer3D.body_create()
		_bodies.append(body)
		_registry.registrar().add_part(id, body, Transform3D.IDENTITY)
	_hit = _full_hit()
	_out = GroundHit.new()


func after_each() -> void:
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()


func test_a_part_reported_twice_in_a_frame_is_taken_true_then_false_then_false() -> void:
	_registry.block_reporter().report_blocked(DOOR)
	_registry.block_reporter().report_blocked(DOOR)

	var first: bool = _mover.take_blocked(DOOR)
	var second: bool = _mover.take_blocked(DOOR)
	var third: bool = _mover.take_blocked(DOOR)

	assert_eq([first, second, third], [true, false, false], "once per report since the last take")
	assert_eq(_sink.fault_count(), 0, "no fault")


func test_a_part_never_reported_takes_false() -> void:
	_registry.block_reporter().report_blocked(DOOR)

	assert_false(_mover.take_blocked(LIFT), "another part, never reported")


func test_a_report_after_a_take_is_taken_again() -> void:
	_registry.block_reporter().report_blocked(DOOR)
	_mover.take_blocked(DOOR)

	_registry.block_reporter().report_blocked(DOOR)

	assert_true(_mover.take_blocked(DOOR), "a new report since the last take")


func test_a_removed_part_loses_its_report_and_an_unknown_part_is_one_fault() -> void:
	_registry.block_reporter().report_blocked(DOOR)
	_registry.registrar().remove_part(DOOR)
	_registry.registrar().add_part(DOOR, _bodies[0], Transform3D.IDENTITY)

	_registry.block_reporter().report_blocked(&"no_such_part")

	assert_false(_mover.take_blocked(DOOR), "entered again: no report carried over")
	assert_false(_mover.take_blocked(&"no_such_part"), "an unknown part takes false")
	assert_eq(_sink.fault_count(), 1, "reporting a part not entered is one fault")


func test_each_view_answers_the_same_object_on_every_call() -> void:
	assert_not_null(_registry.block_reporter(), "a block reporter")
	assert_not_null(_registry.ground_view(), "a ground view")
	assert_true(_registry.block_reporter() == _registry.block_reporter(), "block_reporter once")
	assert_true(_registry.registrar() == _registry.registrar(), "registrar once")
	assert_true(_registry.ground_view() == _registry.ground_view(), "ground_view once")


func test_last_ground_of_copies_every_field_and_a_later_change_does_not_reach_out() -> void:
	var id: BearerId = BearerId.for_creature(3)
	_registry.set_body(id, Vector3.ZERO, RADIUS, HEIGHT)
	_registry.set_last_ground(id, _hit)

	var answered: bool = _registry.ground_view().last_ground_of(BearerId.for_creature(3), _out)
	_hit.copy_from(GroundHit.new())

	assert_true(answered, "a body with a last ground answers true")
	_assert_full(_out)


func test_set_last_ground_keeps_a_copy_not_the_callers_record() -> void:
	var id: BearerId = BearerId.party()
	_registry.set_body(id, Vector3.ZERO, RADIUS, HEIGHT)
	_registry.set_last_ground(id, _hit)

	_hit.copy_from(GroundHit.new())
	var answered: bool = _registry.ground_view().last_ground_of(id, _out)

	assert_true(answered, "answered")
	_assert_full(_out)


func test_last_ground_of_is_false_for_a_body_with_none_and_one_removed() -> void:
	var bare: BearerId = BearerId.hero(1)
	var removed: BearerId = BearerId.for_creature(9)
	_registry.set_body(bare, Vector3.ZERO, RADIUS, HEIGHT)
	_registry.set_body(removed, Vector3(5.0, 0.0, 0.0), RADIUS, HEIGHT)
	_registry.set_last_ground(removed, _hit)
	_registry.remove_body(removed)
	_registry.set_body(removed, Vector3(5.0, 0.0, 0.0), RADIUS, HEIGHT)

	var bare_answer: bool = _registry.ground_view().last_ground_of(bare, _out)
	var removed_answer: bool = _registry.ground_view().last_ground_of(removed, _out)
	var absent_answer: bool = _registry.ground_view().last_ground_of(BearerId.for_creature(40),
			_out)

	assert_false(bare_answer, "a body with no last ground")
	assert_false(removed_answer, "a body removed (and set again) has lost its last ground")
	assert_false(absent_answer, "no body at all")
	assert_eq(_out.found, false, "out is not written when the answer is false")


func test_set_last_ground_for_a_bearer_with_no_body_is_one_fault_and_kept_nowhere() -> void:
	var id: BearerId = BearerId.for_creature(12)

	_registry.set_last_ground(id, _hit)
	_registry.set_body(id, Vector3.ZERO, RADIUS, HEIGHT)

	assert_false(_registry.ground_view().last_ground_of(id, _out), "nothing was kept")
	assert_eq(_sink.fault_count(), 1, "one fault")


# A hit with every field set away from its default.
func _full_hit() -> GroundHit:
	var hit: GroundHit = GroundHit.new()
	hit.found = true
	hit.kind = WorldQuery.HitKind.PART
	hit.point = HIT_POINT
	hit.height = HIT_HEIGHT
	hit.normal = HIT_NORMAL
	hit.ground_kind = HIT_GROUND_KIND
	hit.part_id = LIFT
	hit.body = _bodies[1]
	hit.face_index = HIT_FACE
	hit.by_gap = true
	return hit


func _assert_full(out: GroundHit) -> void:
	assert_eq(out.found, true, "found")
	assert_eq(out.kind, WorldQuery.HitKind.PART, "kind")
	assert_eq(out.point, HIT_POINT, "point")
	assert_eq(out.height, HIT_HEIGHT, "height")
	assert_eq(out.normal, HIT_NORMAL, "normal")
	assert_eq(out.ground_kind, HIT_GROUND_KIND, "ground_kind")
	assert_eq(out.part_id, LIFT, "part_id")
	assert_eq(out.body, _bodies[1], "body")
	assert_eq(out.face_index, HIT_FACE, "face_index")
	assert_eq(out.by_gap, true, "by_gap")

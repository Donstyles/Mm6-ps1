## Party movement story 015: the hold and the sounds, on Movement's own steps as App registers them
## (Input's `read_input`, Movement's `w4_bodies` step, the keeper's `step_view` last in `f4_stage`,
## Movement's `present_sounds` in `f6_present` before Sound's). GDD
## `design/gdd/party-movement-and-camera.md` AC-37 (the body held across Staged), AC-22's "the
## body does not move while the view is away", AC-38's footfalls asked by ground kind and placed at
## the party, and the listener reading the shown pose (ADR-0012 Decision 14). Footfalls are asked
## only from the `f6_present` step (EPIC lead ruling 3; ADR-0012 Decision 5), each kind's
## `footfall` ref naming the sound (ADR-0010 Decision 7). Landings are not asked yet (story 015's
## lead ruling line on landing loudness).
extends "res://tests/support/test_case.gd"

## Frames at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## `move` straight forward (screen-shaped: y negative is forward).
const FORWARD: Vector2 = Vector2(0.0, -1.0)
## The walk the criteria name, m/s.
const WALK: float = MovementRig.WALK_SPEED_BASE
## The ground kinds the criteria name, and the footfall sound each names in these tests.
const STONE: StringName = MovementTestPlace.STONE
const EARTH: StringName = &"earth"
const GRASS: StringName = &"grass"
const FOOTFALLS: Dictionary = {&"stone": &"step.stone", &"earth": &"step.earth"}
## The party starts this far behind the earth's edge (z = -NEAR), on stone, m.
const START: Vector3 = Vector3(0.0, 0.0, 4.0)
## The earth's rise above the stone, m (a riser under `step_height`).
const RISER: float = 0.1
## Seconds walked over stone and then earth.
const WALK_FRAMES: int = 300
## Time to reach full walking speed, s, as frames.
const SETTLE_FRAMES: int = 60
## Frames held at Staged in AC-37; 2 s for the fall.
const HOLD_FRAMES: int = 30
const HOLD_2_S: int = 120
## AC-37's fall: a ledge this high, m.
const HIGH_LEDGE: float = 10.0
## Places and speeds compared to this, m and m/s.
const CLOSE: float = 0.0001
## A look turn rate on the stick (screen-shaped: x right).
const TURN: Vector2 = Vector2(1.0, 0.0)
## The borrower's pose in AC-22: 5 m away, turned 90 degrees.
const LENT_AT: Vector3 = Vector3(5.0, 1.6, 0.0)
const LENT_YAW: float = PI * 0.5
const STAGED_MODE: StringName = &"staged_test"
const BORROWER: StringName = &"staged_test_owner"

var _rig: MovementRig
var _requests: RecordingSoundRequests


func after_each() -> void:
	if _rig != null:
		_rig.teardown()
	_rig = null
	_requests = null
	super.after_each()


# Ground kinds whose `footfall` is named as `FOOTFALLS` says (none for the others).
func _kinds() -> Array:
	var out: Array = []
	for row: Dictionary in CollisionData.ground_kind_rows():
		var kind: GroundKind = GroundKind.new()
		kind.id = StringName(row["id"])
		kind.wade = row["wade"]
		kind.cannot_stand = row["cannot_stand"]
		var sound: StringName = FOOTFALLS.get(kind.id, &"")
		kind.footfall = sound
		kind.footfall_set = sound != &""
		out.append(kind)
	return out


func _start(place: FakeWorldQuery, feet: Vector3, bind: bool = true) -> MovementRig:
	_rig = MovementRig.new(place, feet, 0.0, WALK, {}, MovementRig.MAX_WORLD_STEP, _kinds())
	_requests = RecordingSoundRequests.new()
	if bind:
		_rig.movement.bind_sound(_requests)
	return _rig


# One frame as App orders it: clocks, Input, Movement (w4_bodies), the keeper (last in f4_stage),
# Movement's sounds (f6_present).
func _frame(level: ClockView.Level = ClockView.Level.RUNNING) -> void:
	_rig.frame(DT, level)
	_rig.movement.view_keeper().step_view(_rig.clocks)
	_rig.movement.present_sounds(_rig.clocks)


func _frames(count: int, level: ClockView.Level = ClockView.Level.RUNNING) -> void:
	for index: int in count:
		_frame(level)


func _flat_speed() -> float:
	var velocity: Vector3 = _rig.movement.velocity()
	return Vector2(velocity.x, velocity.z).length()


func _stone_then_earth() -> FakeWorldQuery:
	var world: FakeWorldQuery = MovementTestPlace.flat(STONE)
	MovementTestPlace.add_step(world, RISER, EARTH)
	return world


# --- AC-38: footfalls ----------------------------------------------------------------------------

func test_each_footfall_over_stone_then_earth_asks_its_kinds_step_placed_at_the_party() -> void:
	_start(_stone_then_earth(), START)
	_rig.input.set_move(FORWARD)
	var names: Array[StringName] = []

	for index: int in WALK_FRAMES:
		var before: int = _requests.calls.size()
		_frame()
		for call: Array in _requests.calls.slice(before):
			assert_eq(call[0], &"play")
			var request: SoundRequest = call[2] as SoundRequest
			assert_true(request.has_position, "a footfall is placed")
			assert_true(request.position.is_equal_approx(_rig.movement.feet()),
					"placed at the party's feet: %s, feet %s" % [request.position, _rig.movement.feet()])
			names.append(call[1])

	var stone_count: int = names.count(FOOTFALLS[STONE])
	var earth_count: int = names.count(FOOTFALLS[EARTH])
	assert_ge(stone_count, 2, "footfalls on stone: %s" % [names])
	assert_ge(earth_count, 2, "footfalls on earth: %s" % [names])
	assert_eq(stone_count + earth_count, names.size(), "only the two steps are asked")
	assert_true(names.rfind(FOOTFALLS[STONE]) < names.find(FOOTFALLS[EARTH]),
			"stone's steps, then earth's: %s" % [names])
	assert_eq(_rig.faults(), 0)


func test_a_ground_kind_naming_no_footfall_asks_nothing() -> void:
	_start(MovementTestPlace.flat(GRASS), Vector3.ZERO)
	_rig.input.set_move(FORWARD)

	_frames(WALK_FRAMES)

	assert_eq(_requests.calls.size(), 0, "grass names no footfall")
	assert_eq(_rig.faults(), 0)


func test_the_first_ask_after_unasked_frames_asks_only_its_own_frames_footfall() -> void:
	_start(MovementTestPlace.flat(STONE), Vector3.ZERO)
	_rig.input.set_move(FORWARD)
	_rig.frames(WALK_FRAMES, DT)  # Movement's step only: no f6 step asks

	var asked: int = 0
	for index: int in WALK_FRAMES:
		_frame()
		asked = _requests.calls.size()
		if asked > 0:
			break

	assert_eq(asked, 1, "one footfall in its frame; none piled up from the unasked frames")
	_rig.movement.present_sounds(_rig.clocks)
	assert_eq(_requests.calls.size(), 1, "a frame's footfalls are asked once")


func test_with_no_sound_bound_nothing_is_asked_and_a_later_bind_is_heard() -> void:
	_start(MovementTestPlace.flat(STONE), Vector3.ZERO, false)
	_rig.input.set_move(FORWARD)

	_frames(SETTLE_FRAMES)
	assert_eq(_rig.faults(), 0, "no requests bound is not a fault (a rig with no Sound)")

	_rig.movement.bind_sound(_requests)
	_frames(SETTLE_FRAMES)
	assert_ge(_requests.calls.size(), 1, "footfalls asked once Sound's requests are bound")


func test_a_held_world_asks_no_footfall_with_move_held() -> void:
	_start(MovementTestPlace.flat(STONE), Vector3.ZERO)
	_rig.input.set_move(FORWARD)
	_frames(SETTLE_FRAMES)
	var before: int = _requests.calls.size()

	_frames(HOLD_2_S, ClockView.Level.STAGED)

	assert_eq(_requests.calls.size(), before, "no footfall while Staged")


# --- AC-38: the listener -------------------------------------------------------------------------

func test_the_listener_faces_as_the_shown_pose_in_every_frame_while_turning_on_the_spot() -> void:
	_start(MovementTestPlace.flat(STONE), Vector3.ZERO)
	var listener: PartyListener = PartyListener.new(_rig.movement.view_keeper())
	var shown: ViewPose = ViewPose.new()
	_rig.input.set_look(TURN, Vector2.ZERO)
	var last_yaw: float = _rig.movement.facing()

	for index: int in SETTLE_FRAMES:
		_frame()
		_rig.movement.view_keeper().shown_pose(shown)
		assert_true(listener.listener_transform().is_equal_approx(shown.to_transform()),
				"frame %d: the listener is the shown pose" % index)
		assert_false(is_equal_approx(_rig.movement.facing(), last_yaw), "frame %d turned" % index)
		last_yaw = _rig.movement.facing()

	assert_true(_rig.movement.feet().is_equal_approx(Vector3.ZERO), "turned on the spot")
	assert_eq(listener.room_sound_id(), &"", "no room until a place's rooms are read")


func test_the_listener_hears_from_the_borrowers_pose_and_the_body_stays_with_move_held() -> void:
	_start(MovementTestPlace.flat(STONE), Vector3.ZERO)
	var keeper: PartyViewKeeper = _rig.movement.view_keeper()
	var listener: PartyListener = PartyListener.new(keeper)
	_rig.input.set_move(FORWARD)
	_frames(SETTLE_FRAMES)
	_frame(ClockView.Level.STAGED)
	var holder: Array[StringName] = []
	var lease: ViewLease = keeper.lending().borrow(STAGED_MODE, BORROWER, holder)
	assert_not_null(lease, "the staged owner borrows the view")
	lease.set_pose(LENT_AT, LENT_YAW, 0.0)
	var held_at: Vector3 = _rig.movement.feet()

	for index: int in HOLD_2_S:
		_frame(ClockView.Level.STAGED)
		assert_true(listener.listener_transform().origin.is_equal_approx(LENT_AT),
				"frame %d: heard from the lent pose" % index)
		assert_true(_rig.movement.feet().is_equal_approx(held_at),
				"frame %d: the body does not move while the view is away" % index)
	assert_ge(_requests.calls.size(), 1, "it walked on stone before the hold")
	assert_eq(_rig.faults(), 0)


# --- AC-37: the hold -----------------------------------------------------------------------------

func test_place_and_speed_are_unchanged_across_a_staged_hold_and_the_walk_goes_on() -> void:
	_start(MovementTestPlace.flat(STONE), Vector3.ZERO)
	_rig.input.set_move(FORWARD)
	_frames(SETTLE_FRAMES)
	var feet: Vector3 = _rig.movement.feet()
	var velocity: Vector3 = _rig.movement.velocity()
	assert_almost_eq(_flat_speed(), WALK, CLOSE, "full speed before the hold")

	for index: int in HOLD_FRAMES:
		_frame(ClockView.Level.STAGED)
		assert_true(_rig.movement.feet().is_equal_approx(feet), "frame %d: place held" % index)
		assert_true(_rig.movement.velocity().is_equal_approx(velocity), "frame %d: speed held" % index)

	_frame()
	assert_almost_eq(_flat_speed(), WALK, CLOSE, "move still held walks again at once, at full speed")
	assert_almost_eq((_rig.movement.feet() - feet).length(), WALK * DT, CLOSE)


func test_move_let_go_during_the_hold_stands_within_stop_time_of_the_world_running() -> void:
	_start(MovementTestPlace.flat(STONE), Vector3.ZERO)
	_rig.input.set_move(FORWARD)
	_frames(SETTLE_FRAMES)
	_frames(HOLD_FRAMES, ClockView.Level.STAGED)
	_rig.input.set_move(Vector2.ZERO)
	_frames(HOLD_FRAMES, ClockView.Level.STAGED)
	assert_almost_eq(_flat_speed(), WALK, CLOSE, "still the walk's speed while held")

	var stop_frames: int = ceili(_rig.knobs.stop_time / DT)
	_frames(stop_frames)

	assert_almost_eq(_flat_speed(), 0.0, CLOSE, "standing within stop_time of the world running")


func test_in_the_air_a_2_s_staged_hold_neither_falls_nor_moves_and_the_fall_goes_on() -> void:
	_start(MovementTestPlace.ledge(HIGH_LEDGE), Vector3(0.0, HIGH_LEDGE, 0.0))
	_rig.input.set_move(FORWARD)
	for index: int in WALK_FRAMES:
		_frame()
		if _rig.movement.where() == CylinderWalker.Where.IN_AIR and _rig.movement.velocity().y < 0.0:
			break
	assert_eq(_rig.movement.where(), CylinderWalker.Where.IN_AIR, "falling off the ledge")
	var feet: Vector3 = _rig.movement.feet()

	for index: int in HOLD_2_S:
		_frame(ClockView.Level.STAGED)
		assert_true(_rig.movement.feet().is_equal_approx(feet), "frame %d: neither falls nor moves" % index)
		assert_eq(_rig.movement.where(), CylinderWalker.Where.IN_AIR)

	_frame()
	assert_true(_rig.movement.feet().y < feet.y, "the fall goes on when the world runs")

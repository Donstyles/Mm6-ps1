## Party movement story 013 (GDD rules 20, 21; AC-22, AC-23 lent part, AC-34; ADR-0017 Decisions
## 3, 4, 7, 8): one staged-mode owner borrows the view through a `ViewLease`; the view returns to
## the eyes over `view_return_time` on the stage clock, eased by 3s^2 - 2s^3, when given back or
## forced back by the mode leaving; a look during the return wins at once. Clocks from
## `ManualClockSource`; every step is passed in.
extends "res://tests/support/test_case.gd"

const Fixtures: GDScript = preload("res://tests/unit/movement/movement_fixtures.gd")
const HEIGHT_TOLERANCE: float = 0.005
const ANGLE_TOLERANCE: float = 0.001
## 0.05 s frames: the 0.3 s return is six of them, its middle three.
const STEP: float = 0.05
const MODE: StringName = &"staged_entrance"
const OTHER_MODE: StringName = &"staged_other"
const BORROWER: StringName = &"entrance_stager"
const FEET: Vector3 = Vector3(1.0, 0.0, 2.0)
const EYE_YAW: float = 0.5

var _sink: RecordingLogSink
var _clocks: ClockView
var _source: ManualClockSource
var _keeper: PartyViewKeeper
var _out: Array[StringName] = []


func before_each() -> void:
	super()
	_sink = RecordingLogSink.new()
	_clocks = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_clocks))
	_keeper = PartyViewKeeper.new(Fixtures.view_knobs(), _clocks, Log.new(_sink))
	_out = []


# One frame: the clocks, then Movement's `set_eyes` (w4), then `before` (f4 performers), then
# `step_view` (last in f4).
func _frame(level: ClockView.Level, stage_step: float = STEP, yaw: float = EYE_YAW,
		looked: bool = false) -> void:
	_source.set_next(0.0 if level != ClockView.Level.RUNNING else STEP, stage_step, 1.0, level)
	_source.advance(STEP)
	_keeper.set_eyes(FEET, yaw, 0.0, 0.0, looked)
	_keeper.step_view(_clocks)


func _borrow(mode: StringName = MODE, borrower: StringName = BORROWER) -> ViewLease:
	return _keeper.lending().borrow(mode, borrower, _out)


func _shown() -> ViewPose:
	var pose: ViewPose = ViewPose.new()
	_keeper.shown_pose(pose)
	return pose


func _eye() -> ViewPose:
	var pose: ViewPose = ViewPose.new()
	_keeper.eye_pose(pose)
	return pose


func _change(kind: ModeChange.Kind, left: StringName, entered: StringName = &"") -> ModeChange:
	var change: ModeChange = ModeChange.new()
	change.kind = kind
	change.mode_left = left
	change.mode_entered = entered
	return change


func _warns() -> int:
	var count: int = 0
	for entry: Array in _sink.entries:
		if entry[0] == Log.Level.WARN:
			count += 1
	return count


# A lease held over MODE, the view 5 m to the side and turned 90 deg from the eyes.
func _lend_away() -> ViewLease:
	_frame(ClockView.Level.STAGED)
	var lease: ViewLease = _borrow()
	lease.set_pose(FEET + Vector3(5.0, 1.6, 0.0), EYE_YAW + PI / 2.0, 0.0)
	_frame(ClockView.Level.STAGED)
	return lease


# The mode leaves in F0; this frame's step_view starts the return (share 0).
func _leave_and_start_return() -> void:
	_keeper._on_mode_changed(_change(ModeChange.Kind.LEFT, MODE))
	_frame(ClockView.Level.RUNNING)


# ---- AC-22: the eased return -------------------------------------------------------------------

func test_a_mode_ending_without_give_back_returns_to_the_eyes_in_03_eased() -> void:
	# Arrange
	var lease: ViewLease = _lend_away()
	var away: ViewPose = _shown()
	var eye_origin: Vector3 = _eye().origin
	# Act
	_leave_and_start_return()
	var start: ViewPose = _shown()
	for i: int in 3:
		_frame(ClockView.Level.RUNNING)
	var half: ViewPose = _shown()
	for i: int in 3:
		_frame(ClockView.Level.RUNNING)
	var end: ViewPose = _shown()
	# Assert
	assert_false(lease.is_held())
	assert_almost_eq(start.origin.distance_to(away.origin), 0.0, HEIGHT_TOLERANCE)
	assert_almost_eq(half.origin.distance_to(away.origin.lerp(eye_origin, 0.5)), 0.0, HEIGHT_TOLERANCE)
	assert_almost_eq(half.yaw, EYE_YAW + PI / 4.0, ANGLE_TOLERANCE)
	assert_almost_eq(end.origin.distance_to(eye_origin), 0.0, HEIGHT_TOLERANCE)
	assert_almost_eq(end.yaw, EYE_YAW, ANGLE_TOLERANCE)
	assert_true(_keeper.at_eyes())


func test_the_share_is_0_half_and_1_at_the_start_middle_and_end() -> void:
	assert_almost_eq(ViewFormulas.return_share(0.0, 0.3), 0.0, 0.0001)
	assert_almost_eq(ViewFormulas.return_share(0.15, 0.3), 0.5, 0.0001)
	assert_almost_eq(ViewFormulas.return_share(0.3, 0.3), 1.0, 0.0001)
	# Eased, not straight: a third of the time is 3/9 - 2/27 of the way.
	assert_almost_eq(ViewFormulas.return_share(0.1, 0.3), 7.0 / 27.0, 0.0001)


func test_a_given_back_lease_starts_the_return_at_once() -> void:
	var lease: ViewLease = _lend_away()
	lease.give_back()
	assert_false(lease.is_held())
	assert_false(_keeper.at_eyes())
	for i: int in 6:
		_frame(ClockView.Level.STAGED)
	assert_true(_keeper.at_eyes())


func test_the_return_holds_while_the_stage_clock_is_stopped() -> void:
	_lend_away()
	_leave_and_start_return()
	_frame(ClockView.Level.RUNNING)
	var before: ViewPose = _shown()
	for i: int in 4:
		_frame(ClockView.Level.STOPPED, 0.0)
	assert_almost_eq(_shown().origin.distance_to(before.origin), 0.0, HEIGHT_TOLERANCE)
	assert_false(_keeper.at_eyes())


# ---- AC-22: one borrower; refusals; ended leases; pauses ---------------------------------------

func test_a_second_borrow_while_held_is_refused_with_the_holders_name() -> void:
	_lend_away()
	var second: ViewLease = _borrow(OTHER_MODE, &"someone_else")
	assert_null(second)
	assert_eq(_out, [BORROWER] as Array[StringName])
	assert_eq(_warns(), 1)


func test_a_borrow_with_the_level_running_is_refused_with_an_empty_name() -> void:
	_frame(ClockView.Level.RUNNING)
	var lease: ViewLease = _borrow()
	assert_null(lease)
	assert_eq(_out, [&""] as Array[StringName])
	assert_eq(_warns(), 1)


func test_an_ended_lease_ignores_set_pose_with_one_fault() -> void:
	var lease: ViewLease = _lend_away()
	lease.give_back()
	_frame(ClockView.Level.STAGED)
	var before: ViewPose = _shown()
	lease.set_pose(Vector3(50.0, 50.0, 50.0), 0.0, 0.0)
	assert_eq(_sink.fault_count(), 1)
	assert_true(_shown().origin.distance_to(Vector3(50.0, 50.0, 50.0)) > 1.0)
	assert_almost_eq(_shown().origin.distance_to(before.origin), 0.0, HEIGHT_TOLERANCE)


func test_a_pause_over_the_staged_mode_does_not_end_the_lease() -> void:
	var lease: ViewLease = _lend_away()
	_keeper._on_mode_changed(_change(ModeChange.Kind.ENTERED, &"", &"pause"))
	_frame(ClockView.Level.STOPPED, 0.0)
	assert_true(lease.is_held())
	assert_false(_keeper.at_eyes())


func test_step_view_ends_a_lease_it_finds_with_the_level_running() -> void:
	var lease: ViewLease = _lend_away()
	_frame(ClockView.Level.RUNNING)
	assert_false(lease.is_held())
	assert_false(_keeper.at_eyes())


func test_a_mode_closed_from_outside_ends_its_lease() -> void:
	var lease: ViewLease = _lend_away()
	var change: ModeChange = _change(ModeChange.Kind.ENTERED, &"", &"loading")
	change.closed = [MODE] as Array[StringName]
	_keeper._on_mode_changed(change)
	_frame(ClockView.Level.STAGED)
	assert_false(lease.is_held())


func test_a_replaced_staged_mode_can_borrow_in_the_same_frame() -> void:
	var first: ViewLease = _lend_away()
	_keeper._on_mode_changed(_change(ModeChange.Kind.REPLACED, MODE, OTHER_MODE))
	_source.set_next(0.0, STEP, 1.0, ClockView.Level.STAGED)
	_source.advance(STEP)
	var second: ViewLease = _borrow(OTHER_MODE, &"other_stager")
	assert_false(first.is_held())
	assert_not_null(second)
	assert_true(second.is_held())
	assert_eq(second.mode_id(), OTHER_MODE)


# ---- AC-23, AC-34: the view line while lent or returning; the hand wins -----------------------

func test_lent_and_returning_the_eye_pose_stays_the_eyes() -> void:
	_lend_away()
	var lent_eye: ViewPose = _eye()
	var lent_at_eyes: bool = _keeper.at_eyes()
	_leave_and_start_return()
	var returning_eye: ViewPose = _eye()
	assert_false(lent_at_eyes)
	assert_false(_keeper.at_eyes())
	for pose: ViewPose in [lent_eye, returning_eye]:
		assert_almost_eq(pose.origin.distance_to(FEET + Vector3(0.0, 1.6, 0.0)), 0.0, HEIGHT_TOLERANCE)
		assert_almost_eq(pose.yaw, EYE_YAW, ANGLE_TOLERANCE)
		assert_almost_eq(pose.forward().distance_to(Vector3(-sin(EYE_YAW), 0.0, -cos(EYE_YAW))), 0.0, ANGLE_TOLERANCE)


func test_a_look_during_the_return_turns_by_exactly_that_and_shows_the_eye_facing() -> void:
	_lend_away()
	_leave_and_start_return()
	_frame(ClockView.Level.RUNNING)
	var turned: float = EYE_YAW + 0.1
	# A frame with a look: in w4 the shown yaw is the eye's already, before step_view.
	_source.set_next(STEP, STEP, 1.0, ClockView.Level.RUNNING)
	_source.advance(STEP)
	_keeper.set_eyes(FEET, turned, 0.05, 0.0, true)
	var same_frame: ViewPose = _shown()
	_keeper.step_view(_clocks)
	_frame(ClockView.Level.RUNNING, STEP, turned)
	var next: ViewPose = _shown()
	assert_almost_eq(_eye().yaw, turned, ANGLE_TOLERANCE)
	assert_almost_eq(same_frame.yaw, turned, ANGLE_TOLERANCE)
	assert_almost_eq(same_frame.pitch, 0.05, ANGLE_TOLERANCE)
	assert_almost_eq(next.yaw, turned, ANGLE_TOLERANCE)
	assert_almost_eq(next.pitch, 0.0, ANGLE_TOLERANCE)
	assert_false(_keeper.at_eyes())


# ---- ADR-0017 D3, D4: placed, reset; QA edge cases ---------------------------------------------

func test_placed_during_a_return_shows_the_eye_pose_at_once() -> void:
	_lend_away()
	_leave_and_start_return()
	_frame(ClockView.Level.RUNNING)
	_keeper.placed()
	assert_true(_keeper.at_eyes())
	assert_almost_eq(_shown().origin.distance_to(_eye().origin), 0.0, HEIGHT_TOLERANCE)


func test_reset_leaves_no_lease_and_at_the_eyes() -> void:
	var lease: ViewLease = _lend_away()
	_keeper.reset()
	assert_false(lease.is_held())
	assert_true(_keeper.at_eyes())
	_frame(ClockView.Level.STAGED)
	assert_not_null(_borrow(OTHER_MODE))


func test_a_return_across_zero_takes_the_short_way() -> void:
	_frame(ClockView.Level.STAGED, STEP, TAU - 0.1)
	var lease: ViewLease = _borrow()
	lease.set_pose(FEET, 0.1, 0.0)
	_frame(ClockView.Level.STAGED, STEP, TAU - 0.1)
	_keeper._on_mode_changed(_change(ModeChange.Kind.LEFT, MODE))
	_frame(ClockView.Level.RUNNING, STEP, TAU - 0.1)
	for i: int in 3:
		_frame(ClockView.Level.RUNNING, STEP, TAU - 0.1)
	var half: ViewPose = _shown()
	assert_almost_eq(ViewFormulas.wrap_turn(half.yaw), 0.0, ANGLE_TOLERANCE)
	assert_true(half.yaw >= 0.0 and half.yaw < TAU)


func test_a_borrow_during_a_return_starts_from_the_shown_pose() -> void:
	_lend_away()
	_leave_and_start_return()
	for i: int in 3:
		_frame(ClockView.Level.RUNNING)
	var half: ViewPose = _shown()
	_frame(ClockView.Level.STAGED, 0.0)
	var during: ViewPose = _shown()
	var lease: ViewLease = _borrow(OTHER_MODE)
	_frame(ClockView.Level.STAGED)
	assert_not_null(lease)
	assert_almost_eq(_shown().origin.distance_to(during.origin), 0.0, HEIGHT_TOLERANCE)
	assert_almost_eq(_shown().yaw, during.yaw, ANGLE_TOLERANCE)
	assert_almost_eq(during.origin.distance_to(half.origin), 0.0, HEIGHT_TOLERANCE)

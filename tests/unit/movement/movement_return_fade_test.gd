## Party movement story 013b (GDD rule 17, AC-19; ADR-0017 Revision 2026-12-14): the keeper answers
## the return fade through `PartyViewSource.return_fade_amount()`: 1.0 in the frame of a return to
## safe ground (`returned`), falling linearly on the stage clock to 0.0 at `return_fade`, held while
## the stage clock is held, 1.0 again on a second return, and 0.0 after a placing or no return at
## all. `returned` also ends a view return easing back, as `placed` does. Clocks from
## `ManualClockSource`; every step is passed in.
extends "res://tests/support/test_case.gd"

const Fixtures: GDScript = preload("res://tests/unit/movement/movement_fixtures.gd")
const AMOUNT_TOLERANCE: float = 0.0001
const HEIGHT_TOLERANCE: float = 0.005
## A frame's step on both clocks while nothing fades, s.
const STEP: float = 0.05
const MODE: StringName = &"staged_entrance"
const BORROWER: StringName = &"entrance_stager"
const FEET: Vector3 = Vector3(1.0, 0.0, 2.0)
const EYE_YAW: float = 0.5

var _sink: RecordingLogSink
var _clocks: ClockView
var _source: ManualClockSource
var _keeper: PartyViewKeeper
## The starting `return_fade` knob (movement_tuning.json), s.
var _fade: float
## A quarter of the fade: two of these are half of it.
var _quarter: float


func before_each() -> void:
	super()
	_sink = RecordingLogSink.new()
	_clocks = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_clocks))
	_keeper = PartyViewKeeper.new(Fixtures.view_knobs(), _clocks, Log.new(_sink))
	_fade = Fixtures.tuning_values()["return_fade"]
	_quarter = _fade / 4.0


# One frame: the clocks, then Movement's w4 (`set_eyes`, then a return when `fade_time` is not
# negative), then `step_view` (last in f4).
func _frame(stage_step: float, level: ClockView.Level = ClockView.Level.RUNNING,
		fade_time: float = -1.0) -> void:
	_source.set_next(stage_step if level == ClockView.Level.RUNNING else 0.0, stage_step, 1.0, level)
	_source.advance(STEP)
	_keeper.set_eyes(FEET, EYE_YAW, 0.0, 0.0, false)
	if fade_time >= 0.0:
		_keeper.returned(fade_time)
	_keeper.step_view(_clocks)


# A frame whose w4 returns the party to safe ground.
func _return_frame(stage_step: float = _quarter) -> void:
	_frame(stage_step, ClockView.Level.RUNNING, _fade)


func _amount() -> float:
	return _keeper.return_fade_amount()


# ---- AC-19: 1 on the frame of a return, linear on the stage clock, 0 from return_fade on -------

func test_a_return_is_1_in_its_frame_and_half_at_half_of_return_fade() -> void:
	# Arrange
	_frame(STEP)
	# Act: the return in w4; read in that frame before and after step_view
	_source.set_next(_quarter, _quarter, 1.0, ClockView.Level.RUNNING)
	_source.advance(STEP)
	_keeper.set_eyes(FEET, EYE_YAW, 0.0, 0.0, false)
	_keeper.returned(_fade)
	var in_w4: float = _amount()
	_keeper.step_view(_clocks)
	var in_frame: float = _amount()
	_frame(_quarter)
	var quarter: float = _amount()
	_frame(_quarter)
	var half: float = _amount()
	_frame(_quarter)
	var three_quarters: float = _amount()
	# Assert
	assert_almost_eq(in_w4, 1.0, AMOUNT_TOLERANCE, "1.0 in the frame of the return, before step_view")
	assert_almost_eq(in_frame, 1.0, AMOUNT_TOLERANCE, "1.0 in the frame of the return, after step_view")
	assert_almost_eq(quarter, 0.75, AMOUNT_TOLERANCE, "a quarter of return_fade: 0.75")
	assert_almost_eq(half, 0.5, AMOUNT_TOLERANCE, "half of return_fade: 0.5")
	assert_almost_eq(three_quarters, 0.25, AMOUNT_TOLERANCE, "linear: 0.25")


func test_the_amount_is_0_from_return_fade_on() -> void:
	# Arrange
	_return_frame()
	for i: int in 3:
		_frame(_quarter)
	var before_end: float = _amount()
	# Act
	_frame(_quarter)
	var at_end: float = _amount()
	_frame(STEP)
	_frame(STEP)
	var after: float = _amount()
	# Assert
	assert_true(before_end > 0.0, "still fading a quarter before the end, got %f" % before_end)
	assert_almost_eq(at_end, 0.0, AMOUNT_TOLERANCE, "0.0 at return_fade")
	assert_almost_eq(after, 0.0, AMOUNT_TOLERANCE, "0.0 after it")


func test_with_no_return_the_amount_is_0() -> void:
	var before_any: float = _amount()
	for i: int in 3:
		_frame(STEP)
	assert_almost_eq(before_any, 0.0, AMOUNT_TOLERANCE, "0.0 before any frame")
	assert_almost_eq(_amount(), 0.0, AMOUNT_TOLERANCE, "0.0 with no return")


func test_a_placing_starts_no_fade() -> void:
	# Arrange
	_frame(STEP)
	# Act
	_source.set_next(STEP, STEP, 1.0, ClockView.Level.RUNNING)
	_source.advance(STEP)
	_keeper.set_eyes(FEET, EYE_YAW, 0.0, 0.0, false)
	_keeper.placed()
	var in_frame: float = _amount()
	_keeper.step_view(_clocks)
	# Assert
	assert_almost_eq(in_frame, 0.0, AMOUNT_TOLERANCE, "0.0 in the frame of the placing")
	assert_almost_eq(_amount(), 0.0, AMOUNT_TOLERANCE, "0.0 after it")


func test_a_second_return_during_the_fade_is_1_again_in_its_frame() -> void:
	# Arrange
	_return_frame()
	_frame(_quarter)
	_frame(_quarter)
	var half: float = _amount()
	# Act
	_return_frame()
	var again: float = _amount()
	_frame(_quarter)
	var after: float = _amount()
	# Assert
	assert_almost_eq(half, 0.5, AMOUNT_TOLERANCE, "half way through the first fade")
	assert_almost_eq(again, 1.0, AMOUNT_TOLERANCE, "1.0 again in the second return's frame")
	assert_almost_eq(after, 0.75, AMOUNT_TOLERANCE, "falling from the second return")


func test_the_amount_does_not_fall_while_the_stage_clock_is_held() -> void:
	# Arrange
	_return_frame()
	_frame(_quarter)
	_frame(_quarter)
	# Act
	for i: int in 4:
		_frame(0.0, ClockView.Level.STOPPED)
	var held: float = _amount()
	_frame(_quarter)
	var after: float = _amount()
	# Assert
	assert_almost_eq(held, 0.5, AMOUNT_TOLERANCE, "held at 0.5 while the stage clock is stopped")
	assert_almost_eq(after, 0.25, AMOUNT_TOLERANCE, "falls again when it runs")


func test_a_return_with_the_stage_clock_held_stays_at_1() -> void:
	# Act
	_frame(0.0, ClockView.Level.STOPPED, _fade)
	for i: int in 3:
		_frame(0.0, ClockView.Level.STOPPED)
	# Assert
	assert_almost_eq(_amount(), 1.0, AMOUNT_TOLERANCE, "nothing of the fade has passed")


func test_at_return_fade_0_the_amount_is_1_for_the_return_frame_only() -> void:
	# Act
	_frame(STEP, ClockView.Level.RUNNING, 0.0)
	var in_frame: float = _amount()
	_frame(0.0, ClockView.Level.STOPPED)
	var next: float = _amount()
	# Assert
	assert_almost_eq(in_frame, 1.0, AMOUNT_TOLERANCE, "1.0 in the frame of the return")
	assert_almost_eq(next, 0.0, AMOUNT_TOLERANCE, "0.0 from the next frame, even held")


# ---- ADR-0017 Revision: returned() ends a view return as placed() does; reset -----------------

func test_returned_during_a_view_return_shows_the_eye_pose_at_once() -> void:
	# Arrange: lent, given back, one frame into the return
	_frame(STEP, ClockView.Level.STAGED)
	var holder: Array[StringName] = []
	var lease: ViewLease = _keeper.lending().borrow(MODE, BORROWER, holder)
	lease.set_pose(FEET + Vector3(5.0, 1.6, 0.0), EYE_YAW + PI / 2.0, 0.0)
	_frame(STEP, ClockView.Level.STAGED)
	lease.give_back()
	_frame(STEP)
	var returning: bool = not _keeper.at_eyes()
	# Act
	_keeper.returned(_fade)
	# Assert
	var shown: ViewPose = ViewPose.new()
	var eye: ViewPose = ViewPose.new()
	_keeper.shown_pose(shown)
	_keeper.eye_pose(eye)
	assert_true(returning, "the view was returning")
	assert_true(_keeper.at_eyes(), "the view return ended")
	assert_almost_eq(shown.origin.distance_to(eye.origin), 0.0, HEIGHT_TOLERANCE, "shown at the eyes")


func test_reset_clears_the_fade() -> void:
	# Arrange
	_return_frame()
	_frame(_quarter)
	# Act
	_keeper.reset()
	var after_reset: float = _amount()
	_frame(STEP)
	# Assert
	assert_almost_eq(after_reset, 0.0, AMOUNT_TOLERANCE, "a new game, a load or Try again has no fade")
	assert_almost_eq(_amount(), 0.0, AMOUNT_TOLERANCE, "and none comes back")


func test_the_keeper_answers_the_amount_as_a_party_view_source() -> void:
	# Arrange
	var view: PartyViewSource = _keeper
	# Act
	_return_frame()
	# Assert
	assert_almost_eq(view.return_fade_amount(), 1.0, AMOUNT_TOLERANCE, "read through the interface")

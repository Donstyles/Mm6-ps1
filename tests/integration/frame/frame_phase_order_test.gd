## Frame-loop story 001: FrameLoop runs every phase, in order, every frame
## (ADR-0004 Decision 1 and Validation 10; ADR-0006 Decision 7).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0

# The phases in ADR-0004's order, written out here on purpose: the test is the second copy.
const EXPECTED_PHASES: Array[StringName] = [&"f0_modes", &"f2_input", &"w1_heroes",
		&"w2_creatures", &"w3_conditions", &"w4_bodies", &"w4_shots", &"w4_landings",
		&"f4_stage", &"f5_end_frame", &"f6_present", &"f7_between"]


## A real Deferrer that also writes what FrameLoop asks of it into a shared record.
class SpyDeferrer extends Deferrer:
	var record: Array[String]

	func _init(shared_record: Array[String]) -> void:
		super(1000, NullLog.new())
		record = shared_record

	func enter_phase(phase: StringName) -> void:
		record.append("enter_phase(%s)" % phase)
		super(phase)

	func drain() -> void:
		record.append("drain")
		super()


## A clock source that writes `advance` into the same record, then writes the clocks.
class SpyClockSource extends ManualClockSource:
	var record: Array[String]

	func _init(writer: ClockWriter, shared_record: Array[String]) -> void:
		super(writer)
		record = shared_record

	func advance(frame_time: float) -> void:
		record.append("advance(%s)" % frame_time)
		super(frame_time)


## Holds the steps and answers a test registers; every one writes its name into the record.
class Steps extends RefCounted:
	var record: Array[String]
	var deferrer: Deferrer

	func _init(shared_record: Array[String], to_defer_with: Deferrer) -> void:
		record = shared_record
		deferrer = to_defer_with

	func plain(clocks: ClockView) -> void:
		record.append("step(plain,%d)" % clocks.frame_index())

	func f0_first(_clocks: ClockView) -> void:
		record.append("step(f0_first)")
		deferrer.defer(answer_f0)

	func f0_second(_clocks: ClockView) -> void:
		record.append("step(f0_second)")

	func f2(_clocks: ClockView) -> void:
		record.append("step(f2_input)")
		deferrer.defer(answer_f2)

	func f5(_clocks: ClockView) -> void:
		record.append("step(f5_end_frame)")
		deferrer.defer(answer_f5)

	func answer_f0() -> void:
		record.append("answer(f0_modes)")

	func answer_f2() -> void:
		record.append("answer(f2_input)")

	func answer_f5() -> void:
		record.append("answer(f5_end_frame)")


func test_two_frames_run_every_phase_in_order_with_drains_after_all_but_the_last_two() -> void:
	var record: Array[String] = []
	var view: ClockView = ClockView.new()
	var deferrer: SpyDeferrer = SpyDeferrer.new(record)
	var clock_source: SpyClockSource = SpyClockSource.new(ClockWriter.new(view), record)
	var steps: Steps = Steps.new(record, deferrer)
	var loop: FrameLoop = FrameLoop.new()
	loop.setup(deferrer, clock_source, view, NullLog.new(), false)
	loop.add_step(&"f0_modes", steps.f0_first)
	loop.add_step(&"f0_modes", steps.f0_second)
	loop.add_step(&"f2_input", steps.f2)
	loop.add_step(&"f5_end_frame", steps.f5)
	for phase: StringName in [&"w1_heroes", &"w2_creatures", &"w3_conditions", &"w4_bodies",
			&"w4_shots", &"w4_landings", &"f4_stage", &"f6_present", &"f7_between"]:
		loop.add_step(phase, steps.plain)

	loop.run_frames(2, FRAME_TIME)

	var first: Array[String] = _expected_frame(0)
	var second: Array[String] = _expected_frame(1)
	assert_eq(record, first + second)
	assert_eq(view.frame_index(), 2)
	assert_eq(loop.deferrer(), deferrer)
	loop.free()


# What one frame writes into the record; `before` is the frame_index the F0 and F1 steps see
# (steps from F2 on see it raised by the advance).
func _expected_frame(before: int) -> Array[String]:
	var after: int = before + 1
	var out: Array[String] = [
		"enter_phase(f0_modes)", "step(f0_first)", "drain", "answer(f0_modes)",
		"step(f0_second)", "drain",
		"advance(%s)" % FRAME_TIME,
	]
	var plain: Array[StringName] = [&"w1_heroes", &"w2_creatures", &"w3_conditions", &"w4_bodies",
			&"w4_shots", &"w4_landings", &"f4_stage"]
	out.append("enter_phase(f2_input)")
	out.append_array(["step(f2_input)", "drain", "answer(f2_input)"])
	for phase: StringName in plain:
		out.append("enter_phase(%s)" % phase)
		out.append("step(plain,%d)" % after)
		out.append("drain")
	out.append("enter_phase(f5_end_frame)")
	out.append_array(["step(f5_end_frame)", "drain", "answer(f5_end_frame)"])
	out.append_array(["enter_phase(f6_present)", "step(plain,%d)" % after,
			"enter_phase(f7_between)", "step(plain,%d)" % after])
	return out


func test_the_phase_list_is_the_one_in_the_record() -> void:
	assert_eq(FrameLoop.PHASES, EXPECTED_PHASES)


func test_a_phase_with_no_steps_still_enters_and_drains() -> void:
	var record: Array[String] = []
	var view: ClockView = ClockView.new()
	var deferrer: SpyDeferrer = SpyDeferrer.new(record)
	var loop: FrameLoop = FrameLoop.new()
	loop.setup(deferrer, SpyClockSource.new(ClockWriter.new(view), record), view, NullLog.new(), false)

	loop.run_frames(1, FRAME_TIME)

	assert_eq(record.count("drain"), 9, "f2_input to f5_end_frame drain even with no step; f0 drains per step")
	var entered: int = 0
	for entry: String in record:
		if entry.begins_with("enter_phase("):
			entered += 1
	assert_eq(entered, 12)
	loop.free()

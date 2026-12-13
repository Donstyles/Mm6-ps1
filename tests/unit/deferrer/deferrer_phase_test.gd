## Events story 004: the Deferrer checks each phase it enters and refuses a defer in
## `f6_present` and `f7_between` (ADR-0006 Decision 8 rule 7).
extends "res://tests/support/test_case.gd"


## A target with one named method to defer.
class Target extends RefCounted:
	func answer() -> void:
		pass


func test_phase_names_and_defers_in_the_last_two_phases_are_faults() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var target: Target = Target.new()

	deferrer.enter_phase(&"f6_presnt")
	deferrer.defer(target.answer)
	deferrer.enter_phase(&"f6_present")
	deferrer.defer(target.answer)
	deferrer.enter_phase(&"f7_between")
	deferrer.defer(target.answer)

	assert_eq(sink.fault_count(), 4, "unknown name, non-empty queue, two refused defers")
	assert_eq(deferrer.pending(), 1, "only the first defer, made in the boot phase, is queued")


func test_a_defer_queues_normally_after_a_phase_that_allows_it() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var target: Target = Target.new()
	deferrer.enter_phase(&"f7_between")

	deferrer.enter_phase(&"f0_modes")
	deferrer.defer(target.answer)

	assert_eq(deferrer.pending(), 1)
	assert_eq(sink.fault_count(), 0)


func test_every_phase_of_the_loop_and_boot_is_accepted() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))

	deferrer.enter_phase(&"boot")
	for phase: StringName in FrameLoop.PHASES:
		deferrer.enter_phase(phase)

	assert_eq(sink.fault_count(), 0)


func test_an_unknown_phase_keeps_the_last_phase() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var target: Target = Target.new()
	deferrer.enter_phase(&"f6_present")

	deferrer.enter_phase(&"nonsense")
	deferrer.defer(target.answer)

	assert_eq(sink.fault_count(), 2, "the unknown name, then the defer still refused in f6_present")
	assert_eq(deferrer.pending(), 0)


func test_an_empty_queue_at_f6_present_is_not_a_fault() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))

	deferrer.enter_phase(&"f6_present")

	assert_eq(sink.fault_count(), 0)

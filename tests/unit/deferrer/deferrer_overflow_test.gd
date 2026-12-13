## Events story 003: a drain past the cap drops the rest, logs one fault and emits `overflowed`
## (ADR-0006 Decision 8 rule 5).
##
## There is one path in every build: `deferrer.gd` holds no `OS.is_debug_build` or
## `OS.has_feature` call, and a test below reads the file to prove it.
extends "res://tests/support/test_case.gd"


## A target that records what ran, and a listener for `overflowed`.
class Target extends RefCounted:
	var ran: Array[String] = []
	var heard: Array = []

	func one() -> void:
		ran.append("one")

	func two() -> void:
		ran.append("two")

	func three() -> void:
		ran.append("three")

	func four() -> void:
		ran.append("four")

	func five() -> void:
		ran.append("five")

	func on_overflowed(last_method: StringName, dropped: int) -> void:
		heard.append([last_method, dropped])


func test_a_drain_past_the_cap_runs_the_cap_drops_the_rest_and_reports_once() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(3, Log.new(sink))
	var target: Target = Target.new()
	deferrer.overflowed.connect(target.on_overflowed)
	deferrer.defer(target.one)
	deferrer.defer(target.two)
	deferrer.defer(target.three)
	deferrer.defer(target.four)
	deferrer.defer(target.five)

	deferrer.drain()

	assert_eq(target.ran, ["one", "two", "three"] as Array[String])
	assert_eq(sink.fault_count(), 1)
	assert_eq(target.heard, [[&"three", 2]])
	assert_eq(deferrer.pending(), 0)


func test_a_drain_after_an_overflow_runs_normally_with_no_fault() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(3, Log.new(sink))
	var target: Target = Target.new()
	for i: int in 5:
		deferrer.defer(target.one)
	deferrer.drain()
	target.ran.clear()
	var faults_before: int = sink.fault_count()

	deferrer.defer(target.four)
	deferrer.defer(target.five)
	deferrer.drain()

	assert_eq(target.ran, ["four", "five"] as Array[String])
	assert_eq(sink.fault_count(), faults_before)


func test_exactly_the_cap_is_not_an_overflow() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(3, Log.new(sink))
	var target: Target = Target.new()
	deferrer.overflowed.connect(target.on_overflowed)
	deferrer.defer(target.one)
	deferrer.defer(target.two)
	deferrer.defer(target.three)

	deferrer.drain()

	assert_eq(target.ran.size(), 3)
	assert_eq(sink.fault_count(), 0)
	assert_eq(target.heard, [])


func test_the_state_is_final_before_overflowed_is_emitted() -> void:
	var deferrer: Deferrer = Deferrer.new(1, NullLog.new())
	var target: Target = Target.new()
	var seen: Array[int] = []
	var listener: Callable = func(_method: StringName, _dropped: int) -> void:
		seen.append(deferrer.pending())
	deferrer.overflowed.connect(listener)
	deferrer.defer(target.one)
	deferrer.defer(target.two)

	deferrer.drain()

	deferrer.overflowed.disconnect(listener)  # the lambda holds the deferrer: a cycle otherwise
	assert_eq(seen, [0] as Array[int])


func test_deferrer_source_holds_no_build_check() -> void:
	var text: String = FileAccess.get_file_as_string("res://src/core/frame/deferrer.gd")

	assert_false(text.is_empty(), "could not read deferrer.gd")
	assert_false(text.contains("OS.is_debug_build"))
	assert_false(text.contains("OS.has_feature"))

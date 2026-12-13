## Events story 002: the Deferrer drains first in, first out, and refuses a drain inside a drain
## (ADR-0006 Decision 8 rules 4 and 6).
extends "res://tests/support/test_case.gd"


## A target whose answers record what ran, and may defer or drain.
class Target extends RefCounted:
	var ran: Array[String] = []
	var deferrer: Deferrer = null

	func a() -> void:
		ran.append("A")
		deferrer.defer(d)

	func b(value: int) -> void:
		ran.append("B(%d)" % value)
		deferrer.drain()

	func d() -> void:
		ran.append("D")


## An object a test frees on purpose.
class Doomed extends Object:
	func c() -> void:
		pass


func test_drain_runs_in_order_joins_new_calls_skips_freed_and_refuses_a_nested_drain() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var target: Target = Target.new()
	target.deferrer = deferrer
	var doomed: Doomed = Doomed.new()
	deferrer.defer(target.a)
	deferrer.defer(target.b.bind(7))
	deferrer.defer(doomed.c)
	doomed.free()

	deferrer.drain()

	assert_eq(target.ran, ["A", "B(7)", "D"] as Array[String])
	assert_eq(sink.fault_count(), 2, "the nested drain and the freed target, one each")
	assert_eq(deferrer.pending(), 0)


func test_the_skip_fault_names_the_method() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var doomed: Doomed = Doomed.new()
	deferrer.defer(doomed.c)
	doomed.free()

	deferrer.drain()

	assert_eq(sink.fault_count(), 1)
	assert_true(String(sink.entries[0][2]).contains("method 'c'"), String(sink.entries[0][2]))


func test_a_drain_of_an_empty_queue_does_nothing_and_a_later_drain_still_works() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var target: Target = Target.new()
	target.deferrer = deferrer

	deferrer.drain()
	deferrer.defer(target.d)
	deferrer.drain()

	assert_eq(target.ran, ["D"] as Array[String])
	assert_eq(sink.fault_count(), 0)
	assert_eq(deferrer.pending(), 0)


func test_a_drain_is_allowed_again_after_the_first_finished() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var target: Target = Target.new()
	target.deferrer = deferrer

	deferrer.drain()
	deferrer.drain()

	assert_eq(sink.fault_count(), 0)

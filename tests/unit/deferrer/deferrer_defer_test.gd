## Events story 001: the Deferrer queues only named methods and refuses lambdas
## (ADR-0006 Decision 8 rule 2).
##
## The story names a sixth Callable "with an empty method name". The engine refuses to build
## one (`Callable(object, &"")` prints an error and gives a null Callable), so that case is the
## same as `Callable()` and three calls are refused, not four. `Deferrer.defer` still tests
## for an empty name.
extends "res://tests/support/test_case.gd"


## A target with named methods that record what ran.
class Target extends RefCounted:
	var ran: Array[String] = []

	func answer() -> void:
		ran.append("answer")

	func answer_with(value: int) -> void:
		ran.append("answer_with:%d" % value)


func test_defer_queues_named_methods_and_refuses_the_rest_with_one_fault_each() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var target: Target = Target.new()
	var lambda: Callable = func() -> void: target.ran.append("lambda")

	deferrer.defer(target.answer)
	deferrer.defer(target.answer_with.bind(3))
	deferrer.defer(lambda)
	deferrer.defer(lambda.bind(1))
	deferrer.defer(Callable())

	assert_eq(deferrer.pending(), 2)
	assert_eq(target.ran, [] as Array[String], "nothing runs at defer")
	assert_eq(sink.fault_count(), 3)


func test_defer_fault_names_the_target_and_the_method() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var deferrer: Deferrer = Deferrer.new(1000, Log.new(sink))
	var target: Target = Target.new()
	var lambda: Callable = func() -> void: target.ran.append("lambda")

	deferrer.defer(lambda)
	deferrer.defer(lambda.bind(1))

	assert_eq(sink.fault_count(), 2)
	var lambda_text: String = sink.entries[0][2]
	assert_true(lambda_text.contains("<"), "names the lambda's method: " + lambda_text)
	assert_true(lambda_text.contains("deferrer_defer_test.gd"), "names the target's script: " + lambda_text)
	var bound_text: String = sink.entries[1][2]
	assert_true(bound_text.contains("deferrer_defer_test.gd"), "names the target's script: " + bound_text)


func test_a_fresh_deferrer_has_nothing_pending() -> void:
	var deferrer: Deferrer = Deferrer.new(1000, NullLog.new())

	assert_eq(deferrer.pending(), 0)

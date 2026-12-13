## Story 001: Log records each level in order and counts faults (ADR-0005 Validation 5).
extends "res://tests/support/test_case.gd"


func test_calls_in_known_order_are_recorded_with_level_tag_and_text() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var logger: Log = Log.new(sink)

	logger.info(&"boot", "started")
	logger.warn(&"data", "slow")
	logger.fault(&"chance", "unseeded")
	logger.info(&"boot", "done")

	assert_eq(sink.entries.size(), 4)
	assert_eq(sink.entries[0], [Log.Level.INFO, &"boot", "started"])
	assert_eq(sink.entries[1], [Log.Level.WARN, &"data", "slow"])
	assert_eq(sink.entries[2], [Log.Level.FAULT, &"chance", "unseeded"])
	assert_eq(sink.entries[3], [Log.Level.INFO, &"boot", "done"])


func test_fault_count_equals_number_of_fault_calls() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var logger: Log = Log.new(sink)

	logger.info(&"a", "x")
	logger.fault(&"a", "y")
	logger.warn(&"a", "z")
	logger.fault(&"a", "w")

	assert_eq(logger.fault_count(), 2)
	assert_eq(sink.fault_count(), 2)


func test_fresh_log_has_no_faults() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())

	assert_eq(logger.fault_count(), 0)


func test_null_log_given_the_same_calls_records_nothing() -> void:
	var logger: NullLog = NullLog.new()

	logger.info(&"boot", "started")
	logger.warn(&"data", "slow")
	logger.fault(&"chance", "unseeded")

	assert_eq(logger.fault_count(), 0)

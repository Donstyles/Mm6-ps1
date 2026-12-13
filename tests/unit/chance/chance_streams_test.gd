## Story 004: ChanceStreams cache by name, reseed in place and refuse bad seeds
## (ADR-0005 Validation 2).
extends "res://tests/support/test_case.gd"

var _sink: RecordingLogSink
var _streams: ChanceStreams


func before_each() -> void:
	_sink = RecordingLogSink.new()
	_streams = ChanceStreams.new(Log.new(_sink))


func _draw_floats(source: ChanceSource, count: int) -> Array[float]:
	var out: Array[float] = []
	for i: int in count:
		out.append(source.next_float())
	return out


func test_same_name_returns_the_same_instance() -> void:
	assert_true(_streams.play_stream(&"hits") == _streams.play_stream(&"hits"))
	assert_true(_streams.presentation_stream(&"fx", 3) == _streams.presentation_stream(&"fx", 3))
	assert_eq(_sink.fault_count(), 0)


func test_different_names_return_different_instances() -> void:
	assert_true(_streams.play_stream(&"hits") != _streams.play_stream(&"other"))


func test_play_stream_drawn_before_reseed_logs_one_fault() -> void:
	var hits: ChanceSource = _streams.play_stream(&"hits")

	hits.next_float()

	assert_eq(_sink.fault_count(), 1)


func test_reseed_twice_with_the_same_seed_gives_the_same_hits_sequence() -> void:
	var hits: ChanceSource = _streams.play_stream(&"hits")

	_streams.reseed(7)
	var first: Array[float] = _draw_floats(hits, 8)
	_streams.reseed(7)
	var second: Array[float] = _draw_floats(hits, 8)

	assert_eq(first, second)
	assert_eq(_sink.fault_count(), 0)


func test_reseed_with_a_different_seed_gives_a_different_sequence() -> void:
	var hits: ChanceSource = _streams.play_stream(&"hits")

	_streams.reseed(7)
	var first: Array[float] = _draw_floats(hits, 8)
	_streams.reseed(8)

	assert_ne(_draw_floats(hits, 8), first)


func test_presentation_stream_is_unchanged_by_reseed() -> void:
	var control: ChanceStreams = ChanceStreams.new(NullLog.new())
	var expected: Array[float] = _draw_floats(control.presentation_stream(&"fx", 3), 6)
	var fx: ChanceSource = _streams.presentation_stream(&"fx", 3)

	var before: Array[float] = _draw_floats(fx, 3)
	_streams.reseed(7)
	var after: Array[float] = _draw_floats(fx, 3)

	assert_eq(before + after, expected)


func test_reseed_below_zero_logs_a_fault_and_changes_nothing() -> void:
	var hits: ChanceSource = _streams.play_stream(&"hits")
	_streams.reseed(7)
	var expected: Array[float] = _draw_floats(hits, 4)
	_streams.reseed(7)

	_streams.reseed(-1)

	assert_eq(_sink.fault_count(), 1)
	assert_eq(_draw_floats(hits, 4), expected)


func test_reseed_above_the_maximum_logs_a_fault_and_changes_nothing() -> void:
	var hits: ChanceSource = _streams.play_stream(&"hits")
	_streams.reseed(7)
	var expected: Array[float] = _draw_floats(hits, 4)
	_streams.reseed(7)

	_streams.reseed(ChanceStreams.MASTER_SEED_MAX + 1)

	assert_eq(_sink.fault_count(), 1)
	assert_eq(_draw_floats(hits, 4), expected)


func test_reseed_at_both_limits_is_accepted() -> void:
	_streams.play_stream(&"hits")

	_streams.reseed(0)
	_streams.reseed(ChanceStreams.MASTER_SEED_MAX)

	assert_eq(_sink.fault_count(), 0)


func test_name_asked_for_as_play_then_presentation_logs_a_fault_and_returns_existing() -> void:
	var play: ChanceSource = _streams.play_stream(&"hits")

	var other: ChanceSource = _streams.presentation_stream(&"hits", 1)

	assert_eq(_sink.fault_count(), 1)
	assert_true(other == play)


func test_name_asked_for_as_presentation_then_play_logs_a_fault_and_returns_existing() -> void:
	var presentation: ChanceSource = _streams.presentation_stream(&"fx", 1)

	var other: ChanceSource = _streams.play_stream(&"fx")

	assert_eq(_sink.fault_count(), 1)
	assert_true(other == presentation)


func test_stream_taken_before_reseed_is_the_stream_reseed_refilled() -> void:
	var held: ChanceSource = _streams.play_stream(&"hits")

	_streams.reseed(7)

	assert_true(held == _streams.play_stream(&"hits"))
	assert_eq(_sink.fault_count(), 0)
	held.next_float()
	assert_eq(_sink.fault_count(), 0)


func test_play_streams_with_different_names_draw_differently_from_one_master_seed() -> void:
	var a: ChanceSource = _streams.play_stream(&"hits")
	var b: ChanceSource = _streams.play_stream(&"other")

	_streams.reseed(7)

	assert_ne(_draw_floats(a, 4), _draw_floats(b, 4))


func test_play_stream_made_after_reseed_is_seeded_from_the_master_seed() -> void:
	# Arrange: one stream made before the reseed, one made after it (code review, 2026-12-13).
	_streams.play_stream(&"early")
	_streams.reseed(42)
	var other: ChanceStreams = ChanceStreams.new(Log.new(RecordingLogSink.new()))
	var reference: ChanceSource = other.play_stream(&"late")
	other.reseed(42)
	var expected: Array[float] = _draw_floats(reference, 5)

	# Act
	var late: ChanceSource = _streams.play_stream(&"late")
	var drawn: Array[float] = _draw_floats(late, 5)

	# Assert: the late stream draws as if it had existed at the reseed, with no fault.
	assert_eq(drawn, expected)
	assert_eq(_sink.fault_count(), 0)

## Story 003: SeededChance draws stay in range; master seeds are built from two words
## (ADR-0005 Validation 4).
extends "res://tests/support/test_case.gd"

const DRAWS: int = 1000000


func test_next_float_over_a_million_draws_stays_in_zero_to_below_one() -> void:
	var chance: SeededChance = SeededChance.new(NullLog.new())
	chance.refill(12345)
	var lowest: float = 1.0
	var highest: float = 0.0

	for i: int in DRAWS:
		var value: float = chance.next_float()
		lowest = minf(lowest, value)
		highest = maxf(highest, value)

	assert_ge(lowest, 0.0)
	assert_true(highest < 1.0, "highest draw %s reached 1.0" % highest)


func test_next_int_one_to_three_returns_both_ends() -> void:
	var chance: SeededChance = SeededChance.new(NullLog.new())
	chance.refill(12345)
	var seen: Dictionary = {}

	for i: int in 1000:
		var value: int = chance.next_int(1, 3)
		assert_true(value >= 1 and value <= 3, "draw %d out of range" % value)
		seen[value] = true

	assert_true(seen.has(1), "never drew 1")
	assert_true(seen.has(3), "never drew 3")


func test_same_seed_gives_the_same_sequence() -> void:
	var a: SeededChance = SeededChance.new(NullLog.new())
	var b: SeededChance = SeededChance.new(NullLog.new())
	a.refill(99)
	b.refill(99)

	for i: int in 20:
		assert_eq(a.next_float(), b.next_float())


func test_refill_restarts_the_same_object() -> void:
	var chance: SeededChance = SeededChance.new(NullLog.new())
	chance.refill(5)
	var first: float = chance.next_float()
	chance.next_float()

	chance.refill(5)

	assert_eq(chance.next_float(), first)


func test_draw_while_unseeded_logs_one_fault_and_returns_zero_or_lo() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var chance: SeededChance = SeededChance.new(Log.new(sink))

	var f: float = chance.next_float()
	var i: int = chance.next_int(4, 9)

	assert_false(chance.is_seeded())
	assert_eq(f, 0.0)
	assert_eq(i, 4)
	assert_eq(sink.fault_count(), 2)


func test_is_seeded_after_refill() -> void:
	var chance: SeededChance = SeededChance.new(NullLog.new())

	chance.refill(1)

	assert_true(chance.is_seeded())


func test_master_seed_from_all_ones_is_two_to_the_53_minus_one() -> void:
	assert_eq(ChanceStreams.master_seed_from(0xFFFFFFFF, 0xFFFFFFFF), 9007199254740991)


func test_master_seed_from_high_bit_20_is_two_to_the_52() -> void:
	assert_eq(ChanceStreams.master_seed_from(0x100000, 0), 4503599627370496)


func test_master_seed_from_zero_is_zero() -> void:
	assert_eq(ChanceStreams.master_seed_from(0, 0), 0)


func test_fixed_chance_returns_the_values_a_test_sets() -> void:
	var chance: FixedChance = FixedChance.new()
	chance.floats = [0.25, 0.75]
	chance.ints = [3]

	assert_eq(chance.next_float(), 0.25)
	assert_eq(chance.next_float(), 0.75)
	assert_eq(chance.next_float(), 0.75)
	assert_eq(chance.next_int(1, 6), 3)


## Hits ruling R99 point 14 and AC-60: every next_int is one draw, even when lo == hi.
## RandomNumberGenerator.randi_range(a, a) does not move the generator on 4.7.2.
func test_next_int_with_lo_equal_to_hi_still_moves_the_stream_by_one_draw() -> void:
	var one_choice: SeededChance = SeededChance.new(NullLog.new())
	var two_choices: SeededChance = SeededChance.new(NullLog.new())
	one_choice.refill(7)
	two_choices.refill(7)

	assert_eq(one_choice.next_int(4, 4), 4)
	two_choices.next_int(0, 1)

	assert_eq(one_choice.next_float(), two_choices.next_float(),
			"next_int(4, 4) did not take exactly one draw from the stream")

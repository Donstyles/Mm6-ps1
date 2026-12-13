## Story 005: a stream's draws are not disturbed by another stream's draws
## (ADR-0005 Validation 3).
extends "res://tests/support/test_case.gd"

const MASTER_SEED: int = 424242
const FX_SEED_VALUE: int = 11
const DRAWS: int = 10


func _make_streams() -> ChanceStreams:
	return ChanceStreams.new(NullLog.new())


func test_hits_draws_are_equal_with_and_without_fx_draws_between() -> void:
	var streams: ChanceStreams = _make_streams()
	var hits: ChanceSource = streams.play_stream(&"hits")
	var fx: ChanceSource = streams.presentation_stream(&"fx", FX_SEED_VALUE)

	streams.reseed(MASTER_SEED)
	var disturbed: Array[float] = []
	for i: int in DRAWS:
		disturbed.append(hits.next_float())
		fx.next_float()
		fx.next_int(1, 100)
	streams.reseed(MASTER_SEED)
	var undisturbed: Array[float] = []
	for i: int in DRAWS:
		undisturbed.append(hits.next_float())

	assert_eq(disturbed.size(), DRAWS)
	assert_eq(disturbed, undisturbed)


func test_fx_draws_are_equal_with_and_without_hits_draws_between() -> void:
	var with_hits: ChanceStreams = _make_streams()
	var hits: ChanceSource = with_hits.play_stream(&"hits")
	var fx_a: ChanceSource = with_hits.presentation_stream(&"fx", FX_SEED_VALUE)
	with_hits.reseed(MASTER_SEED)
	var alone: ChanceStreams = _make_streams()
	var fx_b: ChanceSource = alone.presentation_stream(&"fx", FX_SEED_VALUE)

	for i: int in DRAWS:
		hits.next_float()
		assert_eq(fx_a.next_float(), fx_b.next_float())

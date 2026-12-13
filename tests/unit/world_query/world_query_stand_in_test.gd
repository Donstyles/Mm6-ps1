## World queries story 008: the boot stand-in `NoWorldQuery` (until story 014) answers every new
## `WorldQuery` question with no hit, every cell QUERYABLE and no fall-out height.
extends "res://tests/support/test_case.gd"

const TOLERANCE: float = 0.00001
const RADIUS: float = 0.4
const HEIGHT: float = 1.8


func test_no_world_query_answers_no_hit_queryable_and_no_floor() -> void:
	var query: NoWorldQuery = NoWorldQuery.new()
	var sweep: SweepHit = SweepHit.new()
	var ground: GroundHit = GroundHit.new()
	var parts: Array[StringName] = [&"stale"]

	assert_false(query.sweep(Vector3.ZERO, Vector3.RIGHT, RADIUS, HEIGHT, WorldQuery.MASK_BODY, &"", sweep))
	assert_almost_eq(sweep.fraction, 1.0, TOLERANCE)
	assert_false(query.overlap(Vector3.ZERO, RADIUS, HEIGHT, WorldQuery.MASK_BODY, parts))
	assert_eq(parts, [] as Array[StringName])
	assert_false(query.ground_at(Vector3.ZERO, 1.0, -1.0, 0.0, Vector3.RIGHT, ground))
	assert_eq(query.cell_state(Vector3.ZERO), WorldQuery.CellState.QUERYABLE)
	assert_eq(query.fall_out_height(), -INF)

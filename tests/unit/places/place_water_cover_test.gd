## Place pipeline story 027's defect, rulings 2 and 10: `PlaceBakeKnobs.water_cover` is 0 at the
## shoreline, rises evenly to `water_alpha_shallow` at `water_alpha_shore_depth`, then evenly to
## `water_alpha_deep` at `water_alpha_depth` and beyond; the shore depth is a required knob, above 0
## and under `water_alpha_depth`.
extends "res://tests/support/test_case.gd"

const SHALLOW: float = 0.35
const DEEP: float = 0.85
const REACH: float = 1.0
const SHORE: float = 0.08
const EXACT: float = 1e-6


func test_cover_is_0_at_the_shoreline_shallow_at_the_shore_depth_and_deep_at_the_reach() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceBakeKnobs = PlaceBakeKnobs.from_dict(_row(SHORE), problems)
	if not assert_not_null(knobs, "the knobs read: %s" % ", ".join(problems)):
		return
	# Act and assert
	assert_almost_eq(knobs.water_cover(-0.5), 0.0, EXACT, "over a bed above the surface the cover is 0")
	assert_almost_eq(knobs.water_cover(0.0), 0.0, EXACT, "at the shoreline the cover is 0")
	assert_almost_eq(knobs.water_cover(SHORE * 0.5), SHALLOW * 0.5, EXACT, "half the shore depth gives half of shallow")
	assert_almost_eq(knobs.water_cover(SHORE), SHALLOW, EXACT, "the shore depth gives shallow")
	assert_almost_eq(knobs.water_cover((SHORE + REACH) * 0.5), (SHALLOW + DEEP) * 0.5, EXACT,
			"midway from the shore depth to the reach gives midway from shallow to deep")
	assert_almost_eq(knobs.water_cover(REACH), DEEP, EXACT, "the reach gives deep")
	assert_almost_eq(knobs.water_cover(REACH * 3.0), DEEP, EXACT, "deeper than the reach gives deep")


func test_the_shore_depth_is_required_above_0_and_under_the_reach() -> void:
	# Arrange
	var missing: Dictionary = _row(SHORE)
	missing.erase("water_alpha_shore_depth")
	var cases: Array[Array] = [[missing, "missing"], [_row(0.0), "0"], [_row(REACH), "the reach itself"]]
	for case: Array in cases:
		# Act
		var problems: PackedStringArray = PackedStringArray()
		var knobs: PlaceBakeKnobs = PlaceBakeKnobs.from_dict(case[0], problems)
		# Assert
		assert_null(knobs, "a shore depth that is %s is refused" % case[1])
		assert_eq(problems.size(), 1, "one line for a shore depth that is %s: %s" % [case[1], ", ".join(problems)])
		if problems.size() == 1:
			assert_true(problems[0].contains("water_alpha_shore_depth"), "the line names the knob: %s" % problems[0])


func _row(shore: float) -> Dictionary:
	return {"cell_size": 32.0, "collision_chunk_max": 2500, "place_collision_triangles_max": 100000,
			"cold_bake_budget_seconds": 300, "cold_bake_warn_percent": 80, "ladders_traversable": false,
			"place_pieces_max": 4096, "puzzle_states_max": 1000000, "blend_width": 1.5,
			"water_alpha_shallow": SHALLOW, "water_alpha_deep": DEEP, "water_alpha_depth": REACH,
			"water_tile_metres": 2.5, "water_alpha_shore_depth": shore,
			"sky_haze_gap_max": 12, "sky_dome_margin": 200.0}

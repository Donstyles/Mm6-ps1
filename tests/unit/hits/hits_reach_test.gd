## Hits story 003 (TR-hits-003, TR-hits-008): formula 1 says whether a reach touches, both edges
## included, and rule 13 takes the nearest receivers first, by angle then gap, ties by bearer
## order, with no chance (GDD rules 7, 13; formula 1; AC-05, AC-10; ADR-0010 Decision 8;
## ADR-0018 Decision 5). Distances to within 0.02 m, angles to within 0.1 degrees.
extends "res://tests/support/test_case.gd"

const ANGLE_TOLERANCE: float = 0.1
const DISTANCE_TOLERANCE: float = 0.02
## AC-05's stand-in creature distance from the party's middle, metres.
const AC05_DISTANCE: float = 1.9


# Formula 1 for the party striking a stand-in with the default reach, band and sight clear.
func _touches(flat_distance: float, bearing_deg: float) -> bool:
	var gap: float = HitsRules.reach_gap(flat_distance, HitsStrikes.PARTY_BODY_RADIUS,
			HitsStrikes.STAND_IN_RADIUS)
	var off_angle: float = HitsRules.reach_off_angle(flat_distance, bearing_deg, HitsStrikes.STAND_IN_RADIUS)
	return HitsRules.reach_touches(gap, off_angle, HitsStrikes.REACH_RANGE, HitsStrikes.HALF_ANGLE_DEG,
			true, true)


func test_formula_1_worked_example_gives_gap_1_15_and_off_angle_19_4() -> void:
	assert_almost_eq(HitsRules.reach_gap(AC05_DISTANCE, HitsStrikes.PARTY_BODY_RADIUS,
			HitsStrikes.STAND_IN_RADIUS), 1.15, DISTANCE_TOLERANCE)
	assert_almost_eq(HitsRules.reach_off_angle(AC05_DISTANCE, 30.0, HitsStrikes.STAND_IN_RADIUS), 19.4,
			ANGLE_TOLERANCE)


func test_ac05_a_stand_in_at_1_9_m_is_touched_up_to_45_61_degrees() -> void:
	assert_true(_touches(AC05_DISTANCE, 30.0), "30 degrees right is touched")
	assert_false(_touches(AC05_DISTANCE, 50.0), "50 degrees is not")
	assert_true(_touches(AC05_DISTANCE, 45.4), "45.4 degrees is")
	assert_false(_touches(AC05_DISTANCE, 45.8), "45.8 degrees is not")


func test_ac05_a_stand_in_dead_ahead_is_touched_up_to_2_15_m() -> void:
	assert_true(_touches(2.12, 0.0), "2.12 m is touched")
	assert_false(_touches(2.18, 0.0), "2.18 m is not")


func test_ac05_a_gap_equal_to_the_range_and_an_off_angle_equal_to_the_half_angle_touch() -> void:
	assert_true(HitsRules.reach_touches(HitsStrikes.REACH_RANGE, HitsStrikes.HALF_ANGLE_DEG,
			HitsStrikes.REACH_RANGE, HitsStrikes.HALF_ANGLE_DEG, true, true))


func test_a_failed_band_or_sight_term_does_not_touch() -> void:
	assert_false(HitsRules.reach_touches(0.0, 0.0, HitsStrikes.REACH_RANGE, HitsStrikes.HALF_ANGLE_DEG,
			false, true), "band")
	assert_false(HitsRules.reach_touches(0.0, 0.0, HitsStrikes.REACH_RANGE, HitsStrikes.HALF_ANGLE_DEG,
			true, false), "sight")


func test_a_striker_inside_the_receivers_body_passes_the_angle_whatever_its_facing() -> void:
	assert_eq(HitsRules.reach_off_angle(0.3, 180.0, HitsStrikes.STAND_IN_RADIUS), 0.0)
	assert_eq(HitsRules.reach_off_angle(0.0, 90.0, HitsStrikes.STAND_IN_RADIUS), 0.0)


func test_bands_overlap_includes_both_edges() -> void:
	assert_true(HitsRules.bands_overlap(HitsStrikes.BAND_HIGH, HitsStrikes.BAND_HIGH + HitsStrikes.STAND_IN_HEIGHT,
			HitsStrikes.BAND_LOW, HitsStrikes.BAND_HIGH), "feet at the band's top")
	assert_false(HitsRules.bands_overlap(HitsStrikes.BAND_HIGH + 0.1, HitsStrikes.BAND_HIGH + 1.7,
			HitsStrikes.BAND_LOW, HitsStrikes.BAND_HIGH), "feet above the band")


func _take(angles: Array[float], gaps: Array[float], most: int) -> Array[int]:
	var out: Array[int] = [99]
	HitsRules.nearest_first(PackedFloat32Array(angles), PackedFloat32Array(gaps), most, out)
	return out


func test_ac10_most_1_takes_5_degrees_and_most_2_adds_12_degrees_left() -> void:
	# Three stand-ins in reach at 5 degrees right, 20 right and 12 left, at the same gap.
	var angles: Array[float] = [5.0, 20.0, 12.0]
	var gaps: Array[float] = [0.5, 0.5, 0.5]
	assert_eq(_take(angles, gaps, 1), [0] as Array[int])
	assert_eq(_take(angles, gaps, 2), [0, 2] as Array[int])


func test_ac10_at_the_same_angle_the_smaller_gap_is_taken() -> void:
	var angles: Array[float] = [10.0, 10.0]
	var gaps: Array[float] = [0.8, 0.5]
	assert_eq(_take(angles, gaps, 1), [1] as Array[int])


func test_full_ties_go_by_bearer_order_and_most_above_the_count_takes_all() -> void:
	var angles: Array[float] = [10.0, 10.0, 3.0]
	var gaps: Array[float] = [0.5, 0.5, 0.9]
	assert_eq(_take(angles, gaps, 8), [2, 0, 1] as Array[int])


func test_a_burst_orders_by_distance_alone() -> void:
	var distances: Array[float] = [3.0, 1.0, 2.0]
	var none: Array[float] = []
	assert_eq(_take(distances, none, 2), [1, 2] as Array[int])

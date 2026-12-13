## Period rendering story 035 (ADR-0020 Decision 4, the art director's condition 4; art bible Section
## 2, "One air, one curve", 2026-12-14): one haze curve for every surface in either picture. The
## place's near curve w(d) = 1 - exp(-(d / haze_reach)^haze_curve) up to a 0.60 knee, then an even
## climb to min(haze_most, 0.92) at the haze end (`far_far`, else `view_far`, else the knob), held
## beyond. A haze end of 0 (a fog place, or no place held) keeps min(w, haze_most).
## `HazeFormulas.haze_amount` is the GDScript twin of the shader's `haze_amount` in
## `env_haze.gdshaderinc`; the picture suite measures the shader itself.
extends "res://tests/support/test_case.gd"

## The art director's fixture (evidence.md of story 035): reach 250 m, curve 0.80, haze_most 0.92,
## far end 5,500 m, knee distance 224.1 m.
const REACH: float = 250.0
const CURVE: float = 0.8
const MOST: float = 0.92
const END: float = 5500.0
## The art director's table: distance (m), haze, to 0.005.
const TABLE: Array[Vector2] = [
	Vector2(350.0, 0.608), Vector2(400.0, 0.611), Vector2(1500.0, 0.677), Vector2(2000.0, 0.708),
	Vector2(3500.0, 0.799), Vector2(5000.0, 0.890), Vector2(5300.0, 0.908), Vector2(5500.0, 0.920),
	Vector2(8000.0, 0.920),
]
const TABLE_TOLERANCE: float = 0.005


func _h(d: float, most: float = MOST, end: float = END) -> float:
	return HazeFormulas.haze_amount(d, REACH, CURVE, most, end)


func test_the_curve_gives_the_art_directors_fixture_table() -> void:
	for row: Vector2 in TABLE:
		assert_almost_eq(_h(row.x), row.y, TABLE_TOLERANCE, "%.0f m" % row.x)


func test_the_knee_is_at_sixty_percent_and_224_metres() -> void:
	assert_almost_eq(HazeFormulas.knee_distance(REACH, CURVE, MOST), 224.1, 0.05)
	assert_almost_eq(_h(224.1), 0.60, 0.001)


func test_below_the_knee_it_is_the_places_near_curve() -> void:
	for d: float in [5.0, 30.0, 100.0, 200.0]:
		assert_almost_eq(_h(d), 1.0 - exp(-pow(d / REACH, CURVE)), 0.000001, "%.0f m" % d)


func test_past_the_knee_it_climbs_evenly_and_layers_step_paler() -> void:
	var step_a: float = _h(2000.0) - _h(1000.0)
	var step_b: float = _h(4000.0) - _h(3000.0)
	assert_almost_eq(step_a, step_b, 0.000001, "even: equal metres, equal haze")
	assert_true(_h(2000.0) < _h(3500.0) and _h(3500.0) < _h(5000.0))


func test_it_never_passes_ninety_two_percent_whatever_haze_most_says() -> void:
	for most: float in [0.92, 0.97, 1.0]:
		for d: float in [300.0, 3000.0, END, 20000.0]:
			assert_le(_h(d, most), HazeFormulas.HAZE_CEILING + 0.000001, "haze_most %.2f at %.0f m" % [most, d])
	assert_almost_eq(_h(END, 0.97), 0.92, 0.000001, "the ceiling is reached at the end")


func test_a_haze_end_of_zero_keeps_the_near_curve_to_haze_most() -> void:
	assert_almost_eq(_h(3000.0, 0.97, 0.0), 0.97, 0.000001, "a fog place: no climb, no 0.92 ceiling")
	assert_almost_eq(_h(100.0, 0.97, 0.0), 1.0 - exp(-pow(100.0 / REACH, CURVE)), 0.000001)


func test_a_low_haze_most_or_an_end_inside_the_knee_takes_no_climb() -> void:
	assert_almost_eq(_h(3000.0, 0.5), 0.5, 0.000001, "haze_most under the knee: the knee is the top")
	assert_almost_eq(_h(3000.0, MOST, 200.0), MOST, 0.000001, "an end inside the knee: min(w, top)")
	assert_eq(_h(3000.0, 0.0), 0.0, "haze_most 0: no haze")
	assert_eq(_h(0.0), 0.0, "at the eye: none")


func test_the_haze_end_is_far_far_else_view_far_else_the_knob() -> void:
	assert_eq(HazeFormulas.haze_end(5500.0, 1800.0, 1000.0), 5500.0, "a place with a far picture: its far_far")
	assert_eq(HazeFormulas.haze_end(0.0, 1800.0, 1000.0), 1800.0, "no far picture: its view_far")
	assert_eq(HazeFormulas.haze_end(0.0, 0.0, 1000.0), 1000.0, "none baked: the knob's view_far")

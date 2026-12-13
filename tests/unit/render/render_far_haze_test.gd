## Period rendering story 035 (ADR-0020 Decision 4, the art director's condition 4): the far forms'
## haze is the world picture's own curve (ADR-0002 Decision 9: 1 - exp(-(d / reach)^curve), at most
## `haze_most`) with its reach stretched so it reaches `haze_most` at the far end of the reach, never
## past 92 percent. `HazeFormulas.far_haze_amount` is the GDScript twin of the shader's
## `far_haze_amount` in `env_haze.gdshaderinc`; the picture suite measures the shader itself.
extends "res://tests/support/test_case.gd"

## A place's figures as the art bible's open-air table wants them.
const CURVE: float = 1.15
const MOST: float = 0.92
const END: float = 5500.0


func test_layers_at_two_three_and_a_half_and_five_km_each_take_more_haze() -> void:
	var h2: float = HazeFormulas.far_haze_amount(2000.0, END, CURVE, MOST)
	var h35: float = HazeFormulas.far_haze_amount(3500.0, END, CURVE, MOST)
	var h5: float = HazeFormulas.far_haze_amount(5000.0, END, CURVE, MOST)
	assert_true(h2 < h35 and h35 < h5, "2, 3.5, 5 km: %.3f, %.3f, %.3f must rise" % [h2, h35, h5])
	assert_true(h5 < MOST, "5 km is short of the end: below haze_most (%.3f)" % h5)


func test_the_curve_reaches_haze_most_at_the_far_end_of_the_reach() -> void:
	assert_almost_eq(HazeFormulas.far_haze_amount(END, END, CURVE, MOST), MOST, 0.0001)
	assert_almost_eq(HazeFormulas.far_haze_amount(END * 2.0, END, CURVE, MOST), MOST, 0.0001, "held past the end")


func test_it_never_passes_ninety_two_percent_whatever_haze_most_says() -> void:
	for most: float in [0.93, 0.97, 1.0]:
		for d: float in [1000.0, 3000.0, END, 20000.0]:
			var h: float = HazeFormulas.far_haze_amount(d, END, CURVE, most)
			assert_le(h, HazeFormulas.FAR_HAZE_CEILING + 0.000001, "haze_most %.2f at %.0f m gave %.4f" % [most, d, h])
	assert_almost_eq(HazeFormulas.far_haze_amount(END, END, CURVE, 0.97), 0.92, 0.0001, "the ceiling is reached at the end")


func test_it_is_the_world_curve_with_a_longer_reach() -> void:
	# The world curve h(d) = 1 - exp(-(d / r)^curve); the far one keeps the curve and picks r so that
	# h(END) = most. At half the end: 1 - exp(-0.5^curve x -ln(1 - most)).
	var expected: float = 1.0 - exp(-pow(0.5, CURVE) * -log(1.0 - MOST))
	assert_almost_eq(HazeFormulas.far_haze_amount(END * 0.5, END, CURVE, MOST), expected, 0.00001)


func test_no_haze_most_or_no_end_gives_no_haze() -> void:
	assert_eq(HazeFormulas.far_haze_amount(3000.0, END, CURVE, 0.0), 0.0, "haze_most 0: no haze")
	assert_eq(HazeFormulas.far_haze_amount(3000.0, 0.0, CURVE, MOST), MOST, "an end of 0 holds every form at the most")
	assert_eq(HazeFormulas.far_haze_amount(0.0, END, CURVE, MOST), 0.0, "at the eye: none")


func test_the_haze_end_is_far_far_else_view_far_else_the_knob() -> void:
	assert_eq(HazeFormulas.far_haze_end(5500.0, 1800.0, 1000.0), 5500.0, "a place with a far picture: its far_far")
	assert_eq(HazeFormulas.far_haze_end(0.0, 1800.0, 1000.0), 1800.0, "no far picture: its view_far")
	assert_eq(HazeFormulas.far_haze_end(0.0, 0.0, 1000.0), 1000.0, "none baked: the knob's view_far")

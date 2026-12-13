## Sound story 003 (TR-sound-002): formula 1 turns a volume step into a gain and formula 6 gives one
## sound's gain (GDD formulas 1, 3 and 6; AC-31, AC-32; ADR-0012 Key Interfaces, Decision 3).
## The exact numbers are the criteria's own worked values.
extends "res://tests/support/test_case.gd"

const TOLERANCE: float = 0.001
const ROUNDED: float = 0.005

var _knobs: Dictionary = SoundDefs.knobs()


func _slider(step: int) -> float:
	return SoundFormulas.slider_gain(step, _knobs["volume_steps"], _knobs["slider_range_db"])


func _medium_at(d: float) -> float:
	var medium: Dictionary = SoundDefs.profile_rows()[1]
	return SoundFormulas.distance_gain(d, medium["near"], medium["far"], _knobs["falloff_power"])


func test_slider_gain_at_the_criteria_steps() -> void:
	assert_eq(_knobs["slider_range_db"], 40.0)
	assert_eq(_slider(0), 0.0, "step 0 is silence by definition")
	assert_almost_eq(_slider(1), 0.0158, TOLERANCE)
	assert_almost_eq(_slider(5), 0.1, TOLERANCE)
	assert_almost_eq(_slider(8), 0.398, TOLERANCE)
	assert_almost_eq(_slider(10), 1.0, TOLERANCE)


func test_a_step_outside_the_range_is_brought_to_its_nearest_end() -> void:
	assert_almost_eq(_slider(12), 1.0, TOLERANCE, "12 is treated as 10")
	assert_eq(_slider(-1), 0.0, "-1 is treated as 0")


func test_distance_gain_on_the_medium_profile() -> void:
	assert_almost_eq(_medium_at(9.0), 0.5625, TOLERANCE)
	assert_almost_eq(_medium_at(16.0), 0.25, TOLERANCE)
	assert_almost_eq(_medium_at(0.0), 1.0, TOLERANCE, "inside near")
	assert_eq(_medium_at(30.0), 0.0, "at far")
	assert_eq(_medium_at(400.0), 0.0, "beyond far")


func test_a_placed_wind_up_9_m_away_is_0_42_and_0_17_at_master_8() -> void:
	var full: float = SoundFormulas.voice_gain(-3.0, 0.5, 0.0, 0.0, 0.0, _medium_at(9.0), _slider(10), _slider(10))
	assert_almost_eq(full, 0.42, ROUNDED)
	var master_8: float = SoundFormulas.voice_gain(-3.0, 0.5, 0.0, 0.0, 0.0, _medium_at(9.0), _slider(10), _slider(8))
	assert_almost_eq(master_8, 0.17, ROUNDED)


func test_the_loudest_one_sound_can_be_is_2_82() -> void:
	assert_almost_eq(SoundFormulas.voice_gain(6.0, 3.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0), 2.82, ROUNDED)


func test_each_cut_adds_in_db_and_an_option_at_0_silences() -> void:
	var cut: float = SoundFormulas.voice_gain(0.0, 0.0, -4.0, -9.0, -6.0, 1.0, 1.0, 1.0)
	assert_almost_eq(cut, pow(10.0, -19.0 / 20.0), TOLERANCE)
	assert_eq(SoundFormulas.voice_gain(0.0, 0.0, 0.0, 0.0, 0.0, 1.0, _slider(0), 1.0), 0.0)

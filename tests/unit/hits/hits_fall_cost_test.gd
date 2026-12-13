## Hits story 025 (TR-hits-013): formula 7, what a fall costs. Nothing at or below `safe_fall`;
## just past it `fall_pct_start` per cent of the health limit, doubling every `fall_double_m`,
## held at `fall_pct_max` before it is multiplied; `ceil(round(x, 3))` of the share; never above
## the limit or `harm_cap` (GDD rule 23, formula 7 and its table; AC-34).
extends "res://tests/support/test_case.gd"

## Formula 7's table: the first party's health limits, Aldith, Corm, Wenna, Tobin.
const LIMITS: Array[int] = [108, 92, 63, 36]
## A creature's largest limit (`creature_health_max`), formula 7's creature example.
const CREATURE_LIMIT: int = 20000
## Formula 7's longest height, metres.
const LONGEST: float = 200.0

var _tuning: HitsTuning


func before_each() -> void:
	super()
	_tuning = HitsStrikes.tuning()


func _costs(height: float, tuning: HitsTuning = _tuning) -> Array[int]:
	var out: Array[int] = []
	for limit: int in LIMITS:
		out.append(HitsRules.fall_cost(height, limit, tuning))
	return out


func test_the_table_of_formula_7() -> void:
	assert_eq(_costs(3.0), [0, 0, 0, 0] as Array[int], "3.0 m")
	assert_eq(_costs(5.5), [11, 10, 7, 4] as Array[int], "5.5 m")
	assert_eq(_costs(8.0), [22, 19, 13, 8] as Array[int], "8 m")
	assert_eq(_costs(10.5), [44, 37, 26, 15] as Array[int], "10.5 m")
	assert_eq(_costs(13.0), [87, 74, 51, 29] as Array[int], "13 m")
	assert_eq(_costs(15.5), [108, 92, 63, 36] as Array[int], "15.5 m")


func test_nothing_at_or_below_safe_fall_and_a_step_just_past_it() -> void:
	assert_eq(_costs(0.0), [0, 0, 0, 0] as Array[int], "0 m")
	assert_eq(_costs(-1.0), [0, 0, 0, 0] as Array[int], "below the ground")
	assert_eq(_costs(_tuning.safe_fall), [0, 0, 0, 0] as Array[int], "exactly safe_fall")
	assert_eq(_costs(3.1), [6, 5, 4, 2] as Array[int], "3.1 m")


func test_a_fall_of_any_height_is_held_at_the_limit() -> void:
	assert_eq(_costs(LONGEST), [108, 92, 63, 36] as Array[int], "200 m")
	assert_eq(_costs(LONGEST * 1000.0), [108, 92, 63, 36] as Array[int], "far past 200 m")


func test_fall_pct_max_holds_the_share_before_it_is_multiplied() -> void:
	var held: HitsTuning = HitsStrikes.tuning({"fall_pct_max": 90})
	assert_eq(HitsRules.fall_cost(LONGEST, LIMITS[0], held), 98, "Aldith at 90%: ceil(97.2)")


func test_a_creature_s_fall_is_held_to_harm_cap() -> void:
	assert_eq(HitsRules.fall_cost(LONGEST, CREATURE_LIMIT, _tuning), HitsTuning.HARM_CAP,
			"formula 7's creature example")


func test_the_share_is_rounded_to_a_thousandth_before_the_ceiling() -> void:
	# 7.000000000000001 per cent of 100 is 7 plus noise; the noise must not make it 8.
	assert_eq(HitsRules.share_up(100, 7.000000000000001), 7, "noise is not pushed up")
	assert_eq(HitsRules.share_up(108, 20.0), 22, "21.6 goes up")
	assert_eq(HitsRules.share_up(100, 0.0), 0, "no share")


func test_the_knobs_move_the_curve() -> void:
	var slower: HitsTuning = HitsStrikes.tuning({"fall_double_m": 5.0})
	# 5 * 2^((8 - 3) / 5) = 10%.
	assert_eq(HitsRules.fall_cost(8.0, LIMITS[0], slower), 11, "fall_double_m 5")
	var later: HitsTuning = HitsStrikes.tuning({"safe_fall": 5.5})
	assert_eq(HitsRules.fall_cost(5.5, LIMITS[0], later), 0, "safe_fall 5.5")
	var dearer: HitsTuning = HitsStrikes.tuning({"fall_pct_start": 10})
	assert_eq(HitsRules.fall_cost(5.5, LIMITS[0], dearer), 22, "fall_pct_start 10")

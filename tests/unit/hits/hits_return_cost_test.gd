## Hits story 026 (TR-hits-013): formula 8, what a return to safe ground costs, and the merge of a
## landing and a return within `fall_merge_time`. `return_cost` is `ceil(round(limit *
## return_pct / 100, 3))`; `return_harm` holds it at `health - 1`; the second of a merged pair is
## charged `max(0, second_cost - first_cost)` (GDD rule 23, formula 8; AC-35, AC-36, AC-48).
extends "res://tests/support/test_case.gd"

## Formula 8's example limits: Aldith and Tobin.
const ALDITH_LIMIT: int = 108
const TOBIN_LIMIT: int = 36

var _tuning: HitsTuning


func before_each() -> void:
	super()
	_tuning = HitsStrikes.tuning()


func test_formula_8_cost_is_a_share_of_the_limit_rounded_up() -> void:
	assert_eq(HitsRules.return_cost(ALDITH_LIMIT, _tuning), 17, "ceil(16.2)")
	assert_eq(HitsRules.return_cost(TOBIN_LIMIT, _tuning), 6, "ceil(5.4)")
	var free: HitsTuning = HitsStrikes.tuning({"return_pct": 0})
	assert_eq(HitsRules.return_cost(ALDITH_LIMIT, free), 0, "return_pct 0 is free")


func test_a_return_never_takes_the_last_point() -> void:
	assert_eq(HitsRules.return_harm(17, 60), 17, "Aldith at 60: 17, leaving 43")
	assert_eq(HitsRules.return_harm(6, 4), 3, "Tobin at 4: held to 3, leaving 1")
	assert_eq(HitsRules.return_harm(17, 1), 0, "a hero at 1 loses nothing")
	assert_eq(HitsRules.return_harm(17, 0), 0, "a Down hero loses nothing")


func test_the_second_of_a_merged_pair_costs_only_what_it_exceeds_the_first_by() -> void:
	assert_eq(HitsRules.merged_charge(17, 22), 0, "a return after an 8 m landing")
	assert_eq(HitsRules.merged_charge(17, 11), 6, "a return after a 5.5 m landing")
	assert_eq(HitsRules.merged_charge(22, 17), 5, "an 8 m landing after a return")
	assert_eq(HitsRules.merged_charge(108, 17), 91, "a 15.5 m landing after a return")
	assert_eq(HitsRules.merged_charge(0, 0), 0, "nothing after nothing")

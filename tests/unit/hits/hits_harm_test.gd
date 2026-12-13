## Hits story 005 (TR-hits-011): formula 5 works out the harm of one hit, from roll to rounding,
## at its edges too (GDD rules 17, 18, 19; formula 5; AC-25, AC-26; ADR-0018 Decisions 5 and 7).
## Knobs at the GDD's starting values; one harm roll supplied by `FixedChance` each time.
extends "res://tests/support/test_case.gd"

## An added kind that armour does not meet, as formula 5's example D (rule 18).
const FIRE_ROW: Dictionary = {"id": "fire", "armour_meets": false}


## A strike of `low` to `high` of Hits' own kind, using might or not.
func _strike(low: int, high: int, uses_might: bool = false) -> Strike:
	var blow: Strike = HitsStrikes.reach()
	blow.harm_low = low
	blow.harm_high = high
	blow.uses_might = uses_might
	return blow


func _bodily() -> HarmKind:
	return HitsStrikes.kinds()[HitsStrikes.KIND]


## Formula 5 with one roll supplied; checks one number was drawn and the roll was asked for
## between the strike's low and high.
func _harm(blow: Strike, kind: HarmKind, roll: int, might: int, quality: HitResult.Quality,
		armour: int, ward: int, account: HitAccount = HitAccount.new(),
		result: HitResult = HitResult.new(), tuning: HitsTuning = HitsStrikes.tuning()) -> int:
	var chance: FixedChance = FixedChance.new()
	chance.ints = [roll]
	var harm: int = HitsRules.harm(blow, kind, might, quality, armour, ward, tuning, chance, account, result)
	assert_eq(chance.ints_drawn, 1, "one number drawn for harm")
	assert_eq(chance.floats_drawn, 0)
	assert_eq(result.harm_worked, harm, "the harm is written into the result")
	assert_eq(account.harm_worked, harm, "the harm is written into the account")
	return harm


func test_ac25_corm_maul_on_a_wolf_is_19() -> void:
	# Example A: might 4, a maul of 14 to 22 that uses might, armour 2, roll 17, solid.
	assert_eq(_harm(_strike(14, 22, true), _bodily(), 17, 4, HitResult.Quality.SOLID, 2, 0), 19)


func test_ac25_wenna_glancing_on_a_shell_is_1() -> void:
	# Example B: might 0, a blade of 4 to 7, armour 6, roll 5, glancing.
	assert_eq(_harm(_strike(4, 7), _bodily(), 5, 0, HitResult.Quality.GLANCING, 6, 0), 1)


func test_ac25_brute_telling_on_tobin_is_33() -> void:
	# Example C: a club of 18 to 26, armour 0, roll 22, telling.
	assert_eq(_harm(_strike(18, 26), _bodily(), 22, 0, HitResult.Quality.TELLING, 0, 0), 33)


func test_ac25_an_added_kind_armour_does_not_meet_with_ward_minus_50_is_15() -> void:
	# Example D: armour 6 is passed to show armour does not meet the kind.
	var fire: HarmKind = HarmKind.from_row(FIRE_ROW)
	var blow: Strike = _strike(8, 12)
	blow.kind_id = fire.id
	assert_eq(_harm(blow, fire, 10, 0, HitResult.Quality.SOLID, 6, -50), 15)


func test_ac26_lowest_edge_is_held_to_1() -> void:
	assert_eq(_harm(_strike(0, 10, true), _bodily(), 0, -20, HitResult.Quality.GLANCING, 200, 90), 1)


func test_ac26_highest_edge_is_held_to_harm_cap() -> void:
	var harm: int = _harm(_strike(0, 999, true), _bodily(), 999, 200, HitResult.Quality.TELLING, 0, -100)
	assert_eq(harm, 999)
	assert_eq(harm, HitsTuning.HARM_CAP)


func test_ac26_a_blow_of_8_against_armour_5_6_and_10() -> void:
	assert_eq(_harm(_strike(8, 8), _bodily(), 8, 0, HitResult.Quality.SOLID, 5, 0), 3)
	assert_eq(_harm(_strike(8, 8), _bodily(), 8, 0, HitResult.Quality.SOLID, 6, 0), 2)
	assert_eq(_harm(_strike(8, 8), _bodily(), 8, 0, HitResult.Quality.SOLID, 10, 0), 2)


func test_rule19_might_below_the_roll_makes_raw_1() -> void:
	var account: HitAccount = HitAccount.new()
	assert_eq(_harm(_strike(3, 3, true), _bodily(), 3, -20, HitResult.Quality.SOLID, 0, 0, account), 1)
	assert_eq(account.might_added, -20, "the might added is shown as it was")
	# The final hold to 1 hides the floor on raw; armour shows it: raw 1 against armour 2 leaves
	# the leak of 0.25, so armour took 0.75 (raw -17 would show -12.75).
	assert_eq(_harm(_strike(3, 3, true), _bodily(), 3, -20, HitResult.Quality.SOLID, 2, 0, account), 1)
	assert_almost_eq(account.armour_taken, 0.75, 0.0001, "raw is never below 1")


func test_might_is_added_only_when_the_strike_uses_it() -> void:
	var account: HitAccount = HitAccount.new()
	assert_eq(_harm(_strike(10, 10), _bodily(), 10, 50, HitResult.Quality.SOLID, 0, 0, account), 10)
	assert_eq(account.might_added, 0)


func test_rounding_is_once_and_halves_go_upward() -> void:
	# 5 glancing is 2.5, rounded up to 3; 3 glancing is 1.5, to 2.
	assert_eq(_harm(_strike(5, 5), _bodily(), 5, 0, HitResult.Quality.GLANCING, 0, 0), 3)
	assert_eq(_harm(_strike(3, 3), _bodily(), 3, 0, HitResult.Quality.GLANCING, 0, 0), 2)
	# 7 telling is 10.5; a ward of 10 leaves 9.45, rounded once to 9 (not 10.5 to 11 then 9.9 to 10).
	assert_eq(_harm(_strike(7, 7), _bodily(), 7, 0, HitResult.Quality.TELLING, 0, 10), 9)


func test_the_ward_is_held_within_ward_min_and_ward_max() -> void:
	var account: HitAccount = HitAccount.new()
	assert_eq(_harm(_strike(100, 100), _bodily(), 100, 0, HitResult.Quality.SOLID, 0, 150, account), 10)
	assert_eq(account.ward_pct, 90, "held at ward_max")
	assert_eq(_harm(_strike(100, 100), _bodily(), 100, 0, HitResult.Quality.SOLID, 0, -300, account), 200)
	assert_eq(account.ward_pct, -100, "held at ward_min")


func test_a_strike_that_ignores_armour_or_wards() -> void:
	var blow: Strike = _strike(20, 20)
	blow.ignores_armour = true
	assert_eq(_harm(blow, _bodily(), 20, 0, HitResult.Quality.SOLID, 15, 0), 20)
	blow = _strike(20, 20)
	blow.ignores_wards = true
	var account: HitAccount = HitAccount.new()
	assert_eq(_harm(blow, _bodily(), 20, 0, HitResult.Quality.SOLID, 0, 50, account), 20)
	assert_eq(account.ward_pct, 0, "an ignored ward counts 0")
	assert_eq(account.ward_stat, &"", "no ward stat read")


func test_the_knobs_set_the_multipliers_and_the_leak() -> void:
	var tuning: HitsTuning = HitsStrikes.tuning({"telling_mult": 2.0, "armour_leak": 0.5})
	var account: HitAccount = HitAccount.new()
	var result: HitResult = HitResult.new()
	# 10 telling at 2.0 is 20; armour 15 would leave 5, the leak of a half leaves 10.
	assert_eq(_harm(_strike(10, 10), _bodily(), 10, 0, HitResult.Quality.TELLING, 15, 0, account, result, tuning), 10)
	assert_true(account.leak_applied)
	assert_eq(HitsRules.quality_mult(HitResult.Quality.GLANCING, tuning), 0.5)
	assert_eq(HitsRules.quality_mult(HitResult.Quality.SOLID, tuning), 1.0)
	assert_eq(HitsRules.quality_mult(HitResult.Quality.TELLING, tuning), 2.0)


func test_each_step_is_written_into_the_account() -> void:
	var account: HitAccount = HitAccount.new()
	_harm(_strike(14, 22, true), _bodily(), 17, 4, HitResult.Quality.SOLID, 2, 10, account)
	assert_eq(account.harm_low, 14)
	assert_eq(account.harm_high, 22)
	assert_eq(account.harm_rolled, 17)
	assert_eq(account.might_added, 4)
	assert_eq(account.quality_mult, 1.0)
	assert_almost_eq(account.armour_taken, 2.0, 0.0001)
	assert_false(account.leak_applied, "21 - 2 is more than the leak")
	assert_eq(account.ward_stat, &"ward_bodily")
	assert_eq(account.ward_pct, 10)
	assert_eq(account.harm_worked, 17, "19 less a ward of 10 is 17.1, rounded 17")


func test_the_leak_is_shown_when_armour_would_take_more() -> void:
	var account: HitAccount = HitAccount.new()
	_harm(_strike(5, 5), _bodily(), 5, 0, HitResult.Quality.GLANCING, 6, 0, account)
	assert_true(account.leak_applied)
	assert_almost_eq(account.armour_taken, 1.875, 0.0001, "2.5 less the leak of 0.625")


func test_turned_when_armour_takes_turned_share_or_more() -> void:
	# AC-41's arithmetic (story 019 proves it is told): a blow of 10 against armour 5 is turned,
	# against 4 it is not. Armour that does not meet the kind never turns.
	var result: HitResult = HitResult.new()
	_harm(_strike(10, 10), _bodily(), 10, 0, HitResult.Quality.SOLID, 5, 0, HitAccount.new(), result)
	assert_true(result.turned, "armour 5 takes half of 10")
	_harm(_strike(10, 10), _bodily(), 10, 0, HitResult.Quality.SOLID, 4, 0, HitAccount.new(), result)
	assert_false(result.turned, "armour 4 takes less than half")
	var fire: HarmKind = HarmKind.from_row(FIRE_ROW)
	_harm(_strike(10, 10), fire, 10, 0, HitResult.Quality.SOLID, 50, 0, HitAccount.new(), result)
	assert_false(result.turned, "armour does not meet fire")
	var tuning: HitsTuning = HitsStrikes.tuning({"turned_share": 0.3})
	_harm(_strike(10, 10), _bodily(), 10, 0, HitResult.Quality.SOLID, 3, 0, HitAccount.new(), result, tuning)
	assert_true(result.turned, "turned_share is the knob's")


func test_a_strike_whose_high_harm_is_0_carries_no_harm_and_draws_nothing() -> void:
	# Rule 17's shove (lead ruling 1 on story writing): no steps, no roll, no floor of 1.
	var chance: FixedChance = FixedChance.new()
	chance.ints = [5]
	var account: HitAccount = HitAccount.new()
	var result: HitResult = HitResult.new()
	result.turned = true
	var harm: int = HitsRules.harm(_strike(0, 0, true), _bodily(), 4, HitResult.Quality.TELLING, 0, 0,
			HitsStrikes.tuning(), chance, account, result)
	assert_eq(harm, 0)
	assert_eq(chance.ints_drawn, 0, "no number drawn for harm")
	assert_eq(result.harm_worked, 0)
	assert_false(result.turned, "the callee clears what it fills")
	assert_eq(account.harm_worked, 0)
	assert_eq(account.harm_rolled, 0)

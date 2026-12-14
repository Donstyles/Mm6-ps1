## Heroes and party story 002 (TR-party-004, TR-party-007, TR-party-010's arithmetic): each GDD
## formula is a pure static function on `PartyFormulas`, pinned by a table of the GDD's examples
## and boundaries (Formulas 1 to 6; AC-06, AC-13, AC-16 arithmetic half; ADR-0018 Decision 1).
## No module, no tree, no fake. The numbers are the GDD's own worked values.
extends "res://tests/support/test_case.gd"


# ---- formula 1: the final value in whole steps --------------------------------------------

func test_final_in_steps_holds_formula_1s_table() -> void:
	# [base_steps, flat_steps, pct_total, expected steps, what]
	var table: Array = [
		[18, 3, -10, 19, "Corm's Brawn: 21 x 90 = 1,890, 18.9 rounds to 19"],
		[500, 0, 30, 650, "a speed of 5.00 held as 500 hundredths, +30%: 6.50"],
		[35, 0, 30, 46, "45.5, a true half step, rounds up"],
		[37, 0, -50, 19, "18.5 rounds up"],
		[18, 0, -100, 0, "percent -100: multiplier 0"],
		[18, 0, -250, 0, "percent -250: multiplier held at 0"],
		[5, -9, 0, 0, "base + flat below zero: product held at 0"],
		[5, -9, -250, 0, "negative sum and negative multiplier never come out positive"],
		[0, 0, 50, 0, "a base of 0: a percent does nothing"],
		[0, 10, 0, 10, "a base of 0: a flat still adds"],
		[18, 0, 0, 18, "no modifiers: the base"],
	]
	for row: Array in table:
		assert_eq(PartyFormulas.final_in_steps(row[0], row[1], row[2]), row[3], row[4])


func test_final_in_steps_rounds_a_half_up_and_just_under_a_half_down() -> void:
	assert_eq(PartyFormulas.final_in_steps(1, 0, -50), 1, "0.5 rounds up to 1")
	assert_eq(PartyFormulas.final_in_steps(1, 0, -51), 0, "0.49 rounds down to 0")
	assert_eq(PartyFormulas.final_in_steps(3, 0, -50), 2, "1.5 rounds up to 2")
	assert_eq(PartyFormulas.final_in_steps(99, 0, -49), 50, "50.49 rounds down to 50")


func test_the_callers_clamp_turns_0_steps_into_1_for_an_attribute() -> void:
	var steps: int = PartyFormulas.final_in_steps(18, 0, -100)

	assert_eq(clampi(steps, 1, 99), 1, "the owner's clamp to stat_min, not the formula's")


func test_final_in_steps_at_rule_13s_extremes_stays_whole_with_no_overflow() -> void:
	assert_eq(PartyFormulas.final_in_steps(0, 127872, 64000), 127872 * 641, "127,872 x 64,100 / 100")
	assert_eq(PartyFormulas.final_in_steps(0, 127872, -12800), 0, "multiplier held at 0")
	assert_eq(PartyFormulas.final_in_steps(0, -127872, 64000), 0, "a negative sum held at 0")
	assert_eq(typeof(PartyFormulas.final_in_steps(0, 127872, 64000)), TYPE_INT)


# ---- formula 2: edge ----------------------------------------------------------------------

func test_edge_with_baseline_10_and_step_4_holds_formula_2s_table() -> void:
	var finals: Array[int] = [1, 2, 5, 6, 9, 10, 13, 14, 17, 18, 19, 21, 50, 53, 98, 99]
	var edges: Array[int] = [-3, -2, -2, -1, -1, 0, 0, 1, 1, 2, 2, 2, 10, 10, 22, 22]
	for i: int in finals.size():
		assert_eq(PartyFormulas.edge(finals[i], 10, 4), edges[i], "final %d" % finals[i])


func test_edge_rounds_down_not_toward_zero() -> void:
	assert_eq(PartyFormulas.edge(9, 10, 4), -1, "floor(-0.25) is -1, not 0")
	assert_eq(PartyFormulas.edge(7, 10, 4), -1, "the edge 0 band is 10 to 13 only")


func test_edge_at_attr_step_1_and_6() -> void:
	var table: Array = [[1, 1, -9], [99, 1, 89], [10, 1, 0], [1, 6, -2], [4, 6, -1], [3, 6, -2], [15, 6, 0], [16, 6, 1], [99, 6, 14]]
	for row: Array in table:
		assert_eq(PartyFormulas.edge(row[0], 10, row[1]), row[2], "final %d step %d" % [row[0], row[1]])


# ---- formulas 3 and 4: the two limit bases ------------------------------------------------

func test_max_health_base_holds_formula_3s_examples() -> void:
	assert_eq(PartyFormulas.max_health_base(44, 16, 4), 108, "Aldith the Warden at Grit 16")
	assert_eq(PartyFormulas.max_health_base(44, 1, 4), 48, "Warden at Grit 1")
	assert_eq(PartyFormulas.max_health_base(44, 99, 4), 440, "Warden at Grit 99")
	assert_eq(PartyFormulas.max_health_base(18, 1, 2), 20, "Scrivener at Grit 1")


func test_max_health_base_of_the_six_starting_spreads() -> void:
	# [base_health, starting Grit, health per Grit] of rule 3's two tables.
	var callings: Array = [[44, 16, 4], [36, 14, 4], [30, 11, 3], [28, 12, 3], [24, 12, 3], [18, 9, 2]]
	var expected: Array[int] = [108, 92, 63, 64, 60, 36]
	for i: int in callings.size():
		assert_eq(PartyFormulas.max_health_base(callings[i][0], callings[i][1], callings[i][2]), expected[i], "calling %d" % i)


func test_max_mana_base_holds_formula_4s_examples() -> void:
	assert_eq(PartyFormulas.max_mana_base(12, 18, 3, true), 66, "Tobin the Scrivener at Wits 18")
	assert_eq(PartyFormulas.max_mana_base(12, 1, 3, true), 15, "Scrivener at Wits 1")
	assert_eq(PartyFormulas.max_mana_base(12, 99, 3, true), 309, "Scrivener at Wits 99")


func test_max_mana_base_of_the_six_starting_spreads() -> void:
	# [base_mana, starting casting attribute, mana per point, casts]
	var callings: Array = [[0, 9, 0, false], [0, 8, 0, false], [0, 10, 0, false], [6, 13, 1, true], [10, 17, 2, true], [12, 18, 3, true]]
	var expected: Array[int] = [0, 0, 0, 19, 44, 66]
	for i: int in callings.size():
		var row: Array = callings[i]
		assert_eq(PartyFormulas.max_mana_base(row[0], row[1], row[2], row[3]), expected[i], "calling %d" % i)


func test_a_calling_that_does_not_cast_has_a_mana_base_of_0_whatever_its_numbers() -> void:
	assert_eq(PartyFormulas.max_mana_base(12, 18, 3, false), 0)
	assert_eq(PartyFormulas.max_mana_base(40, 99, 5, false), 0)


# ---- formula 5: the health band -----------------------------------------------------------

func test_health_band_with_grave_25_and_hurt_50_holds_formula_5s_example() -> void:
	var table: Array = [
		[55, 108, PartyStats.Band.WHOLE, "5,500 is above 5,400"],
		[54, 108, PartyStats.Band.HURT, "5,400 is not above 5,400"],
		[28, 108, PartyStats.Band.HURT, "2,800 is above 2,700"],
		[27, 108, PartyStats.Band.GRAVE, "2,700 is not above 2,700"],
		[0, 108, PartyStats.Band.DOWN, "health 0"],
		[108, 108, PartyStats.Band.WHOLE, "full"],
		[1, 1, PartyStats.Band.WHOLE, "a limit of 1: health 1 is Whole"],
		[1, 2, PartyStats.Band.HURT, "a limit of 2: health 1 is Hurt, no Grave band"],
		[1, 3, PartyStats.Band.HURT, "a limit of 3: health 1 is Hurt, no Grave band"],
		[0, 1, PartyStats.Band.DOWN, "a limit of 1 at 0"],
	]
	for row: Array in table:
		assert_eq(PartyFormulas.health_band(row[0], row[1], 25, 50), row[2], row[3])


func test_health_band_at_the_ends_of_grave_pct_and_hurt_pct() -> void:
	# [health, grave_pct, hurt_pct, band] on a limit of 100.
	var table: Array = [
		[10, 10, 40, PartyStats.Band.GRAVE], [11, 10, 40, PartyStats.Band.HURT],
		[40, 10, 40, PartyStats.Band.HURT], [41, 10, 40, PartyStats.Band.WHOLE],
		[40, 40, 75, PartyStats.Band.GRAVE], [41, 40, 75, PartyStats.Band.HURT],
		[75, 40, 75, PartyStats.Band.HURT], [76, 40, 75, PartyStats.Band.WHOLE],
		[10, 10, 75, PartyStats.Band.GRAVE], [75, 10, 75, PartyStats.Band.HURT],
	]
	for row: Array in table:
		assert_eq(PartyFormulas.health_band(row[0], 100, row[1], row[2]), row[3], "health %d grave %d hurt %d" % [row[0], row[1], row[2]])


# ---- formula 6: the amount applied to a pool ----------------------------------------------

func test_applied_holds_formula_6s_table() -> void:
	assert_eq(PartyFormulas.applied(30, 100, 108), 78, "health 30 of 108 healed by 100")
	assert_eq(PartyFormulas.applied(30, -45, 108), -30, "health 30 harmed by 45; 15 are gone")
	assert_eq(PartyFormulas.applied(108, 5, 108), 0, "a full pool added to")
	assert_eq(PartyFormulas.applied(0, -10, 108), 0, "a pool of 0 harmed")
	assert_eq(PartyFormulas.applied(30, 10, 108), 10, "inside the pool: all of it")


func test_applied_with_a_pool_limit_of_0_is_0_for_any_amount() -> void:
	for amount: int in [-999, -1, 1, 999]:
		assert_eq(PartyFormulas.applied(0, amount, 0), 0, "amount %d" % amount)

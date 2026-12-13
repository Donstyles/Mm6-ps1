## Hits story 004 (TR-hits-010): formulas 3 and 4 make a blow glancing, solid or telling, and a
## strike that does not roll quality is solid with no draw (GDD rules 5, 15; AC-23, AC-24;
## ADR-0018 Decision 5; ADR-0005 Decision 7). Knobs at the GDD's starting values.
extends "res://tests/support/test_case.gd"


func _lean(keenness: int, slip: int, edge_striker: int, edge_receiver: int, strike_lean: int) -> int:
	return HitsRules.lean(keenness, slip, edge_striker, edge_receiver, strike_lean, HitsStrikes.tuning())


## Formula 4 with one roll supplied; returns the quality and checks one draw was made.
func _quality_on(roll: int, lean: int) -> HitResult.Quality:
	var chance: FixedChance = FixedChance.new()
	chance.ints = [roll]
	var account: HitAccount = HitAccount.new()
	var quality: HitResult.Quality = HitsRules.quality(lean, true, false, HitsStrikes.tuning(), chance, account)
	assert_eq(chance.ints_drawn, 1, "one number drawn for quality")
	assert_eq(account.quality_roll, roll, "the roll is written into the account")
	return quality


func test_ac23_best_lean_is_40_and_55_solid_56_telling() -> void:
	var lean: int = _lean(100, -100, 0, 0, 0)
	assert_eq(lean, 40)
	assert_eq(_quality_on(55, lean), HitResult.Quality.SOLID)
	assert_eq(_quality_on(56, lean), HitResult.Quality.TELLING)


func test_ac23_worst_lean_is_minus_40_and_60_glancing_61_solid() -> void:
	var lean: int = _lean(-100, 100, 0, 0, 0)
	assert_eq(lean, -40)
	assert_eq(_quality_on(60, lean), HitResult.Quality.GLANCING)
	assert_eq(_quality_on(61, lean), HitResult.Quality.SOLID)


func test_ac23_fortune_edge_3_against_0_leans_6() -> void:
	assert_eq(_lean(0, 0, 3, 0, 0), 6)
	assert_eq(_lean(0, 0, 0, 3, 0), -6, "the receiver's edge leans the other way")


func test_formula3_worked_example() -> void:
	# Wenna (keenness 4, Fortune edge 0) on a wolf (slip 8, edge 0) with a blade of lean 0.
	assert_eq(_lean(4, 8, 0, 0, 0), -4)
	assert_eq(_lean(12, 8, 0, 0, 0), 4)


func test_formula3_adds_the_strike_lean_and_holds_to_lean_limit() -> void:
	assert_eq(_lean(0, 0, 0, 0, 25), 25)
	assert_eq(_lean(30, 0, 0, 0, 25), 40, "held at lean_limit")
	assert_eq(_lean(-30, 0, 0, 0, -25), -40, "held at -lean_limit")
	var narrow: HitsTuning = HitsStrikes.tuning({"lean_limit": 20})
	assert_eq(HitsRules.lean(30, 0, 0, 0, 0, narrow), 20, "lean_limit is the knob's")


func test_formula4_worked_example_lean_minus_4() -> void:
	assert_eq(_quality_on(24, -4), HitResult.Quality.GLANCING)
	assert_eq(_quality_on(25, -4), HitResult.Quality.SOLID)
	assert_eq(_quality_on(99, -4), HitResult.Quality.SOLID)
	assert_eq(_quality_on(100, -4), HitResult.Quality.TELLING)


func test_formula4_reads_its_lines_from_the_knobs() -> void:
	var tuning: HitsTuning = HitsStrikes.tuning({"glance_line": 10, "telling_line": 90})
	var chance: FixedChance = FixedChance.new()
	chance.ints = [10, 11, 90, 91]
	var account: HitAccount = HitAccount.new()
	assert_eq(HitsRules.quality(0, true, false, tuning, chance, account), HitResult.Quality.GLANCING)
	assert_eq(HitsRules.quality(0, true, false, tuning, chance, account), HitResult.Quality.SOLID)
	assert_eq(HitsRules.quality(0, true, false, tuning, chance, account), HitResult.Quality.SOLID)
	assert_eq(HitsRules.quality(0, true, false, tuning, chance, account), HitResult.Quality.TELLING)


func test_ac24_a_strike_that_does_not_roll_is_solid_with_no_draw() -> void:
	var chance: FixedChance = FixedChance.new()
	chance.ints = [1]
	var account: HitAccount = HitAccount.new()
	var quality: HitResult.Quality = HitsRules.quality(-40, false, false, HitsStrikes.tuning(), chance, account)
	assert_eq(quality, HitResult.Quality.SOLID)
	assert_eq(chance.ints_drawn, 0, "no number drawn for quality")
	assert_eq(chance.floats_drawn, 0)
	assert_eq(account.quality_roll, 0, "0 when not rolled")


func test_an_open_receiver_is_told_with_no_draw_for_story_008() -> void:
	# The parameter story 008 drives: open is telling whatever the lean, and draws nothing.
	var chance: FixedChance = FixedChance.new()
	var account: HitAccount = HitAccount.new()
	assert_eq(HitsRules.quality(-40, true, true, HitsStrikes.tuning(), chance, account), HitResult.Quality.TELLING)
	assert_eq(chance.ints_drawn, 0)
	assert_eq(account.quality_roll, 0)

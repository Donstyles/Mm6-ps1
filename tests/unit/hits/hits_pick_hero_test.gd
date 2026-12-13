## Hits story 006 (TR-hits-009): a blow on `one` goes to a covering Standing hero first, else to
## any Standing hero, each as likely; one number is drawn whenever at least one hero can be
## chosen, one included, and none when none can; a blow on `all` ignores cover (GDD rule 14,
## formula 2; AC-21, AC-60; ruling R99; ADR-0018 Decisions 5 and 6; ADR-0005 Decision 7).
## The file name is ADR-0018 Decision 5's.
extends "res://tests/support/test_case.gd"

## The first party's slots, in slot order (Heroes and party; Hits AC-41's order).
const ALDITH: int = 0
const CORM: int = 1
const WENNA: int = 2
const TOBIN: int = 3
## Rule 14's "100 blows" (AC-21).
const BLOWS: int = 100
## AC-60's "source of chance started at a fixed number": any fixed seed will do.
const SEED: int = 7
## The draw read after the choice to see where the stream stands: formula 4's roll.
const QUALITY_LOW: int = HitsRules.QUALITY_ROLL_LOW
const QUALITY_HIGH: int = HitsRules.QUALITY_ROLL_HIGH


func _slots(values: Array) -> Array[int]:
	var out: Array[int] = []
	out.assign(values)
	return out


## The covering slots as Hits reads them: through the base, into an array it owns.
func _covering(cover: CoverSource) -> Array[int]:
	var out: Array[int] = [WENNA]
	cover.covering(out)
	return out


## A chance source holding `count` numbers that walk 0 to `candidates` - 1 in turn.
func _walking_chance(candidates: int, count: int) -> FixedChance:
	var chance: FixedChance = FixedChance.new()
	for at: int in count:
		chance.ints.append(at % candidates)
	return chance


## Lets `BLOWS` blows fall on `one`; returns how many fell on each slot.
func _fall(standing: Array[int], covering: Array[int], candidates: int) -> Array[int]:
	var chance: FixedChance = _walking_chance(candidates, BLOWS)
	var taken: Array[int] = [0, 0, 0, 0]
	for blow: int in BLOWS:
		var slot: int = HitsRules.pick_hero(standing, covering, chance)
		assert_ne(slot, -1, "a Standing hero takes it")
		taken[slot] += 1
	assert_eq(chance.ints_drawn, BLOWS, "one number a blow")
	return taken


func test_the_fake_fills_the_callers_array_in_slot_order_after_clearing_it() -> void:
	var cover: FixedCover = FixedCover.new()
	cover.slots = _slots([ALDITH, CORM])
	assert_eq(_covering(cover), _slots([ALDITH, CORM]))
	assert_eq(cover.asks, 1)


func test_ac21_every_blow_on_one_falls_on_covering_aldith() -> void:
	var cover: FixedCover = FixedCover.new()
	cover.slots = _slots([ALDITH])
	var taken: Array[int] = _fall(_slots([ALDITH, CORM, WENNA, TOBIN]), _covering(cover), 1)
	assert_eq(taken, _slots([BLOWS, 0, 0, 0]))


func test_ac21_aldith_down_the_blows_fall_on_the_other_three() -> void:
	var cover: FixedCover = FixedCover.new()
	cover.slots = _slots([ALDITH])
	var taken: Array[int] = _fall(_slots([CORM, WENNA, TOBIN]), _covering(cover), 3)
	assert_eq(taken[ALDITH], 0, "a Down hero's cover counts for nothing")
	assert_true(taken[CORM] > 0 and taken[WENNA] > 0 and taken[TOBIN] > 0, "each of the three is chosen")
	assert_eq(taken[CORM] + taken[WENNA] + taken[TOBIN], BLOWS)


func test_ac21_aldith_and_corm_covering_take_every_blow_between_them() -> void:
	var cover: FixedCover = FixedCover.new()
	cover.slots = _slots([ALDITH, CORM])
	var taken: Array[int] = _fall(_slots([ALDITH, CORM, WENNA, TOBIN]), _covering(cover), 2)
	assert_eq(taken[WENNA] + taken[TOBIN], 0)
	assert_eq(taken[ALDITH], BLOWS / 2, "drawn between the two")
	assert_eq(taken[CORM], BLOWS / 2)


func test_ac21_a_blow_on_all_ignores_cover_and_draws_nothing() -> void:
	var cover: FixedCover = FixedCover.new()
	cover.slots = _slots([ALDITH])
	var chance: FixedChance = FixedChance.new()
	var out: Array[int] = [ALDITH]
	HitsRules.heroes_struck(Strike.FallsOn.ALL, _slots([ALDITH, CORM, WENNA, TOBIN]), _covering(cover), chance, out)
	assert_eq(out, _slots([ALDITH, CORM, WENNA, TOBIN]), "every Standing hero, in slot order")
	HitsRules.heroes_struck(Strike.FallsOn.ALL, _slots([CORM, TOBIN]), _covering(cover), chance, out)
	assert_eq(out, _slots([CORM, TOBIN]), "the Down are left out, nobody twice")
	assert_eq(chance.ints_drawn, 0, "no number drawn for a blow on all")


func test_a_blow_on_one_falls_on_the_hero_pick_hero_chose() -> void:
	var chance: FixedChance = FixedChance.new()
	chance.ints = [2]
	var out: Array[int] = []
	HitsRules.heroes_struck(Strike.FallsOn.ONE, _slots([ALDITH, CORM, WENNA, TOBIN]), _slots([]), chance, out)
	assert_eq(out, _slots([WENNA]))
	assert_eq(chance.ints_drawn, 1)


func test_ac60_only_corm_standing_takes_it_and_one_number_is_drawn_before_quality_and_harm() -> void:
	var cover: FixedCover = FixedCover.new()
	var chance: FixedChance = FixedChance.new()
	chance.ints = [0, 50, 17]
	var slot: int = HitsRules.pick_hero(_slots([CORM]), _covering(cover), chance)
	assert_eq(slot, CORM)
	assert_eq(chance.ints_drawn, 1, "exactly one number for the choice, also with one candidate")
	# The hit's next two draws are quality's and harm's, in that order (ADR-0018 Decision 5).
	var account: HitAccount = HitAccount.new()
	var tuning: HitsTuning = HitsStrikes.tuning()
	var quality: HitResult.Quality = HitsRules.quality(0, true, false, tuning, chance, account)
	assert_eq(account.quality_roll, 50, "quality took the second number")
	var blow: Strike = HitsStrikes.reach()
	blow.harm_low = 10
	blow.harm_high = 20
	HitsRules.harm(blow, HitsStrikes.kinds()[HitsStrikes.KIND], 0, quality, 0, 0, tuning, chance, account, HitResult.new())
	assert_eq(account.harm_rolled, 17, "harm took the third")
	assert_eq(chance.ints_drawn, 3)


func test_ac60_only_corm_covering_takes_it_and_one_number_is_still_drawn() -> void:
	var cover: FixedCover = FixedCover.new()
	cover.slots = _slots([CORM])
	var chance: FixedChance = FixedChance.new()
	assert_eq(HitsRules.pick_hero(_slots([ALDITH, CORM, WENNA, TOBIN]), _covering(cover), chance), CORM)
	assert_eq(chance.ints_drawn, 1)


func test_ac60_no_hero_standing_touches_nobody_and_draws_nothing() -> void:
	var cover: FixedCover = FixedCover.new()
	cover.slots = _slots([ALDITH])
	var chance: FixedChance = FixedChance.new()
	assert_eq(HitsRules.pick_hero(_slots([]), _covering(cover), chance), -1)
	assert_eq(chance.ints_drawn, 0, "the source has not moved on")
	var out: Array[int] = [CORM]
	HitsRules.heroes_struck(Strike.FallsOn.ONE, _slots([]), _covering(cover), chance, out)
	assert_true(out.is_empty(), "the party is not touched")
	HitsRules.heroes_struck(Strike.FallsOn.ALL, _slots([]), _covering(cover), chance, out)
	assert_true(out.is_empty())
	assert_eq(chance.ints_drawn, 0)


func test_the_draw_is_over_the_candidates_from_0() -> void:
	# Two covering among four Standing: the number picks the second covering slot, not slot 1.
	var chance: FixedChance = FixedChance.new()
	chance.ints = [1]
	assert_eq(HitsRules.pick_hero(_slots([ALDITH, CORM, WENNA, TOBIN]), _slots([CORM, TOBIN]), chance), TOBIN)
	chance = FixedChance.new()
	chance.ints = [1]
	assert_eq(HitsRules.pick_hero(_slots([ALDITH, WENNA, TOBIN]), _slots([]), chance), WENNA)


func test_formula2_odds_of_each_hero() -> void:
	var four: Array[int] = _slots([ALDITH, CORM, WENNA, TOBIN])
	var none: Array[int] = _slots([])
	assert_eq(HitsRules.hero_chance(WENNA, four, none), 0.25, "all four stand, nobody covers")
	assert_eq(HitsRules.hero_chance(ALDITH, _slots([CORM, WENNA, TOBIN]), none), 0.0, "Aldith Down")
	assert_almost_eq(HitsRules.hero_chance(CORM, _slots([CORM, WENNA, TOBIN]), none), 1.0 / 3.0, 0.0001)
	assert_eq(HitsRules.hero_chance(CORM, four, _slots([CORM])), 1.0, "Corm covers")
	assert_eq(HitsRules.hero_chance(TOBIN, four, _slots([CORM])), 0.0)
	assert_eq(HitsRules.hero_chance(CORM, _slots([CORM]), none), 1.0, "only Corm stands")
	assert_eq(HitsRules.hero_chance(ALDITH, four, _slots([ALDITH, CORM])), 0.5, "two cover")
	assert_eq(HitsRules.hero_chance(WENNA, _slots([CORM, WENNA]), _slots([ALDITH])), 0.5,
			"a Down hero's cover counts for nothing")


## The real stream (ADR-0005 Decision 7), refilled from `SEED`.
func _seeded() -> SeededChance:
	var chance: SeededChance = SeededChance.new(NullLog.new())
	chance.refill(SEED)
	return chance


func test_ac60_on_the_real_stream_one_standing_hero_moves_it_as_far_as_two() -> void:
	var one: SeededChance = _seeded()
	var two: SeededChance = _seeded()
	var none: SeededChance = _seeded()
	var untouched: SeededChance = _seeded()
	assert_eq(HitsRules.pick_hero(_slots([CORM]), _slots([]), one), CORM)
	HitsRules.pick_hero(_slots([ALDITH, CORM]), _slots([]), two)
	assert_eq(HitsRules.pick_hero(_slots([]), _slots([]), none), -1)
	var after_one: int = one.next_int(QUALITY_LOW, QUALITY_HIGH)
	assert_eq(after_one, two.next_int(QUALITY_LOW, QUALITY_HIGH),
			"the same place after one candidate as after two")
	assert_eq(none.next_int(QUALITY_LOW, QUALITY_HIGH), untouched.next_int(QUALITY_LOW, QUALITY_HIGH),
			"no candidate, no draw")


func test_on_the_real_stream_a_fixed_harm_strike_takes_its_draw() -> void:
	var fixed: SeededChance = _seeded()
	var ranged: SeededChance = _seeded()
	var kind: HarmKind = HitsStrikes.kinds()[HitsStrikes.KIND]
	var tuning: HitsTuning = HitsStrikes.tuning()
	var blow: Strike = HitsStrikes.reach()
	blow.harm_low = HitsStrikes.HARM
	blow.harm_high = HitsStrikes.HARM
	assert_eq(HitsRules.harm(blow, kind, 0, HitResult.Quality.SOLID, 0, 0, tuning, fixed, HitAccount.new(),
			HitResult.new()), HitsStrikes.HARM)
	var wide: Strike = HitsStrikes.reach()
	wide.harm_low = HitsStrikes.HARM
	wide.harm_high = HitsStrikes.HARM * 2
	HitsRules.harm(wide, kind, 0, HitResult.Quality.SOLID, 0, 0, tuning, ranged, HitAccount.new(), HitResult.new())
	assert_eq(fixed.next_int(QUALITY_LOW, QUALITY_HIGH), ranged.next_int(QUALITY_LOW, QUALITY_HIGH),
			"low equal to high still moves the stream by one")

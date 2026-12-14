## Creature behaviour story 101: `ActivityRules`, the pure rules of ADR-0020 Decisions 5 and 6 over
## plain arrays: the quiet test, the candidate test, the ranking and the tier cut (ADR-0018
## Decision 1's rule form). ADR-0020 Validation 6 and 7; creature-behaviour rules 3 and 4.
## No file is read; every fixture is built here from named figures.
extends "res://tests/support/test_case.gd"

## `activity_settle_max` (story 107) at `place_pieces_max`: more pieces than any fixture here
## reaches, so a recompute job settles whole and cuts in the frame it starts.
const SETTLE_WHOLE: int = CreaturesSchema.PLACE_PIECES_MAX
## ADR-0013's `creatures_active_max` and `creatures_still_max`: 24 each (ADR-0020 Decision 5).
const ACTIVE_MAX: int = 24
const STILL_MAX: int = 24
## The 40 candidates of ADR-0020 Validation 7.
const FIXTURE_SIZE: int = 40
## A stride coprime with 40, to feed the fixture in another order with no chance.
const STRIDE: int = 7
## ADR-0020 Decision 6: `sense_reach` of a fixture kind, and the party's longest shot.
const REACH: float = 20.0
const SHOT_RANGE: float = 30.0
## `activity_interval` steps, and the AC's 1.9 s and 0.1 s.
const STEP: float = 0.25
const NEARLY: float = 1.9
const REST: float = 0.1

const A: int = ActivityRules.Tier.ACTIVE
const S: int = ActivityRules.Tier.STILL
const D: int = ActivityRules.Tier.DORMANT

## Story 110: today's heap sort and seven-key comparison, kept as the reference the packed rank is
## compared with.
const RankReference: GDScript = preload("res://tests/support/activity_rank_reference.gd")


func _knobs() -> ActivityKnobs:
	return ActivityKnobs.from_row({
		"activity_interval": 0.25,
		"activity_margin": 8.0,
		"route_reach_max": 150.0,
		"demote_delay": 2.0,
		"floor_gap": 2.5,
		"activity_settle_max": SETTLE_WHOLE,
	})


# One row: placement, quiet, candidate, first band, route cost, distance, tier.
func _rows(spec: Array) -> ActivityRows:
	var rows: ActivityRows = ActivityRows.new()
	rows.resize(spec.size())
	for i: int in spec.size():
		var r: Array = spec[i]
		rows.placement[i] = r[0]
		rows.quiet[i] = 1 if r[1] else 0
		rows.candidate[i] = 1 if r[2] else 0
		rows.first_band[i] = 1 if r[3] else 0
		rows.route_cost[i] = r[4]
		rows.distance[i] = r[5]
		rows.tier[i] = r[6]
	return rows


# Ranks `rows` by `ActivityRules.rank` with a keys array of its own, and checks the order against
# the story 109 rank kept as the reference (story 110): every fixture that ranks compares.
func _order(rows: ActivityRows) -> PackedInt32Array:
	var order: PackedInt32Array = PackedInt32Array()
	order.resize(rows.size())
	var keys: PackedInt64Array = PackedInt64Array()
	ActivityRules.rank(rows, order, -1, keys)
	assert_eq(order, RankReference.order_of(rows), "the packed rank gives the reference order")
	return order


func _placements_in(rows: ActivityRows, order: PackedInt32Array) -> Array[int]:
	var out: Array[int] = []
	for index: int in order:
		out.append(rows.placement[index])
	return out


func _cut(rows: ActivityRows, dt: float, active_max: int = ACTIVE_MAX, still_max: int = STILL_MAX) -> void:
	ActivityRules.cut_tiers(rows, _order(rows), dt, active_max, still_max, _knobs())


# --- The quiet test (ADR-0020 Decision 5) ---

func test_quiet_only_when_all_five_hold() -> void:
	assert_true(ActivityRules.is_quiet(true, true, true, false, false), "Unaware, Free, on the ground, no path, no mark")
	assert_false(ActivityRules.is_quiet(false, true, true, false, false), "mind not Unaware")
	assert_false(ActivityRules.is_quiet(true, false, true, false, false), "hand not Free")
	assert_false(ActivityRules.is_quiet(true, true, false, false, false), "not on the ground")
	assert_false(ActivityRules.is_quiet(true, true, true, true, false), "in the path queue")
	assert_false(ActivityRules.is_quiet(true, true, true, false, true), "a mark with a running clock")


# --- The candidate test (ADR-0020 Decision 6) ---

func test_sense_reach_is_the_largest_of_the_four_ranges() -> void:
	assert_eq(ActivityRules.sense_reach(18.0, 8.0, 3.0, 12.0), 18.0)
	assert_eq(ActivityRules.sense_reach(10.0, 25.0, 3.0, 12.0), 25.0)
	assert_eq(ActivityRules.sense_reach(10.0, 8.0, 30.0, 12.0), 30.0)
	assert_eq(ActivityRules.sense_reach(10.0, 8.0, 3.0, 40.0), 40.0)


func test_a_route_candidate_needs_sense_distance_and_a_route_within_reach() -> void:
	var knobs: ActivityKnobs = _knobs()
	var edge: float = REACH + knobs.activity_margin
	assert_true(ActivityRules.is_candidate(edge, REACH, knobs.route_reach_max, false, SHOT_RANGE, knobs), "route at the max, distance at the edge")
	assert_false(ActivityRules.is_candidate(edge + 0.01, REACH, 10.0, false, SHOT_RANGE, knobs), "past sense distance")
	assert_false(ActivityRules.is_candidate(10.0, REACH, knobs.route_reach_max + 0.01, false, SHOT_RANGE, knobs), "route past route_reach_max")
	assert_false(ActivityRules.is_candidate(10.0, REACH, ActivityRules.NO_ROUTE, false, SHOT_RANGE, knobs), "no route, no sight")


func test_a_sight_candidate_needs_the_eye_row_and_the_larger_of_reach_and_shot() -> void:
	var knobs: ActivityKnobs = _knobs()
	var none: float = ActivityRules.NO_ROUTE
	# Shot 30 above reach 20; sense distance 28: within both.
	assert_true(ActivityRules.is_candidate(REACH + knobs.activity_margin, REACH, none, true, SHOT_RANGE, knobs), "in the row, within the shot")
	assert_false(ActivityRules.is_candidate(REACH, REACH, none, false, SHOT_RANGE, knobs), "out of the row")
	# Shot 5 under reach 20: reach is the larger, so 20 holds and 20.01 does not.
	assert_true(ActivityRules.is_candidate(REACH, REACH, none, true, 5.0, knobs), "within reach, the larger")
	assert_false(ActivityRules.is_candidate(REACH + 0.01, REACH, none, true, 5.0, knobs), "past both reach and shot")
	# A long shot never lifts sense distance.
	assert_false(ActivityRules.is_candidate(REACH + knobs.activity_margin + 0.01, REACH, none, true, 100.0, knobs), "past sense distance")


func test_the_first_band_is_route_and_sight_or_sight_with_an_act_that_reaches() -> void:
	assert_true(ActivityRules.in_first_band(true, true, false))
	assert_true(ActivityRules.in_first_band(false, true, true), "an archer on a wall")
	assert_false(ActivityRules.in_first_band(true, false, true), "route alone")
	assert_false(ActivityRules.in_first_band(false, true, false), "sight alone, no act reaching")


# --- The ranking (ADR-0020 Decision 6 step 3) ---

func test_the_ranking_keys_fall_in_their_fixed_order() -> void:
	# placement, quiet, candidate, first band, route cost, distance, tier
	var rows: ActivityRows = _rows([
		[1, true, true, false, 10.0, 5.0, D],   # route only, cost 10
		[2, true, true, true, 40.0, 9.0, D],    # first band beats any cost
		[3, false, false, false, ActivityRules.NO_ROUTE, 90.0, A],  # not quiet: first whatever
		[4, true, true, false, 10.0, 4.0, D],   # same cost as 1, nearer
		[5, true, true, false, 10.0, 4.0, D],   # tie with 4: placement
		[6, true, false, false, ActivityRules.NO_ROUTE, 1.0, D],  # not a candidate: last
	])
	assert_eq(_placements_in(rows, _order(rows)), [3, 2, 4, 5, 1, 6])


func test_forty_candidates_rank_and_cut_the_same_in_any_order() -> void:
	var spec: Array = []
	for i: int in FIXTURE_SIZE:
		# Ties by design: 4 costs, 3 distances, 1 in 5 in the first band, 2 not quiet.
		var placement: int = 100 + ((i * 13) % FIXTURE_SIZE)
		spec.append([placement, i % 20 != 3, true, i % 5 == 0, float(10 * (i % 4)), float(i % 3), D])
	var reference: Dictionary = {}
	var reference_order: Array[int] = []
	for feed: int in 3:
		var fed: Array = []
		for k: int in FIXTURE_SIZE:
			match feed:
				0: fed.append(spec[k])
				1: fed.append(spec[FIXTURE_SIZE - 1 - k])
				_: fed.append(spec[(k * STRIDE) % FIXTURE_SIZE])
		var rows: ActivityRows = _rows(fed)
		var order: Array[int] = _placements_in(rows, _order(rows))
		_cut(rows, STEP)
		var tiers: Dictionary = {}
		for k: int in FIXTURE_SIZE:
			tiers[rows.placement[k]] = rows.tier[k]
		if feed == 0:
			reference = tiers
			reference_order = order
			continue
		assert_eq(order, reference_order, "feed %d ranks the same" % feed)
		assert_eq(tiers, reference, "feed %d cuts the same" % feed)
	var counts: Array[int] = [0, 0, 0]
	for placement: int in reference:
		counts[reference[placement]] += 1
	assert_eq(counts, [ACTIVE_MAX, FIXTURE_SIZE - ACTIVE_MAX, 0], "from Dormant: 24 Active, the other 16 Still")


# --- Story 110: the packed rank against the reference -----------------------------------------

## Rows of the arithmetic fixture: many ties on every key, no chance.
const MIXED_SIZE: int = 97
## A float32 step far under the rank's quantum (1/1024 m): two figures this close share a code.
const UNDER_QUANTUM: float = 1.0 / 65536.0


# `rows` ranked by the packed rank, in `feeds` orders of the same rows (as given, reversed, by a
# stride), each against the reference; returns the placements of the first, best first.
func _ranks_as_reference(spec: Array) -> Array[int]:
	var first: Array[int] = []
	for feed: int in 3:
		var fed: Array = []
		for k: int in spec.size():
			match feed:
				0: fed.append(spec[k])
				1: fed.append(spec[spec.size() - 1 - k])
				_: fed.append(spec[(k * STRIDE) % spec.size()])
		var rows: ActivityRows = _rows(fed)
		var order: Array[int] = _placements_in(rows, _order(rows))
		if feed == 0:
			first = order
	return first


func test_ties_on_every_key_down_to_the_index_rank_as_the_reference() -> void:
	# placement, quiet, candidate, first band, route cost, distance, tier. Each pair ties on every
	# key above the one that parts it; the last two tie on all seven but the index.
	var spec: Array = [
		[7, true, true, true, 5.0, 2.0, D],
		[7, true, true, true, 5.0, 2.0, D],   # the same as the 1st: the index decides
		[6, true, true, true, 5.0, 2.0, D],   # parted from the 1st by placement
		[7, true, true, true, 5.0, 1.5, D],   # by distance
		[7, true, true, true, 4.5, 2.0, D],   # by route cost
		[7, true, true, false, 5.0, 2.0, D],  # by the first band
		[7, true, false, false, 5.0, 2.0, D], # by candidate
		[7, false, true, true, 5.0, 2.0, A],  # by quiet
		[7, false, true, true, 5.0, 2.0, A],  # the same as the 8th
		[7, true, false, false, ActivityRules.NO_ROUTE, INF, D],
		[7, true, false, false, ActivityRules.NO_ROUTE, INF, D],
	]

	var rows: ActivityRows = _rows(spec)
	var order: PackedInt32Array = _order(rows)

	assert_eq(Array(order), [7, 8, 4, 3, 2, 0, 1, 5, 6, 9, 10],
			"quiet, candidate, band, route, distance, placement, then the index")
	_ranks_as_reference(spec)


func test_no_route_ranks_after_every_large_finite_route_cost_as_the_reference() -> void:
	# Costs past any code the key can hold tie in their code; the exact pass parts them.
	var spec: Array = [
		[1, true, true, false, ActivityRules.NO_ROUTE, 3.0, D],
		[2, true, true, false, 3.4e38, 3.0, D],
		[3, true, true, false, 1.0e30, 3.0, D],
		[4, true, true, false, 1.0e9, 3.0, D],
		[5, true, true, false, 1.0e6, 3.0, D],
		[6, true, true, false, 65536.0, 3.0, D],
		[7, true, true, false, 150.0, 3.0, D],
		[8, true, true, false, ActivityRules.NO_ROUTE, 2.0, D],
		[9, true, true, false, ActivityRules.NO_ROUTE, 1.0e9, D],
		[10, true, true, false, ActivityRules.NO_ROUTE, INF, D],
		[11, true, true, false, 1.0e9, INF, D],
	]

	var placements: Array[int] = _ranks_as_reference(spec)

	assert_eq(placements, [7, 6, 5, 4, 11, 3, 2, 8, 1, 9, 10],
			"finite costs least first, NO_ROUTE last, distance parting the NO_ROUTE ones")


func test_figures_closer_than_the_quantum_rank_as_the_reference() -> void:
	# Pairs one float32 step apart or a fraction of the quantum apart share a code.
	var near: float = 10.0
	var spec: Array = [
		[1, true, true, false, near + UNDER_QUANTUM, 4.0, D],
		[2, true, true, false, near, 4.0 + UNDER_QUANTUM, D],
		[3, true, true, false, near, 4.0, D],
		[4, true, true, false, near + 2.0 * UNDER_QUANTUM, 4.0 - UNDER_QUANTUM, D],
		[5, true, true, false, 0.0, 0.0, D],
		[6, true, true, false, -0.0, UNDER_QUANTUM, D],
		[7, true, true, false, UNDER_QUANTUM, 0.0, D],
		[8, true, true, false, near, 4.0, D],
		[9, true, true, false, near - UNDER_QUANTUM, 4.0 + 1.0 / 1024.0, D],
	]

	var placements: Array[int] = _ranks_as_reference(spec)

	assert_eq(placements, [5, 6, 7, 9, 3, 8, 2, 1, 4],
			"the exact figures decide inside a code, then placement")


func test_a_mixed_crowd_with_ties_on_every_key_ranks_as_the_reference_in_any_order() -> void:
	var spec: Array = []
	for i: int in MIXED_SIZE:
		var route: float = ActivityRules.NO_ROUTE if i % 11 == 0 else float(i % 6) * 0.25 \
				+ float(i % 4) * UNDER_QUANTUM
		var distance: float = float(i % 5) + float(i % 3) * UNDER_QUANTUM
		spec.append([i % 13, i % 9 != 0, i % 7 != 0, i % 3 == 0, route, distance, D])

	var placements: Array[int] = _ranks_as_reference(spec)

	assert_eq(placements.size(), MIXED_SIZE, "every row ranked")


func test_a_keys_array_longer_than_the_count_ranks_only_the_count() -> void:
	var rows: ActivityRows = _rows([
		[3, true, true, false, 9.0, 1.0, D],
		[2, true, true, true, 9.0, 1.0, D],
		[1, false, false, false, ActivityRules.NO_ROUTE, 50.0, A],
		[9, true, true, true, 1.0, 1.0, D],   # past the count: not ranked
	])
	var keys: PackedInt64Array = PackedInt64Array()
	keys.resize(MIXED_SIZE)
	var order: PackedInt32Array = PackedInt32Array()
	order.resize(MIXED_SIZE)
	order.fill(-1)

	ActivityRules.rank(rows, order, 3, keys)
	var three: Array = Array(order.slice(0, 3))
	ActivityRules.rank(rows, order, 1, keys)
	var one: int = order[0]
	ActivityRules.rank(rows, order, 0, keys)

	assert_eq(three, [2, 1, 0], "three rows ranked, whatever the keys array held past them")
	assert_eq(order[3], -1, "nothing written past the count")
	assert_eq(keys.size(), MIXED_SIZE, "the keys array is not shrunk")
	assert_eq(one, 0, "one row: itself")


# --- The tier cut (ADR-0020 Decision 6 step 4; Validation 6) ---

func test_the_cut_fills_active_then_still_then_dormant() -> void:
	var spec: Array = []
	for i: int in 7:
		spec.append([i, true, true, false, float(i), 1.0, D])
	var rows: ActivityRows = _rows(spec)
	_cut(rows, STEP, 2, 3)
	assert_eq(Array(rows.tier), [A, A, S, S, S, D, D])


# Story 102 (ADR-0020 Decision 6, Validation 4): a quiet candidate by sight alone passes over the
# Active slots for a Still one, and leaves the Active slot to the next; one that is not quiet
# takes its rank's slot.
func test_a_quiet_sight_only_candidate_takes_a_still_slot_and_leaves_active_to_the_next() -> void:
	var rows: ActivityRows = _rows([
		[1, true, true, false, ActivityRules.NO_ROUTE, 1.0, D],
		[2, true, true, false, 50.0, 9.0, D],
		[3, false, true, false, ActivityRules.NO_ROUTE, 2.0, D],
	])
	rows.still_only[0] = 1
	rows.still_only[2] = 1
	_cut(rows, STEP, 3, 1)
	assert_eq(Array(rows.tier), [S, A, A], "sight alone: Still; the route one Active; not quiet: Active")


func test_a_quiet_creature_that_is_no_candidate_is_dormant_and_takes_no_slot() -> void:
	var rows: ActivityRows = _rows([
		[1, true, false, false, ActivityRules.NO_ROUTE, 1.0, D],
		[2, true, true, false, 50.0, 9.0, D],
	])
	_cut(rows, STEP, 1, 1)
	assert_eq(Array(rows.tier), [D, A])


func test_every_kind_of_not_quiet_keeps_its_tier_however_it_ranks() -> void:
	# Hunting, Returning, Fleeing (mind not Unaware), Telling (hand), falling (ground), marked.
	var kinds: Array = [
		["hunting", ActivityRules.is_quiet(false, true, true, false, false)],
		["returning", ActivityRules.is_quiet(false, true, true, false, false)],
		["fleeing", ActivityRules.is_quiet(false, true, true, false, false)],
		["telling", ActivityRules.is_quiet(true, false, true, false, false)],
		["falling", ActivityRules.is_quiet(true, true, false, false, false)],
		["marked", ActivityRules.is_quiet(true, true, true, false, true)],
	]
	for kind: Array in kinds:
		for start: int in [A, S]:
			# A better-ranked Hunting candidate holds the one Active slot and no Still slot is
			# given, so the creature under test is ranked to Dormant, below its tier.
			var rows: ActivityRows = _rows([
				[1, false, true, true, 1.0, 1.0, A],
				[3, kind[1], false, false, ActivityRules.NO_ROUTE, 99.0, start],
			])
			for step: int in 40:
				_cut(rows, STEP, 1, 0)
			assert_eq(rows.target[1], D, "%s is ranked below its tier" % kind[0])
			assert_eq(rows.tier[1], start, "%s keeps tier %d after 10 s" % [kind[0], start])


func test_a_quiet_creature_ranked_below_moves_down_at_demote_delay_and_not_before() -> void:
	var rows: ActivityRows = _rows([
		[1, true, true, true, 1.0, 1.0, S],
		[2, true, true, false, 90.0, 9.0, A],
	])
	_cut(rows, STEP, 1, 1)
	assert_eq(Array(rows.tier), [S, A], "first ranked below: the clock starts, no slot free")
	_cut(rows, NEARLY, 1, 1)
	assert_eq(rows.tier[1], A, "1.9 s below: still Active")
	_cut(rows, REST, 1, 1)
	assert_eq(Array(rows.tier), [A, S], "2.0 s below: down to Still, and the freed slot taken")


func test_the_clock_counts_only_while_quiet_and_below() -> void:
	var rows: ActivityRows = _rows([
		[1, true, true, true, 1.0, 1.0, S],
		[2, false, true, false, 90.0, 9.0, A],
	])
	for step: int in 12:
		_cut(rows, STEP, 1, 1)
	assert_eq(rows.tier[1], A, "not quiet for 3 s: kept")
	rows.quiet[1] = 1
	_cut(rows, STEP, 1, 1)
	_cut(rows, NEARLY, 1, 1)
	assert_eq(rows.tier[1], A, "quiet and below for 1.9 s: kept")
	_cut(rows, REST, 1, 1)
	assert_eq(rows.tier[1], S, "quiet and below for 2.0 s: down")


func test_ranked_back_into_its_tier_the_clock_starts_again() -> void:
	var rows: ActivityRows = _rows([
		[1, true, true, true, 1.0, 1.0, S],
		[2, true, true, false, 90.0, 9.0, A],
	])
	_cut(rows, STEP, 1, 1)
	_cut(rows, NEARLY, 1, 1)
	rows.first_band[1] = 1
	rows.route_cost[1] = 0.5
	_cut(rows, STEP, 1, 1)
	assert_eq(rows.below_time[1], ActivityRules.NOT_BELOW, "back in its tier")
	rows.first_band[1] = 0
	rows.route_cost[1] = 90.0
	_cut(rows, STEP, 1, 1)
	_cut(rows, NEARLY, 1, 1)
	assert_eq(rows.tier[1], A, "a fresh 1.9 s: kept")


func test_promotion_is_at_once_into_a_free_slot() -> void:
	var rows: ActivityRows = _rows([
		[1, true, true, false, 5.0, 1.0, D],
		[2, true, true, false, 6.0, 1.0, D],
	])
	_cut(rows, 0.0, 1, 1)
	assert_eq(Array(rows.tier), [A, S])


func test_a_still_tier_over_its_cap_lets_its_lowest_ranked_creature_ranked_out_go_at_once() -> void:
	# Story 106: the one Still slot is held by a creature ranked out, not yet due to leave, when
	# an Active creature comes due down to Still.
	var rows: ActivityRows = _rows([
		[1, true, true, true, 1.0, 1.0, D],
		[2, true, true, false, 2.0, 1.0, A],
		[3, true, true, false, 90.0, 9.0, S],
	])
	rows.below_time[1] = NEARLY
	rows.below_time[2] = REST
	_cut(rows, REST, 1, 1)
	assert_eq(Array(rows.tier), [A, S, D], "Still held to one: the ranked-out creature let go")
	assert_eq(rows.below_time[2], ActivityRules.NOT_BELOW, "its clock cleared")


# --- Story 108: step 4 written once, called by the cut and by a wake (ADR-0020 amendment
# 2026-12-14 (b)) ---

# Rows a wake is served over: ranked, targets written, as `CreatureActivity` does before a wake.
func _wake_rows(spec: Array, active_max: int, still_max: int) -> Array:
	var rows: ActivityRows = _rows(spec)
	var order: PackedInt32Array = _order(rows)
	ActivityRules.target_tiers(rows, order, active_max, still_max)
	return [rows, order]


func test_hold_still_lets_the_lowest_ranked_quiet_creatures_ranked_out_go_and_no_other() -> void:
	# Five Still, two Still targets: the 3rd, not quiet, is ranked out but never let go.
	var rows: ActivityRows = _rows([
		[1, false, true, true, 1.0, 1.0, S],
		[2, false, true, false, 5.0, 2.0, S],
		[3, false, true, false, 20.0, 3.0, S],
		[4, true, true, false, 30.0, 4.0, S],
		[5, true, true, false, 40.0, 5.0, S],
	])
	var order: PackedInt32Array = _order(rows)
	ActivityRules.target_tiers(rows, order, 0, 2)
	rows.below_time[4] = NEARLY
	var still: int = ActivityRules.hold_still(rows, order, 2)
	assert_eq(Array(rows.target), [S, S, D, D, D], "the fixture: the 3rd to 5th ranked out")
	assert_eq(Array(rows.tier), [S, S, S, D, D], "the two quiet ones let go, the 3rd kept")
	assert_eq(still, 3, "over the cap with nobody left to let go: the count says so")
	assert_eq(rows.below_time[4], ActivityRules.NOT_BELOW, "its clock cut short")


func test_hold_still_over_its_cap_with_nobody_ranked_out_lets_nobody_go() -> void:
	var rows: ActivityRows = _rows([
		[1, true, true, true, 1.0, 1.0, S],
		[2, true, true, false, 5.0, 2.0, S],
	])
	var order: PackedInt32Array = _order(rows)
	ActivityRules.target_tiers(rows, order, 0, 2)
	assert_eq(ActivityRules.hold_still(rows, order, 1), 2, "both target Still: the count stays over")
	assert_eq(Array(rows.tier), [S, S])


func test_the_cut_and_a_wake_let_the_same_creature_go_for_the_same_rows() -> void:
	# One Active slot held by a quiet creature (2nd), two Still slots full (3rd, 4th), and a
	# creature not quiet (1st, Dormant) that takes the Active target: the quiet three share the two
	# Still targets, so the 4th, lowest-ranked, is ranked out.
	var spec: Array = [
		[1, false, true, true, 1.0, 1.0, D],
		[2, true, true, false, 5.0, 2.0, A],
		[3, true, true, false, 6.0, 3.0, S],
		[4, true, true, false, 7.0, 4.0, S],
	]
	# The cut: the 2nd is due down (2.0 s below) and the 1st moves up into its slot.
	var cut: ActivityRows = _rows(spec)
	cut.below_time[1] = NEARLY
	_cut(cut, REST, 1, 2)
	# A wake: the 1st asks its wake; the 2nd is the lowest-ranked quiet Active creature.
	var woken: Array = _wake_rows(spec, 1, 2)
	var wake: ActivityRows = woken[0]
	var served: bool = ActivityRules.serve_wake(wake, woken[1], 0, 1, 1, 2)
	assert_true(served)
	assert_eq(Array(cut.tier), [A, S, S, D], "the cut: the 4th let go")
	assert_eq(Array(wake.tier), Array(cut.tier), "the wake: the same tiers, the same one let go")


func test_a_wake_into_a_full_still_tier_lets_the_ranked_out_one_go_and_still_stays_full() -> void:
	# Story 108 AC 1 over plain arrays: Active 2 (the 3rd quiet), Still 2 (4th, 5th), a Dormant
	# creature woken (not quiet): the 5th is ranked out.
	var woken: Array = _wake_rows([
		[1, false, true, true, 1.0, 1.0, D],
		[2, false, true, true, 2.0, 1.0, A],
		[3, true, true, false, 5.0, 2.0, A],
		[4, true, true, false, 6.0, 3.0, S],
		[5, true, true, false, 7.0, 4.0, S],
	], 2, 2)
	var rows: ActivityRows = woken[0]
	var served: bool = ActivityRules.serve_wake(rows, woken[1], 0, 2, 3, 2)
	assert_true(served)
	assert_eq(Array(rows.tier), [A, A, S, S, D], "the quiet one down, the ranked-out one let go")


func test_a_wake_with_nobody_to_let_go_goes_past_the_cap_and_demotes_nobody() -> void:
	# AC 2: the quiet Active one (3rd) ranks below both Still creatures: it is the one ranked out,
	# and no Still creature is quiet with target Dormant.
	var woken: Array = _wake_rows([
		[1, false, true, true, 1.0, 1.0, D],
		[2, false, true, true, 2.0, 1.0, A],
		[3, true, true, false, 9.0, 9.0, A],
		[4, true, true, false, 6.0, 3.0, S],
		[5, true, true, false, 7.0, 4.0, S],
	], 2, 2)
	var rows: ActivityRows = woken[0]
	var served: bool = ActivityRules.serve_wake(rows, woken[1], 0, 2, 3, 2)
	assert_true(served)
	assert_eq(Array(rows.tier), [A, A, A, S, S], "past the cap: 3 Active, Still stays 2")


func test_at_the_ceiling_with_nobody_to_let_go_a_wake_waits_and_changes_nothing() -> void:
	# AC 3: Active at the ceiling (3), the quiet one (3rd) ranked out, and both Still creatures
	# not quiet (their move up failed: a running mark), so nobody can be let go.
	var woken: Array = _wake_rows([
		[1, false, true, true, 1.0, 1.0, D],
		[2, false, true, true, 2.0, 1.0, A],
		[3, true, true, false, 9.0, 9.0, A],
		[4, false, true, false, 6.0, 3.0, S],
		[5, false, true, false, 7.0, 4.0, S],
		[6, false, true, true, 3.0, 1.0, A],
	], 2, 2)
	var rows: ActivityRows = woken[0]
	rows.below_time[2] = REST
	var served: bool = ActivityRules.serve_wake(rows, woken[1], 0, 2, 3, 2)
	assert_false(served, "it waits")
	assert_eq(Array(rows.tier), [D, A, A, S, S, A], "nobody demoted, nobody let go")
	assert_eq(rows.below_time[2], REST, "the quiet one's clock untouched")


func test_a_woken_still_creature_gives_its_own_still_slot_to_the_quiet_active_one() -> void:
	# The woken one (1st) is Still; the 5th, Still, is ranked out but Still does not grow.
	var woken: Array = _wake_rows([
		[1, false, true, true, 1.0, 1.0, S],
		[2, false, true, true, 2.0, 1.0, A],
		[3, true, true, false, 5.0, 2.0, A],
		[4, true, true, false, 6.0, 3.0, D],
		[5, true, true, false, 7.0, 4.0, S],
	], 2, 2)
	var rows: ActivityRows = woken[0]
	var served: bool = ActivityRules.serve_wake(rows, woken[1], 0, 2, 3, 2)
	assert_true(served)
	assert_eq(rows.target[4], D, "the fixture: the 5th ranked out")
	assert_eq(Array(rows.tier), [A, A, S, D, S], "a swap: Still stays 2, nobody let go")


func test_two_wakes_in_one_frame_the_first_lets_one_go_the_second_finds_nobody_quiet() -> void:
	# Active 1 (the 2nd, quiet), Still 1 (the 3rd, ranked out), two Dormant creatures woken.
	var woken: Array = _wake_rows([
		[1, false, true, true, 1.0, 1.0, D],
		[2, true, true, false, 5.0, 2.0, A],
		[3, true, true, false, 7.0, 4.0, S],
		[4, false, true, true, 1.5, 1.0, D],
	], 1, 1)
	var rows: ActivityRows = woken[0]
	var first: bool = ActivityRules.serve_wake(rows, woken[1], 0, 1, 3, 1)
	var after_first: Array = Array(rows.tier)
	var second: bool = ActivityRules.serve_wake(rows, woken[1], 3, 1, 3, 1)
	assert_true(first and second)
	assert_eq(after_first, [A, S, D, D], "the first: the quiet one down, the ranked-out one let go")
	assert_eq(Array(rows.tier), [A, S, D, A], "the second: nobody quiet in Active, past the cap")


func test_with_still_max_zero_a_wake_never_makes_a_still_creature() -> void:
	# ADR-0020's rollback plan: no Still tier. The quiet Active one cannot move down, so the wake
	# goes past the cap.
	var woken: Array = _wake_rows([
		[1, false, true, true, 1.0, 1.0, D],
		[2, true, true, false, 5.0, 2.0, A],
	], 1, 0)
	var rows: ActivityRows = woken[0]
	var served: bool = ActivityRules.serve_wake(rows, woken[1], 0, 1, 2, 0)
	assert_true(served)
	assert_eq(Array(rows.tier), [A, A], "two Active, none Still")


# --- Story 109: Still over its cap with nobody ranked out (ADR-0020 amendment 2026-12-14 (b),
# Decision 6 step 4, the open case) ---

## A second of world time between cuts in the story 109 fixtures: under `demote_delay` (2 s), so a
## clock runs over more than one cut.
const SECOND: float = 1.0
## The exhaustive cut: four creatures, caps 2 and 1, the ceiling 3, and the start states it cuts
## (3^4 tier sets, 47 with Still within 1 and Active within 3, times 2^4 clocks, quiet and
## candidate flags each).
const EXHAUST_SIZE: int = 4
const EXHAUST_ACTIVE_MAX: int = 2
const EXHAUST_STILL_MAX: int = 1
const EXHAUST_CEILING: int = 3
const EXHAUST_STATES: int = 47 * 16 * 16 * 16


func _count(rows: ActivityRows, tier: int) -> int:
	var n: int = 0
	for i: int in rows.size():
		if rows.tier[i] == tier:
			n += 1
	return n


func test_still_over_its_cap_with_nobody_ranked_out_is_reached_by_three_cuts_and_held() -> void:
	# Story 109 AC 1 and 2. Four quiet route-and-sight candidates (every one drawn: in the party's
	# row), one Active slot pair and one Still slot. X, A, B, D start Dormant.
	var rows: ActivityRows = _rows([
		[1, true, true, true, 1.0, 1.0, D],   # X
		[2, true, true, true, 2.0, 1.0, D],   # A
		[3, true, true, true, 3.0, 1.0, D],   # B
		[4, true, true, true, 4.0, 1.0, D],   # D
	])
	_cut(rows, 0.0, 2, 1)
	assert_eq(Array(rows.tier), [A, A, S, D], "cut 0: X and A Active, B Still")
	# The party moves: B ranks first, X is ranked out to Still. B's move up fails (Active full),
	# X's clock starts.
	rows.route_cost[0] = 3.0
	rows.route_cost[2] = 1.0
	_cut(rows, SECOND, 2, 1)
	_cut(rows, SECOND, 2, 1)
	assert_eq(Array(rows.tier), [A, A, S, D], "cuts 1 and 2: nobody moved, X's clock at 1 s")
	# The party moves again: D ranks first, A is ranked out to Dormant. X comes due down to Still
	# (2 s), A's clock starts; one Active slot frees.
	rows.route_cost[3] = 0.5
	rows.route_cost[1] = 5.0
	_cut(rows, SECOND, 2, 1)
	assert_eq(Array(rows.target), [S, D, A, A], "cut 3: X to Still, A ranked out, B and D to Active")
	assert_le(_count(rows, S), 1, "cut 3: Still held to its cap of 1")
	assert_le(_count(rows, A), 2, "cut 3: Active not past its cap of 2")
	assert_eq(Array(rows.tier), [S, A, A, D], "the freed Active slot goes to B, waiting in Still; D waits Dormant")


func test_a_creature_due_down_into_a_full_still_tier_waits_in_active_when_active_is_past_its_cap() -> void:
	# Story 109 AC 4. Active 3 past its cap of 2 (a wake's named worst frame (g), ceiling 3): W not
	# quiet, X due down to Still, A just ranked out to Dormant. Still holds B, whose move up
	# fails. Every creature is drawn (route and sight), so none may be taken to Dormant for room.
	var rows: ActivityRows = _rows([
		[1, false, true, true, 1.0, 1.0, A],   # W
		[2, true, true, true, 2.0, 1.0, S],    # B
		[3, true, true, true, 3.0, 1.0, A],    # X
		[4, true, true, true, 4.0, 1.0, A],    # A
	])
	rows.below_time[2] = NEARLY
	_cut(rows, REST, 2, 1)
	assert_eq(Array(rows.target), [A, A, S, D], "the fixture: B to Active, X to Still, A ranked out")
	assert_le(_count(rows, S), 1, "Still held to its cap of 1")
	assert_eq(Array(rows.tier), [A, S, A, A], "X, drawn, waits in Active: nobody to Dormant")
	assert_le(_count(rows, A), 3, "Active no larger than it began the cut")
	assert_ge(rows.below_time[2], _knobs().demote_delay, "X stays due: it comes down when room frees")
	# A's 2 s below pass: A goes Dormant by its own clock, B moves up, X comes down.
	_cut(rows, NEARLY, 2, 1)
	_cut(rows, REST, 2, 1)
	assert_eq(Array(rows.tier), [A, A, S, D], "A out by its clock, B up, X down: Active 2, Still 1")


func test_every_cut_from_every_small_state_holds_still_and_takes_nobody_ranked_in_to_dormant() -> void:
	# Story 109 AC 4, exhaustive over a small place, no chance: four drawn creatures (route and
	# sight) in rank order, every start tier with Still within its cap of 1 and Active within the
	# ceiling of 3 (a wake's slots past the cap of 2 included), every quiet and candidate flag, and
	# every clock either new or due. After each one cut: Still within its cap; Active no larger than
	# the larger of its cap and what it began with; no creature taken to Dormant unless ranked out;
	# no step-5 mark left behind.
	var rows: ActivityRows = ActivityRows.new()
	rows.resize(EXHAUST_SIZE)
	var order: PackedInt32Array = PackedInt32Array()
	var reference: PackedInt32Array = PackedInt32Array()
	var keys: PackedInt64Array = PackedInt64Array()
	var unlike_reference: int = 0
	var start: PackedByteArray = PackedByteArray()
	start.resize(EXHAUST_SIZE)
	var flags: int = 1 << EXHAUST_SIZE
	var tier_sets: int = 1
	for i: int in EXHAUST_SIZE:
		tier_sets *= 3
	var states: int = 0
	var over_still: int = 0
	var active_grew: int = 0
	var taken_in: int = 0
	var marks_left: int = 0
	for t: int in tier_sets:
		var digits: int = t
		for i: int in EXHAUST_SIZE:
			start[i] = digits % 3
			digits /= 3
		var active_start: int = start.count(A)
		if start.count(S) > EXHAUST_STILL_MAX or active_start > EXHAUST_CEILING:
			continue
		for due: int in flags:
			for quiet: int in flags:
				for candidate: int in flags:
					for i: int in EXHAUST_SIZE:
						rows.placement[i] = i + 1
						rows.quiet[i] = (quiet >> i) & 1
						rows.candidate[i] = (candidate >> i) & 1
						rows.first_band[i] = 1
						rows.route_cost[i] = float(i + 1)
						rows.distance[i] = 1.0
						rows.tier[i] = start[i]
						rows.below_time[i] = NEARLY if (due >> i) & 1 == 1 else ActivityRules.NOT_BELOW
					ActivityRules.rank(rows, order, -1, keys)
					RankReference.rank(rows, reference)
					if order != reference:
						unlike_reference += 1
					ActivityRules.cut_tiers(rows, order, REST, EXHAUST_ACTIVE_MAX, EXHAUST_STILL_MAX,
							_knobs())
					states += 1
					if _count(rows, S) > EXHAUST_STILL_MAX:
						over_still += 1
					if _count(rows, A) > maxi(EXHAUST_ACTIVE_MAX, active_start):
						active_grew += 1
					for i: int in EXHAUST_SIZE:
						if start[i] != D and rows.tier[i] == D and rows.target[i] != D:
							taken_in += 1
						if rows.tier[i] == S and rows.target[i] == S \
								and rows.below_time[i] != ActivityRules.NOT_BELOW:
							marks_left += 1
	assert_eq(states, EXHAUST_STATES, "every start state cut once")
	assert_eq(unlike_reference, 0, "states whose packed rank differs from the reference (story 110)")
	assert_eq(over_still, 0, "cuts ending with Still over its cap")
	assert_eq(active_grew, 0, "cuts ending with Active past both its cap and what it began with")
	assert_eq(taken_in, 0, "creatures not ranked out taken to Dormant")
	assert_eq(marks_left, 0, "Still creatures left with a clock")

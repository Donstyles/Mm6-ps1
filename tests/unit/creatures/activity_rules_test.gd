## Creature behaviour story 101: `ActivityRules`, the pure rules of ADR-0020 Decisions 5 and 6 over
## plain arrays: the quiet test, the candidate test, the ranking and the tier cut (ADR-0018
## Decision 1's rule form). ADR-0020 Validation 6 and 7; creature-behaviour rules 3 and 4.
## No file is read; every fixture is built here from named figures.
extends "res://tests/support/test_case.gd"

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


func _knobs() -> ActivityKnobs:
	return ActivityKnobs.from_row({
		"activity_interval": 0.25,
		"activity_margin": 8.0,
		"route_reach_max": 150.0,
		"demote_delay": 2.0,
		"floor_gap": 2.5,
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


func _order(rows: ActivityRows) -> PackedInt32Array:
	var order: PackedInt32Array = PackedInt32Array()
	order.resize(rows.size())
	ActivityRules.rank(rows, order)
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

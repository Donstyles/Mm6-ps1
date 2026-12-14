## Creature activity's rules: pure static functions over plain values and `ActivityRows` (ADR-0018
## Decision 1's rule form; ADR-0020 Decisions 5, 6 and 7). The quiet test, the candidate test, the
## ranking and the tier cut; across a floor, and hearing and the cry across one (story 105). No
## chance, no clock, no engine call, no state of its own: the same rows give the same tiers on
## every run and in any input order (creature-behaviour rule 4). The
## activity step (story 102) and the bake's report of spots over the cap (place pipeline story 075)
## both call these. Fixed in code, never knobs (ADR-0020 Decision 11): the ranking's order and the
## quiet rule.
## Design: design/gdd/creature-behaviour.md rules 3, 4, 6, 7 and 11; formula 1.
##
## Example (the activity step):
## [codeblock]
## ActivityRules.rank(rows, order)
## ActivityRules.cut_tiers(rows, order, since_last, active_max, still_max, knobs)
## [/codeblock]
class_name ActivityRules
extends RefCounted

## A creature's tier (ADR-0020 Decision 5). `CreatureActivity` (story 102) uses this enum.
enum Tier { ACTIVE, STILL, DORMANT }

## `ActivityRows.route_cost` when no route reaches the party's piece within `route_reach_max`.
const NO_ROUTE: float = INF
## `ActivityRows.below_time` of a creature not quiet and ranked below its tier.
const NOT_BELOW: float = -1.0
## A numerical guard on summed world time, as ADR-0004's `TIME_EPSILON`: `demote_delay` is met
## when the time below it is within this of it. Not a design value.
const TIME_EPSILON: float = 1e-6


## ADR-0020 Decision 5, GDD rule 3: a creature is quiet only when its mind is Unaware, its hand is
## Free, it is on the ground (not falling, not carried by a push or lunge), it is not in the path
## queue, and it carries no mark with a running clock. Only a quiet creature may leave Active.
static func is_quiet(unaware: bool, hand_free: bool, on_ground: bool, in_path_queue: bool,
		running_mark: bool) -> bool:
	return unaware and hand_free and on_ground and not in_path_queue and not running_mark


## ADR-0020 Decision 6: a kind's `sense_reach`, the largest of its profile's sight range,
## `hear_reach`, nearness range and `cry_range` (rules 6 to 8 and 11). Worked out once at data read.
static func sense_reach(sight_range: float, hear_reach: float, near_range: float,
		cry_range: float) -> float:
	return maxf(maxf(sight_range, hear_reach), maxf(near_range, cry_range))


## ADR-0020 Decision 6, sense distance: the straight distance is at most `reach` plus
## `activity_margin`.
static func in_sense_distance(distance: float, reach: float, knobs: ActivityKnobs) -> bool:
	return distance <= reach + knobs.activity_margin


## ADR-0020 Decision 6, route: the party's piece is reached within `route_reach_max` of path.
static func has_route(route_cost: float, knobs: ActivityKnobs) -> bool:
	return route_cost <= knobs.route_reach_max


## ADR-0020 Decision 6, sight: the creature's piece is in the party's eye row and the straight
## distance is within the larger of `reach` and the party's longest `shot_range`.
static func has_sight(distance: float, reach: float, in_eye_row: bool, party_shot_range: float) -> bool:
	return in_eye_row and distance <= maxf(reach, party_shot_range)


## ADR-0020 Decision 6: a candidate for Active or Still holds its sense distance and either its
## route or its sight. `route_cost` is `NO_ROUTE` when the search found none.
static func is_candidate(distance: float, reach: float, route_cost: float, in_eye_row: bool,
		party_shot_range: float, knobs: ActivityKnobs) -> bool:
	if not in_sense_distance(distance, reach, knobs):
		return false
	return has_route(route_cost, knobs) or has_sight(distance, reach, in_eye_row, party_shot_range)


## ADR-0020 Decision 6 step 3: the ranking's second key. Route and sight together, or sight with an
## act whose reach covers the party now (an archer on a wall, a caster across a shaft).
static func in_first_band(route: bool, sight: bool, act_reaches: bool) -> bool:
	return sight and (route or act_reaches)


## ADR-0020 Decision 6, across a floor (GDD rule 6, formula 1's `across_floor`): the line of rule 6
## between the two is cut (`line_clear` false) and their feet differ in height by more than
## `floor_gap`. `height_gap` is the difference of the two feet's heights, either sign. Exactly
## `floor_gap` is not across a floor; a clear line never is, however great the gap.
static func is_across_floor(line_clear: bool, height_gap: float, knobs: ActivityKnobs) -> bool:
	return not line_clear and absf(height_gap) > knobs.floor_gap


## ADR-0020 Decision 6, hearing across a floor (GDD rule 7, formula 1): footsteps never cross; a
## loud event (a hero's act released, a landing from more than `loud_landing`) crosses only when
## the creature's route to the party's piece, open edges only, is within `hear_range` of path, at
## noise 1 and without `hear_blocked`. `route_cost` is the activity step's (`hear_range`, at most
## 40 m, is under `route_reach_max`, so its search holds the answer), `ActivityRules.NO_ROUTE`
## when none: then nothing crosses.
static func heard_across_floor(loud_event: bool, route_cost: float, hear_range: float) -> bool:
	return loud_event and route_cost <= hear_range


## GDD formula 1's `heard`, past its `NOT asleep` (the senses test `asleep` and Returning first,
## rule 7): across a floor (`is_across_floor`), `heard_across_floor`; else the flat test, the flat
## distance between the middles within `hear_reach` (`hear_range x noise`, times `hear_blocked`
## when the line is cut: the senses' part of formula 1).
static func heard(across: bool, loud_event: bool, route_cost: float, hear_range: float,
		flat_distance: float, hear_reach: float) -> bool:
	if across:
		return heard_across_floor(loud_event, route_cost, hear_range)
	return flat_distance <= hear_reach


## ADR-0020 Decision 7, a cry across a floor (GDD rule 11): it reaches a pack member only when the
## member's route to the crier's piece is within `cry_range` of path. `route_cost` is
## `ActivityRules.NO_ROUTE` when the search bounded by `cry_range` found none.
static func cry_reaches_across_floor(route_cost: float, cry_range: float) -> bool:
	return route_cost <= cry_range


## ADR-0020 Decision 6 step 3: fills `out_order` with the indices of `rows`, best first. Keys, in
## this fixed order: not quiet first; then candidates; then the first band; then route cost, least
## first; then straight distance, nearest first; then placement number, lowest first; then index
## (rule 4). A total order, so the result does not depend on the input order. An in-place heap
## sort: no allocation once `out_order` has the rows' size. `count`, when given (not -1), ranks
## only the first `count` rows into the first `count` entries of `out_order`, grown only when too
## short (the activity step ranks its working set so; story 102).
static func rank(rows: ActivityRows, out_order: PackedInt32Array, count: int = -1) -> void:
	if count < 0:
		count = rows.size()
		if out_order.size() != count:
			out_order.resize(count)
	elif out_order.size() < count:
		out_order.resize(count)
	for i: int in count:
		out_order[i] = i
	var start: int = count / 2 - 1
	while start >= 0:
		_sift(rows, out_order, start, count)
		start -= 1
	var last: int = count - 1
	while last > 0:
		var top: int = out_order[0]
		out_order[0] = out_order[last]
		out_order[last] = top
		_sift(rows, out_order, 0, last)
		last -= 1


## ADR-0020 Decision 6 step 4: the tier cut over `order` (from `rank`), writing `rows.tier`,
## `rows.target` and `rows.below_time`. `dt` is the world time since the last cut. `count`, when
## given (not -1), cuts only the first `count` rows, whose order is the first `count` entries of
## `order` (as `rank` with the same `count` wrote them).
## 1. Targets: a quiet creature that is no candidate is Dormant and takes no slot; every other, in
##    rank order, takes the first `active_max` Active slots, the next `still_max` Still, the rest
##    Dormant. A quiet creature marked `still_only` (a candidate by sight alone) passes over the
##    Active slots and takes a Still one (story 102; ADR-0020 Validation 4).
## 2. Down: a creature whose target is below its tier moves down only when it is quiet and has been
##    quiet and ranked below for `demote_delay`; a creature that is not quiet never moves down.
## 3. Up: in rank order, a creature whose target is above its tier moves up at once into a free
##    slot of its target tier, else of the next tier down that is still above its own.
## 4. Still held to `still_max`: when step 2 moved a creature down from Active into a Still tier
##    full of creatures ranked out and not yet due to leave, the lowest-ranked of those (quiet,
##    target Dormant) goes Dormant at once, its clock cut short, as Decision 7 makes room in Active
##    (story 106: the registry holds at most `active_max + still_max` bodies).
static func cut_tiers(rows: ActivityRows, order: PackedInt32Array, dt: float, active_max: int,
		still_max: int, knobs: ActivityKnobs, count: int = -1) -> void:
	if count < 0:
		count = rows.size()
	var active_slots: int = 0
	var still_slots: int = 0
	for at: int in count:
		var index: int = order[at]
		if rows.quiet[index] == 1 and rows.candidate[index] == 0:
			rows.target[index] = Tier.DORMANT
			continue
		var sight_only: bool = rows.quiet[index] == 1 and rows.still_only[index] == 1
		if active_slots < active_max and not sight_only:
			rows.target[index] = Tier.ACTIVE
			active_slots += 1
		elif still_slots < still_max:
			rows.target[index] = Tier.STILL
			still_slots += 1
		else:
			rows.target[index] = Tier.DORMANT
	var active_count: int = 0
	var still_count: int = 0
	for i: int in count:
		if rows.target[i] > rows.tier[i] and rows.quiet[i] == 1:
			if rows.below_time[i] == NOT_BELOW:
				rows.below_time[i] = 0.0
			else:
				rows.below_time[i] += dt
			if rows.below_time[i] + TIME_EPSILON >= knobs.demote_delay:
				rows.tier[i] = rows.target[i]
				rows.below_time[i] = NOT_BELOW
		else:
			rows.below_time[i] = NOT_BELOW
		if rows.tier[i] == Tier.ACTIVE:
			active_count += 1
		elif rows.tier[i] == Tier.STILL:
			still_count += 1
	for at: int in count:
		var index: int = order[at]
		var want: int = rows.target[index]
		var have: int = rows.tier[index]
		while want < have:
			var room: bool = active_count < active_max if want == Tier.ACTIVE else still_count < still_max
			if room:
				if have == Tier.STILL:
					still_count -= 1
				if want == Tier.ACTIVE:
					active_count += 1
				else:
					still_count += 1
				rows.tier[index] = want
				rows.below_time[index] = NOT_BELOW
				break
			want += 1
	var back: int = count - 1
	while still_count > still_max and back >= 0:
		var index: int = order[back]
		if rows.tier[index] == Tier.STILL and rows.target[index] == Tier.DORMANT \
				and rows.quiet[index] == 1:
			rows.tier[index] = Tier.DORMANT
			rows.below_time[index] = NOT_BELOW
			still_count -= 1
		back -= 1


# True when entry `a` ranks before entry `b` (the keys of `rank`).
static func _before(rows: ActivityRows, a: int, b: int) -> bool:
	if rows.quiet[a] != rows.quiet[b]:
		return rows.quiet[a] < rows.quiet[b]
	if rows.candidate[a] != rows.candidate[b]:
		return rows.candidate[a] > rows.candidate[b]
	if rows.first_band[a] != rows.first_band[b]:
		return rows.first_band[a] > rows.first_band[b]
	if rows.route_cost[a] != rows.route_cost[b]:
		return rows.route_cost[a] < rows.route_cost[b]
	if rows.distance[a] != rows.distance[b]:
		return rows.distance[a] < rows.distance[b]
	if rows.placement[a] != rows.placement[b]:
		return rows.placement[a] < rows.placement[b]
	return a < b


# Sifts `order[root]` down a heap of `count` entries whose top ranks last.
static func _sift(rows: ActivityRows, order: PackedInt32Array, root: int, count: int) -> void:
	var at: int = root
	while true:
		var child: int = 2 * at + 1
		if child >= count:
			return
		if child + 1 < count and _before(rows, order[child], order[child + 1]):
			child += 1
		if not _before(rows, order[at], order[child]):
			return
		var held: int = order[at]
		order[at] = order[child]
		order[child] = held
		at = child

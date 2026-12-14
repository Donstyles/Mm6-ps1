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
## # A wake (story 108): targets first, then each wake through step 4's `hold_still`.
## ActivityRules.target_tiers(rows, order, active_max, still_max)
## var served: bool = ActivityRules.serve_wake(rows, order, woken, active_max, ceiling, still_max)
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
## The packed rank's quantum (story 110): metres a code of route cost and of straight distance.
## Not a design value: two figures closer than this share a code and the full comparison orders
## them, so the rank's order is the same for any quantum.
const RANK_QUANTUM: float = 1.0 / 1024.0

const _CODES_PER_METRE: float = 1.0 / RANK_QUANTUM
# The packed key: three flag bits over the two codes and the index, which share `_FIGURE_BITS`.
const _QUIET_BIT: int = 1 << 62
const _NOT_CANDIDATE_BIT: int = 1 << 61
const _NOT_FIRST_BAND_BIT: int = 1 << 60
const _FIGURE_BITS: int = 60
# A key past every row's: the tail of a keys array longer than the rows ranked.
const _KEY_PAD: int = 0x7FFFFFFFFFFFFFFF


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
## (rule 4). A total order, so the result does not depend on the input order. `count`, when given
## (not -1), ranks only the first `count` rows into the first `count` entries of `out_order`, grown
## only when too short (the activity step ranks its working set so; story 102).
## One packed int a row and a plain sort (story 110): the three flags in bits 62 to 60, then route
## cost and distance as codes of `RANK_QUANTUM` metres (a figure at or past the largest code, INF
## and NaN included, takes the largest; a negative one takes 0), then the index in the low bits.
## A code never orders two rows against their figures; rows whose flags and route codes tie are put
## in order by one insertion pass with the full comparison, so the order is exactly the seven keys.
## `keys` is the caller's work array, grown only when shorter than `count` and never shrunk (its
## tail past `count` is padded each call): no allocation once it and `out_order` have the size.
static func rank(rows: ActivityRows, out_order: PackedInt32Array, count: int = -1,
		keys: PackedInt64Array = PackedInt64Array()) -> void:
	if count < 0:
		count = rows.size()
		if out_order.size() != count:
			out_order.resize(count)
	elif out_order.size() < count:
		out_order.resize(count)
	if keys.size() < count:
		keys.resize(count)
	var index_bits: int = 1
	while (1 << index_bits) < count:
		index_bits += 1
	var code_bits: int = (_FIGURE_BITS - index_bits) >> 1
	var code_max: int = (1 << code_bits) - 1
	var limit: float = float(code_max)
	var route_shift: int = index_bits + code_bits
	for i: int in count:
		var key: int = i
		if rows.quiet[i] != 0:
			key |= _QUIET_BIT
		if rows.candidate[i] == 0:
			key |= _NOT_CANDIDATE_BIT
		if rows.first_band[i] == 0:
			key |= _NOT_FIRST_BAND_BIT
		var scaled: float = rows.route_cost[i] * _CODES_PER_METRE
		var code: int = code_max
		if scaled < limit:
			code = int(scaled) if scaled > 0.0 else 0
		key |= code << route_shift
		scaled = rows.distance[i] * _CODES_PER_METRE
		code = code_max
		if scaled < limit:
			code = int(scaled) if scaled > 0.0 else 0
		keys[i] = key | (code << index_bits)
	for i: int in range(count, keys.size()):
		keys[i] = _KEY_PAD
	keys.sort()
	# The pass: rows whose flags and route codes tie are in order of distance code, not yet of the
	# exact route cost (two costs in one code, or both past the largest) nor of the exact distance.
	# A row after one of the same exact cost and a smaller distance code is in place; any other in
	# its group goes back past every row `_before` puts after it.
	var index_mask: int = (1 << index_bits) - 1
	for i: int in range(1, count):
		var held: int = keys[i]
		var group: int = held >> route_shift
		var last: int = keys[i - 1]
		if last >> route_shift != group:
			continue
		var row: int = held & index_mask
		if last >> index_bits < held >> index_bits \
				and rows.route_cost[last & index_mask] == rows.route_cost[row]:
			continue
		var at: int = i
		while at > 0 and keys[at - 1] >> route_shift == group \
				and _before(rows, row, keys[at - 1] & index_mask):
			keys[at] = keys[at - 1]
			at -= 1
		keys[at] = held
	for i: int in count:
		out_order[i] = keys[i] & index_mask


## ADR-0020 Decision 6 step 4: the tier cut over `order` (from `rank`), writing `rows.tier`,
## `rows.target` and `rows.below_time`. `dt` is the world time since the last cut. `count`, when
## given (not -1), cuts only the first `count` rows, whose order is the first `count` entries of
## `order` (as `rank` with the same `count` wrote them).
## 1. Targets (`target_tiers`).
## 2. Down: a creature whose target is below its tier moves down only when it is quiet and has been
##    quiet and ranked below for `demote_delay`; a creature that is not quiet never moves down.
## 3. Up: a creature whose target is above its tier moves up at once into a free slot of its
##    target tier, else of the next tier down that is still above its own. Still creatures first,
##    in rank order, then Dormant ones, in rank order (story 109): a creature with a body is served
##    before one without, so an Active slot freed by step 2 goes to a Still creature waiting for
##    one, not past it to a Dormant one while Still stays full.
## 4. Still held to `still_max` (`hold_still`): when step 2 moved a creature down from Active into
##    a Still tier full of creatures ranked out and not yet due to leave, the lowest-ranked of those
##    goes Dormant at once (story 106: the registry holds at most `active_max + still_max` bodies).
## 5. Still over `still_max` with nobody ranked out (story 109, ADR-0020 amendment 2026-12-14 (b),
##    the open case): a creature step 2 moved down from Active into Still waits in Active,
##    highest-ranked first, until Still holds `still_max`; its clock stays due, so it comes down in
##    the first cut with room. Nobody is taken to Dormant for room. Still began the cut within
##    `still_max` (every cut and every wake leaves it so), so step 5 always reaches it; Active ends
##    no larger than the larger of `active_max` and what it began with, so only a wake's slot past
##    the cap (ADR-0013's named worst frame (g)) is ever held a little longer.
static func cut_tiers(rows: ActivityRows, order: PackedInt32Array, dt: float, active_max: int,
		still_max: int, knobs: ActivityKnobs, count: int = -1) -> void:
	if count < 0:
		count = rows.size()
	target_tiers(rows, order, active_max, still_max, count)
	var active_count: int = 0
	var still_count: int = 0
	var came_down: int = 0
	for i: int in count:
		if rows.target[i] > rows.tier[i] and rows.quiet[i] == 1:
			if rows.below_time[i] == NOT_BELOW:
				rows.below_time[i] = 0.0
			else:
				rows.below_time[i] += dt
			if rows.below_time[i] + TIME_EPSILON >= knobs.demote_delay:
				if rows.tier[i] == Tier.ACTIVE and rows.target[i] == Tier.STILL:
					# Its clock is kept until step 5: the mark of a creature that came down from
					# Active in this cut (a Still creature targeting Still has no clock otherwise).
					came_down += 1
				else:
					rows.below_time[i] = NOT_BELOW
				rows.tier[i] = rows.target[i]
		else:
			rows.below_time[i] = NOT_BELOW
		if rows.tier[i] == Tier.ACTIVE:
			active_count += 1
		elif rows.tier[i] == Tier.STILL:
			still_count += 1
	var from: int = Tier.STILL
	while from <= Tier.DORMANT:
		for at: int in count:
			var index: int = order[at]
			var have: int = rows.tier[index]
			if have != from:
				continue
			var want: int = rows.target[index]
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
		from += 1
	still_count = hold_still(rows, order, still_max, count)
	if came_down == 0:
		return
	for at: int in count:
		var index: int = order[at]
		if not _came_down(rows, index):
			continue
		if still_count > still_max:
			rows.tier[index] = Tier.ACTIVE
			still_count -= 1
		else:
			rows.below_time[index] = NOT_BELOW


## ADR-0020 Decision 6 step 4, part 1: writes `rows.target` in rank order over `order` (from
## `rank`; `count` as `cut_tiers`). A quiet creature that is no candidate is Dormant and takes no
## slot; every other takes the first `active_max` Active slots, the next `still_max` Still, the
## rest Dormant. A quiet creature marked `still_only` (a candidate by sight alone) passes over the
## Active slots and takes a Still one (story 102; ADR-0020 Validation 4). Reads only `quiet`,
## `candidate`, `still_only` and the order, never a tier: the same rows give the same targets
## before and after a wake is served (story 108).
static func target_tiers(rows: ActivityRows, order: PackedInt32Array, active_max: int,
		still_max: int, count: int = -1) -> void:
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


## ADR-0020 Decision 6 step 4, Still held to `still_max` (amendment 2026-12-14 (b)): while the
## Still tier holds more than `still_max`, its lowest-ranked creature that is quiet and whose
## target is Dormant goes Dormant at once, its `demote_delay` clock cut short. A creature that is
## not quiet, or whose target is Still or Active, is never let go. Returns the Still count after,
## which is over `still_max` only when nobody was left to let go. `rows.target` is read as
## `target_tiers` wrote it; `order` and `count` as `cut_tiers`. The one rule for both callers: the
## cut's step 4 and a wake's demotion (`serve_wake`). `still_max` may be negative (a wake asking
## room for one in a Still tier of `still_max` 0): nobody is let go past the last eligible one.
static func hold_still(rows: ActivityRows, order: PackedInt32Array, still_max: int,
		count: int = -1) -> int:
	if count < 0:
		count = rows.size()
	var still_count: int = 0
	for i: int in count:
		if rows.tier[i] == Tier.STILL:
			still_count += 1
	var back: int = count - 1
	while still_count > still_max and back >= 0:
		var index: int = order[back]
		if rows.tier[index] == Tier.STILL and rows.target[index] == Tier.DORMANT \
				and rows.quiet[index] == 1:
			rows.tier[index] = Tier.DORMANT
			rows.below_time[index] = NOT_BELOW
			still_count -= 1
		back -= 1
	return still_count


## ADR-0020 Decision 7 with amendment 2026-12-14 (b): serves one wake, row `woken`, against the
## tiers as they stand; true when it was served (its tier Active, its clock cleared), false when it
## must wait (nothing changed but `hold_still`'s lets-go). The caller marks a creature waiting for
## its wake as not quiet before `rank`, and writes `target_tiers` for the same order first.
## - A free Active slot under `active_max`: it takes it.
## - Else the lowest-ranked quiet Active creature (`lowest_quiet_active`) moves down to Still, but
##   only when the Still tier has room for it once the woken creature has left Still (a woken Still
##   creature gives up its own slot): `hold_still` makes the room, letting go Still creatures
##   ranked out; the creature moved down is never one of them. Still so never passes `still_max`.
## - Else (nobody quiet in Active, or nobody to let go) a slot past `active_max` while Active holds
##   fewer than `active_ceiling` (ADR-0013's named worst frame (g)); at the ceiling it waits.
## A row already Active is served as it is.
static func serve_wake(rows: ActivityRows, order: PackedInt32Array, woken: int, active_max: int,
		active_ceiling: int, still_max: int, count: int = -1) -> bool:
	if count < 0:
		count = rows.size()
	if rows.tier[woken] == Tier.ACTIVE:
		return true
	var active: int = 0
	for i: int in count:
		if rows.tier[i] == Tier.ACTIVE:
			active += 1
	if active >= active_max:
		var demoted: int = lowest_quiet_active(rows, order, count)
		var made_room: bool = false
		if demoted >= 0:
			var room: int = still_max - 1
			if rows.tier[woken] == Tier.STILL:
				room += 1
			if hold_still(rows, order, room, count) <= room:
				rows.tier[demoted] = Tier.STILL
				rows.below_time[demoted] = NOT_BELOW
				made_room = true
		if not made_room and active >= active_ceiling:
			return false
	rows.tier[woken] = Tier.ACTIVE
	rows.below_time[woken] = NOT_BELOW
	return true


## The row of the lowest-ranked quiet Active creature over `order` (`count` as `cut_tiers`), or -1
## when every Active creature is engaged (a creature waiting for its wake ranks as not quiet).
static func lowest_quiet_active(rows: ActivityRows, order: PackedInt32Array, count: int = -1) -> int:
	if count < 0:
		count = rows.size()
	var at: int = count - 1
	while at >= 0:
		var index: int = order[at]
		if rows.tier[index] == Tier.ACTIVE and rows.quiet[index] == 1:
			return index
		at -= 1
	return -1


# True when row `index` came down from Active to Still in this cut's step 2 (`cut_tiers` keeps its
# clock until step 5; any other Still creature targeting Still has none).
static func _came_down(rows: ActivityRows, index: int) -> bool:
	return rows.tier[index] == Tier.STILL and rows.target[index] == Tier.STILL \
			and rows.below_time[index] != NOT_BELOW


# True when entry `a` ranks before entry `b` (the seven keys of `rank`, exactly; `rank`'s pass over
# rows whose flags and codes tie).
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

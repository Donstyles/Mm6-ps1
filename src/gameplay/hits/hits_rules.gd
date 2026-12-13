## Hits' rules: pure static functions over plain values, records and sealed rows (ADR-0018
## Decision 1). A rule never holds a module, a clock, the deferrer or the log, and never makes an
## engine call. Chance only as a `ChanceSource` argument.
## Design: design/gdd/hits-damage-and-defence.md.
class_name HitsRules
extends RefCounted

## `strike_fault`: harm below 0 or above `harm_cap` (rule 5).
const FAULT_HARM: StringName = &"harm_out_of_limits"
## `strike_fault`: low harm above high harm (rule 5).
const FAULT_HARM_LOW_ABOVE_HIGH: StringName = &"harm_low_above_high"
## `strike_fault`: a kind not in the data (rule 18, ADR-0018 Decision 7).
const FAULT_UNKNOWN_KIND: StringName = &"unknown_kind"
## `strike_fault`: an empty label (rule 5).
const FAULT_NO_LABEL: StringName = &"no_label"
## `strike_fault`: the strike's own lean outside plus or minus `Strike.LEAN_LIMIT` (rule 5).
const FAULT_LEAN: StringName = &"lean_out_of_limits"
## `strike_fault`: most receivers outside 1 to `max_targets_limit` (rule 5).
const FAULT_MOST_RECEIVERS: StringName = &"most_receivers_out_of_limits"
## `strike_fault`: jolt outside 0 to `Strike.JOLT_MAX` (rule 5).
const FAULT_JOLT: StringName = &"jolt_out_of_limits"
## `strike_fault`: push outside 0 to `Strike.PUSH_MAX` (rule 5).
const FAULT_PUSH: StringName = &"push_out_of_limits"
## `strike_fault`: the world is not Running (rule 27).
const FAULT_WORLD_NOT_RUNNING: StringName = &"world_not_running"
## `strike_fault`: the striker went down in an earlier frame (rule 27).
const FAULT_STRIKER_DOWN: StringName = &"striker_down"
## `shot_fault`: a shot whose direction has no length, or whose speed or range is 0 or less (Edge
## Cases, "Shots").
const FAULT_SHOT_PATH: StringName = &"shot_path_out_of_limits"
## A numerical guard on a shot's flight time, seconds, as ADR-0004's `TIME_EPSILON`: a shot whose
## time left is within it of the step's is spent at its range on that step. Not a design value.
const SHOT_TIME_EPSILON: float = 1e-6
## Formula 4: the lowest quality roll. The roll is 1 to 100 by the formula, not a Tuning Knob.
const QUALITY_ROLL_LOW: int = 1
## Formula 4: the highest quality roll.
const QUALITY_ROLL_HIGH: int = 100
## Rule 18: the name of the ward stat each kind brings, filled from the kind's id.
const WARD_STAT_PATTERN: String = "ward_%s"
## Formula 6: the `last_stagger_time` of a receiver never staggered; it is never resting.
const NEVER_STAGGERED: float = -INF


## Rule 5 and ADR-0018 Decision 5: the first reason `blow` must be refused, or `&""` when it is
## acceptable. Also the Boot row check Hero actions and Creature behaviour run on their act rows,
## where the two world inputs keep their defaults. `world_running` and `striker_down_earlier` are
## plain inputs the module reads from the world (stories 017 and 029).
static func strike_fault(blow: Strike, tuning: HitsTuning, kinds: Dictionary[StringName, HarmKind],
		world_running: bool = true, striker_down_earlier: bool = false) -> StringName:
	if not world_running:
		return FAULT_WORLD_NOT_RUNNING
	if striker_down_earlier:
		return FAULT_STRIKER_DOWN
	if blow.harm_low < 0 or blow.harm_high < 0 or blow.harm_low > HitsTuning.HARM_CAP \
			or blow.harm_high > HitsTuning.HARM_CAP:
		return FAULT_HARM
	if blow.harm_low > blow.harm_high:
		return FAULT_HARM_LOW_ABOVE_HIGH
	if not kinds.has(blow.kind_id):
		return FAULT_UNKNOWN_KIND
	if blow.label == &"":
		return FAULT_NO_LABEL
	if absi(blow.lean) > Strike.LEAN_LIMIT:
		return FAULT_LEAN
	if blow.most_receivers < 1 or blow.most_receivers > tuning.max_targets_limit:
		return FAULT_MOST_RECEIVERS
	if blow.jolt < 0 or blow.jolt > Strike.JOLT_MAX:
		return FAULT_JOLT
	if blow.push < 0.0 or blow.push > Strike.PUSH_MAX:
		return FAULT_PUSH
	return &""


## Edge Cases, "Shots": the reason a shot must be refused for its path, or `&""`. Run by Hits on a
## shot handed to `strike()`, after `strike_fault`. Kept apart from `strike_fault` because an act
## row checked at Boot has no direction yet (it is aimed when loosed).
static func shot_fault(blow: Strike) -> StringName:
	if blow.direction.length_squared() == 0.0 or blow.speed <= 0.0 or blow.shot_range <= 0.0:
		return FAULT_SHOT_PATH
	return &""


## Rule 8: where a shot is after `time` world seconds of flight from `start` at `velocity`,
## falling at `drop` m/s each second (0 flies straight). Worked from the start every step, so the
## places a shot passes do not depend on the step rate.
static func shot_point(start: Vector3, velocity: Vector3, drop: float, time: float) -> Vector3:
	return start + velocity * time + Vector3.DOWN * (0.5 * drop * time * time)


## Formula 1's gap: the flat distance between two bodies, edge to edge, in metres.
## `flat_distance` is between their middles (rule 7).
## Rule 8: the world time of a shot's contact, taken within its step by the contact `fraction`
## along that step's segment (held to 0 to 1), so a landing's time and place do not depend on the
## step's size. `age` is the time flown before the step, `step_time` the step's flight time.
static func shot_contact_time(age: float, step_time: float, fraction: float) -> float:
	return age + clampf(fraction, 0.0, 1.0) * step_time


## Rule 14's last-Down shot (ADR-0018 Decision 4): the hero slot that went Down last this frame,
## from Hits' list in the order seen, or -1 when none did. Hits lists each strike's slots in slot
## order, so the last of one strike that put several Down is the highest slot. No chance.
static func last_down(went_down_this_frame: Array[int]) -> int:
	if went_down_this_frame.is_empty():
		return -1
	return went_down_this_frame[went_down_this_frame.size() - 1]


static func reach_gap(flat_distance: float, striker_radius: float, receiver_radius: float) -> float:
	return flat_distance - striker_radius - receiver_radius


## Formula 1's off-angle, degrees: the bearing to the receiver's middle less the half-width its
## body shows at that distance, never below 0. A striker standing inside the receiver's body
## (`flat_distance` no more than `receiver_radius`) gets 0 whatever its facing. `bearing_deg` is
## the unsigned flat angle from the striker's facing to the receiver's middle, 0 to 180.
static func reach_off_angle(flat_distance: float, bearing_deg: float, receiver_radius: float) -> float:
	if flat_distance <= receiver_radius:
		return 0.0
	var half_width_deg: float = rad_to_deg(asin(minf(1.0, receiver_radius / flat_distance)))
	return maxf(0.0, bearing_deg - half_width_deg)


## Rule 7's height term: the receiver's body, feet to top, overlaps the band; both edges included.
## All four heights are measured the same way (above the striker's feet for the band).
static func bands_overlap(body_low: float, body_high: float, band_low: float, band_high: float) -> bool:
	return body_low <= band_high and body_high >= band_low


## Formula 1: a reach touches when the gap is within the range and the off-angle within the
## half-angle (both edges included), the height band overlaps and sight is clear (rules 7, 11).
static func reach_touches(gap: float, off_angle_deg: float, reach_range: float, half_angle_deg: float,
		band_ok: bool, sight_clear: bool) -> bool:
	return gap <= reach_range and off_angle_deg <= half_angle_deg and band_ok and sight_clear


## Formula 9's distance, metres: from a burst's centre to the nearest point of a receiver's body,
## `sqrt(flat_part^2 + up_part^2)`. `flat_distance` is from the centre to the body's middle, flat;
## `flat_part` is that less the body's radius, never below 0; `up_part` is 0 when the centre's
## height is between the body's `feet` and `top` (both included), else the height to the nearer
## of the two. The same arithmetic as `MoverRegistry.bodies_near` (ADR-0010 Decision 8).
static func burst_distance(flat_distance: float, receiver_radius: float, centre_height: float,
		feet: float, top: float) -> float:
	var flat_part: float = maxf(0.0, flat_distance - receiver_radius)
	var up_part: float = 0.0
	if centre_height < feet or centre_height > top:
		up_part = minf(absf(centre_height - feet), absf(centre_height - top))
	return sqrt(flat_part * flat_part + up_part * up_part)


## Formula 9 (rule 9; ADR-0018 Decision 5): a burst touches a receiver when `distance`
## (`burst_distance`) is no more than `burst_radius`, the edge included, and sight is clear
## (rule 11; always clear when the centre is inside the body, `burst_centre_inside`).
static func burst_touches(distance: float, burst_radius: float, sight_clear: bool) -> bool:
	return distance <= burst_radius and sight_clear


## Rule 11: true when a burst's centre is inside a receiver's body (its flat distance to the
## body's middle no more than the radius, its height between `feet` and `top`, edges included),
## which the burst then touches without a sight line.
static func burst_centre_inside(flat_distance: float, receiver_radius: float, centre_height: float,
		feet: float, top: float) -> bool:
	return flat_distance <= receiver_radius and centre_height >= feet and centre_height <= top


## Rule 3: true when a strike naming `harms_sides` may harm a receiver of `side`. A strike harms
## only the sides it names (an empty list harms nobody); a receiver with no side (`&""`) is
## harmed by none. The striker's own body is the caller's to leave out ("no strike harms its own
## striker").
static func harms_side(harms_sides: Array[StringName], side: StringName) -> bool:
	return side != &"" and harms_sides.has(side)


## Rule 13 (TR-hits-008): writes into `out` the positions of the first `most` candidates,
## nearest first. Smaller `first_keys` first (a reach's angle, a burst's distance), then smaller
## `second_keys` (a reach's gap; empty for a burst), then the earlier position, so a caller that
## lists candidates in bearer order gets ADR-0018's ties by bearer order. No chance. `out` is
## cleared first. The ordering part of ADR-0018's `order_reach` and `order_burst`.
##
## Story 037: one pass over the candidates in position order, each put into the kept list after
## every entry it is not strictly nearer than (so an equal one stays behind the earlier), the
## farthest dropped once `most` are kept. The same order as choosing the nearest again and again,
## at about one comparison a candidate when most tie (AC-47's busiest frame).
static func nearest_first(first_keys: PackedFloat32Array, second_keys: PackedFloat32Array, most: int,
		out: Array[int]) -> void:
	out.clear()
	var count: int = first_keys.size()
	var has_second: bool = second_keys.size() == count
	var keep: int = mini(most, count)
	if keep <= 0:
		return
	for at: int in count:
		var kept: int = out.size()
		if kept == keep and not _nearer(first_keys, second_keys, has_second, at, out[kept - 1]):
			continue
		var place: int = kept
		while place > 0 and _nearer(first_keys, second_keys, has_second, at, out[place - 1]):
			place -= 1
		if kept == keep:
			out.remove_at(kept - 1)
		out.insert(place, at)


## Rule 13 for a reach (ADR-0018 Decision 5): writes into `out` the first `most` of `ids`, smaller
## off-angle first (formula 1's, lead ruling 5 on story 003), then smaller gap, ties by bearer
## order. `angles` and `gaps` are parallel to `ids`; `out` is cleared first. No chance.
static func order_reach(ids: Array[BearerId], angles: PackedFloat32Array, gaps: PackedFloat32Array,
		most: int, out: Array[BearerId]) -> void:
	var positions: Array[int] = []
	nearest_first(angles, gaps, most, positions)
	_ids_at(ids, positions, out)


## Rule 13 for a burst (ADR-0018 Decision 5): writes into `out` the first `most` of `ids` by
## smaller distance, ties by bearer order. `distances` is parallel to `ids` (Hits passes formula
## 9's, to each body's nearest point, `burst_distance`); `out` is cleared first. No chance.
static func order_burst(ids: Array[BearerId], distances: PackedFloat32Array, most: int,
		out: Array[BearerId]) -> void:
	var positions: Array[int] = []
	nearest_first(distances, PackedFloat32Array(), most, positions)
	_ids_at(ids, positions, out)


# Clears `out` and fills it with the ids at `positions`, in that order.
static func _ids_at(ids: Array[BearerId], positions: Array[int], out: Array[BearerId]) -> void:
	out.clear()
	for at: int in positions:
		out.append(ids[at])


# True when candidate `a` is strictly nearer than `b` by rule 13; equal keys keep the earlier.
static func _nearer(first_keys: PackedFloat32Array, second_keys: PackedFloat32Array, has_second: bool,
		a: int, b: int) -> bool:
	if first_keys[a] != first_keys[b]:
		return first_keys[a] < first_keys[b]
	if has_second and second_keys[a] != second_keys[b]:
		return second_keys[a] < second_keys[b]
	return false


## Formula 3 (rule 15): the lean of one blow, `keenness - slip + fortune_lean x (edge_striker -
## edge_receiver) + strike_lean`, held to plus or minus `lean_limit`. A strike with no striker
## passes 0 for `keenness` and `edge_striker`. The caller writes the parts into the account.
static func lean(keenness: int, slip: int, edge_striker: int, edge_receiver: int, strike_lean: int,
		tuning: HitsTuning) -> int:
	var total: int = keenness - slip + tuning.fortune_lean * (edge_striker - edge_receiver) + strike_lean
	return clampi(total, -tuning.lean_limit, tuning.lean_limit)


## Formula 4 (rules 5, 15, 16): how cleanly a blow lands. A strike that does not roll quality is
## solid; an open receiver is telling; neither draws. Otherwise one `next_int(1, 100)` from
## `chance` (Hits' own stream, ADR-0005 Decision 7; in a hit it comes after the hero pick and
## before harm, ADR-0018 Decision 5), and roll plus `lean_value` at or below `glance_line` is
## glancing, above `telling_line` telling, else solid. Writes the roll into `account.quality_roll`,
## 0 when none was drawn.
static func quality(lean_value: int, rolls_quality: bool, is_open: bool, tuning: HitsTuning,
		chance: ChanceSource, account: HitAccount) -> HitResult.Quality:
	account.quality_roll = 0
	if not rolls_quality:
		return HitResult.Quality.SOLID
	if is_open:
		return HitResult.Quality.TELLING
	var roll: int = chance.next_int(QUALITY_ROLL_LOW, QUALITY_ROLL_HIGH)
	account.quality_roll = roll
	var total: int = roll + lean_value
	if total <= tuning.glance_line:
		return HitResult.Quality.GLANCING
	if total > tuning.telling_line:
		return HitResult.Quality.TELLING
	return HitResult.Quality.SOLID


## Formula 5's quality multiplier (rule 15): `glance_mult`, 1 or `telling_mult`. NONE, a blow
## touched for 0 or immune, multiplies by 1; it never reaches formula 5.
static func quality_mult(quality_value: HitResult.Quality, tuning: HitsTuning) -> float:
	match quality_value:
		HitResult.Quality.GLANCING:
			return tuning.glance_mult
		HitResult.Quality.TELLING:
			return tuning.telling_mult
	return 1.0


## Rule 18: the ward stat a kind brings, `ward_<id>`, for heroes and for creatures.
static func ward_stat_of(kind_id: StringName) -> StringName:
	return StringName(WARD_STAT_PATTERN % kind_id)


## Formula 5 (rules 17, 18, 19): the harm of one hit on one receiver. One `next_int(low, high)`
## from `chance` (the third of a hit's draws, after the hero pick and quality; ADR-0018 Decision 5),
## then might if the strike uses it (raw never below 1), times the quality's multiplier, less
## `armour` when `kind` is one armour meets and the strike does not ignore armour (never below the
## `armour_leak` share), less the ward in per cent held to `ward_min`..`ward_max` (0 when the strike
## ignores wards), rounded once with halves upward and held to 1..`HitsTuning.HARM_CAP`.
## A strike whose high harm is 0 carries no harm: 0, nothing drawn (rule 17; lead ruling 1).
## Immunity is the caller's (story 016). `might` is the striker's final might, 0 for no striker;
## `armour` and `ward` the receiver's final stats. Writes each step into `account` and the harm and
## rule 26's turned flag into `result`, clearing what it fills first. Returns the harm.
## `ward_stat`, when given, is `ward_stat_of(kind.id)` made once by the caller (story 037: Hits
## keeps one per kind, so no text is formatted per hit); left empty, it is made here.
static func harm(blow: Strike, kind: HarmKind, might: int, quality_value: HitResult.Quality,
		armour: int, ward: int, tuning: HitsTuning, chance: ChanceSource, account: HitAccount,
		result: HitResult, ward_stat: StringName = &"") -> int:
	account.harm_low = blow.harm_low
	account.harm_high = blow.harm_high
	account.harm_rolled = 0
	account.might_added = 0
	account.quality_mult = 0.0
	account.armour_taken = 0.0
	account.leak_applied = false
	account.ward_stat = &""
	account.ward_pct = 0
	account.harm_worked = 0
	result.harm_worked = 0
	result.turned = false
	if blow.harm_high <= 0:
		return 0
	var rolled: int = chance.next_int(blow.harm_low, blow.harm_high)
	account.harm_rolled = rolled
	var might_added: int = might if blow.uses_might else 0
	account.might_added = might_added
	var raw: int = maxi(1, rolled + might_added)
	var mult: float = quality_mult(quality_value, tuning)
	account.quality_mult = mult
	var struck: float = raw * mult
	var through: float = struck
	if kind.armour_meets and not blow.ignores_armour:
		var leak: float = struck * tuning.armour_leak
		var cut: float = struck - armour
		account.leak_applied = leak > cut
		through = maxf(leak, cut)
	account.armour_taken = struck - through
	result.turned = account.armour_taken >= struck * tuning.turned_share and account.armour_taken > 0.0
	var ward_value: int = 0
	if not blow.ignores_wards:
		ward_value = clampi(ward, tuning.ward_min, tuning.ward_max)
		account.ward_stat = ward_stat if ward_stat != &"" else ward_stat_of(kind.id)
	account.ward_pct = ward_value
	var worked: int = clampi(round_half_up(through * (1.0 - ward_value / 100.0)), 1, HitsTuning.HARM_CAP)
	account.harm_worked = worked
	result.harm_worked = worked
	return worked


## Formula 5's one rounding: to the nearest whole number, halves upward (toward plus infinity,
## negative values included), never `roundi`, which takes halves away from 0.
static func round_half_up(value: float) -> int:
	return floori(value + 0.5)


## Formula 6's `jolt_now`: the strike's jolt times the quality's multiplier (`quality_mult`),
## rounded once with halves upward. 0 to 150 within rule 5's limits.
static func jolt_now(jolt: int, quality_mult_value: float) -> int:
	return round_half_up(jolt * quality_mult_value)


## Formula 6 (rule 21; ADR-0018 Decision 5): true when a blow staggers its receiver. The jolt is
## above 0, `jolt_now` meets `footing` (the receiver's final footing), and the receiver is not
## resting: it was last staggered at `last_stagger_time` (world seconds; `NEVER_STAGGERED` when
## never), and a receiver staggered less than `stagger_rest` before `now` is resting. The formula's
## other two terms, went down and immune, come from the same hit after its harm is applied, and
## the caller holds them (a receiver that went down or was immune is never staggered). No chance.
static func staggers(jolt: int, quality_mult_value: float, footing: int, last_stagger_time: float,
		now: float, tuning: HitsTuning) -> bool:
	if jolt <= 0:
		return false
	if jolt_now(jolt, quality_mult_value) < footing:
		return false
	return now - last_stagger_time >= tuning.stagger_rest


## Rule 14 and formula 2 (TR-hits-009; ADR-0018 Decision 5): the slot of the hero who takes a blow
## that falls on `one`. The candidates are the slots of `covering` that are in `standing` (a Down
## hero's cover counts for nothing), else every slot of `standing`; one `next_int(0, n - 1)` from
## `chance` (Hits' own stream, the first of a hit's draws) picks among the `n` candidates in the
## order given, also when `n` is 1 (ruling R99 point 14). With no candidate: -1 and no draw, and
## the party is not touched. `standing` is the Standing slots now, a hero put Down earlier in the
## frame left out; `covering` is `CoverSource.covering`'s answer. Allocates nothing.
static func pick_hero(standing: Array[int], covering: Array[int], chance: ChanceSource) -> int:
	var covering_standing: int = _count_covering(standing, covering)
	if covering_standing > 0:
		var nth: int = chance.next_int(0, covering_standing - 1)
		for slot: int in covering:
			if standing.has(slot):
				if nth == 0:
					return slot
				nth -= 1
	if standing.is_empty():
		return -1
	return standing[chance.next_int(0, standing.size() - 1)]


## Formula 2: the odds that the hero in `slot` takes a blow that falls on `one`; 0 when not
## Standing, 1 / covering when covering, 0 when another Standing hero covers, else 1 / standing.
## The account's `hero_odds` (rule 25). No chance.
static func hero_chance(slot: int, standing: Array[int], covering: Array[int]) -> float:
	if not standing.has(slot):
		return 0.0
	var covering_standing: int = _count_covering(standing, covering)
	if covering_standing > 0:
		return 1.0 / covering_standing if covering.has(slot) else 0.0
	return 1.0 / standing.size()


## Rule 14: clears `out` and fills it with the slots a blow on the party falls on. `ONE`: the one
## `pick_hero` chooses, or none (one draw whenever a hero can be chosen). `ALL`: every slot of
## `standing` in the order given (slot order), cover ignored, nothing drawn.
static func heroes_struck(falls_on: Strike.FallsOn, standing: Array[int], covering: Array[int],
		chance: ChanceSource, out: Array[int]) -> void:
	out.clear()
	if falls_on == Strike.FallsOn.ALL:
		out.append_array(standing)
		return
	var slot: int = pick_hero(standing, covering, chance)
	if slot != -1:
		out.append(slot)


# How many slots of `covering` are Standing.
static func _count_covering(standing: Array[int], covering: Array[int]) -> int:
	var count: int = 0
	for slot: int in covering:
		if standing.has(slot):
			count += 1
	return count



## Formula 7: the per cent of the health limit a fall of `height` metres costs. 0 at or below
## `safe_fall`; past it `fall_pct_start` doubling every `fall_double_m`, held at `fall_pct_max`
## before anything is multiplied, so no height is too great to work out (a power too large for a
## float is infinity, which the hold takes).
static func fall_pct(height: float, tuning: HitsTuning) -> float:
	if not height > tuning.safe_fall:
		return 0.0
	var doublings: float = (height - tuning.safe_fall) / tuning.fall_double_m
	return minf(float(tuning.fall_pct_max), tuning.fall_pct_start * pow(2.0, doublings))


## Formula 7: what a fall of `height` metres costs one who has the health limit `max_health`:
## `ceil(round(max_health * fall_pct / 100, 3))`, never above the limit nor `harm_cap`.
## Armour and wards do not meet it (rule 23).
static func fall_cost(height: float, max_health: int, tuning: HitsTuning) -> int:
	var pct: float = fall_pct(height, tuning)
	if pct <= 0.0:
		return 0
	return clampi(share_up(max_health, pct), 0, mini(maxi(max_health, 0), HitsTuning.HARM_CAP))


## Formulas 7 and 8: `pct` per cent of `max_health`, rounded to the nearest thousandth and then
## up, so a share that comes out whole is not pushed up by noise in the arithmetic.
static func share_up(max_health: int, pct: float) -> int:
	return ceili(snappedf(max_health * pct / 100.0, 0.001))


## Formula 8: what a return to safe ground costs a hero with the limit `max_health`, before the
## hold at `health - 1`: `ceil(round(max_health * return_pct / 100, 3))`. The cost a merge
## compares (rule 23). The cause `stuck` costs nothing; that is the caller's.
static func return_cost(max_health: int, tuning: HitsTuning) -> int:
	return maxi(share_up(max_health, tuning.return_pct), 0)


## Formula 8's hold: what a return charge of `cost` takes from a hero with `health`, never the
## last point. 0 for a hero at 1 health or Down.
static func return_harm(cost: int, health: int) -> int:
	return clampi(cost, 0, maxi(health - 1, 0))


## Rule 23's merge: the second of a landing and a return within `fall_merge_time` is charged only
## what its cost exceeds the first's by, `max(0, second_cost - first_cost)`. The costs are
## compared, not the amounts taken; the caller then holds it as the second is held.
static func merged_charge(second_cost: int, first_cost: int) -> int:
	return maxi(second_cost - first_cost, 0)

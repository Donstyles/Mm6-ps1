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
## Formula 4: the lowest quality roll. The roll is 1 to 100 by the formula, not a Tuning Knob.
const QUALITY_ROLL_LOW: int = 1
## Formula 4: the highest quality roll.
const QUALITY_ROLL_HIGH: int = 100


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


## Formula 1's gap: the flat distance between two bodies, edge to edge, in metres.
## `flat_distance` is between their middles (rule 7).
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


## Rule 13 (TR-hits-008): writes into `out` the positions of the first `most` candidates,
## nearest first. Smaller `first_keys` first (a reach's angle, a burst's distance), then smaller
## `second_keys` (a reach's gap; empty for a burst), then the earlier position, so a caller that
## lists candidates in bearer order gets ADR-0018's ties by bearer order. No chance. `out` is
## cleared first. The ordering part of ADR-0018's `order_reach` and `order_burst`.
static func nearest_first(first_keys: PackedFloat32Array, second_keys: PackedFloat32Array, most: int,
		out: Array[int]) -> void:
	out.clear()
	var count: int = first_keys.size()
	var has_second: bool = second_keys.size() == count
	while out.size() < mini(most, count):
		var best: int = -1
		for at: int in count:
			if out.has(at):
				continue
			if best == -1 or _nearer(first_keys, second_keys, has_second, at, best):
				best = at
		out.append(best)


## Rule 13 for a reach (ADR-0018 Decision 5): writes into `out` the first `most` of `ids`, smaller
## off-angle first (formula 1's, lead ruling 5 on story 003), then smaller gap, ties by bearer
## order. `angles` and `gaps` are parallel to `ids`; `out` is cleared first. No chance.
static func order_reach(ids: Array[BearerId], angles: PackedFloat32Array, gaps: PackedFloat32Array,
		most: int, out: Array[BearerId]) -> void:
	var positions: Array[int] = []
	nearest_first(angles, gaps, most, positions)
	_ids_at(ids, positions, out)


## Rule 13 for a burst (ADR-0018 Decision 5): writes into `out` the first `most` of `ids` by
## smaller distance, ties by bearer order. `distances` is parallel to `ids`; `out` is cleared
## first. No chance.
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

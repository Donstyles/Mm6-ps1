## The activity step (ADR-0020 Decisions 5 and 6; ADR-0010 Decision 13 and its sixth amendment):
## which creatures of the held place are Active (they think, in the `ThinkRing`), Still (a body in
## the `MoverRegistry`, nothing of their own) or Dormant (nothing; their record kept). Runs first
## in `w2_creatures`, before the path queue serves and any creature thinks (`CreatureFrame`).
##
## A recompute, every `activity_interval` of world time, in the step the party's piece changed (a
## fall, a lift or a stair into another piece: a pit wakes the frame the party's feet pass in) and
## in the step after a gate's way opened or closed (ADR-0020 Decision 7: the parts move in
## `w4_bodies`, so a door opened in frame n wakes the creatures behind it in frame n + 1, before
## their first think; the step compares the gates' serial once and reads no gate per creature):
## 1. the party's visibility row, read from `ActivityPlace` (the table, never `PieceCuller`);
## 2. for each size class with a living creature, a Dijkstra from the party's piece over the class's
##    route graph reversed (creature to party), open edges only, stopping at `route_reach_max`;
## 3. the candidates, listed by the piece-to-creatures index in the pieces each search reached and
##    the pieces of the party's row, each tested by `ActivityRules.is_candidate`;
## 4. `ActivityRules.rank` and `ActivityRules.cut_tiers` over the working set: every Active and
##    Still creature and every candidate (a quiet Dormant creature that is no candidate stays
##    Dormant and takes no slot, so it is left out);
## 5. the changes applied in rank order: from Dormant, the body set in the registry at its kept
##    place; into Active, the ring joined just behind the cursor; out of Active, the ring left and
##    the path queue told to forget; into Dormant, the body taken out of the registry.
## Across a floor (story 105): `route_cost_of` is formula 1's route for hearing, and
## `cry_across_floor` is the cry's own search, bounded by `cry_range`, once a crier per `cry_rest`.
## Waking (story 104; ADR-0020 Decision 7): `ask_wake` (harm, a cry, a push) only records a request
## and asks a recompute in the next step. There each request, in the order asked and before the
## tier cut, takes a free Active slot under `creatures_active_max`; else the place of the
## lowest-ranked quiet Active creature, which moves down to Still at once; else, when every Active
## creature is engaged, a slot past the cap up to `creatures_active_ceiling`; else it waits, and
## every request behind it, until a slot frees (a recompute after an Active creature is taken out,
## or the interval's). A request waiting ranks as a creature that is not quiet. `creatures_within`
## is the cry's listing (GDD rule 11), any tier.
## Never writes a creature's record. Allocates nothing per frame once every array has held its
## largest size (ADR-0020 Guidelines); a tier change moves a registry body, which may.
## Design: design/gdd/creature-behaviour.md rules 3, 4 and 40.
##
## Example (App or the module, at Boot and at a place's load; then each frame):
## [codeblock]
## var activity: CreatureActivity = CreatureActivity.new(knobs, active_max, still_max, place,
##         party_body, creature_view, paths, registry)
## activity.add_creature(id, placement, nav_class, sense_reach, radius, height)
## activity.ask_wake(id, CreatureActivity.WAKE_HARM)  # the harm handler, any phase
## activity.step_activity(clocks)  # first in w2_creatures
## [/codeblock]
class_name CreatureActivity
extends RefCounted

## `piece_of` for a creature in no piece (or never placed).
const NO_PIECE: int = -1
## `ask_wake`'s reasons (ADR-0020 Decision 7): harm (Hits, Conditions), a fellow's cry, a push.
const WAKE_HARM: StringName = &"harm"
const WAKE_CRY: StringName = &"cry"
const WAKE_PUSH: StringName = &"push"

const _NO_ENTRY: int = -1
const _NEVER: float = -INF
const _ACTIVE: int = ActivityRules.Tier.ACTIVE
const _STILL: int = ActivityRules.Tier.STILL
const _DORMANT: int = ActivityRules.Tier.DORMANT

var _knobs: ActivityKnobs
var _active_max: int
var _ceiling: int
var _still_max: int
var _place: ActivityPlace
var _party: PartyBodyView
var _creatures: ActivityCreatureView
var _paths: ActivityPaths
var _registry: MoverRegistry
var _ring: ThinkRing = ThinkRing.new()

# One entry a creature added, in the order added; never reused within a place.
var _ids: Array[BearerId] = []
var _entry_of: Dictionary[int, int] = {}
var _nav_class: PackedInt32Array = PackedInt32Array()
var _reach: PackedFloat32Array = PackedFloat32Array()
var _radius: PackedFloat32Array = PackedFloat32Array()
var _height: PackedFloat32Array = PackedFloat32Array()
var _living: PackedByteArray = PackedByteArray()
var _piece: PackedInt32Array = PackedInt32Array()
var _next_in_piece: PackedInt32Array = PackedInt32Array()
var _prev_in_piece: PackedInt32Array = PackedInt32Array()
var _listed: PackedInt32Array = PackedInt32Array()
# Every creature's row, by entry: its tier, delay clock and last recompute's figures.
var _rows: ActivityRows = ActivityRows.new()
# The working set of a recompute (the Active and Still creatures and the candidates), copied from
# `_rows` so the rank sorts tens of rows, not every creature of the place; `_work_entry` maps back.
var _work: ActivityRows = ActivityRows.new()
var _work_entry: PackedInt32Array = PackedInt32Array()
var _order: PackedInt32Array = PackedInt32Array()

# The piece index: the first entry in each piece, -1 for none; sized to the place's pieces.
var _piece_total: int = -1
var _head: PackedInt32Array = PackedInt32Array()
var _row: PackedByteArray = PackedByteArray()

# The searches: per size class, the living creatures; per class and piece (at
# `nav_class * _piece_total + piece`), the path cost and the recompute that wrote it. One flat
# array each, so a write never copies a shared array.
var _class_living: PackedInt32Array = PackedInt32Array()
var _cost: PackedFloat32Array = PackedFloat32Array()
var _cost_stamp: PackedInt32Array = PackedInt32Array()
var _heap_piece: PackedInt32Array = PackedInt32Array()
var _heap_cost: PackedFloat32Array = PackedFloat32Array()
var _heap_count: int = 0
var _edge_from: PackedInt32Array = PackedInt32Array()
var _edge_cost: PackedFloat32Array = PackedFloat32Array()
var _edge_gate: PackedInt32Array = PackedInt32Array()

var _stamp: int = 0
var _visited: int = 0
# The cry across a floor (story 105): each crier's world time of its last cry, `_NEVER` before
# its first; the searches made and the pieces the last cry's searches settled.
var _cry_at: PackedFloat64Array = PackedFloat64Array()
var _cry_searches: int = 0
var _cry_visited: int = 0
# The wakes (story 104): the requests in the order asked (`_wake_count` of them, at the front of
# `_wake_queue`, sized to the entries), 1 in `_waking` for an entry waiting, its last reason, and
# each entry's row in the working set (valid for the entries of the recompute under way).
var _wake_queue: PackedInt32Array = PackedInt32Array()
var _wake_count: int = 0
var _waking: PackedByteArray = PackedByteArray()
var _wake_reason: Array[StringName] = []
var _work_row: PackedInt32Array = PackedInt32Array()
var _wake_due: bool = false
var _recomputes: int = 0
var _party_piece: int = NO_PIECE
var _gate_serial: int = 0
var _party_feet: Vector3 = Vector3.ZERO
var _shot_range: float = 0.0
var _since: float = 0.0


## `knobs`: the sealed `ActivityKnobs`. `active_max` and `still_max`: ADR-0013's
## `creatures_active_max` and `creatures_still_max`, read from data by the caller. The rest are
## the narrow views the step reads and the registry it sets bodies in (ADR-0005 Decision 3).
## `active_ceiling`: `creatures_active_ceiling`, the most Active creatures a wake may make (ADR-0020
## Decision 7), held at `active_max` or over it; -1 (or any figure under `active_max`) is no wake
## past the cap.
func _init(knobs: ActivityKnobs, active_max: int, still_max: int, place: ActivityPlace,
		party: PartyBodyView, creatures: ActivityCreatureView, paths: ActivityPaths,
		registry: MoverRegistry, active_ceiling: int = -1) -> void:
	_knobs = knobs
	_active_max = active_max
	_ceiling = maxi(active_ceiling, active_max)
	_still_max = still_max
	_place = place
	_party = party
	_creatures = creatures
	_paths = paths
	_registry = registry


## Adds a creature made at a place's load (ADR-0018 Decision 12): Dormant, with no body, until a
## recompute ranks it. `placement` is its placement number (the last tie-break, rule 4),
## `nav_class` its size class's route graph, `sense_reach` its kind's (`ActivityRules.sense_reach`),
## `radius` and `height` its body's. A creature already added is left as it is.
func add_creature(id: BearerId, placement: int, nav_class: int, sense_reach: float, radius: float,
		height: float) -> void:
	if _entry_of.has(id.creature):
		return
	var entry: int = _ids.size()
	_entry_of[id.creature] = entry
	_ids.append(id)
	_nav_class.append(nav_class)
	_reach.append(sense_reach)
	_radius.append(radius)
	_height.append(height)
	_living.append(1)
	_piece.append(NO_PIECE)
	_next_in_piece.append(_NO_ENTRY)
	_prev_in_piece.append(_NO_ENTRY)
	_listed.append(0)
	_cry_at.append(_NEVER)
	_wake_queue.append(_NO_ENTRY)
	_waking.append(0)
	_wake_reason.append(&"")
	_work_row.append(_NO_ENTRY)
	_work.resize(entry + 1)
	_work_entry.append(_NO_ENTRY)
	_rows.resize(entry + 1)
	_rows.placement[entry] = placement
	_rows.tier[entry] = _DORMANT
	_rows.target[entry] = _DORMANT
	_rows.quiet[entry] = 1
	_rows.route_cost[entry] = ActivityRules.NO_ROUTE
	_rows.distance[entry] = INF
	_order.resize(entry + 1)
	if _class_living.size() <= nav_class:
		_class_living.resize(nav_class + 1)
		_size_costs()
	_class_living[nav_class] += 1
	if _piece_total > 0:
		_link(entry, _place.piece_at(_creatures.feet_of(id)))


## Takes a creature out for good (killed, or its place left): out of the ring, forgotten by the
## path queue, its body out of the registry and its entry out of the piece index; a wake it waited
## for goes with it. An Active creature taken out while a wake waits frees a slot: the next step
## recomputes. `tier_of` answers Dormant for it afterwards.
func remove_creature(id: BearerId) -> void:
	var entry: int = _entry_of.get(id.creature, _NO_ENTRY)
	if entry == _NO_ENTRY or _living[entry] == 0:
		return
	_drop_wake(entry)
	var tier: int = _rows.tier[entry]
	if tier == _ACTIVE:
		_ring.leave(entry)
		_paths.forget(id)
		if _wake_count > 0:
			_wake_due = true
	if tier != _DORMANT:
		_registry.remove_body(id)
	_unlink(entry)
	_living[entry] = 0
	_rows.tier[entry] = _DORMANT
	_rows.target[entry] = _DORMANT
	_rows.below_time[entry] = ActivityRules.NOT_BELOW
	_class_living[_nav_class[entry]] -= 1


## The party's longest shot (Hits' `shot_range` of the longest act in the party's hands), read by
## the sight test (ADR-0020 Decision 6). Set by the party's owner when the hands change.
func set_party_shot_range(metres: float) -> void:
	_shot_range = metres


## First in `w2_creatures`. Moves Active and Still creatures in the piece index, then recomputes
## when it is due: on the first step, every `activity_interval` of world time, in the step the
## party's piece changed (a point in no piece keeps the last one), in the step the gates'
## serial differs from the last step's (a gated way opened or closed since), and in the step after
## a wake was asked (`ask_wake`) or an Active creature was taken out while a wake waits. Otherwise
## does nothing more: one serial read, no gate read.
func step_activity(clocks: ClockView) -> void:
	_ensure_index()
	_since += clocks.world_step()
	track_pieces()
	var feet: Vector3 = _party.feet()
	var piece: int = _place.piece_at(feet)
	var moved: bool = piece != NO_PIECE and piece != _party_piece
	if moved:
		_party_piece = piece
	var serial: int = _place.gate_serial()
	var gates_changed: bool = serial != _gate_serial
	_gate_serial = serial
	if _recomputes > 0 and not moved and not gates_changed and not _wake_due \
			and _since + ActivityRules.TIME_EPSILON < _knobs.activity_interval:
		return
	_wake_due = false
	_party_feet = feet
	_recompute(_since)
	_since = 0.0


## Moves every Active and Still creature whose feet entered another piece to that piece in the
## index. `CreatureFrame` calls it after the moves in `w4_bodies`, so a creature that walked into
## a piece is listed there in that frame; `step_activity` calls it too.
func track_pieces() -> void:
	if _piece_total <= 0:
		return
	for entry: int in _ids.size():
		if _living[entry] == 0 or _rows.tier[entry] == _DORMANT:
			continue
		var piece: int = _place.piece_at(_creatures.feet_of(_ids[entry]))
		if piece != NO_PIECE and piece != _piece[entry]:
			_unlink(entry)
			_link(entry, piece)


## ADR-0020 Decision 7: wakes creature `id` before its next think. Records only, from any phase
## (a handler records, ADR-0006): the request, in the order asked, and `reason` (`WAKE_HARM`,
## `WAKE_CRY` or `WAKE_PUSH`); the next step recomputes and serves it (the class's comment). The
## caller has already written what the wake means to the record (harm makes the creature Hunting in
## the frame of the harm, rule 10), which the step never reads back nor rewrites. Nothing for a
## creature never added, taken out or already Active; a creature already waiting keeps its place
## in the order and takes the new reason. A Dormant creature has no body and cannot be struck, so
## only a cry wakes one.
func ask_wake(id: BearerId, reason: StringName) -> void:
	var entry: int = _entry_of.get(id.creature, _NO_ENTRY)
	if entry == _NO_ENTRY or _living[entry] == 0 or _rows.tier[entry] == _ACTIVE:
		return
	_wake_reason[entry] = reason
	_wake_due = true
	if _waking[entry] == 1:
		return
	_waking[entry] = 1
	_wake_queue[_wake_count] = entry
	_wake_count += 1


## True while a wake asked for creature `id` waits to be served.
func is_wake_waiting(id: BearerId) -> bool:
	var entry: int = _entry_of.get(id.creature, _NO_ENTRY)
	return entry != _NO_ENTRY and _waking[entry] == 1


## The reason of the wake waiting for creature `id`, or `&""` when none waits.
func wake_reason_of(id: BearerId) -> StringName:
	var entry: int = _entry_of.get(id.creature, _NO_ENTRY)
	return &"" if entry == _NO_ENTRY else _wake_reason[entry]


## How many wakes wait (past `creatures_active_ceiling`, every Active creature engaged).
func wakes_waiting() -> int:
	return _wake_count


## GDD rule 11's listing (ADR-0020 Decision 7): writes into `out` (cleared first), in the order the
## creatures were added, every living creature but `crier` listed in a piece of the index, whatever
## its tier (a Dormant one at its kept place), whose feet are within `cry_range` of the crier's,
## measured flat (rule 6's measure). The caller (the cry) keeps its pack members that are not
## `asleep` and are Unaware or Wary, sends those across a floor from the crier to
## `cry_across_floor`, and wakes each one reached with `ask_wake(id, WAKE_CRY)`. Nobody for a
## crier never added or taken out. Allocates nothing past `out`'s appends.
func creatures_within(crier: BearerId, cry_range: float, out: Array[BearerId]) -> void:
	out.clear()
	var crier_entry: int = _entry_of.get(crier.creature, _NO_ENTRY)
	if crier_entry == _NO_ENTRY or _living[crier_entry] == 0:
		return
	var at: Vector3 = _creatures.feet_of(crier)
	var reach: float = cry_range * cry_range
	for entry: int in _ids.size():
		if entry == crier_entry or _living[entry] == 0 or _piece[entry] == NO_PIECE:
			continue
		var feet: Vector3 = _creatures.feet_of(_ids[entry])
		var dx: float = feet.x - at.x
		var dz: float = feet.z - at.z
		if dx * dx + dz * dz <= reach:
			out.append(_ids[entry])


## Creature `id`'s tier. Dormant for a creature never added or taken out.
func tier_of(id: BearerId) -> ActivityRules.Tier:
	var entry: int = _entry_of.get(id.creature, _NO_ENTRY)
	if entry == _NO_ENTRY:
		return ActivityRules.Tier.DORMANT
	return _rows.tier[entry] as ActivityRules.Tier


## The think ring of the Active creatures, members by entry (`id_at`). `CreatureFrame` takes its
## thinks; only this class joins and removes.
func ring() -> ThinkRing:
	return _ring


## The creature of `entry` (a ring member).
func id_at(entry: int) -> BearerId:
	return _ids[entry]


## The piece creature `id` is listed in, or `NO_PIECE`.
func piece_of(id: BearerId) -> int:
	var entry: int = _entry_of.get(id.creature, _NO_ENTRY)
	return NO_PIECE if entry == _NO_ENTRY else _piece[entry]


## Writes into `out` (cleared first) the living creatures listed in `piece`, through the index.
## For the cry's listing (story 104) and tests.
func creatures_in_piece(piece: int, out: Array[BearerId]) -> void:
	out.clear()
	if piece < 0 or piece >= _piece_total:
		return
	var entry: int = _head[piece]
	while entry != _NO_ENTRY:
		out.append(_ids[entry])
		entry = _next_in_piece[entry]


## Creature `id`'s metres of path to the party's piece at the last recompute, or
## `ActivityRules.NO_ROUTE`. Formula 1's `route_cost` for hearing across a floor
## (`ActivityRules.heard_across_floor`): `hear_range` is under `route_reach_max`, so the step's
## search already holds it (ADR-0020 Decision 6), refreshed before any think in a frame whose gates
## or party piece changed.
func route_cost_of(id: BearerId) -> float:
	var entry: int = _entry_of.get(id.creature, _NO_ENTRY)
	return ActivityRules.NO_ROUTE if entry == _NO_ENTRY else _rows.route_cost[entry]


## GDD rule 11 across a floor (ADR-0020 Decision 7): writes into `out_reached` (cleared first)
## those of `members` whose route to `crier`'s piece, in their own size class's route graph with
## open edges only, is within `cry_range` of path (`ActivityRules.cry_reaches_across_floor`).
## `members` are the crier's pack members the caller (the cry, the core's senses) found across a
## floor from it: the line between their eye points cut and `ActivityRules.is_across_floor`.
## One search a size class among `members`, from the crier's piece, bounded by `cry_range`; at most
## one cry a crier per `cry_rest` (GDD rule 11's knob, read from data by the caller) of world time:
## a call within `cry_rest` of the crier's last makes no search and reaches nobody (rule 11: a
## creature does not cry again for `cry_rest`). A member not reached is left in its tier; waking
## one reached is `ask_wake`'s, on the same terms as harm (story 104). Nobody is reached from a
## crier taken out, never added or in no piece. Allocates nothing past `out_reached`'s appends.
func cry_across_floor(clocks: ClockView, crier: BearerId, members: Array[BearerId],
		cry_range: float, cry_rest: float, out_reached: Array[BearerId]) -> void:
	out_reached.clear()
	var crier_entry: int = _entry_of.get(crier.creature, _NO_ENTRY)
	if crier_entry == _NO_ENTRY or _living[crier_entry] == 0:
		return
	var now: float = clocks.world_time()
	if now - _cry_at[crier_entry] + ActivityRules.TIME_EPSILON < cry_rest:
		return
	_cry_at[crier_entry] = now
	_cry_visited = 0
	var start: int = _piece[crier_entry]
	if start == NO_PIECE or _piece_total <= 0:
		return
	for nav_class: int in _class_living.size():
		var searched: bool = false
		var base: int = nav_class * _piece_total
		for member: BearerId in members:
			var entry: int = _entry_of.get(member.creature, _NO_ENTRY)
			if entry == _NO_ENTRY or _living[entry] == 0 or _nav_class[entry] != nav_class:
				continue
			if not searched:
				_stamp += 1
				_cry_searches += 1
				_cry_visited += _dijkstra(nav_class, start, cry_range, false)
				searched = true
			var piece: int = _piece[entry]
			var cost: float = ActivityRules.NO_ROUTE
			if piece != NO_PIECE and _cost_stamp[base + piece] == _stamp:
				cost = _cost[base + piece]
			if ActivityRules.cry_reaches_across_floor(cost, cry_range):
				out_reached.append(member)


## Route searches `cry_across_floor` has made since this step was made. Tests and the work counts
## (story 106).
func cry_search_count() -> int:
	return _cry_searches


## Pieces the last cry's searches settled, all classes together (never past `cry_range` of path).
func cry_pieces_visited() -> int:
	return _cry_visited


## Pieces the last recompute's searches settled, all classes together (ADR-0020 Decision 6 step 1:
## tens of pieces, never past `route_reach_max`).
func pieces_visited() -> int:
	return _visited


## Recomputes since this step was made. Tests and the work counts (story 106).
func recompute_count() -> int:
	return _recomputes


# Sizes the searches' cost arrays to the classes and the pieces; every cost is stale after it.
func _size_costs() -> void:
	var size: int = _class_living.size() * maxi(_piece_total, 0)
	_cost.resize(size)
	_cost_stamp.resize(size)
	_cost_stamp.fill(0)


# Sizes the index and the searches' arrays to the held place's pieces and relists every creature;
# nothing when the count is unchanged.
func _ensure_index() -> void:
	var total: int = _place.piece_count()
	if total == _piece_total:
		return
	_piece_total = total
	_head.resize(total)
	_head.fill(_NO_ENTRY)
	_size_costs()
	var row_bytes: int = (total + 7) / 8
	_row.resize(row_bytes)
	_party_piece = NO_PIECE
	for entry: int in _ids.size():
		_piece[entry] = NO_PIECE
		_next_in_piece[entry] = _NO_ENTRY
		_prev_in_piece[entry] = _NO_ENTRY
		if _living[entry] == 1:
			_link(entry, _place.piece_at(_creatures.feet_of(_ids[entry])))


func _recompute(since_last: float) -> void:
	_recomputes += 1
	_stamp += 1
	_visited = 0
	var count: int = _ids.size()
	for entry: int in count:
		_rows.candidate[entry] = 0
		_rows.first_band[entry] = 0
		_rows.still_only[entry] = 0
		_rows.route_cost[entry] = ActivityRules.NO_ROUTE
		_rows.distance[entry] = INF
		_rows.quiet[entry] = 1
		if _living[entry] == 0:
			continue
		var id: BearerId = _ids[entry]
		if _piece[entry] == NO_PIECE:
			_link(entry, _place.piece_at(_creatures.feet_of(id)))
		if _rows.tier[entry] != _DORMANT:
			_rows.distance[entry] = _creatures.feet_of(id).distance_to(_party_feet)
			var quiet: bool = ActivityRules.is_quiet(_creatures.is_unaware(id),
					_creatures.is_hand_free(id), _creatures.is_on_ground(id), _paths.is_waiting(id),
					_creatures.has_running_mark(id))
			_rows.quiet[entry] = 1 if quiet else 0
	if _party_piece != NO_PIECE:
		_place.row_of(_party_piece, _row)
		for nav_class: int in _class_living.size():
			if _class_living[nav_class] > 0:
				_search(nav_class)
		_list_row()
	var work: int = 0
	for entry: int in count:
		if _living[entry] == 0 or (_rows.tier[entry] == _DORMANT and _rows.candidate[entry] == 0
				and _waking[entry] == 0):
			continue
		_copy_row(_rows, entry, _work, work)
		if _waking[entry] == 1:
			_work.quiet[work] = 0
		_work_entry[work] = entry
		_work_row[entry] = work
		work += 1
	ActivityRules.rank(_work, _order, work)
	_serve_wakes(work)
	ActivityRules.cut_tiers(_work, _order, since_last, _active_max, _still_max, _knobs, work)
	for at: int in work:
		var row: int = _order[at]
		var entry: int = _work_entry[row]
		var was: int = _rows.tier[entry]
		_rows.tier[entry] = _work.tier[row]
		_rows.target[entry] = _work.target[row]
		_rows.below_time[entry] = _work.below_time[row]
		var now: int = _rows.tier[entry]
		if was == now:
			continue
		var id: BearerId = _ids[entry]
		if was == _DORMANT:
			_registry.set_body(id, _creatures.feet_of(id), _radius[entry], _height[entry])
		if now == _ACTIVE:
			_ring.join(entry)
		if was == _ACTIVE:
			_ring.leave(entry)
			_paths.forget(id)
		if now == _DORMANT:
			_registry.remove_body(id)


# ADR-0020 Decision 7, before the tier cut: the requests in the order asked, each into a free
# Active slot, else the place of the lowest-ranked quiet Active creature (moved down to Still at
# once), else past the cap up to the ceiling; the first that finds none waits, and the rest behind
# it. Writes only the working set's tiers; the recompute applies them.
func _serve_wakes(work: int) -> void:
	if _wake_count == 0:
		return
	var active: int = 0
	for row: int in work:
		if _work.tier[row] == _ACTIVE:
			active += 1
	var served: int = 0
	while served < _wake_count:
		var entry: int = _wake_queue[served]
		var row: int = _work_row[entry]
		if active >= _active_max:
			var quiet_row: int = _lowest_quiet_active(work)
			if quiet_row != _NO_ENTRY:
				_work.tier[quiet_row] = _STILL
				_work.below_time[quiet_row] = ActivityRules.NOT_BELOW
				active -= 1
			elif active >= _ceiling:
				break
		_work.tier[row] = _ACTIVE
		_work.below_time[row] = ActivityRules.NOT_BELOW
		active += 1
		_waking[entry] = 0
		_wake_reason[entry] = &""
		served += 1
	for at: int in _wake_count - served:
		_wake_queue[at] = _wake_queue[at + served]
	_wake_count -= served


# The working-set row of the lowest-ranked quiet Active creature (a request waiting ranks as not
# quiet), or -1 when every Active creature is engaged.
func _lowest_quiet_active(work: int) -> int:
	var at: int = work - 1
	while at >= 0:
		var row: int = _order[at]
		if _work.tier[row] == _ACTIVE and _work.quiet[row] == 1:
			return row
		at -= 1
	return _NO_ENTRY


# Takes `entry`'s request, if one waits, out of the order.
func _drop_wake(entry: int) -> void:
	if _waking[entry] == 0:
		return
	_waking[entry] = 0
	_wake_reason[entry] = &""
	var at: int = _wake_queue.find(entry)
	if at < 0 or at >= _wake_count:
		return
	for next: int in range(at, _wake_count - 1):
		_wake_queue[next] = _wake_queue[next + 1]
	_wake_count -= 1


# Copies row `from` of `source` into row `to` of `target`.
static func _copy_row(source: ActivityRows, from: int, target: ActivityRows, to: int) -> void:
	target.placement[to] = source.placement[from]
	target.quiet[to] = source.quiet[from]
	target.candidate[to] = source.candidate[from]
	target.first_band[to] = source.first_band[from]
	target.still_only[to] = source.still_only[from]
	target.route_cost[to] = source.route_cost[from]
	target.distance[to] = source.distance[from]
	target.target[to] = source.target[from]
	target.tier[to] = source.tier[from]
	target.below_time[to] = source.below_time[from]


# Decision 6 step 1: Dijkstra from the party's piece over `nav_class`'s reversed graph, open edges
# only, no piece past `route_reach_max`; each piece settled lists its creatures of the class.
func _search(nav_class: int) -> void:
	_visited += _dijkstra(nav_class, _party_piece, _knobs.route_reach_max, true)


# Dijkstra from `start` over `nav_class`'s graph reversed (toward `start`), open edges only, no
# piece past `bound` metres of path; writes `_cost` under `_stamp` and returns the pieces settled.
# With `listing`, each piece settled lists its creatures of the class (the activity step's search);
# without, it only writes the costs (the cry's search).
func _dijkstra(nav_class: int, start: int, bound: float, listing: bool) -> int:
	var base: int = nav_class * _piece_total
	var settled: int = 0
	_heap_count = 0
	_cost[base + start] = 0.0
	_cost_stamp[base + start] = _stamp
	_push(start, 0.0)
	while _heap_count > 0:
		var piece: int = _heap_piece[0]
		var cost: float = _heap_cost[0]
		_pop()
		if cost > _cost[base + piece]:
			continue
		settled += 1
		if listing:
			_list_piece(piece, nav_class, cost)
		var edges: int = _place.edges_into(nav_class, piece, _edge_from, _edge_cost, _edge_gate)
		for index: int in edges:
			var gate: int = _edge_gate[index]
			if gate != ActivityPlace.NO_GATE and not _place.gate_open(gate):
				continue
			var next: int = _edge_from[index]
			var next_cost: float = cost + _edge_cost[index]
			if next < 0 or next >= _piece_total or next_cost > bound:
				continue
			if _cost_stamp[base + next] == _stamp and next_cost >= _cost[base + next]:
				continue
			_cost[base + next] = next_cost
			_cost_stamp[base + next] = _stamp
			_push(next, next_cost)
	return settled


# Tests each living creature of `nav_class` listed in `piece`, with `route_cost` metres of path.
func _list_piece(piece: int, nav_class: int, route_cost: float) -> void:
	var entry: int = _head[piece]
	while entry != _NO_ENTRY:
		if _nav_class[entry] == nav_class:
			_test(entry, route_cost)
		entry = _next_in_piece[entry]


# Decision 6 step 2, the row: tests every creature in a piece of the party's row not yet tested.
func _list_row() -> void:
	for byte_index: int in _row.size():
		var bits: int = _row[byte_index]
		if bits == 0:
			continue
		for bit: int in 8:
			if bits & (1 << bit) == 0:
				continue
			var piece: int = (byte_index << 3) + bit
			if piece >= _piece_total:
				return
			var entry: int = _head[piece]
			while entry != _NO_ENTRY:
				_test(entry, ActivityRules.NO_ROUTE)
				entry = _next_in_piece[entry]


# Decision 6's three conditions for one creature, once a recompute.
func _test(entry: int, route_cost: float) -> void:
	if _listed[entry] == _stamp:
		return
	_listed[entry] = _stamp
	var id: BearerId = _ids[entry]
	var reach: float = _reach[entry]
	var distance: float = _creatures.feet_of(id).distance_to(_party_feet)
	var in_row: bool = _seen(_piece[entry])
	var candidate: bool = ActivityRules.is_candidate(distance, reach, route_cost, in_row,
			_shot_range, _knobs)
	_rows.distance[entry] = distance
	_rows.route_cost[entry] = route_cost
	if not candidate:
		return
	var route: bool = ActivityRules.has_route(route_cost, _knobs)
	var sight: bool = ActivityRules.has_sight(distance, reach, in_row, _shot_range)
	var reaches: bool = sight and not route and _creatures.act_reaches_party(id)
	_rows.candidate[entry] = 1
	_rows.first_band[entry] = 1 if ActivityRules.in_first_band(route, sight, reaches) else 0
	_rows.still_only[entry] = 1 if not route and not reaches else 0


# True when `piece` is in the party's row.
func _seen(piece: int) -> bool:
	if piece < 0 or piece >= _piece_total:
		return false
	return _row[piece >> 3] & (1 << (piece & 7)) != 0


func _link(entry: int, piece: int) -> void:
	_piece[entry] = piece
	_prev_in_piece[entry] = _NO_ENTRY
	_next_in_piece[entry] = _NO_ENTRY
	if piece < 0 or piece >= _piece_total:
		_piece[entry] = NO_PIECE
		return
	var first: int = _head[piece]
	_next_in_piece[entry] = first
	if first != _NO_ENTRY:
		_prev_in_piece[first] = entry
	_head[piece] = entry


func _unlink(entry: int) -> void:
	var piece: int = _piece[entry]
	if piece == NO_PIECE:
		return
	var before: int = _prev_in_piece[entry]
	var after: int = _next_in_piece[entry]
	if before != _NO_ENTRY:
		_next_in_piece[before] = after
	else:
		_head[piece] = after
	if after != _NO_ENTRY:
		_prev_in_piece[after] = before
	_piece[entry] = NO_PIECE
	_prev_in_piece[entry] = _NO_ENTRY
	_next_in_piece[entry] = _NO_ENTRY


# The search's min-heap on cost (ties by piece, so the same on every run); grows only.
func _push(piece: int, cost: float) -> void:
	if _heap_count == _heap_piece.size():
		_heap_piece.resize(_heap_count + 16)
		_heap_cost.resize(_heap_count + 16)
	var at: int = _heap_count
	_heap_count += 1
	while at > 0:
		var parent: int = (at - 1) >> 1
		if not _lighter(piece, cost, _heap_piece[parent], _heap_cost[parent]):
			break
		_heap_piece[at] = _heap_piece[parent]
		_heap_cost[at] = _heap_cost[parent]
		at = parent
	_heap_piece[at] = piece
	_heap_cost[at] = cost


func _pop() -> void:
	_heap_count -= 1
	if _heap_count == 0:
		return
	var piece: int = _heap_piece[_heap_count]
	var cost: float = _heap_cost[_heap_count]
	var at: int = 0
	while true:
		var child: int = 2 * at + 1
		if child >= _heap_count:
			break
		if child + 1 < _heap_count and _lighter(_heap_piece[child + 1], _heap_cost[child + 1],
				_heap_piece[child], _heap_cost[child]):
			child += 1
		if not _lighter(_heap_piece[child], _heap_cost[child], piece, cost):
			break
		_heap_piece[at] = _heap_piece[child]
		_heap_cost[at] = _heap_cost[child]
		at = child
	_heap_piece[at] = piece
	_heap_cost[at] = cost


static func _lighter(piece_a: int, cost_a: float, piece_b: int, cost_b: float) -> bool:
	if cost_a != cost_b:
		return cost_a < cost_b
	return piece_a < piece_b

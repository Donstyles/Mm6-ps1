## The activity step (ADR-0020 Decisions 5 and 6; ADR-0010 Decision 13 and its sixth amendment):
## which creatures of the held place are Active (they think, in the `ThinkRing`), Still (a body in
## the `MoverRegistry`, nothing of their own) or Dormant (nothing; their record kept). Runs first
## in `w2_creatures`, before the path queue serves and any creature thinks (`CreatureFrame`).
##
## The recompute is a job over frames (ADR-0020 amendment 2026-12-14 (b); story 107). A job starts
## on the first step, every `activity_interval` of world time from the last start, in the step the
## party's piece changed (a fall, a lift or a stair into another piece) and in the step after a
## gate's way opened or closed (the parts move in `w4_bodies`; the step compares the gates' serial
## once and reads no gate per creature). Any of these while a job runs restarts it from the party's
## piece now, unless the job has run for `activity_interval` since it first started: then the new
## job is owed and starts in the step after the cut, so a job restarted every frame still ends.
## Each frame the job settles at most `activity_settle_max` pieces across its classes' searches:
## 1. for each size class with a living creature, in class order, a Dijkstra from the party's piece
##    over the class's route graph reversed (creature to party), open edges only, stopping at
##    `route_reach_max` (`ActivitySearch`, gates read as they stand in the frame each piece settles);
## 2. in the same slice (story 110), the candidates: the creatures of the class listed by the
##    piece-to-creatures index in each piece settled, and, when the class's search ends, its
##    creatures not yet tested in the pieces of the party's visibility row (read from
##    `ActivityPlace` when the job starts: the table, never `PieceCuller`), each tested by
##    `ActivityRules.is_candidate` against the party's feet when the job started. The figures are
##    the job's own until its cut: the last cut's stay readable (`route_cost_of`, a wake's serve);
## and in its last frame (the first, when the searches fit one slice), past its own slice's listing:
## 3. `ActivityRules.rank`, the wakes and `ActivityRules.cut_tiers` over the working set: every
##    Active and Still creature, every candidate and every creature waiting for its wake. The
##    demote clock counts the world time since the last cut;
## 4. the changes applied in rank order: from Dormant, the body set in the registry at its kept
##    place; into Active, the ring joined just behind the cursor; out of Active, the ring left and
##    the path queue told to forget; into Dormant, the body taken out of the registry.
## Until the cut every creature keeps the tier of the last one. Only the working set is touched: no
## pass over every placed creature. Each creature's candidate figures are kept on two sides, the
## last cut's and the running job's, each stamped with the job that wrote it, as the searches' costs
## are with their round: a restart takes a new stamp and so drops what it had listed, and the cut
## makes the job's side the last cut's. Feet are read only for Active and Still creatures (each
## step, kept for the listing) and a Dormant creature's kept place is the feet it had when it went
## Dormant; the quiet test is read only for Active and Still creatures, and the act's reach only for
## candidates by sight.
## Across a floor (story 105): `route_cost_of` is formula 1's route for hearing, as the last cut
## left it, and `cry_across_floor` is the cry's own search, bounded by `cry_range`, once a crier
## per `cry_rest`, never touching the job's.
## Waking (stories 104 and 108; ADR-0020 Decision 7): `ask_wake` (harm, a cry, a push) only records
## a request. The next step serves it with no search, against the tiers and the figures the last
## cut left (in the cut itself when a job ends in that step): each request, in the order asked,
## takes a free Active slot under `creatures_active_max`; else the place of the lowest-ranked quiet
## Active creature, which moves down to Still at once when step 4 leaves the Still tier room for it
## (a woken Still creature gives up its own slot, else the lowest-ranked quiet Still creature ranked
## out goes Dormant at once; `creatures_still_max` holds on every frame); else, when no Active
## creature is quiet or nobody can be let go, a slot past the cap up to `creatures_active_ceiling`;
## else it waits, and every request behind it, until a slot frees (the step after an Active creature
## is taken out, or a cut). A request waiting ranks as a creature that is not quiet.
## `creatures_within` is the cry's listing (GDD rule 11).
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
const _DORMANT: int = ActivityRules.Tier.DORMANT
# A search settled to its end in one call (the cry's): more pieces than any place holds.
const _ALL_PIECES: int = 1 << 30
# `_fig_job` of a side no job has written.
const _NEVER_LISTED: int = -1
# `_fig_flags`' bits: a candidate, in the first band, a candidate by sight alone.
const _FIG_CANDIDATE: int = 1
const _FIG_FIRST_BAND: int = 2
const _FIG_STILL_ONLY: int = 4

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
# Each creature's feet as last read: every step for an Active or Still one (`track_pieces`); for a
# Dormant one, its kept place, read when it was added or last had a body.
var _feet: PackedVector3Array = PackedVector3Array()
# Each creature's candidate figures on two sides, at `entry * 2 + side` (story 110): the side of the
# last cut (`_front`, written by the job `_front_job`) and the running job's (the other, under
# `_job_stamp`). A side's figures hold only while its stamp is that side's job; `_NEVER_LISTED`
# before any. Flags: `_FIG_CANDIDATE`, `_FIG_FIRST_BAND`, `_FIG_STILL_ONLY`.
var _fig_job: PackedInt32Array = PackedInt32Array()
var _fig_route: PackedFloat32Array = PackedFloat32Array()
var _fig_distance: PackedFloat32Array = PackedFloat32Array()
var _fig_flags: PackedByteArray = PackedByteArray()
var _front: int = 0
var _front_job: int = 0
# Every creature's row, by entry: its tier and delay clock (the figures are `_fig_*`'s).
var _rows: ActivityRows = ActivityRows.new()
# The working set of a cut or a wake (the Active and Still creatures, the last listing's candidates
# and the creatures waiting for a wake), copied from `_rows` so the rank sorts tens of rows, not
# every creature of the place; `_work_entry` maps back, `_work_mark` keeps an entry from being
# copied twice (it holds `_work_serial` once copied).
var _work: ActivityRows = ActivityRows.new()
var _work_entry: PackedInt32Array = PackedInt32Array()
var _work_mark: PackedInt32Array = PackedInt32Array()
var _work_serial: int = 0
var _order: PackedInt32Array = PackedInt32Array()
var _keys: PackedInt64Array = PackedInt64Array()
var _work_count: int = 0
# The Active and Still creatures (`_bodied_count` at the front), and each entry's place in it.
var _bodied: PackedInt32Array = PackedInt32Array()
var _bodied_at: PackedInt32Array = PackedInt32Array()
var _bodied_count: int = 0
# The last cut's candidates (`_candidate_count` at the front), in the order listed; the running
# job's in `_job_cand`, swapped in at its cut.
var _candidates: PackedInt32Array = PackedInt32Array()
var _candidate_count: int = 0
var _job_cand: PackedInt32Array = PackedInt32Array()
var _job_cand_count: int = 0

# The piece index: the first entry in each piece, -1 for none; sized to the place's pieces.
var _piece_total: int = -1
var _head: PackedInt32Array = PackedInt32Array()
var _row: PackedByteArray = PackedByteArray()

# Per size class, the living creatures.
var _class_living: PackedInt32Array = PackedInt32Array()
# The job's searches, and the cry's (story 105), each with its own heap and costs.
var _job_search: ActivitySearch
var _cry_search: ActivitySearch
# The job (story 107): whether one runs, the piece it started from, the class being searched and
# whether its search has begun, the frames it has run, the world time since it first started
# (restarts keep it), and whether a job is owed for the step after the cut. Story 110: its stamp
# (one a start or restart), the party's feet when it started, and how many of its settled pieces
# it has listed.
var _job_running: bool = false
var _job_start: int = NO_PIECE
var _job_class: int = 0
var _job_begun: bool = false
var _job_frames: int = 0
var _job_age: float = 0.0
var _job_owed: bool = false
var _jobs: int = 0
var _last_job_frames: int = 0
var _job_stamp: int = 0
var _job_feet: Vector3 = Vector3.ZERO
var _job_list_at: int = 0
var _cuts: int = 0
var _tested: int = 0

var _visited: int = 0
# The cry across a floor (story 105): each crier's world time of its last cry, `_NEVER` before
# its first; the searches made and the pieces the last cry's searches settled.
var _cry_at: PackedFloat64Array = PackedFloat64Array()
var _cry_searches: int = 0
var _cry_visited: int = 0
# The wakes (story 104): the requests in the order asked (`_wake_count` of them, at the front of
# `_wake_queue`, sized to the entries), 1 in `_waking` for an entry waiting, its last reason, and
# each entry's row in the working set (valid for the entries of the cut or wake under way).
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
# World time since the last job started (the interval's clock) and since the last cut (the
# `demote_delay` clock's step).
var _since_start: float = 0.0
var _since_cut: float = 0.0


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
	_job_search = ActivitySearch.new(place)
	_cry_search = ActivitySearch.new(place)


## Adds a creature made at a place's load (ADR-0018 Decision 12): Dormant, with no body, until a
## cut ranks it. `placement` is its placement number (the last tie-break, rule 4), `nav_class` its
## size class's route graph, `sense_reach` its kind's (`ActivityRules.sense_reach`), `radius` and
## `height` its body's. A creature already added is left as it is.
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
	_feet.append(_creatures.feet_of(id))
	for side: int in 2:
		_fig_job.append(_NEVER_LISTED)
		_fig_route.append(ActivityRules.NO_ROUTE)
		_fig_distance.append(INF)
		_fig_flags.append(0)
	_job_cand.append(_NO_ENTRY)
	_cry_at.append(_NEVER)
	_wake_queue.append(_NO_ENTRY)
	_waking.append(0)
	_wake_reason.append(&"")
	_work_row.append(_NO_ENTRY)
	_work.resize(entry + 1)
	_work_entry.append(_NO_ENTRY)
	_work_mark.append(0)
	_bodied.append(_NO_ENTRY)
	_bodied_at.append(_NO_ENTRY)
	_candidates.append(_NO_ENTRY)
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
		_size_searches()
	_class_living[nav_class] += 1
	if _piece_total > 0:
		_link(entry, _place.piece_at(_feet[entry]))


## Takes a creature out for good (killed, or its place left): out of the ring, forgotten by the
## path queue, its body out of the registry and its entry out of the piece index; a wake it waited
## for goes with it. An Active creature taken out while a wake waits frees a slot: the next step
## serves the wakes. A job under way goes on without it. `tier_of` answers Dormant for it afterwards.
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
		_unbody(entry)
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


## First in `w2_creatures`. Moves Active and Still creatures in the piece index; starts a job (or
## restarts the running one) on the first step, every `activity_interval` of world time from the
## last start, in the step the party's piece changed (a point in no piece keeps the last one) and
## in the step the gates' serial differs from the last step's; runs one slice of the job, cutting
## in its last frame; and, in a step with no cut, serves the wakes asked since the last step with
## no search. Otherwise does nothing more: one serial read, no gate read.
func step_activity(clocks: ClockView) -> void:
	_ensure_index()
	var world_step: float = clocks.world_step()
	_since_start += world_step
	_since_cut += world_step
	if _job_running:
		_job_age += world_step
	track_pieces()
	var feet: Vector3 = _party.feet()
	var piece: int = _place.piece_at(feet)
	var moved: bool = piece != NO_PIECE and piece != _party_piece
	if moved:
		_party_piece = piece
	var serial: int = _place.gate_serial()
	var gates_changed: bool = serial != _gate_serial
	_gate_serial = serial
	if _jobs == 0 or moved or gates_changed or (_job_owed and not _job_running) \
			or _since_start + ActivityRules.TIME_EPSILON >= _knobs.activity_interval:
		_ask_job(feet)
	var cut: bool = false
	if _job_running:
		cut = _run_slice()
	if _wake_due and not cut and _wake_count > 0:
		_serve_alone()
	_wake_due = false


## Moves every Active and Still creature whose feet entered another piece to that piece in the
## index, and keeps its feet for the listing. `CreatureFrame` calls it after the moves in
## `w4_bodies`, so a creature that walked into a piece is listed there in that frame;
## `step_activity` calls it too. Reads no Dormant creature.
func track_pieces() -> void:
	if _piece_total <= 0:
		return
	for at: int in _bodied_count:
		var entry: int = _bodied[at]
		var feet: Vector3 = _creatures.feet_of(_ids[entry])
		_feet[entry] = feet
		var piece: int = _place.piece_at(feet)
		if piece != NO_PIECE and piece != _piece[entry]:
			_unlink(entry)
			_link(entry, piece)


## ADR-0020 Decision 7: wakes creature `id` before its next think. Records only, from any phase
## (a handler records, ADR-0006): the request, in the order asked, and `reason` (`WAKE_HARM`,
## `WAKE_CRY` or `WAKE_PUSH`); the next step serves it with no search (the class's comment). The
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


## Creature `id`'s metres of path to the party's piece at the last cut, or
## `ActivityRules.NO_ROUTE` (no route within `route_reach_max`, not listed by the last cut's job,
## or taken out).
## Formula 1's `route_cost` for hearing across a floor (`ActivityRules.heard_across_floor`):
## `hear_range` is under `route_reach_max`, so the job's search already holds it (ADR-0020
## Decision 6), refreshed when the job begun after the gates or the party's piece changed ends.
func route_cost_of(id: BearerId) -> float:
	var entry: int = _entry_of.get(id.creature, _NO_ENTRY)
	if entry == _NO_ENTRY or _living[entry] == 0:
		return ActivityRules.NO_ROUTE
	var slot: int = entry * 2 + _front
	return _fig_route[slot] if _fig_job[slot] == _front_job else ActivityRules.NO_ROUTE


## GDD rule 11 across a floor (ADR-0020 Decision 7): writes into `out_reached` (cleared first)
## those of `members` whose route to `crier`'s piece, in their own size class's route graph with
## open edges only, is within `cry_range` of path (`ActivityRules.cry_reaches_across_floor`).
## `members` are the crier's pack members the caller (the cry, the core's senses) found across a
## floor from it: the line between their eye points cut and `ActivityRules.is_across_floor`.
## One search a size class among `members`, from the crier's piece, bounded by `cry_range`, with
## its own heap and costs (a job under way is untouched); at most one cry a crier per `cry_rest`
## (GDD rule 11's knob, read from data by the caller) of world time: a call within `cry_rest` of
## the crier's last makes no search and reaches nobody (rule 11: a creature does not cry again for
## `cry_rest`). A member not reached is left in its tier; waking one reached is `ask_wake`'s, on
## the same terms as harm (story 104). Nobody is reached from a crier taken out, never added or in
## no piece. Allocates nothing past `out_reached`'s appends.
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
	_cry_search.new_round()
	for nav_class: int in _class_living.size():
		var searched: bool = false
		for member: BearerId in members:
			var entry: int = _entry_of.get(member.creature, _NO_ENTRY)
			if entry == _NO_ENTRY or _living[entry] == 0 or _nav_class[entry] != nav_class:
				continue
			if not searched:
				_cry_searches += 1
				_cry_search.begin(nav_class, start, cry_range)
				_cry_visited += _cry_search.settle(_ALL_PIECES)
				searched = true
			var cost: float = _cry_search.cost_of(nav_class, _piece[entry])
			if ActivityRules.cry_reaches_across_floor(cost, cry_range):
				out_reached.append(member)


## Route searches `cry_across_floor` has made since this step was made. Tests and the work counts
## (story 106).
func cry_search_count() -> int:
	return _cry_searches


## Pieces the last cry's searches settled, all classes together (never past `cry_range` of path).
func cry_pieces_visited() -> int:
	return _cry_visited


## Pieces the last finished job's searches settled, all classes together (ADR-0020 Decision 6 step
## 1: tens of pieces, never past `route_reach_max`). A wake leaves it as it is.
func pieces_visited() -> int:
	return _visited


## Pieces the running job (or, between jobs, the last one) has settled so far, all classes
## together. Tests and the work counts.
func job_pieces_settled() -> int:
	return _job_search.settled_count()


## Times the tiers were worked out since this step was made: each job's cut, and each step that
## served wakes with no search. Tests and the work counts (story 106).
func recompute_count() -> int:
	return _recomputes


## Jobs' cuts since this step was made (story 107).
func cut_count() -> int:
	return _cuts


## Jobs started or restarted since this step was made (story 107).
func job_count() -> int:
	return _jobs


## True while a job runs: it has settled part of its searches and not yet cut.
func is_job_running() -> bool:
	return _job_running


## Creatures the jobs' listings have tested since this step was made (story 110): a test reads it
## frame by frame to see each piece's creatures listed in the slice that settles the piece.
func listing_count() -> int:
	return _tested


## The rows of the last cut's or wake's working set (story 110), read-only: the first
## `last_work_count()` are that working set's, as ranked. Tests compare the rank with a reference.
func last_work_rows() -> ActivityRows:
	return _work


## The rank order of the last working set: its first `last_work_count()` entries, read-only.
func last_work_order() -> PackedInt32Array:
	return _order


## The rows in the last cut's or wake's working set.
func last_work_count() -> int:
	return _work_count


## The frames the last finished job ran, its first and its last included (story 107; place
## pipeline story 081 reports the same figure from the bake).
func last_job_frames() -> int:
	return _last_job_frames


# Sizes the searches to the classes and the pieces; every cost is stale after a piece change.
func _size_searches() -> void:
	var pieces: int = maxi(_piece_total, 0)
	_job_search.size_to(_class_living.size(), pieces)
	_cry_search.size_to(_class_living.size(), pieces)


# Sizes the index and the searches' arrays to the held place's pieces and relists every creature
# at its kept feet (no read: an Active or Still one's are this step's, a Dormant one's its kept
# place); nothing when the count is unchanged. A job under way is dropped (its costs are stale) and
# owed.
func _ensure_index() -> void:
	var total: int = _place.piece_count()
	if total == _piece_total:
		return
	_piece_total = total
	_head.resize(total)
	_head.fill(_NO_ENTRY)
	_size_searches()
	var row_bytes: int = (total + 7) / 8
	_row.resize(row_bytes)
	_party_piece = NO_PIECE
	if _job_running:
		_job_running = false
		_job_owed = true
	for entry: int in _ids.size():
		_piece[entry] = NO_PIECE
		_next_in_piece[entry] = _NO_ENTRY
		_prev_in_piece[entry] = _NO_ENTRY
		if _living[entry] == 1:
			_link(entry, _place.piece_at(_feet[entry]))


# Starts a job from the party's piece now and `feet`, or restarts the running one (a new stamp: what
# it had listed is dropped); a job that has run for `activity_interval` since it first started is
# not restarted: the next is owed for after its cut.
func _ask_job(feet: Vector3) -> void:
	if _job_running and _job_age + ActivityRules.TIME_EPSILON >= _knobs.activity_interval:
		_job_owed = true
		return
	if not _job_running:
		_job_age = 0.0
	_job_running = true
	_job_owed = false
	_jobs += 1
	_since_start = 0.0
	_job_start = _party_piece
	_job_class = 0
	_job_begun = false
	_job_frames = 0
	_job_search.new_round()
	_job_stamp += 1
	_job_feet = feet
	_job_list_at = 0
	_job_cand_count = 0
	if _job_start != NO_PIECE:
		_place.row_of(_job_start, _row)


# One frame of the job: settles at most `activity_settle_max` pieces across the classes' searches,
# in class order, a class with no living creature skipped, and lists the creatures of each piece
# settled; when a class's search ends, lists its creatures left in the row's pieces; when every
# search has ended, ranks, serves the wakes and cuts (`_finish_job`) and returns true.
func _run_slice() -> bool:
	_job_frames += 1
	if _job_start != NO_PIECE:
		var budget: int = maxi(_knobs.activity_settle_max, 1)
		var classes: int = _class_living.size()
		while _job_class < classes:
			if not _job_begun:
				if _class_living[_job_class] == 0:
					_job_class += 1
					continue
				_job_search.begin(_job_class, _job_start, _knobs.route_reach_max)
				_job_begun = true
			if budget > 0:
				budget -= _job_search.settle(budget)
			_list_settled()
			if not _job_search.is_done():
				return false
			_list_row(_job_class)
			_job_class += 1
			_job_begun = false
	_finish_job()
	return true


# The job's last frame, past its slice: the job's figures, candidates and party feet become the last
# cut's (no listing here), then the cut over the working set.
func _finish_job() -> void:
	_job_running = false
	_last_job_frames = _job_frames
	_visited = _job_search.settled_count()
	_front = 1 - _front
	_front_job = _job_stamp
	var held: PackedInt32Array = _candidates
	_candidates = _job_cand
	_job_cand = held
	_candidate_count = _job_cand_count
	_job_cand_count = 0
	_party_feet = _job_feet
	_cuts += 1
	_work_out_tiers(true)
	_since_cut = 0.0


# A step with wakes and no cut: the wakes served against the last cut's tiers and figures, with no
# search and no listing (ADR-0020 amendment 2026-12-14 (b), "A wake needs no search").
func _serve_alone() -> void:
	_work_out_tiers(false)


# The working set (the last listing's candidates, the Active and Still creatures, the creatures
# waiting for a wake), ranked; the wakes served; with `cut`, the tier cut, its clock the world time
# since the last cut; then the changes applied in rank order.
func _work_out_tiers(cut: bool) -> void:
	_recomputes += 1
	_work_serial += 1
	var work: int = 0
	for at: int in _candidate_count:
		work = _add_work(_candidates[at], work)
	for at: int in _bodied_count:
		work = _add_work(_bodied[at], work)
	for at: int in _wake_count:
		work = _add_work(_wake_queue[at], work)
	_work_count = work
	ActivityRules.rank(_work, _order, work, _keys)
	_serve_wakes(work)
	if cut:
		ActivityRules.cut_tiers(_work, _order, _since_cut, _active_max, _still_max, _knobs, work)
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
			_registry.set_body(id, _feet[entry], _radius[entry], _height[entry])
			_body(entry)
		if now == _ACTIVE:
			_ring.join(entry)
		if was == _ACTIVE:
			_ring.leave(entry)
			_paths.forget(id)
		if now == _DORMANT:
			_registry.remove_body(id)
			_unbody(entry)


# Writes `entry`'s row into the working set at `work` and returns the next free row; nothing for an
# entry already copied or taken out. Its figures are the last cut's side; a creature the last cut's
# job did not test takes none (no route, its straight distance from its kept feet). The quiet test
# is read here, at the cut or the wake, for a creature with a body (lead ruling 2); a Dormant one is
# quiet; one waiting for its wake ranks as not quiet.
func _add_work(entry: int, work: int) -> int:
	if _work_mark[entry] == _work_serial or _living[entry] == 0:
		return work
	_work_mark[entry] = _work_serial
	var slot: int = entry * 2 + _front
	if _fig_job[slot] == _front_job:
		var flags: int = _fig_flags[slot]
		_work.candidate[work] = flags & _FIG_CANDIDATE
		_work.first_band[work] = 1 if flags & _FIG_FIRST_BAND != 0 else 0
		_work.still_only[work] = 1 if flags & _FIG_STILL_ONLY != 0 else 0
		_work.route_cost[work] = _fig_route[slot]
		_work.distance[work] = _fig_distance[slot]
	else:
		_work.candidate[work] = 0
		_work.first_band[work] = 0
		_work.still_only[work] = 0
		_work.route_cost[work] = ActivityRules.NO_ROUTE
		_work.distance[work] = _feet[entry].distance_to(_party_feet)
	var quiet: int = 1
	if _waking[entry] == 1:
		quiet = 0
	elif _rows.tier[entry] != _DORMANT:
		var id: BearerId = _ids[entry]
		quiet = 1 if ActivityRules.is_quiet(_creatures.is_unaware(id),
				_creatures.is_hand_free(id), _creatures.is_on_ground(id), _paths.is_waiting(id),
				_creatures.has_running_mark(id)) else 0
	_work.quiet[work] = quiet
	_work.placement[work] = _rows.placement[entry]
	_work.target[work] = _rows.target[entry]
	_work.tier[work] = _rows.tier[entry]
	_work.below_time[work] = _rows.below_time[entry]
	_work_entry[work] = entry
	_work_row[entry] = work
	return work + 1


# Adds `entry` to the creatures with a body.
func _body(entry: int) -> void:
	if _bodied_at[entry] != _NO_ENTRY:
		return
	_bodied[_bodied_count] = entry
	_bodied_at[entry] = _bodied_count
	_bodied_count += 1


# Takes `entry` out of the creatures with a body (the last one takes its place).
func _unbody(entry: int) -> void:
	var at: int = _bodied_at[entry]
	if at == _NO_ENTRY:
		return
	_bodied_count -= 1
	var last: int = _bodied[_bodied_count]
	_bodied[at] = last
	_bodied_at[last] = at
	_bodied[_bodied_count] = _NO_ENTRY
	_bodied_at[entry] = _NO_ENTRY


# ADR-0020 Decision 7 with amendment 2026-12-14 (b), before the tier cut: the targets of the
# working set (`ActivityRules.target_tiers`, which the cut writes again the same), then the requests
# in the order asked, each through `ActivityRules.serve_wake`: a free Active slot; else the place of
# the lowest-ranked quiet Active creature, moved down to Still only when step 4 (`hold_still`)
# leaves the Still tier room for it; else past the cap up to the ceiling. The first that finds none
# waits, and the rest behind it. Writes only the working set's tiers; the caller applies them.
func _serve_wakes(work: int) -> void:
	if _wake_count == 0:
		return
	ActivityRules.target_tiers(_work, _order, _active_max, _still_max, work)
	var served: int = 0
	while served < _wake_count:
		var entry: int = _wake_queue[served]
		if not ActivityRules.serve_wake(_work, _order, _work_row[entry], _active_max, _ceiling,
				_still_max, work):
			break
		_waking[entry] = 0
		_wake_reason[entry] = &""
		served += 1
	for at: int in _wake_count - served:
		_wake_queue[at] = _wake_queue[at + served]
	_wake_count -= served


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


# Tests each living creature of `nav_class` listed in `piece`, with `route_cost` metres of path.
func _list_piece(piece: int, nav_class: int, route_cost: float) -> void:
	var entry: int = _head[piece]
	while entry != _NO_ENTRY:
		if _nav_class[entry] == nav_class:
			_test(entry, route_cost)
		entry = _next_in_piece[entry]


# Lists the creatures of the pieces the job has settled since it last listed, each at its piece's
# cost in its class's search (final once settled).
func _list_settled() -> void:
	var settled: int = _job_search.settled_count()
	for index: int in range(_job_list_at, settled):
		var nav_class: int = _job_search.settled_class_at(index)
		var piece: int = _job_search.settled_piece_at(index)
		_list_piece(piece, nav_class, _job_search.cost_of(nav_class, piece))
	_job_list_at = settled


# Decision 6 step 2, the row, when `nav_class`'s search has ended: tests every creature of the class
# in a piece of the party's row not yet tested, with no route.
func _list_row(nav_class: int) -> void:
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
				if _nav_class[entry] == nav_class:
					_test(entry, ActivityRules.NO_ROUTE)
				entry = _next_in_piece[entry]


# Decision 6's three conditions for one creature, once a job, from its kept feet and the party's
# feet when the job started: writes its figures on the job's side under the job's stamp, and lists
# it among the job's candidates when it is one. The act's reach is read only for a candidate by
# sight alone.
func _test(entry: int, route_cost: float) -> void:
	var slot: int = entry * 2 + 1 - _front
	if _fig_job[slot] == _job_stamp:
		return
	_fig_job[slot] = _job_stamp
	_tested += 1
	var reach: float = _reach[entry]
	var distance: float = _feet[entry].distance_to(_job_feet)
	var in_row: bool = _seen(_piece[entry])
	_fig_distance[slot] = distance
	_fig_route[slot] = route_cost
	_fig_flags[slot] = 0
	if not ActivityRules.is_candidate(distance, reach, route_cost, in_row, _shot_range, _knobs):
		return
	var route: bool = ActivityRules.has_route(route_cost, _knobs)
	var sight: bool = ActivityRules.has_sight(distance, reach, in_row, _shot_range)
	var reaches: bool = sight and not route and _creatures.act_reaches_party(_ids[entry])
	var flags: int = _FIG_CANDIDATE
	if ActivityRules.in_first_band(route, sight, reaches):
		flags |= _FIG_FIRST_BAND
	if not route and not reaches:
		flags |= _FIG_STILL_ONLY
	_fig_flags[slot] = flags
	_job_cand[_job_cand_count] = entry
	_job_cand_count += 1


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

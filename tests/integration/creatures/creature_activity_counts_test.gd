## Creature behaviour story 106: the work counts on a two-floor place (ADR-0020 Validation 9,
## Decisions 5, 6 and 8; GDD rules 3, 4 and 40; TR-behaviour-020). `CreatureActivity` and
## `CreatureFrame` run frame by frame over `TwoFloorPlace` (two floors of 8 by 8 rooms 10 m apart,
## an open stair, a gated stair behind a portcullis, a grating) with 200 placements and a real
## `MoverRegistry`, while the party walks the upper floor from the grating to the open stair, along
## the far side and down to the gated stair, which opens as it starts the last leg. Each frame the
## suite reads every creature's tier and checks: the thinks against the ring's bound
## `ceil(active x step / think_interval) + 1` with `active` at most `creatures_active_max`; the
## registry's bodies at most `creatures_active_max + creatures_still_max`; time, thinks, moves and
## path requests (asked and served) only for Active creatures; and the roster's read, whose
## candidates are the living creatures with a body in the registry (ADR-0018's amendment of
## 2026-12-14, Decision 13), bounded at one ray a candidate. The walk is checked to have filled
## both caps and to have met the floor below asleep, Still and Active, so it tests the caps.
## With 256 placements the activity step is timed by `FrameTimer` (a mark before `step_w2`, and
## one as the path queue's serve begins, which `CreatureFrame` calls right after the step), every
## frame of every recompute job included (story 107: the recompute is a job of at most
## `activity_settle_max` pieces a frame, cut in its last frame). Its mean, worst frame, worst slice
## (a job's frame that does not cut) and worst cut frame are written as a `PERF creature_activity:`
## log line, each figure x 1.5: the mean against the proposed 0.1 ms and every frame that does not
## cut against 0.4 ms (ADR-0013 amendment 2026-12-14 (b), row 8); the cut frames, interval frame (1)
## of amendment 2026-12-14 (d), their worst against its 1.6 ms ceiling and their mean's charge
## (mean x 1.5 less 0.4 ms) against row 14's 1.0 ms reserve (story 111). ADVISORY: no time is
## asserted (ADR-0013 Decision 3); counts block. The sweep of `activity_settle_max` is not a test (story 107 lead
## ruling 7): `tools/perf/creature_settle_sweep.gd` loads this suite and calls `timed_walk` once a
## value.
extends "res://tests/support/test_case.gd"

## `activity_settle_max` (story 107) at `place_pieces_max`: more pieces than any fixture here
## reaches, so a recompute job settles whole and cuts in the frame it starts.
const SETTLE_WHOLE: int = CreaturesSchema.PLACE_PIECES_MAX
## `activity_settle_max` as shipped in `creatures_activity_knobs.json` (story 110's measurement,
## its Builder notes; story 107 shipped 48); `activity_knobs_test` holds the file to it.
const SETTLE_SHIPPED: int = 32
## ADR-0013 Decision 2's margin from the container to the reference machine.
const MARGIN: float = 1.5
## The slice frames' percentile written beside their worst: one frame in a hundred on the shared
## container is a scheduler spike at any `activity_settle_max` (story 107's Builder notes).
const SLICE_PERCENTILE: float = 0.99
## ADR-0020 Decision 8's counts: `creatures_active_max`, `creatures_still_max`.
const ACTIVE_MAX: int = 24
const STILL_MAX: int = 24
## The roster's read at most (ADR-0020 Decision 8, Query count): one ray a creature with a body.
const READ_RAYS_MAX: int = ACTIVE_MAX + STILL_MAX
## Validation 9's crowd, and `creatures_placed_max` for the timing.
const PLACEMENTS: int = 200
const PLACED_MAX: int = 256
## One frame of world time at 60 fps.
const STEP: float = 1.0 / 60.0
## GDD rule 3's `think_interval`.
const THINK_INTERVAL: float = 0.2
## ADR-0010's `paths_per_frame_max` (world_collision_knobs.json).
const PATHS_PER_FRAME: int = 1
## How near the party, m, a creature's think asks for a path (it noticed the party).
const NOTICE: float = 12.0
## The registry's grid (`registry_grid`, 4 m).
const REGISTRY_GRID: float = 4.0
## The party's longest shot (Hits' `shot_range`).
const SHOT_RANGE: float = 30.0
## The party's walk speed, m/s, and the frames it stands at the end of the walk.
const WALK_SPEED: float = 8.0
const STAND_FRAMES: int = 180
## The walk on the upper floor, by room (row, column): from the grating west, north to the open
## stair, east along the far side, south to the gated stair. The gate opens at `GATE_LEG`'s start.
const WALK_ROOMS: Array[Vector2i] = [Vector2i(3, 4), Vector2i(3, 0), Vector2i(0, 0),
		Vector2i(0, 7), Vector2i(7, 7)]
const GATE_LEG: int = 3
## The timing: frames run first and not kept (the first recompute grows every array).
const WARM_UP_FRAMES: int = 15
## ADR-0013 row 8's proposed times, ms: the step's mean, and any one frame's, a slice included.
const MEAN_BUDGET_MS: float = 0.1
const RECOMPUTE_BUDGET_MS: float = 0.4
## ADR-0013 amendment 2026-12-14 (d), interval frame (1), the activity cut: its ceiling, ms at the
## class (4 times the step's 0.4 ms one-frame line), against which the cut frames' worst x 1.5 is
## read.
const CUT_CEILING_MS: float = 1.6
## ADR-0013 amendment 2026-12-14 (d): row 14's reserve, ms, from which interval frame (1)'s charge
## (the cut frames' mean x 1.5 less `RECOMPUTE_BUDGET_MS`) is taken.
const CUT_RESERVE_MS: float = 1.0
const USEC_PER_MS: float = 1000.0
const PERF_PREFIX: String = "PERF creature_activity:"
const PERF_TAG: StringName = &"perf"
## Marked on the timer just before `step_w2`; the queue's serve marks the activity step's end.
const STEP_MARK: StringName = &"w2_began"

const A: int = ActivityRules.Tier.ACTIVE
const S: int = ActivityRules.Tier.STILL
const D: int = ActivityRules.Tier.DORMANT

var _clocks: ClockView
var _writer: ClockWriter
var _place: TwoFloorPlace
var _creatures: FakeActivityCreatures
var _paths: ServingActivityPaths
var _work: CountingCreatureWork
var _registry: MoverRegistry
var _party: FixedPartyBodyView
var _knobs: ActivityKnobs
var _activity: CreatureActivity
var _frame: CreatureFrame
var _ids: Array[BearerId] = []
var _bodies: Array[BearerId] = []

# What a walk saw, frame by frame (`_walk`).
var _frames_run: int = 0
var _thinks_over_bound: int = 0
var _ring_over_cap: int = 0
var _active_over_cap: int = 0
var _bodies_over_cap: int = 0
var _bodies_not_tiers: int = 0
var _read_over_cap: int = 0
var _work_not_active: int = 0
var _asks_not_active: int = 0
var _served_not_active: int = 0
var _most_active: int = 0
var _most_still: int = 0
var _most_bodies: int = 0
var _most_thinks: int = 0
var _lower_asleep_in_reach: int = 0
var _lower_most_still: int = 0
var _lower_most_active: int = 0
var _lower_active_after_gate: int = 0
var _first_bad: String = ""


func after_each() -> void:
	_frame = null
	_activity = null
	_work = null
	_paths = null


# ---- Validation 9: thinks and the Active cap ----------------------------------------------------

func test_on_two_floors_with_200_placements_thinks_a_frame_stay_within_the_ring_bound_and_active_at_most_24() -> void:
	_build(PLACEMENTS)

	_walk(null)

	assert_eq(_thinks_over_bound, 0,
			"frames thinking past ceil(active x step / think_interval) + 1 (%s)" % _first_bad)
	assert_eq(_ring_over_cap, 0, "frames with more than %d in the think ring" % ACTIVE_MAX)
	assert_eq(_active_over_cap, 0, "frames with more than %d Active" % ACTIVE_MAX)
	assert_eq(_most_active, ACTIVE_MAX, "the walk filled the Active cap, so the cap was tested")
	assert_eq(_most_thinks, ceili(float(ACTIVE_MAX) * STEP / THINK_INTERVAL
			- ActivityRules.TIME_EPSILON), "a full ring thought at its whole rate, 2 a frame")
	assert_gt_zero(_work.thinks, "thinks given")


# ---- Validation 9: registry bodies and the roster's read ---------------------------------------

func test_on_two_floors_with_200_placements_registry_bodies_and_the_read_stay_at_most_48() -> void:
	_build(PLACEMENTS)

	_walk(null)

	assert_eq(_bodies_over_cap, 0, "frames with more than %d registry bodies" % READ_RAYS_MAX)
	assert_eq(_bodies_not_tiers, 0, "frames whose bodies were not the Active and Still creatures")
	assert_eq(_read_over_cap, 0, "frames whose read had more than %d candidates" % READ_RAYS_MAX)
	assert_eq(_most_still, STILL_MAX, "the walk filled the Still cap, so the cap was tested")
	assert_eq(_most_bodies, READ_RAYS_MAX, "the busiest frame held 48 bodies")


# ---- Validation 9: path requests from Active creatures only ------------------------------------

func test_on_two_floors_with_200_placements_every_path_request_comes_from_an_active_creature() -> void:
	_build(PLACEMENTS)

	_walk(null)

	assert_eq(_asks_not_active, 0, "path requests asked by a creature not Active")
	assert_eq(_served_not_active, 0, "path requests served for a creature not Active")
	assert_eq(_work_not_active, 0, "time, thinks or moves given to a creature not Active")
	assert_gt_zero(_paths.asks, "path requests asked")
	assert_gt_zero(_paths.serves, "path requests served")
	assert_gt_zero(_paths.forgets, "creatures forgotten as they left Active")


# ---- The fixture reaches the rules it is for ----------------------------------------------------

func test_on_two_floors_the_floor_below_sleeps_in_reach_is_still_and_wakes_by_the_stairs() -> void:
	_build(PLACEMENTS)

	_walk(null)

	assert_gt_zero(_lower_asleep_in_reach,
			"frames with a lower-floor creature within its sense distance kept Dormant")
	assert_gt_zero(_lower_most_still, "lower-floor creatures Still at once")
	assert_gt_zero(_lower_most_active, "lower-floor creatures Active at once")
	assert_gt_zero(_lower_active_after_gate,
			"lower-floor creatures by the gated stair Active after it opened")


# ---- ADR-0020 Decision 8's times, 256 placements (advisory) -------------------------------------

func test_with_256_placements_the_activity_step_time_is_recorded_against_the_proposed_times_as_advisory() -> void:
	var timing: Dictionary = timed_walk(SETTLE_SHIPPED)

	Log.new(ConsoleLogSink.new()).info(PERF_TAG, _perf_line(timing))
	assert_eq(int(timing["frames"]), _frames_run - WARM_UP_FRAMES, "frames timed")
	assert_gt_zero(int(timing["recompute_frames"]), "recompute frames timed")
	assert_gt_zero(int(timing["slice_frames"]), "slice frames timed: the job was sliced")
	assert_eq(_active_over_cap, 0, "frames with more than %d Active at 256" % ACTIVE_MAX)
	assert_eq(_bodies_over_cap, 0, "frames with more than %d bodies at 256" % READ_RAYS_MAX)
	assert_eq(_thinks_over_bound, 0, "frames thinking past the bound at 256 (%s)" % _first_bad)
	assert_eq(_read_over_cap, 0, "frames whose read had more than %d candidates at 256" % READ_RAYS_MAX)
	assert_eq(_asks_not_active + _served_not_active + _work_not_active, 0,
			"path requests, time, thinks or moves for a creature not Active at 256")
	assert_true(_most_still <= STILL_MAX, "Still at most %d at 256" % STILL_MAX)


# ---- helpers ------------------------------------------------------------------------------------

func assert_gt_zero(value: int, what: String) -> bool:
	return assert_true(value > 0, "%s: expected more than 0, got %d" % [what, value])


## Builds the 256-placement place with `activity_settle_max` at `settle_max`, walks it with every
## activity step timed, and returns the timing (`_walk`'s keys, usec) with three more: `figures`,
## the run's figures as the PERF lines write them, `cut_charge_ms`, interval frame (1)'s charge, ms
## (`cut_charge_ms` below), and `counts_broken`, the frames with more than 24 Active, more than 48
## bodies or thinks past the ring's bound. The PERF test above and
## `tools/perf/creature_settle_sweep.gd` (story 107 lead ruling 7) both call it.
func timed_walk(settle_max: int) -> Dictionary:
	_reset_counts()
	_ids.clear()
	_build(PLACED_MAX, settle_max)
	var timer: FrameTimer = FrameTimer.new()
	_paths.timer = timer
	var timing: Dictionary = _walk(timer)
	timing["figures"] = _figures(timing)
	timing["cut_charge_ms"] = cut_charge_ms(timing)
	timing["counts_broken"] = _active_over_cap + _bodies_over_cap + _thinks_over_bound
	return timing


func _build(placements: int, settle_max: int = SETTLE_WHOLE) -> void:
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_place = TwoFloorPlace.new(placements)
	_creatures = FakeActivityCreatures.new()
	_paths = ServingActivityPaths.new(PATHS_PER_FRAME)
	_registry = MoverRegistry.new(_clocks, REGISTRY_GRID)
	_party = FixedPartyBodyView.new()
	_party.feet_value = _walk_point(0.0)
	_knobs = ActivityKnobs.from_row({
		"activity_interval": 0.25,
		"activity_margin": 8.0,
		"route_reach_max": 150.0,
		"demote_delay": 2.0,
		"floor_gap": 2.5,
		"activity_settle_max": settle_max,
	})
	_activity = CreatureActivity.new(_knobs, ACTIVE_MAX, STILL_MAX, _place, _party, _creatures,
			_paths, _registry)
	_activity.set_party_shot_range(SHOT_RANGE)
	_work = CountingCreatureWork.new(_paths, _creatures, _party, NOTICE)
	_frame = CreatureFrame.new(_activity, _paths, _work, THINK_INTERVAL)
	for index: int in _place.placement_count():
		var id: BearerId = BearerId.for_creature(index + 1)
		_creatures.put(id, _place.feet_of_placement(index))
		_activity.add_creature(id, index + 1, _place.class_of(index), _place.reach_of(index),
				_place.radius_of(index), _place.height_of(index))
		_ids.append(id)


# Runs the walk frame by frame, checking every count each frame into the members. With `timer`,
# times each activity step and returns the timing (frames, mean and recompute figures, usec).
func _walk(timer: FrameTimer) -> Dictionary:
	var length: float = _walk_length()
	var walk_frames: int = ceili(length / (WALK_SPEED * STEP))
	var total_frames: int = walk_frames + STAND_FRAMES
	var gate_at: float = _leg_start(GATE_LEG)
	var gate_open: bool = false
	var step_usec: int = 0
	var recompute_usec: int = 0
	var recompute_worst: int = 0
	var recompute_frames: int = 0
	var slice_usec: int = 0
	var slice_worst: int = 0
	var slice_frames: int = 0
	var slice_times: PackedInt32Array = PackedInt32Array()
	var worst: int = 0
	var uncut_worst: int = 0
	var timed: int = 0
	_frames_run = 0
	for frame: int in total_frames:
		_paths.clear_frame()
		_work.clear_frame()
		_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		var cuts: int = _activity.cut_count()
		if timer != null:
			timer.mark(STEP_MARK)
		_frame.step_w2(_clocks)
		if timer != null and frame >= WARM_UP_FRAMES:
			var usec: int = timer.mark_usec(ServingActivityPaths.SERVE_MARK) \
					- timer.mark_usec(STEP_MARK)
			timed += 1
			step_usec += usec
			worst = maxi(worst, usec)
			if _activity.cut_count() != cuts:
				recompute_frames += 1
				recompute_usec += usec
				recompute_worst = maxi(recompute_worst, usec)
			else:
				uncut_worst = maxi(uncut_worst, usec)
				if _activity.is_job_running():
					slice_frames += 1
					slice_usec += usec
					slice_worst = maxi(slice_worst, usec)
					slice_times.append(usec)
		_frame.step_w4(_clocks)
		_check_frame(frame, gate_open)
		_frames_run += 1
		var travelled: float = minf(float(frame + 1) * WALK_SPEED * STEP, length)
		if not gate_open and travelled >= gate_at:
			_place.set_gate(TwoFloorPlace.STAIR_GATE, true)
			gate_open = true
		_party.feet_value = _walk_point(travelled)
	return {
		"frames": timed,
		"step_usec": step_usec,
		"recompute_frames": recompute_frames,
		"recompute_usec": recompute_usec,
		"recompute_worst": recompute_worst,
		"slice_frames": slice_frames,
		"slice_usec": slice_usec,
		"slice_worst": slice_worst,
		"worst": worst,
		"uncut_worst": uncut_worst,
		"slice_p99": _percentile(slice_times, SLICE_PERCENTILE),
		"job_frames": _activity.last_job_frames(),
	}


# Every count of one frame, after its `w2_creatures` and `w4_bodies`.
func _check_frame(frame: int, gate_open: bool) -> void:
	var active: int = 0
	var still: int = 0
	var lower_active: int = 0
	var lower_still: int = 0
	var party_feet: Vector3 = _party.feet_value
	for index: int in _ids.size():
		var tier: int = _activity.tier_of(_ids[index])
		var lower: bool = TwoFloorPlace.floor_of_piece(_activity.piece_of(_ids[index])) \
				== TwoFloorPlace.LOWER
		if tier == A:
			active += 1
			if lower:
				lower_active += 1
				if gate_open and _place.feet_of_placement(index).x > TwoFloorPlace.ROOM \
						* float(TwoFloorPlace.GRID - 2):
					_lower_active_after_gate += 1
		elif tier == S:
			still += 1
			if lower:
				lower_still += 1
		elif lower and _place.feet_of_placement(index).distance_to(party_feet) \
				<= _place.reach_of(index) + _knobs.activity_margin:
			_lower_asleep_in_reach += 1
	var ring: int = _activity.ring().size()
	var bound: int = ceili(float(ring) * STEP / THINK_INTERVAL - ActivityRules.TIME_EPSILON) + 1
	var thinks: int = _work.thought_now.size()
	if thinks > bound:
		_thinks_over_bound += 1
		if _first_bad.is_empty():
			_first_bad = "frame %d: %d thinks, ring %d, bound %d" % [frame, thinks, ring, bound]
	if ring > ACTIVE_MAX:
		_ring_over_cap += 1
	if active > ACTIVE_MAX:
		_active_over_cap += 1
	_registry.bodies_in_box(TwoFloorPlace.whole_box(), _bodies)
	if _bodies.size() > READ_RAYS_MAX:
		_bodies_over_cap += 1
	if _bodies.size() != active + still:
		_bodies_not_tiers += 1
	# The roster's read: its candidates are the living creatures with a body in the registry, each
	# tested by arithmetic, one ray a candidate at most (ADR-0018 Decision 13 and its amendment).
	var read_candidates: int = 0
	for body: BearerId in _bodies:
		if _activity.tier_of(body) != D:
			read_candidates += 1
	if read_candidates > READ_RAYS_MAX:
		_read_over_cap += 1
	for id: BearerId in _work.timed_now + _work.thought_now + _work.moved_now:
		if _activity.tier_of(id) != A:
			_work_not_active += 1
	for id: BearerId in _paths.asked_now:
		if _activity.tier_of(id) != A:
			_asks_not_active += 1
	for id: BearerId in _paths.served_now:
		if _activity.tier_of(id) != A:
			_served_not_active += 1
	_most_active = maxi(_most_active, active)
	_most_still = maxi(_most_still, still)
	_most_bodies = maxi(_most_bodies, _bodies.size())
	_most_thinks = maxi(_most_thinks, thinks)
	_lower_most_active = maxi(_lower_most_active, lower_active)
	_lower_most_still = maxi(_lower_most_still, lower_still)


# The walk's length, m.
func _walk_length() -> float:
	return _leg_start(WALK_ROOMS.size() - 1)


# Metres walked when leg `leg` (from `WALK_ROOMS[leg]`) begins.
func _leg_start(leg: int) -> float:
	var metres: float = 0.0
	for index: int in leg:
		metres += _room_point(WALK_ROOMS[index]).distance_to(_room_point(WALK_ROOMS[index + 1]))
	return metres


# The party's feet `metres` along the walk.
func _walk_point(metres: float) -> Vector3:
	var left: float = metres
	for index: int in WALK_ROOMS.size() - 1:
		var from: Vector3 = _room_point(WALK_ROOMS[index])
		var to: Vector3 = _room_point(WALK_ROOMS[index + 1])
		var leg: float = from.distance_to(to)
		if left <= leg:
			return from.lerp(to, left / leg)
		left -= leg
	return _room_point(WALK_ROOMS[WALK_ROOMS.size() - 1])


static func _room_point(room: Vector2i) -> Vector3:
	return TwoFloorPlace.room_middle(TwoFloorPlace.UPPER, room.x, room.y)


func _perf_line(timing: Dictionary) -> String:
	if int(timing["frames"]) == 0 or int(timing["recompute_frames"]) == 0:
		return "%s NOT MEASURED: nothing timed" % PERF_PREFIX
	return "%s %d placements, %d pieces, activity_settle_max %d; %s; machine: %s, %s, %d cores (container); ADVISORY: proposed times, awaiting the reference machine" % [
			PERF_PREFIX, _place.placement_count(), _place.piece_count(), _knobs.activity_settle_max,
			_figures(timing), OS.get_name(), OS.get_processor_name(), OS.get_processor_count()]


# One run's figures, each x 1.5 beside it: the mean against 0.1 ms; the cut frames (interval frame
# (1), ADR-0013 amendment 2026-12-14 (d)), their worst against `CUT_CEILING_MS` and their mean's
# charge against `CUT_RESERVE_MS`; every frame that does not cut, and the slice frames, against
# 0.4 ms; and the last job's frames.
func _figures(timing: Dictionary) -> String:
	var frames: int = int(timing["frames"])
	var cut_frames: int = int(timing["recompute_frames"])
	var slice_frames: int = int(timing["slice_frames"])
	if frames == 0:
		return "NOT MEASURED: nothing timed"
	var mean_ms: float = float(timing["step_usec"]) / float(frames) / USEC_PER_MS
	var uncut_ms: float = float(timing["uncut_worst"]) / USEC_PER_MS
	var cut_mean: float = _cut_mean_ms(timing)
	var cut_worst: float = float(timing["recompute_worst"]) / USEC_PER_MS
	var charge: float = cut_charge_ms(timing)
	var slice_mean: float = 0.0 if slice_frames == 0 \
			else float(timing["slice_usec"]) / float(slice_frames) / USEC_PER_MS
	var slice_p99: float = float(timing["slice_p99"]) / USEC_PER_MS
	var slice_worst: float = float(timing["slice_worst"]) / USEC_PER_MS
	return "frames %d, mean %.4f ms (x %.1f %.4f) against %.1f ms: %s; cut frames (interval frame (1)) %d, mean %.4f ms, worst %.4f ms (x %.1f %.4f) against the %.1f ms ceiling: %s, charge %.4f ms (mean x %.1f %.4f less %.1f) against the %.1f ms reserve: %s; worst frame not a cut %.4f ms (x %.1f %.4f) against %.1f ms: %s; slice frames %d, mean %.4f, 99th percentile %.4f ms (x %.1f %.4f) against %.1f ms: %s, worst %.4f ms (x %.1f %.4f) against %.1f ms: %s; last job %d frames" % [
			frames, mean_ms, MARGIN, mean_ms * MARGIN, MEAN_BUDGET_MS,
			_verdict(mean_ms * MARGIN, MEAN_BUDGET_MS),
			cut_frames, cut_mean, cut_worst, MARGIN, cut_worst * MARGIN, CUT_CEILING_MS,
			_verdict(cut_worst * MARGIN, CUT_CEILING_MS, cut_frames),
			charge, MARGIN, cut_mean * MARGIN, RECOMPUTE_BUDGET_MS, CUT_RESERVE_MS,
			_verdict(charge, CUT_RESERVE_MS, cut_frames),
			uncut_ms, MARGIN, uncut_ms * MARGIN, RECOMPUTE_BUDGET_MS,
			_verdict(uncut_ms * MARGIN, RECOMPUTE_BUDGET_MS),
			slice_frames, slice_mean, slice_p99, MARGIN, slice_p99 * MARGIN, RECOMPUTE_BUDGET_MS,
			_verdict(slice_p99 * MARGIN, RECOMPUTE_BUDGET_MS, slice_frames),
			slice_worst, MARGIN, slice_worst * MARGIN, RECOMPUTE_BUDGET_MS,
			_verdict(slice_worst * MARGIN, RECOMPUTE_BUDGET_MS, slice_frames),
			int(timing["job_frames"])]


## Interval frame (1)'s charge on row 14's reserve, ms (ADR-0013 amendment 2026-12-14 (d)): the cut
## frames' mean x 1.5 less the step's 0.4 ms one-frame line, and 0 when that mean sits under the
## line or nothing cut (a frame under its line takes nothing from the reserve).
func cut_charge_ms(timing: Dictionary) -> float:
	return maxf(0.0, _cut_mean_ms(timing) * MARGIN - RECOMPUTE_BUDGET_MS)


# The cut frames' mean, ms, container (0 when nothing cut).
static func _cut_mean_ms(timing: Dictionary) -> float:
	var cut_frames: int = int(timing["recompute_frames"])
	if cut_frames == 0:
		return 0.0
	return float(timing["recompute_usec"]) / float(cut_frames) / USEC_PER_MS


# An advisory verdict: `figure_ms` (already x 1.5) against `line_ms`, from `timed` frames (none
# timed is no verdict: a place whose job is one frame has no slices).
static func _verdict(figure_ms: float, line_ms: float, timed: int = 1) -> String:
	if timed == 0:
		return "NOT MEASURED"
	return "UNDER" if figure_ms <= line_ms else "OVER (advisory)"


# The `fraction` percentile of `times` (0 when empty), nearest rank.
static func _percentile(times: PackedInt32Array, fraction: float) -> int:
	if times.is_empty():
		return 0
	var sorted: PackedInt32Array = times.duplicate()
	sorted.sort()
	var rank: int = clampi(ceili(fraction * float(sorted.size())) - 1, 0, sorted.size() - 1)
	return sorted[rank]


# Zeroes what a walk saw, for a test that walks more than once.
func _reset_counts() -> void:
	_thinks_over_bound = 0
	_ring_over_cap = 0
	_active_over_cap = 0
	_bodies_over_cap = 0
	_bodies_not_tiers = 0
	_read_over_cap = 0
	_work_not_active = 0
	_asks_not_active = 0
	_served_not_active = 0
	_first_bad = ""

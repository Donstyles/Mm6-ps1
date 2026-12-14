## Creature behaviour story 103: waking by a gate and by a drop (ADR-0020 Decision 7; Validation 5).
## A gated part's way opening or closing raises `RouteGates.serial()` (read through
## `ActivityPlace.gate_serial`); the activity step compares it once a step and starts a recompute
## job the step after a change, so a door opened in frame n's `w4_bodies` wakes the creatures behind
## it when the job begun in frame n + 1's `w2_creatures` ends: that frame when the job settles whole,
## before their first think. A fall that takes the party's feet into a pit's piece starts a job in
## that frame, so the pit is awake when it ends, before the party lands. Story 107 (ADR-0020
## amendment 2026-12-14 (b)): the same timings with the job sliced (`activity_settle_max` 1 to 3),
## and a 1 m drop, about 27 frames at 60, outlasting the job.
## Creature-behaviour rules 3, 4 and 13. Every fixture is built here from named figures over
## `FakeActivityPlace`, `FakeActivityCreatures`, `RecordingActivityPaths` and a real registry.
extends "res://tests/support/test_case.gd"

## `activity_settle_max` (story 107) at `place_pieces_max`: more pieces than any fixture here
## reaches, so a recompute job settles whole and cuts in the frame it starts.
const SETTLE_WHOLE: int = CreaturesSchema.PLACE_PIECES_MAX
## ADR-0013's caps, `creatures_active_max` and `creatures_still_max` (ADR-0020 Decision 5).
const ACTIVE_MAX: int = 24
const STILL_MAX: int = 24
## One frame of world time at 60 fps; `activity_interval` 0.25 s is 15 of them.
const STEP: float = 1.0 / 60.0
const INTERVAL_FRAMES: int = 15
## `demote_delay` (2.0 s) in frames: eight intervals.
const DELAY_FRAMES: int = 120
## Validation 5's fixture: Validation 4's two stacked pieces 10 m apart, the party above, the
## creature below, their 40 m stair gated by a part; and a piece beside the lower one, open.
const UPPER: int = 0
const LOWER: int = 1
const SIDE: int = 2
const PARTY_FEET: Vector3 = Vector3(0.0, 10.0, 0.0)
const BELOW_FEET: Vector3 = Vector3(0.0, 0.0, 0.0)
const SIDE_FEET: Vector3 = Vector3(12.0, 0.0, 0.0)
const SIDE_NEXT_FEET: Vector3 = Vector3(13.0, 0.0, 0.0)
const STAIR: float = 40.0
const GATE: int = 0
## Creatures standing behind the shut gate in the counting test.
const BEHIND_GATE: int = 10
## The pit: a rim piece the party stands on, its floor 20 m above the pit's floor, and the pit's
## piece below it; no creature edge between them (a drop is not a creature edge, Decision 6) and
## no sight down (a dark pit). The party stands, then falls `FALL_PER_FRAME` a frame (15 m/s).
const RIM: int = 0
const PIT: int = 1
const RIM_FLOOR: float = 20.0
const RIM_STAND: Vector3 = Vector3(0.0, 22.0, 0.0)
const PIT_FEET: Array[Vector3] = [Vector3(0.0, 0.0, 0.0), Vector3(2.0, 0.0, 0.0),
		Vector3(0.0, 0.0, 2.0)]
const FALL_PER_FRAME: float = 0.25
const STAND_FRAMES: int = 1
## Story 107's sliced values: `activity_settle_max` 1 and 3.
const SLICES: Array[int] = [1, 3]
## Story 107's drop: the party walks off a rim 1 m over the pit's floor and falls under `GRAVITY`
## (about 27 frames at 60); the pit's piece opens on a tunnel of `DROP_TUNNEL` pieces, 10 m each,
## so a sliced job from the pit runs several frames.
const DROP: float = 1.0
const GRAVITY: float = 9.8
const DROP_TUNNEL: int = 8
const DROP_TUNNEL_EDGE: float = 10.0
const DROP_RIM_STAND: Vector3 = Vector3(0.0, 1.0, 0.0)
const DROP_OVER_PIT: Vector3 = Vector3(6.0, 1.0, 0.0)
const DROP_PIT_FEET: Array[Vector3] = [Vector3(10.0, 0.0, 0.0), Vector3(12.0, 0.0, 0.0),
		Vector3(10.0, 0.0, 2.0)]
## A fixture kind: its size class, `sense_reach` (20 m, so 28 m with `activity_margin`), body.
const KIND_CLASS: int = 0
const REACH: float = 20.0
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
const SHOT_RANGE: float = 15.0
## The ring's `think_interval` (GDD rule 3, 0.2 s).
const THINK_INTERVAL: float = 0.2

const A: int = ActivityRules.Tier.ACTIVE
const S: int = ActivityRules.Tier.STILL
const D: int = ActivityRules.Tier.DORMANT

var _clocks: ClockView
var _writer: ClockWriter
var _place: FakeActivityPlace
var _creatures: FakeActivityCreatures
var _paths: RecordingActivityPaths
var _registry: MoverRegistry
var _party: FixedPartyBodyView
var _activity: CreatureActivity
var _log: Array[String] = []


func _knobs(settle: int = SETTLE_WHOLE) -> ActivityKnobs:
	return ActivityKnobs.from_row({
		"activity_interval": 0.25,
		"activity_margin": 8.0,
		"route_reach_max": 150.0,
		"demote_delay": 2.0,
		"floor_gap": 2.5,
		"activity_settle_max": settle,
	})


# Validation 5's place: the stair from the upper piece to the lower one gated by `GATE`, shut; the
# side piece joined to the upper one by an open stair.
func _gated_place() -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(3)
	place.add_box(UPPER, AABB(Vector3(-5.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(LOWER, AABB(Vector3(-5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(SIDE, AABB(Vector3(5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.join(KIND_CLASS, UPPER, LOWER, STAIR, GATE)
	place.join(KIND_CLASS, UPPER, SIDE, STAIR)
	return place


# The pit's place: the rim above, the pit's piece below its floor, nothing joining them.
func _pit_place() -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(2)
	place.add_box(RIM, AABB(Vector3(-5.0, RIM_FLOOR, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(PIT, AABB(Vector3(-5.0, -1.0, -5.0), Vector3(10.0, RIM_FLOOR + 1.0, 10.0)))
	return place


func _build(place: FakeActivityPlace, party_feet: Vector3 = PARTY_FEET,
		settle: int = SETTLE_WHOLE) -> void:
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_place = place
	_creatures = FakeActivityCreatures.new()
	_paths = RecordingActivityPaths.new(_log)
	_registry = MoverRegistry.new(_clocks, 4.0)
	_party = FixedPartyBodyView.new()
	_party.feet_value = party_feet
	_activity = CreatureActivity.new(_knobs(settle), ACTIVE_MAX, STILL_MAX, _place, _party, _creatures,
			_paths, _registry)
	_activity.set_party_shot_range(SHOT_RANGE)


func _add(number: int, feet: Vector3) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_creatures.put(id, feet)
	_activity.add_creature(id, number, KIND_CLASS, REACH, RADIUS, HEIGHT)
	return id


# `count` frames' `w2_creatures` activity step; the test's hand between calls is `w4_bodies`.
func _step(count: int = 1) -> void:
	for index: int in count:
		_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		_activity.step_activity(_clocks)


func _in_ring(id: BearerId) -> bool:
	var ring: ThinkRing = _activity.ring()
	for position: int in ring.size():
		if _activity.id_at(ring.entry_at(position)).equals(id):
			return true
	return false


# --- Validation 5: a route opens ------------------------------------------------------------------

func test_a_gate_opened_in_frame_n_makes_the_creature_behind_it_active_in_frame_n_plus_1() -> void:
	_build(_gated_place())
	var first: BearerId = _add(1, SIDE_FEET)
	var second: BearerId = _add(2, SIDE_NEXT_FEET)
	var below: BearerId = _add(3, BELOW_FEET)
	var home: Dictionary = _creatures.record_of(below)
	_step()
	var shut: int = _activity.tier_of(below)
	var taken: PackedInt32Array = PackedInt32Array()
	_activity.ring().take_due(THINK_INTERVAL / 2.0, THINK_INTERVAL, taken)

	_place.set_gate(GATE, true)
	_step()
	var round: PackedInt32Array = PackedInt32Array()
	var count: int = _activity.ring().take_due(THINK_INTERVAL, THINK_INTERVAL, round)

	assert_eq(shut, D, "frame n, the stair's door shut: Dormant")
	assert_eq(_activity.recompute_count(), 2, "frame n + 1 recomputed, inside the interval")
	assert_eq(_activity.tier_of(below), A, "frame n + 1: Active")
	assert_almost_eq(_activity.route_cost_of(below), STAIR, 0.001, "by the 40 m stair")
	assert_true(_registry.has_body(below), "its body is in the registry")
	assert_eq(_registry.feet_of(below), BELOW_FEET, "at home")
	assert_eq(_creatures.record_of(below), home, "its record untouched: Unaware at home")
	if not assert_eq(count, 3, "one round thinks all three"):
		return
	assert_true(_activity.id_at(round[0]).equals(second), "the cursor was at the second")
	assert_true(_activity.id_at(round[1]).equals(first), "then the first")
	assert_true(_activity.id_at(round[2]).equals(below), "the woken one last: behind the cursor")


func test_a_gate_opened_in_w4_is_active_in_the_next_w2_before_its_first_think() -> void:
	_build(_gated_place())
	var below: BearerId = _add(1, BELOW_FEET)
	var work: RecordingCreatureWork = RecordingCreatureWork.new(_log, _paths)
	var frame: CreatureFrame = CreatureFrame.new(_activity, _paths, work, THINK_INTERVAL)
	_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
	frame.step_w2(_clocks)
	frame.step_w4(_clocks)
	_place.set_gate(GATE, true)
	var before: int = _activity.tier_of(below)

	_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
	frame.step_w2(_clocks)

	assert_eq(before, D, "frame n: the door opened in w4_bodies, the creature still Dormant")
	assert_eq(_activity.tier_of(below), A, "frame n + 1's w2_creatures: Active")
	assert_eq(work.times_of(below), 1, "its time counted in frame n + 1, before any think")
	assert_eq(work.thinks_of(below), 0, "no think yet: its first comes within think_interval")


# --- The gate closing again -----------------------------------------------------------------------

func test_a_gate_closing_on_a_quiet_creature_moves_it_down_only_after_demote_delay() -> void:
	var place: FakeActivityPlace = _gated_place()
	place.set_gate(GATE, true)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	var open: int = _activity.tier_of(below)

	place.set_gate(GATE, false)
	_step()
	var closed_at: int = _activity.recompute_count()
	var at_once: int = _activity.tier_of(below)
	_step(DELAY_FRAMES - 1)
	var just_before: int = _activity.tier_of(below)
	_step()

	assert_eq(open, A, "the door open: Active")
	assert_eq(closed_at, 2, "the step after the close recomputed")
	assert_eq(at_once, A, "the step after the close: kept, quiet but not yet for demote_delay")
	assert_eq(just_before, A, "1.98 s after: still Active")
	assert_eq(_activity.tier_of(below), D, "2.0 s after: Dormant")
	assert_false(_in_ring(below), "it left the ring")
	assert_false(_registry.has_body(below), "and the registry")


func test_a_gate_closing_on_a_creature_that_is_not_quiet_keeps_its_tier() -> void:
	var place: FakeActivityPlace = _gated_place()
	place.set_gate(GATE, true)
	_build(place)
	var below: BearerId = _add(1, BELOW_FEET)
	_step()
	_creatures.set_mind(below, &"hunting")

	place.set_gate(GATE, false)
	_step(DELAY_FRAMES * 2)

	assert_eq(_activity.tier_of(below), A, "Hunting behind a shut door: kept Active")
	assert_true(_in_ring(below), "still thinking")
	assert_eq(_paths.forgotten.size(), 0, "never forgotten by the path queue")


# --- No gate change: one serial read a step -------------------------------------------------------

func test_with_no_gate_change_the_step_reads_the_serial_once_and_no_gate_per_creature() -> void:
	_build(_gated_place())
	for number: int in BEHIND_GATE:
		_add(number + 1, Vector3(float(number) * 0.5 - 2.0, 0.0, 0.0))
	_step()
	_place.clear_counts()
	var recomputes: int = _activity.recompute_count()

	_step(INTERVAL_FRAMES - 1)
	var quiet_serials: int = _place.serial_asks
	var quiet_gates: int = _place.gate_asks
	var quiet_recomputes: int = _activity.recompute_count() - recomputes
	_place.set_gate(GATE, false)
	_step()

	assert_eq(quiet_recomputes, 0, "no gate change inside the interval: no recompute")
	assert_eq(quiet_serials, INTERVAL_FRAMES - 1, "the serial read once a step")
	assert_eq(quiet_gates, 0, "no gate read in a step that does not recompute")
	assert_eq(_activity.recompute_count() - recomputes, 1, "the interval's recompute")
	assert_eq(_place.gate_asks, 1, "one gated edge met: one read for ten creatures behind it")


func test_a_gate_change_recomputes_once_in_the_next_step_and_not_after() -> void:
	_build(_gated_place())
	_add(1, BELOW_FEET)
	_step()

	_place.set_gate(GATE, true)
	_step()
	var after_change: int = _activity.recompute_count()
	_step(INTERVAL_FRAMES - 1)
	var until_interval: int = _activity.recompute_count()
	_place.set_gate(GATE, true)
	_step()
	var set_again: int = _activity.recompute_count()

	assert_eq(after_change, 2, "the step after the open recomputed")
	assert_eq(until_interval, 2, "and no step after it until the interval")
	assert_eq(set_again, 3, "a gate set to what it was: only the interval's recompute")


# --- The party drops into a pit -------------------------------------------------------------------

func test_a_party_falling_into_a_pit_wakes_it_the_frame_its_feet_pass_in_before_it_lands() -> void:
	_build(_pit_place(), RIM_STAND)
	var pit: Array[BearerId] = []
	for index: int in PIT_FEET.size():
		pit.append(_add(index + 1, PIT_FEET[index]))
	_step(STAND_FRAMES)
	var on_the_rim: Array[int] = _tiers(pit)

	var feet: Vector3 = RIM_STAND
	var frame: int = 0
	var crossed_at: int = -1
	var before_crossing: Array[int] = []
	var at_crossing: Array[int] = []
	var recomputed_at_crossing: bool = false
	while feet.y > 0.0:
		var tiers_before: Array[int] = _tiers(pit)
		var recomputes: int = _activity.recompute_count()
		feet.y = maxf(feet.y - FALL_PER_FRAME, 0.0)
		_party.feet_value = feet
		frame += 1
		_step()
		if crossed_at < 0 and _place.piece_at(feet) == PIT:
			crossed_at = frame
			before_crossing = tiers_before
			at_crossing = _tiers(pit)
			recomputed_at_crossing = _activity.recompute_count() == recomputes + 1
	var landed_at: int = frame

	assert_eq(on_the_rim, [D, D, D] as Array[int], "on the rim, no route and no sight: Dormant")
	assert_true(crossed_at > 0, "the feet passed into the pit's piece")
	assert_eq(before_crossing, [D, D, D] as Array[int], "the frame before: still Dormant")
	assert_true(recomputed_at_crossing, "the frame the feet passed in recomputed")
	assert_eq(at_crossing, [A, A, A] as Array[int], "that frame: ranked and Active")
	assert_true(landed_at > crossed_at, "before the party lands")
	for id: BearerId in pit:
		assert_true(_in_ring(id), "each joined the ring")


# --- Story 107: the same timings with the job sliced ---------------------------------------------

func test_sliced_a_gate_opened_in_frame_n_wakes_the_creature_behind_it_when_the_job_begun_in_n_plus_1_ends() -> void:
	for settle: int in SLICES:
		_build(_gated_place(), PARTY_FEET, settle)
		var below: BearerId = _add(1, BELOW_FEET)
		_add(2, SIDE_FEET)
		while _activity.cut_count() == 0 or _activity.is_job_running():
			_step()
		var shut: int = _activity.tier_of(below)

		_place.set_gate(GATE, true)
		var jobs: int = _activity.job_count()
		var cuts: int = _activity.cut_count()
		_step()
		var started: bool = _activity.job_count() == jobs + 1
		var frames: int = 1
		var dormant_until_cut: bool = true
		while _activity.cut_count() == cuts and frames < INTERVAL_FRAMES:
			if _activity.tier_of(below) != D:
				dormant_until_cut = false
			_step()
			frames += 1

		assert_eq(shut, D, "settle %d, frame n: the door shut, Dormant" % settle)
		assert_true(started, "settle %d: frame n + 1 began a job" % settle)
		assert_eq(frames, _activity.last_job_frames(), "settle %d: it ended %d frames later" % [
				settle, frames])
		assert_true(settle > 1 or frames > 1, "settle 1: the job ran more than one frame")
		assert_true(dormant_until_cut, "settle %d: Dormant until the job's cut" % settle)
		assert_eq(_activity.tier_of(below), A, "settle %d: Active when the job ends" % settle)
		assert_almost_eq(_activity.route_cost_of(below), STAIR, 0.001, "settle %d: by the stair" % settle)


# The 1 m drop's place: the rim, the pit's piece beside and under its edge, and the tunnel off
# the pit; nothing joins the rim to the pit and nothing sees down.
func _drop_place() -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(2 + DROP_TUNNEL)
	place.add_box(RIM, AABB(Vector3(-5.0, 0.5, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(PIT, AABB(Vector3(5.0, -1.0, -5.0), Vector3(10.0, 6.0, 10.0)))
	for index: int in DROP_TUNNEL:
		var x: float = 20.0 + float(index) * DROP_TUNNEL_EDGE
		place.add_box(2 + index, AABB(Vector3(x - 5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
		place.join(KIND_CLASS, PIT if index == 0 else 1 + index, 2 + index, DROP_TUNNEL_EDGE)
	return place


func test_sliced_a_1_m_drop_into_a_pit_wakes_it_when_the_job_begun_as_the_feet_pass_in_ends_before_landing() -> void:
	for settle: int in SLICES:
		_build(_drop_place(), DROP_RIM_STAND, settle)
		var pit: Array[BearerId] = []
		for index: int in DROP_PIT_FEET.size():
			pit.append(_add(index + 1, DROP_PIT_FEET[index]))
		_step(STAND_FRAMES)
		var on_the_rim: Array[int] = _tiers(pit)

		var jobs: int = _activity.job_count()
		var cuts: int = _activity.cut_count()
		_party.feet_value = DROP_OVER_PIT
		_step()
		var entered: bool = _place.piece_at(DROP_OVER_PIT) == PIT
		var started: bool = _activity.job_count() == jobs + 1
		var frame: int = 0
		var woke_at: int = -1
		var job_frames: int = 0
		var landed_at: int = -1
		var asleep_before_cut: bool = true
		while landed_at < 0:
			if woke_at < 0 and _activity.cut_count() > cuts:
				woke_at = frame
				job_frames = _activity.last_job_frames()
			elif woke_at < 0 and _tiers(pit) != on_the_rim:
				asleep_before_cut = false
			if woke_at < 0:
				on_the_rim = _tiers(pit)
			frame += 1
			var fallen: float = 0.5 * GRAVITY * pow(float(frame) * STEP, 2.0)
			var feet: Vector3 = DROP_OVER_PIT - Vector3(0.0, minf(fallen, DROP), 0.0)
			_party.feet_value = feet
			_step()
			if fallen >= DROP:
				landed_at = frame

		assert_eq(on_the_rim, [D, D, D] as Array[int], "settle %d: Dormant until the cut" % settle)
		assert_true(entered, "settle %d: the feet passed into the pit's piece" % settle)
		assert_true(started, "settle %d: that frame began a job" % settle)
		assert_true(asleep_before_cut, "settle %d: no tier changed before the cut" % settle)
		assert_eq(woke_at + 1, job_frames, "settle %d: woken as the job ended" % settle)
		assert_true(settle > 1 or woke_at > 0, "settle 1: the job ran more than one frame")
		assert_true(woke_at < landed_at, "settle %d: awake at frame %d, before landing at %d" % [
				settle, woke_at, landed_at])
		assert_eq(_tiers(pit), [A, A, A] as Array[int], "settle %d: Active" % settle)


func _tiers(ids: Array[BearerId]) -> Array[int]:
	var out: Array[int] = []
	for id: BearerId in ids:
		out.append(_activity.tier_of(id))
	return out

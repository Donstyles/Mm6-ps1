## Creature behaviour story 107: the activity recompute as a sliced job (ADR-0020 amendment
## 2026-12-14 (b); ADR-0013 amendment 2026-12-14 (b), row 8). A job starts on the first step, the
## interval, a change of the party's piece and a gate change, or restarts the running one from the
## party's piece now until it has run for `activity_interval` (lead ruling 1); each frame it settles
## at most `activity_settle_max` pieces across its classes' searches and only in its last frame
## lists, ranks and cuts, so until then every creature keeps the last cut's tier. A sliced job cuts
## the tiers the whole recompute cuts. A wake is served against the last cut with no search. Only
## the working set is read (a per-creature read count on the fake view), and a Dormant creature's
## kept feet are its placed feet or where it went Dormant (lead ruling 4). Every fixture is built
## here from named figures over `FakeActivityPlace` or `TwoFloorPlace`, `FakeActivityCreatures`,
## `RecordingActivityPaths` and a real registry.
extends "res://tests/support/test_case.gd"

## `activity_settle_max` at `place_pieces_max`: the whole recompute, cut in the frame it starts.
const SETTLE_WHOLE: int = CreaturesSchema.PLACE_PIECES_MAX
## The sliced values compared with the whole recompute (AC3).
const SLICES: Array[int] = [1, 3, 7]
## ADR-0013's caps, `creatures_active_max` and `creatures_still_max` (ADR-0020 Decision 5).
const ACTIVE_MAX: int = 24
const STILL_MAX: int = 24
## One frame of world time at 60 fps; `activity_interval` 0.25 s is 15 of them.
const STEP: float = 1.0 / 60.0
const INTERVAL_FRAMES: int = 15
## `demote_delay` (2.0 s) and an interval past it, in frames.
const PAST_DELAY_FRAMES: int = 150
## Frames a test waits for a cut before it calls the job stuck: more than any job here runs.
const CUT_LIMIT: int = 600
## A fixture kind: its size class, `sense_reach`, radius and height; the party's longest shot.
const KIND_CLASS: int = 0
const OTHER_CLASS: int = 1
const REACH: float = 20.0
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
const SHOT_RANGE: float = 15.0
## A `sense_reach` over the whole open chain's 80 m.
const WIDE_REACH: float = 90.0

## The chain: `CHAIN_LENGTH` pieces 10 m apart along x, each joined to the next by a 10 m edge in
## both classes, the last edge behind `GATE` (shut); the party in piece 0. Settled one a frame, a
## job over the open chain runs `CHAIN_LENGTH - 1` frames (the last piece is behind the gate).
const CHAIN_LENGTH: int = 10
const CHAIN_SPACING: float = 10.0
const GATE: int = 0
const CHAIN_PARTY: Vector3 = Vector3(0.0, 0.0, 0.0)
## A chain piece past every creature's sense distance (`REACH` + `activity_margin`) but inside
## `route_reach_max`: its creatures are tested by the listing and are never candidates.
const CHAIN_FAR: int = 6

## The stacked fixture (Validation 4): the party's upper piece seeing the lower one through a
## grating (Still below), with a tunnel of `TUNNEL` pieces off the upper piece so a job at settle 1
## runs several frames.
const UPPER: int = 0
const LOWER: int = 1
const FAR: int = 2
const TUNNEL_FIRST: int = 3
const TUNNEL: int = 8
const PARTY_FEET: Vector3 = Vector3(0.0, 10.0, 0.0)
const BELOW_FEET: Vector3 = Vector3(0.0, 0.0, 0.0)
const BELOW_ELSEWHERE: Vector3 = Vector3(3.0, 0.0, 3.0)
const FAR_FEET: Vector3 = Vector3(500.0, 10.0, 0.0)
const STAIR: float = 40.0

## The crowd of story 102 (`creature_activity_test.gd`'s `_crowd`): 40 creatures over 10 pieces in
## a row, every piece seen from the first, the party in the first.
const CROWD: int = 40
const CROWD_PIECES: int = 10
const CROWD_REACH: float = 100.0

## The two-floor place of story 106 and the party's spots on it: (floor, row, col).
const TWO_FLOOR_PLACEMENTS: int = 200
const SPOTS: Array[Vector3i] = [Vector3i(1, 3, 4), Vector3i(1, 0, 0), Vector3i(0, 7, 7),
		Vector3i(1, 7, 7), Vector3i(0, 2, 5)]
## The two-floor walk of the frame-by-frame tests: rooms visited in turn on the upper floor, a
## room every `ROOM_FRAMES` frames; the gated stair opens at `GATE_AT_FRAME`.
const WALK: Array[Vector2i] = [Vector2i(3, 4), Vector2i(3, 3), Vector2i(3, 2), Vector2i(2, 2),
		Vector2i(1, 2), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 0)]
const ROOM_FRAMES: int = 40
const GATE_AT_FRAME: int = 100
const WALK_TAIL_FRAMES: int = 400

## Story 110: the story 109 rank (heap sort, seven-key comparison), the reference.
const RankReference: GDScript = preload("res://tests/support/activity_rank_reference.gd")

const A: int = ActivityRules.Tier.ACTIVE
const S: int = ActivityRules.Tier.STILL
const D: int = ActivityRules.Tier.DORMANT


## One activity step over its own fakes and registry; a test may hold two (a twin).
class Rig:
	extends RefCounted

	var clocks: ClockView = ClockView.new()
	var writer: ClockWriter
	var place: ActivityPlace
	var creatures: FakeActivityCreatures = FakeActivityCreatures.new()
	var paths: RecordingActivityPaths
	var registry: MoverRegistry
	var party: FixedPartyBodyView = FixedPartyBodyView.new()
	var activity: CreatureActivity
	var ids: Array[BearerId] = []
	var log: Array[String] = []

	func _init(held: ActivityPlace, settle: int, party_feet: Vector3, active_max: int = ACTIVE_MAX,
			still_max: int = STILL_MAX) -> void:
		writer = ClockWriter.new(clocks)
		place = held
		paths = RecordingActivityPaths.new(log)
		registry = MoverRegistry.new(clocks, 4.0)
		party.feet_value = party_feet
		var knobs: ActivityKnobs = ActivityKnobs.from_row({
			"activity_interval": 0.25,
			"activity_margin": 8.0,
			"route_reach_max": 150.0,
			"demote_delay": 2.0,
			"floor_gap": 2.5,
			"activity_settle_max": settle,
		})
		activity = CreatureActivity.new(knobs, active_max, still_max, place, party, creatures,
				paths, registry)
		activity.set_party_shot_range(SHOT_RANGE)

	func add(number: int, feet: Vector3, nav_class: int = KIND_CLASS, reach: float = REACH,
			radius: float = RADIUS, height: float = HEIGHT) -> BearerId:
		var id: BearerId = BearerId.for_creature(number)
		creatures.put(id, feet)
		activity.add_creature(id, number, nav_class, reach, radius, height)
		ids.append(id)
		return id

	func step(count: int = 1) -> void:
		for index: int in count:
			writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
			activity.step_activity(clocks)

	## Steps until a cut more than now, at most `limit` frames; returns the frames stepped, or -1.
	func step_to_cut(limit: int = CUT_LIMIT) -> int:
		var cuts: int = activity.cut_count()
		for frame: int in limit:
			step()
			if activity.cut_count() > cuts:
				return frame + 1
		return -1

	func tiers() -> Array[int]:
		var out: Array[int] = []
		for id: BearerId in ids:
			out.append(activity.tier_of(id))
		return out

	func in_ring(id: BearerId) -> bool:
		var ring: ThinkRing = activity.ring()
		for position: int in ring.size():
			if activity.id_at(ring.entry_at(position)).equals(id):
				return true
		return false


# --- fixtures -------------------------------------------------------------------------------------

# The chain, both classes joined, its last edge gated.
func _chain() -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(CHAIN_LENGTH)
	for piece: int in CHAIN_LENGTH:
		var x: float = float(piece) * CHAIN_SPACING
		place.add_box(piece, AABB(Vector3(x - 5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
		if piece > 0:
			var gate: int = GATE if piece == CHAIN_LENGTH - 1 else -1
			place.join(KIND_CLASS, piece - 1, piece, CHAIN_SPACING, gate)
			place.join(OTHER_CLASS, piece - 1, piece, CHAIN_SPACING, gate)
	return place


static func _chain_feet(piece: int, offset: float = 0.0) -> Vector3:
	return Vector3(float(piece) * CHAIN_SPACING + offset, 0.0, 0.0)


# The stacked place: the grating from the upper piece to the lower, a far piece, and a tunnel of
# `TUNNEL` pieces joined in a row off the upper piece. With `stair`, a 40 m stair joins the upper
# and lower pieces behind `GATE` (shut).
func _stacked(stair: bool = false) -> FakeActivityPlace:
	var place: FakeActivityPlace = FakeActivityPlace.new(TUNNEL_FIRST + TUNNEL)
	place.add_box(UPPER, AABB(Vector3(-5.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(LOWER, AABB(Vector3(-5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	place.add_box(FAR, AABB(Vector3(495.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	for index: int in TUNNEL:
		var x: float = float(index + 1) * CHAIN_SPACING
		place.add_box(TUNNEL_FIRST + index, AABB(Vector3(x - 5.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
		var from: int = UPPER if index == 0 else TUNNEL_FIRST + index - 1
		place.join(KIND_CLASS, from, TUNNEL_FIRST + index, CHAIN_SPACING)
	place.see(UPPER, LOWER)
	if stair:
		place.join(KIND_CLASS, UPPER, LOWER, STAIR, GATE)
	return place


# Story 102's crowd at `settle`.
func _crowd(settle: int) -> Rig:
	var place: FakeActivityPlace = FakeActivityPlace.new(CROWD_PIECES)
	for piece: int in CROWD_PIECES:
		var x: float = float(piece) * CHAIN_SPACING
		place.add_box(piece, AABB(Vector3(x - 5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
		if piece > 0:
			place.join(KIND_CLASS, piece - 1, piece, CHAIN_SPACING)
		place.see(0, piece)
	var rig: Rig = Rig.new(place, settle, Vector3.ZERO)
	for number: int in CROWD:
		var piece: int = number % CROWD_PIECES
		rig.add(number, Vector3(float(piece) * CHAIN_SPACING, 0.0, float(number / CROWD_PIECES)),
				KIND_CLASS, CROWD_REACH)
	return rig


# Story 106's two-floor place at `settle`, the party at `spot`, the gated stair as `gate_open`.
func _two_floor(settle: int, spot: Vector3i, gate_open: bool) -> Rig:
	var place: TwoFloorPlace = TwoFloorPlace.new(TWO_FLOOR_PLACEMENTS)
	place.set_gate(TwoFloorPlace.STAIR_GATE, gate_open)
	var rig: Rig = Rig.new(place, settle, TwoFloorPlace.room_middle(spot.x, spot.y, spot.z))
	for index: int in place.placement_count():
		rig.add(index + 1, place.feet_of_placement(index), place.class_of(index),
				place.reach_of(index), place.radius_of(index), place.height_of(index))
	return rig


# The tiers after the first job's cut on the two-floor place.
func _two_floor_first_cut(settle: int, spot: Vector3i, gate_open: bool) -> Array[int]:
	var rig: Rig = _two_floor(settle, spot, gate_open)
	if rig.step_to_cut() < 0:
		return []
	return rig.tiers()


# --- AC2: when a job starts, restarts and cuts ---------------------------------------------------

func test_the_first_step_starts_a_job_that_cuts_only_in_its_last_frame() -> void:
	var rig: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	var near: BearerId = rig.add(1, _chain_feet(1))

	rig.step()
	var running: bool = rig.activity.is_job_running()
	var jobs: int = rig.activity.job_count()
	var settled: int = rig.activity.job_pieces_settled()
	var tier_in_job: int = rig.activity.tier_of(near)
	var frames: int = 1 + rig.step_to_cut()

	assert_true(running, "settle 1 over nine pieces: the job runs past its first frame")
	assert_eq(jobs, 1, "the first step started one job")
	assert_eq(settled, 1, "one piece settled in the first frame")
	assert_eq(tier_in_job, D, "no cut yet: the tier of the last (none) holds")
	assert_eq(frames, CHAIN_LENGTH - 1, "nine open pieces, one a frame: nine frames")
	assert_eq(rig.activity.last_job_frames(), CHAIN_LENGTH - 1, "last_job_frames counts them")
	assert_eq(rig.activity.pieces_visited(), CHAIN_LENGTH - 1, "the cut lists what was settled")
	assert_eq(rig.activity.tier_of(near), A, "the cut: Active by its route")
	assert_false(rig.activity.is_job_running(), "the job ended with its cut")


func test_the_interval_starts_a_job_when_none_runs() -> void:
	var rig: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	rig.add(1, _chain_feet(1))
	rig.step_to_cut()
	var after_cut: int = rig.activity.job_count()

	rig.step(INTERVAL_FRAMES - (CHAIN_LENGTH - 1))
	var before_interval: int = rig.activity.job_count()
	rig.step()

	assert_eq(after_cut, 1, "one job to the first cut")
	assert_eq(before_interval, 1, "14 frames after the first start: no job")
	assert_eq(rig.activity.job_count(), 2, "15 frames (activity_interval) after it: a job starts")
	assert_true(rig.activity.is_job_running(), "and runs")


func test_a_change_of_the_partys_piece_starts_a_job_or_restarts_the_running_one() -> void:
	var rig: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	rig.add(1, _chain_feet(1))
	rig.step_to_cut()

	rig.party.feet_value = _chain_feet(1)
	rig.step()
	var started: int = rig.activity.job_count()
	rig.step(2)
	var settled_before: int = rig.activity.job_pieces_settled()
	rig.party.feet_value = _chain_feet(2)
	rig.step()

	assert_eq(started, 2, "no job ran: the move started one")
	assert_eq(settled_before, 3, "three frames, three pieces")
	assert_eq(rig.activity.job_count(), 3, "a job ran: the move restarted it")
	assert_eq(rig.activity.job_pieces_settled(), 1, "from the party's piece now: one piece settled")
	assert_true(rig.activity.is_job_running(), "still running")


func test_a_gate_change_starts_a_job_or_restarts_the_running_one() -> void:
	var place: FakeActivityPlace = _chain()
	var rig: Rig = Rig.new(place, 1, CHAIN_PARTY)
	rig.add(1, _chain_feet(1))
	rig.step_to_cut()

	place.set_gate(GATE, true)
	rig.step()
	var started: int = rig.activity.job_count()
	rig.step(2)
	place.set_gate(GATE, false)
	rig.step()
	var restarted: int = rig.activity.job_count()
	var settled: int = rig.activity.job_pieces_settled()

	assert_eq(started, 2, "no job ran: the gate's change started one the step after")
	assert_eq(restarted, 3, "a job ran: the gate's change restarted it")
	assert_eq(settled, 1, "from the party's piece now")


func test_a_job_restarted_every_frame_still_ends() -> void:
	var rig: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	var near: BearerId = rig.add(1, _chain_feet(1))
	var cut_at: int = -1
	var jobs_at_cut: int = 0
	var started_after_cut: bool = false
	var limit: int = INTERVAL_FRAMES + CHAIN_LENGTH + 2

	for frame: int in limit:
		rig.party.feet_value = _chain_feet(frame % 2)
		rig.step()
		if cut_at < 0 and rig.activity.cut_count() > 0:
			cut_at = frame + 1
			jobs_at_cut = rig.activity.job_count()
		elif cut_at > 0 and frame == cut_at:
			started_after_cut = rig.activity.job_count() == jobs_at_cut + 1

	assert_true(cut_at > 0, "the party crossing a border every frame: the job still cut")
	assert_true(cut_at <= INTERVAL_FRAMES + CHAIN_LENGTH,
			"restarted only until it had run activity_interval (cut at frame %d)" % cut_at)
	assert_eq(jobs_at_cut, INTERVAL_FRAMES, "a restart a frame for its first 15 frames, then none")
	assert_true(started_after_cut, "the job owed started the step after the cut")
	assert_eq(rig.activity.tier_of(near), A, "and the cut made its creature Active")


# --- AC2: no tier changes before the cut ---------------------------------------------------------

func test_with_settle_1_no_tier_changes_before_the_cut_on_any_frame_of_a_job() -> void:
	for settle: int in [1, 3]:
		var rig: Rig = _two_floor(settle, Vector3i(1, WALK[0].x, WALK[0].y), false)
		var place: TwoFloorPlace = rig.place as TwoFloorPlace
		var last: Array[int] = rig.tiers()
		var changed_without_cut: int = 0
		var over_slice: int = 0
		var cuts: int = 0
		var longest_job: int = 0
		var frames: int = WALK.size() * ROOM_FRAMES + WALK_TAIL_FRAMES
		for frame: int in frames:
			var room: Vector2i = WALK[mini(frame / ROOM_FRAMES, WALK.size() - 1)]
			rig.party.feet_value = TwoFloorPlace.room_middle(TwoFloorPlace.UPPER, room.x, room.y)
			if frame == GATE_AT_FRAME:
				place.set_gate(TwoFloorPlace.STAIR_GATE, true)
			var cut_before: int = rig.activity.cut_count()
			var jobs_before: int = rig.activity.job_count()
			var settled_before: int = rig.activity.job_pieces_settled()
			rig.step()
			var now: Array[int] = rig.tiers()
			var cut: bool = rig.activity.cut_count() > cut_before
			if cut:
				cuts += 1
				longest_job = maxi(longest_job, rig.activity.last_job_frames())
			elif now != last:
				changed_without_cut += 1
			# A frame's slice: the pieces settled since the last frame, or since a restart.
			var restarted: bool = rig.activity.job_count() != jobs_before
			var slice: int = rig.activity.job_pieces_settled() - (0 if restarted else settled_before)
			if not cut and slice > settle:
				over_slice += 1
			last = now

		assert_eq(changed_without_cut, 0, "settle %d: frames whose tiers changed with no cut" % settle)
		assert_eq(over_slice, 0, "settle %d: frames settling more than %d pieces" % [settle, settle])
		assert_true(cuts >= 2, "settle %d: the walk cut %d times" % [settle, cuts])
		assert_true(longest_job > 1, "settle %d: a job ran %d frames, so the test sliced" % [settle,
				longest_job])


# --- Story 110 AC1: each piece's creatures listed in the slice that settles it ----------------------

func test_each_pieces_creatures_are_listed_in_the_slice_that_settles_it_and_the_cut_lists_no_more() -> void:
	# One creature in each chain piece past the party's; settled one a frame, piece k in frame k + 1.
	var rig: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	for piece: int in range(1, CHAIN_LENGTH - 1):
		rig.add(piece, _chain_feet(piece), KIND_CLASS, WIDE_REACH)
	var per_frame: Array[int] = []
	var cut_frame_listed: int = -1

	for frame: int in CUT_LIMIT:
		var before: int = rig.activity.listing_count()
		rig.step()
		per_frame.append(rig.activity.listing_count() - before)
		if rig.activity.cut_count() > 0:
			cut_frame_listed = per_frame.back()
			break

	assert_eq(per_frame.size(), CHAIN_LENGTH - 1, "nine frames, one piece each")
	assert_eq(per_frame, [0, 1, 1, 1, 1, 1, 1, 1, 1],
			"each frame lists the one creature of the piece it settled (piece 0 has none)")
	assert_eq(cut_frame_listed, 1, "the cut frame lists only the piece it settled itself")


func _chain_of_eight(settle: int) -> Rig:
	var rig: Rig = Rig.new(_chain(), settle, CHAIN_PARTY)
	for piece: int in range(1, CHAIN_LENGTH - 1):
		rig.add(piece, _chain_feet(piece), KIND_CLASS, WIDE_REACH)
	return rig


func _route_costs(rig: Rig) -> Array[float]:
	var out: Array[float] = []
	for id: BearerId in rig.ids:
		out.append(rig.activity.route_cost_of(id))
	return out


func test_a_job_restarted_mid_listing_drops_what_it_listed_and_cuts_as_a_whole_recompute() -> void:
	var rig: Rig = _chain_of_eight(1)
	var whole: Rig = _chain_of_eight(SETTLE_WHOLE)
	rig.step_to_cut()
	whole.step_to_cut()
	rig.party.feet_value = _chain_feet(1)
	rig.step(4)
	var listed_before_restart: int = rig.activity.listing_count()
	var running: bool = rig.activity.is_job_running()

	rig.party.feet_value = _chain_feet(2)
	var jobs: int = rig.activity.job_count()
	rig.step_to_cut()
	whole.party.feet_value = _chain_feet(2)
	whole.step_to_cut()

	assert_true(running, "the job from piece 1 was mid-listing")
	assert_true(listed_before_restart > CHAIN_LENGTH - 2, "and had listed creatures")
	assert_eq(rig.activity.job_count(), jobs + 1, "the move restarted it")
	assert_eq(_route_costs(rig), _route_costs(whole), "route costs from piece 2, as the whole recompute's")
	assert_eq(rig.tiers(), whole.tiers(), "the whole recompute's tiers")


func test_a_creature_removed_after_its_piece_was_listed_ends_dormant_with_no_route() -> void:
	var rig: Rig = _chain_of_eight(1)
	rig.step_to_cut()
	var removed: BearerId = rig.ids[1]   # in piece 2
	var cost_before: float = rig.activity.route_cost_of(removed)
	rig.party.feet_value = _chain_feet(1)
	rig.step(3)   # pieces 1, 0 and 2 settled and listed
	var settled: int = rig.activity.job_pieces_settled()

	rig.activity.remove_creature(removed)
	var frames: int = rig.step_to_cut()

	assert_eq(cost_before, 2.0 * CHAIN_SPACING, "the first cut: 20 m of path")
	assert_eq(settled, 3, "its piece settled and listed before it was taken out")
	assert_true(frames > 0, "the job ended")
	assert_eq(rig.activity.tier_of(removed), D, "taken out: Dormant")
	assert_eq(rig.activity.route_cost_of(removed), ActivityRules.NO_ROUTE, "taken out: no route")
	assert_false(rig.registry.has_body(removed), "out of the registry")


# The rows the last cut ranked, against the story 109 rank kept as the reference; 1 when they
# differ.
func _unlike_reference(rig: Rig) -> int:
	var count: int = rig.activity.last_work_count()
	var rows: ActivityRows = rig.activity.last_work_rows()
	var order: PackedInt32Array = rig.activity.last_work_order().slice(0, count)
	return 0 if order == RankReference.order_of(rows, count) else 1


func test_after_every_cut_the_rank_is_the_reference_order_on_two_floors_and_the_crowd() -> void:
	for settle: int in [1, 3, SETTLE_WHOLE]:
		var rig: Rig = _two_floor(settle, Vector3i(1, WALK[0].x, WALK[0].y), false)
		var place: TwoFloorPlace = rig.place as TwoFloorPlace
		var cuts: int = 0
		var unlike: int = 0
		var largest: int = 0
		for frame: int in WALK.size() * ROOM_FRAMES + WALK_TAIL_FRAMES:
			var room: Vector2i = WALK[mini(frame / ROOM_FRAMES, WALK.size() - 1)]
			rig.party.feet_value = TwoFloorPlace.room_middle(TwoFloorPlace.UPPER, room.x, room.y)
			if frame == GATE_AT_FRAME:
				place.set_gate(TwoFloorPlace.STAIR_GATE, true)
			var before: int = rig.activity.cut_count()
			rig.step()
			if rig.activity.cut_count() > before:
				cuts += 1
				unlike += _unlike_reference(rig)
				largest = maxi(largest, rig.activity.last_work_count())
		assert_true(cuts >= 2 and largest > 1, "two floors, settle %d: %d cuts of up to %d rows" % [
				settle, cuts, largest])
		assert_eq(unlike, 0, "two floors, settle %d: cuts ranked unlike the reference" % settle)
	for settle: int in SLICES:
		var crowd: Rig = _crowd(settle)
		var crowd_cuts: int = 0
		var crowd_unlike: int = 0
		for frame: int in INTERVAL_FRAMES * 8:
			var before: int = crowd.activity.cut_count()
			crowd.step()
			if crowd.activity.cut_count() > before:
				crowd_cuts += 1
				crowd_unlike += _unlike_reference(crowd)
		assert_true(crowd_cuts >= 2, "the crowd, settle %d: %d cuts" % [settle, crowd_cuts])
		assert_eq(crowd.activity.last_work_count(), CROWD, "the crowd: all 40 ranked")
		assert_eq(crowd_unlike, 0, "the crowd, settle %d: cuts ranked unlike the reference" % settle)


# --- AC3: sliced against whole --------------------------------------------------------------------

func test_on_two_floors_sliced_jobs_cut_the_tiers_of_the_whole_recompute() -> void:
	for spot: Vector3i in SPOTS:
		for gate_open: bool in [false, true]:
			var whole: Array[int] = _two_floor_first_cut(SETTLE_WHOLE, spot, gate_open)
			var where: String = "party at %s, gate %s" % [spot, "open" if gate_open else "shut"]
			assert_eq(whole.size(), TWO_FLOOR_PLACEMENTS, "%s: the whole recompute cut" % where)
			var awake: int = whole.count(A) + whole.count(S)
			assert_true(awake > 0, "%s: the cut woke someone, so the comparison tests" % where)
			for settle: int in SLICES:
				var sliced: Array[int] = _two_floor_first_cut(settle, spot, gate_open)
				var again: Array[int] = _two_floor_first_cut(settle, spot, gate_open)
				assert_eq(sliced, whole, "%s, settle %d: the whole recompute's tiers" % [where, settle])
				assert_eq(again, sliced, "%s, settle %d: the same on every run" % [where, settle])


func test_on_two_floors_a_sliced_job_runs_more_than_one_frame() -> void:
	var rig: Rig = _two_floor(1, SPOTS[0], true)

	var frames: int = rig.step_to_cut()

	assert_eq(frames, rig.activity.pieces_visited(),
			"settle 1: one frame a piece settled, both classes")
	assert_true(frames > INTERVAL_FRAMES, "longer than activity_interval: the job is sliced")


func test_on_story_102s_crowd_sliced_jobs_cut_the_tiers_of_the_whole_recompute() -> void:
	var whole: Rig = _crowd(SETTLE_WHOLE)
	whole.step_to_cut()
	var expected: Array[int] = whole.tiers()

	for settle: int in SLICES:
		var sliced: Rig = _crowd(settle)
		var frames: int = sliced.step_to_cut()
		var again: Rig = _crowd(settle)
		again.step_to_cut()

		assert_true(frames > 1 or settle >= CROWD_PIECES, "settle %d: sliced over %d frames" % [settle,
				frames])
		assert_eq(sliced.tiers(), expected, "settle %d: the whole recompute's tiers" % settle)
		assert_eq(again.tiers(), sliced.tiers(), "settle %d: the same on every run" % settle)
	assert_eq([expected.count(A), expected.count(S)], [ACTIVE_MAX, CROWD - ACTIVE_MAX],
			"24 Active and 16 Still, as story 102 cut them")


# --- AC4: a wake needs no search -----------------------------------------------------------------

# The stacked place at settle 1 with the Still creature below and a creature in the tunnel; the twin
# is the same.
func _wake_rig() -> Rig:
	var rig: Rig = Rig.new(_stacked(), 1, PARTY_FEET)
	rig.add(1, BELOW_FEET)
	rig.add(2, Vector3(CHAIN_SPACING, 10.0, 0.0))
	return rig


func test_a_wake_while_no_job_runs_is_served_next_step_with_no_search() -> void:
	var woken: Rig = _wake_rig()
	var twin: Rig = _wake_rig()
	woken.step_to_cut()
	twin.step_to_cut()
	var below: BearerId = woken.ids[0]
	var still: int = woken.activity.tier_of(below)

	woken.creatures.harm(below, woken.clocks.world_time())
	woken.activity.ask_wake(below, CreatureActivity.WAKE_HARM)
	var running: bool = woken.activity.is_job_running()
	woken.step()
	twin.step()

	assert_eq(still, S, "seen through the grating: Still")
	assert_false(running, "no job ran when the wake was asked")
	assert_eq(woken.activity.tier_of(below), A, "frame n + 1: Active (Validation 8)")
	assert_true(woken.in_ring(below), "it thinks")
	assert_eq(woken.activity.pieces_visited(), twin.activity.pieces_visited(),
			"pieces_visited as the twin with no wake")
	assert_eq(woken.activity.job_pieces_settled(), twin.activity.job_pieces_settled(),
			"job_pieces_settled as the twin with no wake")
	assert_eq(woken.activity.cut_count(), twin.activity.cut_count(), "no cut made by the wake")
	assert_eq(woken.activity.recompute_count(), twin.activity.recompute_count() + 1,
			"one wake-only serve (lead ruling 2)")


func test_a_wake_while_a_job_runs_is_served_next_step_and_leaves_the_job_as_the_twin() -> void:
	var woken: Rig = _wake_rig()
	var twin: Rig = _wake_rig()
	woken.step_to_cut()
	twin.step_to_cut()
	while not woken.activity.is_job_running():
		woken.step()
		twin.step()
	woken.step(2)
	twin.step(2)
	var below: BearerId = woken.ids[0]
	var running: bool = woken.activity.is_job_running()
	var unequal_frames: int = 0

	woken.creatures.harm(below, woken.clocks.world_time())
	woken.activity.ask_wake(below, CreatureActivity.WAKE_HARM)
	woken.step()
	twin.step()
	var next_frame: int = woken.activity.tier_of(below)
	var twin_tier: int = twin.activity.tier_of(below)
	var still_running: bool = woken.activity.is_job_running()
	for frame: int in CUT_LIMIT:
		if woken.activity.job_pieces_settled() != twin.activity.job_pieces_settled() \
				or woken.activity.pieces_visited() != twin.activity.pieces_visited():
			unequal_frames += 1
		if not woken.activity.is_job_running():
			break
		woken.step()
		twin.step()

	assert_true(running, "a job ran when the wake was asked")
	assert_true(still_running, "and runs on after the wake's step")
	assert_eq(next_frame, A, "frame n + 1: Active (Validation 8), in the middle of a job")
	assert_eq(twin_tier, S, "the twin's still Still")
	assert_eq(unequal_frames, 0, "every frame's pieces settled and visited as the twin's")
	assert_eq(woken.activity.cut_count(), twin.activity.cut_count(), "the same cuts")
	assert_eq(woken.activity.tier_of(below), A, "Hunting: the cut keeps it Active")


# --- AC6: only the working set is read ------------------------------------------------------------

func test_a_jobs_frames_read_no_dormant_creature_that_is_no_candidate() -> void:
	var rig: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	rig.creatures.count_by_id = true
	var near: BearerId = rig.add(1, _chain_feet(1))
	var far_in_reach: BearerId = rig.add(2, _chain_feet(CHAIN_FAR))
	var behind_gate: BearerId = rig.add(3, _chain_feet(CHAIN_LENGTH - 1))
	rig.creatures.clear_counts()

	rig.step(INTERVAL_FRAMES * 4)

	assert_true(rig.activity.cut_count() >= 3, "several jobs ran")
	assert_eq(rig.activity.tier_of(far_in_reach), D, "listed by its route, out of sense: Dormant")
	assert_eq(rig.activity.tier_of(behind_gate), D, "behind the gate: Dormant")
	assert_eq(rig.creatures.reads_of(far_in_reach), 0, "the Dormant creature the job tests: no read")
	assert_eq(rig.creatures.reads_of(behind_gate), 0, "the Dormant creature past the gate: no read")
	assert_true(rig.creatures.reads_of(near) > 0, "the Active creature's feet and quiet test read")


func test_a_jobs_reads_do_not_grow_with_dormant_creatures_out_of_reach() -> void:
	var lean: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	var crowded: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	for rig: Rig in [lean, crowded]:
		rig.add(1, _chain_feet(1))
		rig.add(2, _chain_feet(2))
	for number: int in CROWD:
		crowded.add(100 + number, _chain_feet(CHAIN_FAR + number % 3, float(number) * 0.1))
	lean.creatures.clear_counts()
	crowded.creatures.clear_counts()

	lean.step(INTERVAL_FRAMES * 4)
	crowded.step(INTERVAL_FRAMES * 4)

	assert_eq(crowded.activity.cut_count(), lean.activity.cut_count(), "the same jobs")
	assert_eq(crowded.creatures.reads, lean.creatures.reads,
			"40 Dormant creatures out of sense or behind the gate: not one read more")


# --- Lead ruling 4: kept feet ---------------------------------------------------------------------

func test_a_creature_that_never_had_a_body_wakes_at_its_placed_feet() -> void:
	var place: FakeActivityPlace = _stacked(true)
	var rig: Rig = Rig.new(place, 1, FAR_FEET)
	var below: BearerId = rig.add(1, BELOW_FEET)
	rig.step_to_cut()
	var never: bool = rig.registry.has_body(below)
	rig.creatures.set_feet(below, BELOW_ELSEWHERE)

	rig.party.feet_value = PARTY_FEET
	place.set_gate(GATE, true)
	rig.step_to_cut()

	assert_false(never, "the party far away: Dormant, never a body")
	assert_eq(rig.activity.tier_of(below), A, "the stair open, the party above: Active")
	assert_eq(rig.registry.feet_of(below), BELOW_FEET, "its body set at its placed feet")


func test_a_creature_gone_dormant_wakes_where_it_stopped() -> void:
	var place: FakeActivityPlace = _stacked(true)
	place.set_gate(GATE, true)
	var rig: Rig = Rig.new(place, 1, PARTY_FEET)
	var below: BearerId = rig.add(1, BELOW_FEET)
	rig.step_to_cut()
	var was: int = rig.activity.tier_of(below)
	rig.party.feet_value = FAR_FEET
	var stopped_at: Vector3 = Vector3.INF
	for frame: int in PAST_DELAY_FRAMES * 2:
		var feet: Vector3 = BELOW_FEET + Vector3(0.01 * float(frame), 0.0, 0.0)
		rig.creatures.set_feet(below, feet)
		rig.step()
		if rig.activity.tier_of(below) == D:
			stopped_at = feet
			break
	rig.creatures.set_feet(below, BELOW_ELSEWHERE)

	rig.party.feet_value = PARTY_FEET
	rig.step_to_cut()

	assert_eq(was, A, "by the open stair: Active")
	assert_true(stopped_at != Vector3.INF, "the party far away: it went Dormant")
	assert_eq(rig.activity.tier_of(below), A, "the party back: Active")
	assert_eq(rig.registry.feet_of(below), stopped_at, "its body set where it went Dormant")


# --- Edge cases -----------------------------------------------------------------------------------

func test_with_the_party_in_no_piece_the_job_cuts_at_once_with_no_search() -> void:
	var rig: Rig = Rig.new(_chain(), 1, Vector3(0.0, 100.0, 0.0))
	var near: BearerId = rig.add(1, _chain_feet(1))

	rig.step()

	assert_eq(rig.activity.cut_count(), 1, "the first step's job cut in its first frame")
	assert_eq(rig.activity.last_job_frames(), 1, "one frame")
	assert_eq(rig.activity.pieces_visited(), 0, "no piece to search from")
	assert_eq(rig.activity.tier_of(near), D, "nobody listed: Dormant")


func test_a_class_with_no_living_creature_is_not_searched() -> void:
	var rig: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	var other: BearerId = rig.add(1, _chain_feet(1), OTHER_CLASS)
	var both: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	both.add(1, _chain_feet(1), OTHER_CLASS)
	var gone: BearerId = both.add(2, _chain_feet(2), KIND_CLASS)
	both.step_to_cut()
	both.activity.remove_creature(gone)

	var both_first: int = both.activity.last_job_frames()
	rig.step_to_cut()
	both.step_to_cut()

	assert_eq(both_first, 2 * (CHAIN_LENGTH - 1), "both classes living: nine pieces each")
	assert_eq(rig.activity.last_job_frames(), CHAIN_LENGTH - 1,
			"class 0 has nobody: only class 1's nine pieces")
	assert_eq(rig.activity.pieces_visited(), CHAIN_LENGTH - 1, "nine pieces settled")
	assert_eq(rig.activity.tier_of(other), A, "class 1's creature cut Active")
	assert_eq(both.activity.last_job_frames(), CHAIN_LENGTH - 1,
			"class 0's last creature taken out: skipped again")


func test_a_creature_removed_mid_job_is_dormant_and_the_job_ends_as_without_it() -> void:
	var rig: Rig = Rig.new(_chain(), 1, CHAIN_PARTY)
	var first: BearerId = rig.add(1, _chain_feet(1), KIND_CLASS, WIDE_REACH)
	var second: BearerId = rig.add(2, _chain_feet(2), KIND_CLASS, WIDE_REACH)
	var removed: BearerId = rig.add(3, _chain_feet(3), KIND_CLASS, WIDE_REACH)
	var unlisted: BearerId = rig.add(4, _chain_feet(4), KIND_CLASS, WIDE_REACH)
	var twin: Rig = Rig.new(_chain(), SETTLE_WHOLE, CHAIN_PARTY)
	twin.add(1, _chain_feet(1), KIND_CLASS, WIDE_REACH)
	twin.add(2, _chain_feet(2), KIND_CLASS, WIDE_REACH)
	twin.add(4, _chain_feet(4), KIND_CLASS, WIDE_REACH)
	rig.step_to_cut()
	twin.step_to_cut()
	rig.party.feet_value = _chain_feet(1)
	twin.party.feet_value = _chain_feet(1)
	rig.step(2)
	var running: bool = rig.activity.is_job_running()
	var was: int = rig.activity.tier_of(removed)

	rig.activity.remove_creature(removed)
	rig.activity.remove_creature(unlisted)
	twin.activity.remove_creature(twin.ids[2])
	var frames: int = rig.step_to_cut()
	twin.step()

	assert_true(running, "a job ran")
	assert_eq(was, A, "Active by the first cut")
	assert_true(frames > 0, "the job ended")
	assert_eq(rig.activity.tier_of(removed), D, "taken out: Dormant")
	assert_false(rig.in_ring(removed), "out of the ring")
	assert_false(rig.registry.has_body(removed), "out of the registry")
	assert_eq(rig.activity.tier_of(unlisted), D, "taken out before its piece settled: Dormant")
	assert_eq([rig.activity.tier_of(first), rig.activity.tier_of(second)],
			[twin.activity.tier_of(twin.ids[0]), twin.activity.tier_of(twin.ids[1])],
			"the rest as a whole recompute without them")

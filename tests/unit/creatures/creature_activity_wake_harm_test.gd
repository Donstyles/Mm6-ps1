## Creature behaviour story 104: waking by harm and by a cry, and a wake past the ceiling (ADR-0020
## Decision 7; Validation 8). Harm to a Still creature makes it Hunting in the frame of the harm
## (the core's harm handler writes the record, whatever the tier: `FakeActivityCreatures.harm`
## stands in for it) and `ask_wake` records the wake; it joins the ring in the next frame's
## `w2_creatures`, past `creatures_active_max` up to `creatures_active_ceiling` when every Active
## creature is engaged, else in the place of the lowest-ranked quiet Active one. A wake past the
## ceiling waits as a request and is served first when a slot frees. A cry lists every creature
## within `cry_range` of the crier through the piece index, whatever its tier. A Dormant creature
## has no body. Creature-behaviour rules 3, 4, 10 and 11. Every fixture is built here from named
## figures over `FakeActivityPlace`, `FakeActivityCreatures`, `RecordingActivityPaths` and a real
## `MoverRegistry`.
extends "res://tests/support/test_case.gd"

## `activity_settle_max` (story 107) at `place_pieces_max`: more pieces than any fixture here
## reaches, so a recompute job settles whole and cuts in the frame it starts.
const SETTLE_WHOLE: int = CreaturesSchema.PLACE_PIECES_MAX
## ADR-0013's caps as amended by ADR-0020 Decision 5: `creatures_active_max`,
## `creatures_still_max` and `creatures_active_ceiling`.
const ACTIVE_MAX: int = 24
const STILL_MAX: int = 24
const CEILING: int = 32
## One frame of world time at 60 fps; `activity_interval` 0.25 s is 15 of them.
const STEP: float = 1.0 / 60.0
const INTERVAL_FRAMES: int = 15
## The frame of the harm in the frame-order test: inside the first interval, so frame n + 1's
## recompute is the wake's and not the interval's.
const HARM_FRAME: int = 3
## GDD rule 3's `think_interval` and rule 11's `cry_delay`.
const THINK_INTERVAL: float = 0.2
const CRY_DELAY: float = 0.6
## One open floor, a single piece 120 m square, the party at its middle.
const FLOOR: int = 0
const PARTY_FEET: Vector3 = Vector3(0.0, 0.0, 0.0)
## Creatures stand in a row along x, `SPACING` apart from `FIRST_X`: each ranks by its distance,
## nearest first. Every one is within `REACH` + `activity_margin` (28 m) of the party.
const FIRST_X: float = 1.0
const SPACING: float = 0.5
## A fixture kind: its size class, `sense_reach`, body.
const KIND_CLASS: int = 0
const REACH: float = 20.0
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
## Still creatures beyond the 24 Active ones in the ceiling fixture: eight to fill the ceiling and
## two that must wait.
const PAST_CAP: int = CEILING - ACTIVE_MAX
const WAITING: int = 2
## The cry fixture: small caps so each tier holds a named creature. The crier and a fellow are
## Active, one creature Still, the rest Dormant; `CRY_RANGE` 12 m (GDD's `plodder`) from the crier.
const CRY_ACTIVE_MAX: int = 2
const CRY_STILL_MAX: int = 1
const CRY_CEILING: int = 3
const CRY_RANGE: float = 12.0
const CRIER_FEET: Vector3 = Vector3(2.0, 0.0, 0.0)
const FELLOW_FEET: Vector3 = Vector3(3.0, 0.0, 0.0)
const STILL_FEET: Vector3 = Vector3(4.0, 0.0, 0.0)
const DORMANT_FEET: Vector3 = Vector3(5.0, 0.0, 0.0)
## 12.0 m flat from the crier, 3 m above it: within `cry_range` (rule 11 measures flat).
const EDGE_FEET: Vector3 = Vector3(2.0, 3.0, 12.0)
## 12.5 m from the crier: past `cry_range`.
const FAR_FEET: Vector3 = Vector3(14.5, 0.0, 0.0)
## The waiting fixture: no wake past the cap (the ceiling at the cap), two engaged Active, two
## Still; a newcomer nearer the party than both Still ones, added while a wake waits, so one Still
## slot must go.
const WAIT_CEILING: int = CRY_ACTIVE_MAX
const WAIT_STILL_MAX: int = 2
const NEWCOMER_FEET: Vector3 = Vector3(1.5, 0.0, 0.0)
## `demote_delay` (2.0 s) in frames, and some.
const PAST_DELAY_FRAMES: int = 150
## A Dormant creature in the AC 5 fixture, past every reach of the party.
const LONE_FEET: Vector3 = Vector3(50.0, 0.0, 0.0)
const STRIKE_REACH: float = 3.0
## Story 108's rows: 58 creatures 0.25 m apart from FIRST_X, all within 16 m; a creature walked off
## to 27 m ranks below every one of them and stays within `REACH` + `activity_margin`.
const CLOSE_SPACING: float = 0.25
const AWAY_FEET: Vector3 = Vector3(27.0, 0.0, 0.0)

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


func _knobs() -> ActivityKnobs:
	return ActivityKnobs.from_row({
		"activity_interval": 0.25,
		"activity_margin": 8.0,
		"route_reach_max": 150.0,
		"demote_delay": 2.0,
		"floor_gap": 2.5,
		"activity_settle_max": SETTLE_WHOLE,
	})


func _build(active_max: int = ACTIVE_MAX, still_max: int = STILL_MAX, ceiling: int = CEILING) -> void:
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_place = FakeActivityPlace.new(1)
	_place.add_box(FLOOR, AABB(Vector3(-60.0, -1.0, -60.0), Vector3(120.0, 10.0, 120.0)))
	_creatures = FakeActivityCreatures.new()
	_paths = RecordingActivityPaths.new(_log)
	_registry = MoverRegistry.new(_clocks, 4.0)
	_party = FixedPartyBodyView.new()
	_party.feet_value = PARTY_FEET
	_activity = CreatureActivity.new(_knobs(), active_max, still_max, _place, _party, _creatures,
			_paths, _registry, ceiling)


func _add(number: int, feet: Vector3) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_creatures.put(id, feet)
	_activity.add_creature(id, number, KIND_CLASS, REACH, RADIUS, HEIGHT)
	return id


# `count` creatures in the row, numbered from `first`, the `index`th at FIRST_X + index x SPACING.
func _add_row(first: int, count: int) -> Array[BearerId]:
	var ids: Array[BearerId] = []
	for index: int in count:
		var number: int = first + index
		ids.append(_add(number, Vector3(FIRST_X + float(number - 1) * SPACING, 0.0, 0.0)))
	return ids


# `count` frames' `w2_creatures` activity step; the test's hand between calls is the rest of the frame.
func _step(count: int = 1) -> void:
	for index: int in count:
		_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		_activity.step_activity(_clocks)


func _engage(ids: Array[BearerId]) -> void:
	for id: BearerId in ids:
		_creatures.set_mind(id, &"hunting")


func _harm(id: BearerId) -> void:
	_creatures.harm(id, _clocks.world_time())
	_activity.ask_wake(id, CreatureActivity.WAKE_HARM)


func _count(tier: int) -> int:
	var total: int = 0
	for entry: int in 256:
		var id: BearerId = BearerId.for_creature(entry + 1)
		if _activity.piece_of(id) != CreatureActivity.NO_PIECE and _activity.tier_of(id) == tier:
			total += 1
	return total


func _in_ring(id: BearerId) -> bool:
	var ring: ThinkRing = _activity.ring()
	for position: int in ring.size():
		if _activity.id_at(ring.entry_at(position)).equals(id):
			return true
	return false


func _numbers(ids: Array[BearerId]) -> Array[int]:
	var out: Array[int] = []
	for id: BearerId in ids:
		out.append(id.creature)
	return out


# --- AC 1, Validation 8: harm to a Still creature -------------------------------------------------

func test_harm_to_a_still_creature_is_hunting_in_its_frame_and_active_in_the_next_w2() -> void:
	_build()
	var engaged: Array[BearerId] = _add_row(1, ACTIVE_MAX)
	var still: BearerId = _add_row(ACTIVE_MAX + 1, 1)[0]
	var work: RecordingCreatureWork = RecordingCreatureWork.new(_log, _paths)
	var frame: CreatureFrame = CreatureFrame.new(_activity, _paths, work, THINK_INTERVAL)
	for index: int in HARM_FRAME:
		_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		frame.step_w2(_clocks)
		frame.step_w4(_clocks)
	_engage(engaged)
	var before: int = _activity.tier_of(still)
	var recomputes: int = _activity.recompute_count()

	_harm(still)
	var harm_time: float = _clocks.world_time()
	var in_frame_n: int = _activity.tier_of(still)
	var mind_in_frame_n: StringName = _creatures.record_of(still)["mind"]
	var body_in_frame_n: bool = _registry.has_body(still)
	_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
	frame.step_w2(_clocks)

	assert_eq(before, S, "the 25th creature, quiet: Still")
	assert_eq(mind_in_frame_n, &"hunting", "frame n: Hunting in the frame of the harm (rule 10)")
	assert_eq(in_frame_n, S, "frame n: ask_wake only records; its entry waits for the next w2")
	assert_true(body_in_frame_n, "a Still creature has its body: it could be struck")
	assert_eq(_activity.recompute_count(), recomputes + 1, "frame n + 1 recomputed for the wake")
	assert_eq(_activity.tier_of(still), A, "frame n + 1's w2_creatures: Active")
	assert_true(_in_ring(still), "in the ring")
	assert_eq(work.times_of(still), 1, "its time counted first in frame n + 1, none while Still")
	assert_almost_eq(float(_creatures.record_of(still)["harmed_at"]), harm_time, 0.000001,
			"the step never rewrites the record: cry_delay counts from frame n's world time")
	assert_almost_eq(float(_creatures.record_of(still)["harmed_at"]) + CRY_DELAY - _clocks.world_time(),
			CRY_DELAY - STEP, 0.000001, "one frame of the 0.6 s already gone when it joins")


func test_ask_wake_records_only_and_changes_nothing_until_the_step() -> void:
	_build()
	var engaged: Array[BearerId] = _add_row(1, ACTIVE_MAX)
	var still: BearerId = _add_row(ACTIVE_MAX + 1, 1)[0]
	_step()
	_engage(engaged)
	var ring_size: int = _activity.ring().size()

	_harm(still)

	assert_true(_activity.is_wake_waiting(still), "the request is recorded")
	assert_eq(_activity.wake_reason_of(still), CreatureActivity.WAKE_HARM, "with its reason")
	assert_eq(_activity.tier_of(still), S, "no tier change at the call")
	assert_eq(_activity.ring().size(), ring_size, "no ring change at the call")
	assert_eq(_paths.forgotten.size(), 0, "no demotion at the call")
	_step()
	assert_false(_activity.is_wake_waiting(still), "served by the step")
	assert_eq(_activity.wake_reason_of(still), &"", "and its record cleared")


func test_a_wake_asked_of_an_active_creature_or_one_never_added_changes_nothing() -> void:
	_build()
	var active: BearerId = _add_row(1, 1)[0]
	_step()
	var recomputes: int = _activity.recompute_count()

	_activity.ask_wake(active, CreatureActivity.WAKE_PUSH)
	_activity.ask_wake(BearerId.for_creature(99), CreatureActivity.WAKE_CRY)
	_step()

	assert_false(_activity.is_wake_waiting(active), "an Active creature is already awake")
	assert_eq(_activity.wakes_waiting(), 0, "nothing waits")
	assert_eq(_activity.recompute_count(), recomputes, "no recompute asked")
	assert_eq(_activity.tier_of(active), A)


# --- AC 2: past the cap when every Active creature is engaged, else in a quiet one's place --------

func test_with_twenty_four_engaged_active_the_harmed_one_makes_twenty_five() -> void:
	_build()
	var engaged: Array[BearerId] = _add_row(1, ACTIVE_MAX)
	var still: BearerId = _add_row(ACTIVE_MAX + 1, 1)[0]
	_step()
	_engage(engaged)
	_step()

	_harm(still)
	_step()

	assert_eq(_activity.tier_of(still), A, "the harmed one is Active")
	assert_eq(_activity.ring().size(), ACTIVE_MAX + 1, "25 Active, past creatures_active_max")
	assert_eq(_count(A), ACTIVE_MAX + 1)
	for id: BearerId in engaged:
		assert_eq(_activity.tier_of(id), A, "no engaged creature is demoted")
	assert_eq(_paths.forgotten.size(), 0, "nobody left the ring")
	_step(INTERVAL_FRAMES * 10)
	assert_eq(_activity.ring().size(), ACTIVE_MAX + 1, "kept past the cap while all are engaged")


func test_with_a_quiet_active_one_the_lowest_ranked_quiet_one_is_demoted_and_the_count_stays() -> void:
	_build()
	var row: Array[BearerId] = _add_row(1, ACTIVE_MAX)
	var still: BearerId = _add_row(ACTIVE_MAX + 1, 1)[0]
	_step()
	# Two stay quiet: the 5th (nearer, ranked higher) and the 20th (farther, ranked lower).
	var near_quiet: BearerId = row[4]
	var far_quiet: BearerId = row[19]
	var engaged: Array[BearerId] = []
	for id: BearerId in row:
		if not id.equals(near_quiet) and not id.equals(far_quiet):
			engaged.append(id)
	_engage(engaged)
	_step()

	_harm(still)
	_step()

	assert_eq(_activity.tier_of(still), A, "the harmed one is Active")
	assert_eq(_activity.tier_of(far_quiet), S, "the lowest-ranked quiet Active one made room: Still")
	assert_eq(_activity.tier_of(near_quiet), A, "the higher-ranked quiet one stays")
	assert_eq(_activity.ring().size(), ACTIVE_MAX, "the count stays 24")
	assert_false(_in_ring(far_quiet), "it left the ring")
	assert_eq(_paths.forgotten, [far_quiet.creature] as Array[int], "forgotten by the path queue")
	assert_true(_registry.has_body(far_quiet), "Still: its body stays")


# --- AC 3: the ceiling ----------------------------------------------------------------------------

func test_at_the_ceiling_a_wake_waits_with_its_harm_on_record_and_is_served_first_when_a_slot_frees() -> void:
	_build()
	var engaged: Array[BearerId] = _add_row(1, ACTIVE_MAX)
	var still: Array[BearerId] = _add_row(ACTIVE_MAX + 1, PAST_CAP + WAITING)
	_step()
	_engage(engaged)
	_step()
	for index: int in PAST_CAP:
		_harm(still[index])
	_step()
	var at_ceiling: int = _activity.ring().size()
	var thirty_third: BearerId = still[PAST_CAP]
	var thirty_fourth: BearerId = still[PAST_CAP + 1]

	_harm(thirty_third)
	_harm(thirty_fourth)
	_step()
	var waits: bool = _activity.is_wake_waiting(thirty_third) and _activity.is_wake_waiting(thirty_fourth)
	var waiting_tier: int = _activity.tier_of(thirty_third)
	_step(INTERVAL_FRAMES * 2)
	var still_waiting: int = _activity.wakes_waiting()
	_activity.remove_creature(engaged[0])
	_step()

	assert_eq(at_ceiling, CEILING, "eight harmed past 24: 32 Active")
	assert_true(waits, "the 33rd and 34th wait as requests")
	assert_eq(waiting_tier, S, "the 33rd stays Still while it waits")
	assert_eq(_creatures.record_of(thirty_third)["mind"], &"hunting", "its harm already on its record")
	assert_eq(still_waiting, WAITING, "they wait across recomputes while no slot frees")
	assert_eq(_activity.tier_of(thirty_third), A, "a slot freed: the 33rd, asked first, is served")
	assert_false(_activity.is_wake_waiting(thirty_third))
	assert_eq(_activity.tier_of(thirty_fourth), S, "the 34th still waits")
	assert_true(_activity.is_wake_waiting(thirty_fourth))
	assert_eq(_activity.ring().size(), CEILING, "never past creatures_active_ceiling")


func test_at_the_ceiling_with_a_quiet_active_one_the_wake_takes_its_place() -> void:
	_build()
	var engaged: Array[BearerId] = _add_row(1, ACTIVE_MAX)
	var still: Array[BearerId] = _add_row(ACTIVE_MAX + 1, PAST_CAP + 1)
	_step()
	_engage(engaged)
	_step()
	for index: int in PAST_CAP:
		_harm(still[index])
	_step()
	_creatures.set_mind(engaged[3], &"unaware")

	_harm(still[PAST_CAP])
	_step()

	assert_eq(_activity.tier_of(still[PAST_CAP]), A, "the 33rd wake is served at once")
	assert_eq(_activity.tier_of(engaged[3]), S, "in the place of the quiet one")
	assert_eq(_activity.ring().size(), CEILING, "the count stays 32")
	assert_eq(_activity.wakes_waiting(), 0)


func test_a_waiting_wake_is_dropped_when_its_creature_is_taken_out() -> void:
	_build()
	var engaged: Array[BearerId] = _add_row(1, ACTIVE_MAX)
	var still: Array[BearerId] = _add_row(ACTIVE_MAX + 1, PAST_CAP + 1)
	_step()
	_engage(engaged)
	_step()
	for index: int in PAST_CAP + 1:
		_harm(still[index])
	_step()
	var waiting: int = _activity.wakes_waiting()

	_activity.remove_creature(still[PAST_CAP])
	_activity.remove_creature(engaged[0])
	_step()

	assert_eq(waiting, 1, "the 33rd waited")
	assert_eq(_activity.wakes_waiting(), 0, "killed while waiting: its request goes with it")
	assert_eq(_activity.tier_of(still[PAST_CAP]), D)
	assert_eq(_activity.ring().size(), CEILING - 1, "the freed slot is not filled by it")


func test_a_creature_waiting_for_its_wake_keeps_its_tier_while_it_waits() -> void:
	_build(CRY_ACTIVE_MAX, WAIT_STILL_MAX, WAIT_CEILING)
	var engaged: Array[BearerId] = [_add(1, CRIER_FEET), _add(2, FELLOW_FEET)]
	var first_still: BearerId = _add(3, STILL_FEET)
	var roused: BearerId = _add(4, DORMANT_FEET)
	_step()
	_engage(engaged)
	_step()
	var before: int = _activity.tier_of(roused)

	_activity.ask_wake(roused, CreatureActivity.WAKE_CRY)
	_step()
	var newcomer: BearerId = _add(5, NEWCOMER_FEET)
	_step(PAST_DELAY_FRAMES)

	assert_eq(before, S, "the roused one, quiet: Still")
	assert_true(_activity.is_wake_waiting(roused), "every Active one engaged, at the ceiling: it waits")
	assert_eq(_creatures.record_of(roused)["mind"], &"unaware", "a cry's member is Unaware until cry_delay")
	assert_eq(_activity.tier_of(roused), S, "waiting ranks as not quiet: never moved down past demote_delay")
	assert_eq(_activity.tier_of(newcomer), S, "the nearer newcomer takes a Still slot")
	assert_eq(_activity.tier_of(first_still), D, "from the quiet Still one ranked below it, not the waiting one")


# --- AC 4: the cry -------------------------------------------------------------------------------

func test_a_cry_lists_every_creature_within_cry_range_through_the_piece_index_whatever_its_tier() -> void:
	_build(CRY_ACTIVE_MAX, CRY_STILL_MAX, CRY_CEILING)
	var crier: BearerId = _add(1, CRIER_FEET)
	var fellow: BearerId = _add(2, FELLOW_FEET)
	var still: BearerId = _add(3, STILL_FEET)
	var dormant: BearerId = _add(4, DORMANT_FEET)
	var edge: BearerId = _add(5, EDGE_FEET)
	var far: BearerId = _add(6, FAR_FEET)
	_step()
	var tiers: Array[int] = [_activity.tier_of(crier), _activity.tier_of(fellow),
			_activity.tier_of(still), _activity.tier_of(dormant), _activity.tier_of(edge),
			_activity.tier_of(far)]
	var listed: Array[BearerId] = []

	_activity.creatures_within(crier, CRY_RANGE, listed)

	assert_eq(tiers, [A, A, S, D, D, D] as Array[int], "the fixture's tiers")
	assert_eq(_numbers(listed), [fellow.creature, still.creature, dormant.creature, edge.creature]
			as Array[int], "Active, Still and Dormant within 12 m flat, in entry order; not the crier")
	assert_false(_numbers(listed).has(far.creature), "12.5 m: past cry_range")


func test_a_dormant_creature_a_cry_reaches_is_woken_on_the_same_terms_as_harm() -> void:
	_build(CRY_ACTIVE_MAX, CRY_STILL_MAX, CRY_CEILING)
	var crier: BearerId = _add(1, CRIER_FEET)
	var fellow: BearerId = _add(2, FELLOW_FEET)
	_add(3, STILL_FEET)
	var dormant: BearerId = _add(4, DORMANT_FEET)
	_step()
	_creatures.harm(crier, _clocks.world_time())
	var listed: Array[BearerId] = []
	_activity.creatures_within(crier, CRY_RANGE, listed)
	var no_body_before: bool = not _registry.has_body(dormant)

	_activity.ask_wake(dormant, CreatureActivity.WAKE_CRY)
	_step()

	assert_true(_numbers(listed).has(dormant.creature), "the cry listed it")
	assert_true(no_body_before, "Dormant: no body before the wake")
	assert_eq(_activity.tier_of(dormant), A, "woken to Active in the next step")
	assert_true(_registry.has_body(dormant), "its body set at its kept place")
	assert_eq(_registry.feet_of(dormant), DORMANT_FEET)
	assert_true(_in_ring(dormant), "in the ring")
	assert_eq(_activity.tier_of(fellow), S, "the quiet fellow, lowest-ranked quiet Active, made room")
	assert_eq(_activity.tier_of(crier), A, "the crier, Hunting, keeps its slot")
	assert_eq(_activity.ring().size(), CRY_ACTIVE_MAX, "the count stays at the cap")


# --- AC 5: a Dormant creature has no body ---------------------------------------------------------

func test_a_dormant_creature_has_no_body_and_nothing_can_strike_it() -> void:
	_build(CRY_ACTIVE_MAX, CRY_STILL_MAX, CRY_CEILING)
	_add(1, CRIER_FEET)
	_add(2, FELLOW_FEET)
	var still: BearerId = _add(3, STILL_FEET)
	var lone: BearerId = _add(4, LONE_FEET)
	_step()
	var near_lone: Array[BearerId] = []
	var near_still: Array[BearerId] = []

	_registry.bodies_near(LONE_FEET, STRIKE_REACH, near_lone)
	_registry.bodies_near(STILL_FEET, STRIKE_REACH, near_still)

	assert_eq(_activity.tier_of(lone), D, "past every reach: Dormant")
	assert_false(_registry.has_body(lone), "no body in the registry")
	assert_eq(near_lone.size(), 0, "a strike at its feet finds nobody")
	assert_eq(_activity.tier_of(still), S)
	assert_true(_numbers(near_still).has(still.creature), "a Still creature can be struck")


# --- Story 108: a wake into a full Still tier (ADR-0020 amendment 2026-12-14 (b), Decision 7) -----
# A wake's demotion of the lowest-ranked quiet Active creature goes through step 4
# (`ActivityRules.hold_still`): with nobody to let go it is not demoted, and the woken creature
# takes a slot past the cap up to the ceiling, or waits there. A woken Still creature leaves its
# own Still slot for the demoted one. Each frame of these runs keeps Still at most 24 and the
# registry within its bounds (AC 4).

# Every creature added in these runs, in order; the bodies are counted over them.
var _all: Array[BearerId] = []


# `count` creatures numbered from `first`, the `index`th at FIRST_X + index x CLOSE_SPACING: 58 of
# them stay within 16 m of the party, each a candidate.
func _add_close_row(first: int, count: int) -> Array[BearerId]:
	var ids: Array[BearerId] = []
	for index: int in count:
		var number: int = first + index
		ids.append(_add(number, Vector3(FIRST_X + float(number - 1) * CLOSE_SPACING, 0.0, 0.0)))
	_all.append_array(ids)
	return ids


func _bodies() -> int:
	var total: int = 0
	for id: BearerId in _all:
		if _registry.has_body(id):
			total += 1
	return total


# AC 4 on one frame: Still at most `creatures_still_max`; the registry's bodies are the Active and
# Still creatures, at most 48 while Active is within its cap and never past the ceiling's 56.
func _check_held(label: String) -> bool:
	var active: int = _count(A)
	var still: int = _count(S)
	var bodies: int = _bodies()
	var bound: int = ACTIVE_MAX + STILL_MAX if active <= ACTIVE_MAX else CEILING + STILL_MAX
	var held: bool = still <= STILL_MAX and active <= CEILING and bodies == active + still \
			and bodies <= bound
	if not held:
		assert_true(false, "%s: %d Active, %d Still, %d bodies" % [label, active, still, bodies])
	return held


# Steps `count` frames, checking AC 4 after each; false at the first frame that breaks it.
func _step_held(count: int, label: String) -> bool:
	for frame: int in count:
		_step()
		if not _check_held("%s, frame %d" % [label, frame]):
			return false
	return true


# The 23 nearest engaged, the 24th quiet: a full Active tier with one quiet creature.
func _engage_all_but_last(held: Array[BearerId]) -> BearerId:
	var engaged: Array[BearerId] = []
	for index: int in ACTIVE_MAX - 1:
		engaged.append(held[index])
	_engage(engaged)
	return held[ACTIVE_MAX - 1]


func test_a_wake_into_a_full_still_tier_keeps_still_at_twenty_four() -> void:
	# The lead's named test. 24 Active (the 24th quiet), 24 Still, and a Dormant creature a cry
	# rouses: it ranks above the quiet ones, so the 48th, the lowest-ranked quiet Still creature,
	# is ranked out (target Dormant).
	_build()
	var held: Array[BearerId] = _add_close_row(1, ACTIVE_MAX + STILL_MAX)
	var roused: BearerId = _add_close_row(ACTIVE_MAX + STILL_MAX + 1, 1)[0]
	_step()
	var quiet: BearerId = _engage_all_but_last(held)
	var ranked_out: BearerId = held[ACTIVE_MAX + STILL_MAX - 1]
	_step()
	var full: bool = _count(A) == ACTIVE_MAX and _count(S) == STILL_MAX \
			and _activity.tier_of(roused) == D

	_activity.ask_wake(roused, CreatureActivity.WAKE_CRY)
	_step()

	assert_true(full, "the fixture: 24 Active, 24 Still, the roused one Dormant")
	assert_eq(_activity.tier_of(roused), A, "the roused one is Active")
	assert_eq(_activity.tier_of(quiet), S, "the quiet Active one dropped to Still")
	assert_eq(_activity.tier_of(ranked_out), D, "step 4 let the lowest-ranked quiet Still one go")
	assert_false(_registry.has_body(ranked_out), "Dormant: its body out of the registry")
	assert_eq(_count(A), ACTIVE_MAX, "Active 24")
	assert_eq(_count(S), STILL_MAX, "Still 24")
	assert_eq(_bodies(), ACTIVE_MAX + STILL_MAX, "48 bodies")
	assert_eq(_paths.forgotten, [quiet.creature] as Array[int], "only the demoted one left the ring")
	assert_true(_step_held(INTERVAL_FRAMES * 10, "after the wake"))


func test_a_wake_into_a_full_still_tier_with_nobody_ranked_out_goes_past_the_cap_and_demotes_nobody() -> void:
	# The quiet Active one walks off to 27 m, ranked below every Still creature: it is the one
	# ranked out (its demote_delay clock runs), and no Still creature is quiet with target Dormant.
	_build()
	var held: Array[BearerId] = _add_close_row(1, ACTIVE_MAX + STILL_MAX)
	var roused: BearerId = _add_close_row(ACTIVE_MAX + STILL_MAX + 1, 1)[0]
	_step()
	var quiet: BearerId = _engage_all_but_last(held)
	_creatures.set_feet(quiet, AWAY_FEET)
	_step(INTERVAL_FRAMES)

	_activity.ask_wake(roused, CreatureActivity.WAKE_CRY)
	_step()
	_creatures.set_mind(roused, &"hunting")

	assert_eq(_activity.tier_of(quiet), A, "nobody to let go: the quiet Active one is not demoted")
	assert_eq(_activity.tier_of(roused), A, "the roused one takes a slot past the cap")
	assert_eq(_activity.ring().size(), ACTIVE_MAX + 1, "25 Active, within the ceiling")
	assert_eq(_count(S), STILL_MAX, "Still stays 24")
	assert_eq(_paths.forgotten.size(), 0, "nobody left the ring")
	assert_true(_check_held("the wake's frame"))
	assert_true(_step_held(PAST_DELAY_FRAMES, "past demote_delay"))
	assert_eq(_activity.tier_of(quiet), D, "ranked out, quiet for demote_delay: Dormant")
	assert_eq(_count(A), ACTIVE_MAX, "back within the cap")
	assert_eq(_bodies(), ACTIVE_MAX + STILL_MAX, "48 bodies")


func test_at_the_ceiling_with_nobody_to_let_go_a_further_wake_waits_and_nobody_is_demoted() -> void:
	# Still holds 24 creatures whose move up failed (a running mark: not quiet), eight roused past
	# the cap fill the ceiling, then one Active creature turns quiet. Two more are roused.
	_build()
	var held: Array[BearerId] = _add_close_row(1, ACTIVE_MAX + STILL_MAX)
	var late: Array[BearerId] = _add_close_row(ACTIVE_MAX + STILL_MAX + 1, PAST_CAP + WAITING)
	_step()
	var engaged: Array[BearerId] = []
	for index: int in ACTIVE_MAX:
		engaged.append(held[index])
	_engage(engaged)
	for index: int in range(ACTIVE_MAX, ACTIVE_MAX + STILL_MAX):
		_creatures.set_mark(held[index], true)
	_step()
	var past_cap: Array[BearerId] = []
	for index: int in PAST_CAP:
		past_cap.append(late[index])
		_activity.ask_wake(late[index], CreatureActivity.WAKE_CRY)
	_step()
	_engage(past_cap)
	var at_ceiling: int = _activity.ring().size()
	var quiet: BearerId = engaged[3]
	_creatures.set_mind(quiet, &"unaware")
	var further: BearerId = late[PAST_CAP]
	var behind: BearerId = late[PAST_CAP + 1]

	_activity.ask_wake(further, CreatureActivity.WAKE_CRY)
	_activity.ask_wake(behind, CreatureActivity.WAKE_CRY)
	_step()
	var waits: bool = _activity.is_wake_waiting(further) and _activity.is_wake_waiting(behind)
	var reason: StringName = _activity.wake_reason_of(further)
	var quiet_tier: int = _activity.tier_of(quiet)
	var forgotten: int = _paths.forgotten.size()
	var held_frame: bool = _check_held("the wakes' frame")
	_activity.remove_creature(engaged[0])
	_step()

	assert_eq(at_ceiling, CEILING, "eight roused past 24: 32 Active")
	assert_true(waits, "both further wakes wait as requests")
	assert_eq(reason, CreatureActivity.WAKE_CRY, "with their reason on record")
	assert_eq(quiet_tier, A, "nobody demoted for them")
	assert_eq(forgotten, 0, "nobody left the ring")
	assert_true(held_frame)
	assert_eq(_activity.tier_of(further), A, "a slot freed: the first asked is served first")
	assert_false(_activity.is_wake_waiting(further))
	assert_true(_activity.is_wake_waiting(behind), "the one behind still waits")
	assert_eq(_activity.tier_of(quiet), A, "the quiet one still not demoted")
	assert_eq(_activity.ring().size(), CEILING, "never past the ceiling")
	assert_true(_check_held("the slot's frame"))


func test_harm_to_a_still_creature_in_a_full_house_gives_its_still_slot_to_the_quiet_active_one() -> void:
	# The woken creature leaves Still as the quiet Active one enters: Still does not grow, so step 4
	# lets nobody go, though the 48th (walked off to 27 m) is ranked out below a Dormant candidate.
	_build()
	var held: Array[BearerId] = _add_close_row(1, ACTIVE_MAX + STILL_MAX)
	var waiting_below: BearerId = _add_close_row(ACTIVE_MAX + STILL_MAX + 1, 1)[0]
	_step()
	var quiet: BearerId = _engage_all_but_last(held)
	var ranked_out: BearerId = held[ACTIVE_MAX + STILL_MAX - 1]
	_creatures.set_feet(ranked_out, AWAY_FEET)
	_step(INTERVAL_FRAMES)
	var struck: BearerId = held[ACTIVE_MAX + 5]

	_harm(struck)
	_step()

	assert_eq(_activity.tier_of(struck), A, "the harmed one is Active")
	assert_eq(_activity.tier_of(quiet), S, "the quiet Active one takes its Still slot")
	assert_eq(_activity.tier_of(ranked_out), S, "nobody let go: Still did not grow")
	assert_eq(_activity.tier_of(waiting_below), D, "and no slot freed for the Dormant candidate")
	assert_eq(_count(A), ACTIVE_MAX, "Active 24, within the cap")
	assert_eq(_count(S), STILL_MAX, "Still 24")
	assert_true(_check_held("the wake's frame"))

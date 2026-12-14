## Creature behaviour story 102: `CreatureFrame`, the order of the creatures' parts of a frame:
## in `w2_creatures` the activity step first, then the path queue's serve, then the time of every
## Active creature, then the thinks from the ring; in `w4_bodies` the Active creatures' moves, then
## the piece index (ADR-0010 Decision 13 and its sixth amendment; ADR-0020 Decision 6; GDD rule 3).
## A Still or Dormant creature never counts time, thinks, moves, probes or asks for a path.
extends "res://tests/support/test_case.gd"

## `activity_settle_max` (story 107) at `place_pieces_max`: more pieces than any fixture here
## reaches, so a recompute job settles whole and cuts in the frame it starts.
const SETTLE_WHOLE: int = CreaturesSchema.PLACE_PIECES_MAX
## ADR-0013's caps, shrunk to one each so three creatures make one of every tier.
const ACTIVE_MAX: int = 1
const STILL_MAX: int = 1
const STEP: float = 1.0 / 60.0
const INTERVAL_FRAMES: int = 15
const LONG_RUN: int = 600
## GDD rule 3's `think_interval`.
const THINK_INTERVAL: float = 0.2
const KIND_CLASS: int = 0
const REACH: float = 20.0
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
const STAIR: float = 40.0
const UPPER: int = 0
const LOWER: int = 1
const PARTY_FEET: Vector3 = Vector3(0.0, 10.0, 0.0)

var _clocks: ClockView
var _writer: ClockWriter
var _log: Array[String] = []
var _place: FakeActivityPlace
var _paths: RecordingActivityPaths
var _work: RecordingCreatureWork
var _activity: CreatureActivity
var _frame: CreatureFrame
var _ids: Array[BearerId] = []


func before_each() -> void:
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_place = FakeActivityPlace.new(2)
	_place.add_box(UPPER, AABB(Vector3(-5.0, 9.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	_place.add_box(LOWER, AABB(Vector3(-5.0, -1.0, -5.0), Vector3(10.0, 4.0, 10.0)))
	_place.join(KIND_CLASS, UPPER, LOWER, STAIR)
	_place.log = _log
	_place.logging = true
	var creatures: FakeActivityCreatures = FakeActivityCreatures.new()
	_paths = RecordingActivityPaths.new(_log)
	_work = RecordingCreatureWork.new(_log, _paths)
	var party: FixedPartyBodyView = FixedPartyBodyView.new()
	party.feet_value = PARTY_FEET
	var knobs: ActivityKnobs = ActivityKnobs.from_row({
		"activity_interval": 0.25, "activity_margin": 8.0, "route_reach_max": 150.0,
		"demote_delay": 2.0, "floor_gap": 2.5, "activity_settle_max": SETTLE_WHOLE,
	})
	_activity = CreatureActivity.new(knobs, ACTIVE_MAX, STILL_MAX, _place, party, creatures,
			_paths, MoverRegistry.new(_clocks, 4.0))
	_frame = CreatureFrame.new(_activity, _paths, _work, THINK_INTERVAL)
	for number: int in 3:
		var id: BearerId = BearerId.for_creature(number + 1)
		creatures.put(id, Vector3(float(number) * 2.0, 0.0, 0.0))
		_activity.add_creature(id, number + 1, KIND_CLASS, REACH, RADIUS, HEIGHT)
		_ids.append(id)


func _frames(count: int) -> void:
	for index: int in count:
		_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		_frame.step_w2(_clocks)
		_frame.step_w4(_clocks)


func test_the_activity_step_runs_before_serve_and_every_think() -> void:
	_frames(1)
	var first: Array[String] = _log.duplicate()
	_log.clear()
	_frames(INTERVAL_FRAMES)
	var later: Array[String] = _log.duplicate()

	assert_eq(first[0], "row", "frame 1: the activity step's recompute first")
	assert_eq(first[1], "serve", "then the path queue")
	assert_eq(first[2], "time 1", "then the Active creature's time")
	assert_eq(first.slice(3), ["move 1"] as Array[String], "no think due in frame 1; then its move")
	var row_at: int = later.find("row")
	var serve_after: int = later.find("serve", row_at)
	assert_true(row_at >= 0, "frame 16 recomputes")
	assert_eq(later[row_at - 1], "move 1", "the recompute opens its frame")
	assert_eq(serve_after, row_at + 1, "and the serve follows it")
	assert_eq(later.count("serve"), INTERVAL_FRAMES, "one serve a frame")
	assert_eq(later.count("think 1"), 1, "one think in frames 2 to 16 (due reaches 1 at frame 12)")


func test_still_and_dormant_creatures_count_no_time_think_move_or_path_over_600_frames() -> void:
	_frames(LONG_RUN)

	assert_eq([_activity.tier_of(_ids[0]), _activity.tier_of(_ids[1]), _activity.tier_of(_ids[2])],
			[ActivityRules.Tier.ACTIVE, ActivityRules.Tier.STILL, ActivityRules.Tier.DORMANT],
			"one of each tier")
	assert_eq(_work.times_of(_ids[0]), LONG_RUN, "the Active one counted every frame")
	assert_eq(_work.thinks_of(_ids[0]), roundi(LONG_RUN * STEP / THINK_INTERVAL), "50 thinks")
	assert_eq(_work.moves_of(_ids[0]), LONG_RUN, "and moved every frame")
	for still_or_dormant: BearerId in [_ids[1], _ids[2]]:
		var who: String = still_or_dormant.describe()
		assert_eq(_work.times_of(still_or_dormant), 0, "%s counts no time" % who)
		assert_eq(_work.thinks_of(still_or_dormant), 0, "%s does not think" % who)
		assert_eq(_work.moves_of(still_or_dormant), 0, "%s neither moves nor probes" % who)
		assert_eq(_paths.asks_of(still_or_dormant), 0, "%s asks for no path" % who)


func test_a_stopped_world_counts_no_time_and_thinks_nothing() -> void:
	_frames(1)
	_log.clear()

	for index: int in INTERVAL_FRAMES:
		_writer.write(0.0, 0.0, STEP, 0.0, ClockView.Level.STOPPED, false)
		_frame.step_w2(_clocks)
		_frame.step_w4(_clocks)

	assert_eq(_log.count("time 1") + _log.count("think 1") + _log.count("move 1"), 0,
			"nothing counts, thinks or moves")

## Hits story 032 (TR-hits-017): a poison tick due in frame F is applied before that frame's shots,
## and a landing is charged after every shot of F, all before Heroes and party's count at the end of
## F (GDD rule 27, the movement step; AC-54; ruling R40; ADR-0004 Decision 2: `w3_conditions`, then
## `w4_bodies`, `w4_shots`, `w4_landings`, then `f5_end_frame`).
##
## Conditions is not built: `StandInConditionTicks` gives Hits one direct strike per due tick as
## Conditions rule 12 says, from its `w3_conditions` step. Party movement and Heroes and party are
## not built either: `ScriptedPartyBody` announces the landing, and the end-of-frame count is a step
## this test adds to `f5_end_frame` of a real `FrameLoop`, recording how many harm calls were made by
## then. The shot is loosed by a stand-in creature in `w2_creatures`, as frame order allows.
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const WOLF: int = 1
## AC-54: the hero has 3 health; the tick is 2; the shot meets the party for 2.
const ALDITH_HEALTH: int = 3
const TICK: int = 2
const SHOT_HARM: int = 2
## AC-54: what the shot's hit lists as harm taken, after the tick.
const SHOT_TAKEN_AFTER_TICK: int = 1
## The party body's height, metres (Party movement's standing body).
const PARTY_HEIGHT: float = 1.8
## One world step, seconds (60 Hz).
const STEP: float = 1.0 / 60.0
## The shot's height above the ground, metres.
const SHOT_HEIGHT: float = 1.0
## Where the shot starts: 0.2 m short of the party body's padded side, so it meets the party in the
## frame's one step.
const SHOT_START_Z: float = -0.7
## The stand-in creature that looses the shot, metres ahead of the party.
const WOLF_Z: float = -3.0
## AC-53's landing height, metres: it costs every Standing hero something (formula 7).
const LANDING: float = 8.0
## Rule 14's draw that picks the first Standing hero, Aldith.
const PICK_FIRST: int = 0
## Enough health for the stand-in creature never to go down.
const WOLF_HEALTH: int = 100

var _rig: HitsRig
var _body: ScriptedPartyBody
var _ticks: StandInConditionTicks
var _loop: FrameLoop
var _wolf: BearerId
var _reports: Array[BlowAccount] = []
var _events: PackedStringArray = PackedStringArray()
## `harm_calls.size()` when the end-of-frame step ran; -1 until it runs.
var _calls_at_end: int = -1
var _shot_for_frame: Strike = null


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_rig.full_first_party()
	# No armour on anyone, so the shot's 2 is the shot's 2 (formula 5).
	for slot: int in BearerId.HERO_SLOTS:
		_rig.stats.set_stat(BearerId.hero(slot), Hits.STAT_ARMOUR, 0)
	_rig.receivers.set_health(BearerId.hero(ALDITH), ALDITH_HEALTH)
	_rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	_wolf = BearerId.for_creature(WOLF)
	_rig.receivers.set_health(_wolf, WOLF_HEALTH)
	_rig.receivers.set_side(_wolf, HitsStrikes.SIDE_HOSTILE)
	_rig.registry.set_body(_wolf, Vector3(0.0, 0.0, WOLF_Z), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	_body = ScriptedPartyBody.new()
	_body.wire(_rig.hits)
	_ticks = StandInConditionTicks.new()
	_ticks.bind_strike_sink(_rig.hits)
	_rig.hits.strike_resolved.connect(_on_resolved)
	_reports.clear()
	_events.clear()
	_calls_at_end = -1
	_shot_for_frame = null


func after_each() -> void:
	_rig.release()
	_rig = null
	_body = null
	_ticks = null
	if _loop != null:
		_loop.free()
		_loop = null
	super()


func _on_resolved(account: BlowAccount) -> void:
	_reports.append(account)
	_events.append("strike_resolved %s" % account.reason)


func _loose_shot(_clocks: ClockView) -> void:
	if _shot_for_frame != null:
		_rig.hits.strike(_shot_for_frame)
		_shot_for_frame = null


func _body_lands(_clocks: ClockView) -> void:
	_body.land(LANDING)


func _end_of_frame(_clocks: ClockView) -> void:
	_calls_at_end = _rig.receivers.harm_calls.size()
	_events.append("end_frame")


# The wolf's shot at the party, solid, for `SHOT_HARM`; it meets the party in the frame's one step.
func _shot_at_party() -> Strike:
	var blow: Strike = HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, SHOT_START_Z), Vector3.BACK, null, _wolf)
	blow.rolls_quality = false
	blow.harm_low = SHOT_HARM
	blow.harm_high = SHOT_HARM
	return blow


# Frame F on a real FrameLoop: the shot in W2, Conditions' step in W3, the landing heard in
# `w4_bodies`, the shots' step, the landings' step, then the count.
func _run_frame_f(with_landing: bool) -> void:
	var source: ManualClockSource = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	source.set_next(STEP, STEP)
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, source, _rig.clocks, Log.new(_rig.log_sink), false)
	_loop.add_step(&"w2_creatures", _loose_shot)
	_loop.add_step(&"w3_conditions", _ticks.step_conditions)
	if with_landing:
		_loop.add_step(&"w4_bodies", _body_lands)
	_loop.add_step(&"w4_shots", _rig.hits.step_shots)
	_loop.add_step(&"w4_landings", _rig.hits.charge_landings)
	_loop.add_step(&"f5_end_frame", _end_of_frame)
	_loop.run_frames(1, STEP)


# The rolls Hits draws in F, in order: the tick's harm (low and high both `TICK`), rule 14's pick of
# Aldith for the shot, the shot's harm.
func _supply_rolls() -> void:
	_rig.chance.ints.assign([TICK, PICK_FIRST, SHOT_HARM])


func _shot_report() -> BlowAccount:
	for report: BlowAccount in _reports:
		if report.reason == &"shot":
			return report
	return null


# ---- Control: the same shot with no tick due ----

func test_control_with_no_tick_the_shot_takes_its_whole_2() -> void:
	_rig.chance.ints.assign([PICK_FIRST, SHOT_HARM])
	_shot_for_frame = _shot_at_party()
	_run_frame_f(false)
	var report: BlowAccount = _shot_report()
	if assert_not_null(report, "the shot resolved in F"):
		if assert_eq(report.hits.size(), 1, "one hit"):
			assert_true(report.hits[0].receiver.equals(BearerId.hero(ALDITH)), "on Aldith")
			assert_eq(report.hits[0].harm_taken, SHOT_HARM, "she takes the whole 2")


# ---- AC-54 (rule 27, ruling R40) ----

func test_ac54_the_tick_is_applied_before_the_shot_and_the_shot_lists_harm_taken_1() -> void:
	_supply_rolls()
	_ticks.due(BearerId.hero(ALDITH), TICK)
	_shot_for_frame = _shot_at_party()
	_run_frame_f(false)
	assert_eq(_events, PackedStringArray(["strike_resolved %s" % StandInConditionTicks.TICK_REASON,
			"strike_resolved shot", "end_frame"]), "the tick resolves, then the shot, then the count")
	var calls: Array[Array] = _rig.receivers.harm_calls
	if assert_eq(calls.size(), 2, "the tick's harm and the shot's"):
		assert_eq(calls[0][2], StandInConditionTicks.TICK_REASON, "the tick's harm is first")
		assert_eq(calls[0][1], TICK, "for 2")
		assert_eq(calls[1][2], &"shot", "then the shot's")
	var report: BlowAccount = _shot_report()
	if assert_not_null(report, "the shot resolved in F"):
		if assert_eq(report.hits.size(), 1, "one hit"):
			assert_true(report.hits[0].receiver.equals(BearerId.hero(ALDITH)), "on Aldith")
			assert_eq(report.hits[0].harm_worked, SHOT_HARM, "the shot worked out 2")
			assert_eq(report.hits[0].harm_taken, SHOT_TAKEN_AFTER_TICK, "and lists harm taken 1")
			assert_true(report.hits[0].went_down, "she goes Down to the shot")


func test_ac54_a_landing_in_f_is_charged_after_every_shot_and_before_the_count() -> void:
	_supply_rolls()
	_ticks.due(BearerId.hero(ALDITH), TICK)
	_shot_for_frame = _shot_at_party()
	_run_frame_f(true)
	assert_eq(_events, PackedStringArray(["strike_resolved %s" % StandInConditionTicks.TICK_REASON,
			"strike_resolved shot", "strike_resolved fall", "end_frame"]),
			"the tick, the shot, the landing, then the count")
	var calls: Array[Array] = _rig.receivers.harm_calls
	# Aldith is Down to the shot, so the landing charges the other three (rule 23).
	if assert_eq(calls.size(), 5, "the tick, the shot and three heroes' landing"):
		assert_eq(calls[1][2], &"shot", "the shot's harm before any landing harm")
		for at: int in range(2, calls.size()):
			assert_eq(calls[at][2], &"fall", "then the landing's, reason fall")
			assert_false((calls[at][0] as BearerId).equals(BearerId.hero(ALDITH)), "never on Down Aldith")
	assert_eq(_calls_at_end, calls.size(), "every charge is made before the count at the end of F")

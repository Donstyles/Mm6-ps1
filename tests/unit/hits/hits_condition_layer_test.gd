## Hits story 032, Hits' side of the no-loop test (architecture section 3.3; ADR-0018 Decision 8;
## ADR-0005's `bind_*` pairs): Hits and Conditions call each other, and at run time the calls cannot
## loop. Conditions gives Hits one direct strike per tick (Conditions rule 12); while Hits is working
## out a strike, a step of shots or a step of landings (`_striking`), a tick handed back from any
## call Hits makes out (the receiver router's "take harm", the issuer's answer, a `strike_resolved`
## listener) is refused with `strike_in_progress` (ADR-0006 Decision 6), touches nothing, and the
## chain stops there.
##
## Conditions is not built, so `ConditionLayer` does not exist: `StandInConditionTicks` holds Hits
## as a `StrikeSink`, as `Conditions.bind_strike_sink` will, and records every tick it tries and how
## deep the calls went. The test makes it misbehave on purpose.
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const WOLF: int = 1
## Health enough that no tick here puts anyone down.
const HEALTH: int = 100
## A tick's harm (low and high both).
const TICK: int = 2
## The party body's height, metres.
const PARTY_HEIGHT: float = 1.8
## One world step, seconds (60 Hz).
const STEP: float = 1.0 / 60.0
## Where a shot starts so it meets the party in one step, metres (see the frame-order suite).
const SHOT_START_Z: float = -0.7
const SHOT_HEIGHT: float = 1.0
## A landing that costs every Standing hero something, metres (formula 7).
const LANDING: float = 8.0

var _rig: HitsRig
var _ticks: StandInConditionTicks
var _aldith: BearerId


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_rig.full_first_party()
	_aldith = BearerId.hero(ALDITH)
	_rig.receivers.set_health(_aldith, HEALTH)
	_ticks = StandInConditionTicks.new()
	_ticks.bind_strike_sink(_rig.hits)


func after_each() -> void:
	_rig.receivers.on_take_harm = Callable()
	_rig.release()
	_rig = null
	_ticks = null
	super()


# Makes every "take harm" Hits asks for hand Conditions a tick on Aldith at once, as a Conditions
# that strikes back from inside a strike would.
func _tick_back_on_harm() -> void:
	_rig.receivers.on_take_harm = func(_bearer: BearerId, _amount: int, _reason: StringName) -> void:
		_ticks.tick_now(_aldith, TICK)


func _assert_one_refusal(what: String) -> void:
	var faults: PackedStringArray = _rig.faults()
	if assert_eq(faults.size(), 1, "%s: one fault" % what):
		assert_true(faults[0].contains(String(Hits.FAULT_STRIKE_IN_PROGRESS)), faults[0])


func _tick_harm_calls() -> int:
	var count: int = 0
	for call: Array in _rig.receivers.harm_calls:
		if call[2] == StandInConditionTicks.TICK_REASON:
			count += 1
	return count


# ---- Control: a tick from Conditions' own step is taken ----

func test_control_a_tick_from_conditions_step_is_taken_once() -> void:
	_ticks.due(_aldith, TICK)
	_ticks.step_conditions(_rig.clocks)
	assert_eq(_rig.receivers.harm_calls.size(), 1, "one take harm")
	assert_eq(_rig.receivers.health_of(_aldith), HEALTH - TICK, "for the tick's 2")
	assert_eq(_rig.faults().size(), 0, "no fault")
	assert_eq(_ticks.tried, 1, "one tick tried")
	assert_eq(_ticks.deepest, 1, "no call went deeper")


# ---- No loop: a tick handed back while Hits is striking is refused ----

func test_a_tick_handed_back_from_take_harm_inside_a_tick_is_refused() -> void:
	_tick_back_on_harm()
	_ticks.tick_now(_aldith, TICK)
	_assert_one_refusal("the tick inside the tick")
	assert_eq(_tick_harm_calls(), 1, "only the first tick harmed")
	assert_eq(_ticks.tried, 2, "the chain stopped after one try back")
	assert_eq(_ticks.deepest, 2, "and went one call deep, no further")


func test_a_tick_handed_back_from_a_strike_resolved_listener_is_refused() -> void:
	_rig.hits.strike_resolved.connect(func(_report: BlowAccount) -> void:
		_ticks.tick_now(_aldith, TICK))
	_ticks.tick_now(_aldith, TICK)
	_assert_one_refusal("the tick from the listener")
	assert_eq(_tick_harm_calls(), 1, "only the first tick harmed")
	assert_eq(_ticks.tried, 2, "the chain stopped after one try back")


func test_a_tick_handed_back_from_the_answer_is_refused() -> void:
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	issuer.on_answered = func(_answer: StrikeAnswer) -> void:
		_ticks.tick_now(_aldith, TICK)
	var named: Array[BearerId] = [_aldith]
	var wolf: BearerId = BearerId.for_creature(WOLF)
	_rig.hits.strike(_rig.stand_striker(HitsStrikes.direct(named, issuer, wolf)))
	assert_eq(issuer.answers.size(), 1, "the blow is answered")
	_assert_one_refusal("the tick from the answer")
	assert_eq(_tick_harm_calls(), 0, "the tick harmed nobody")


func test_a_tick_handed_back_while_a_shot_resolves_is_refused() -> void:
	_rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	var wolf: BearerId = BearerId.for_creature(WOLF)
	var blow: Strike = HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, SHOT_START_Z), Vector3.BACK, null, wolf)
	blow.rolls_quality = false
	_rig.hits.strike(_rig.stand_striker(blow))
	_tick_back_on_harm()
	_rig.next_frame_after(STEP)
	_rig.hits.step_shots(_rig.clocks)
	assert_eq(_rig.receivers.harm_calls.size(), 1, "the shot harmed once")
	_assert_one_refusal("the tick inside the shots' step")
	assert_eq(_tick_harm_calls(), 0, "the tick harmed nobody")


func test_a_tick_handed_back_while_landings_are_charged_is_refused() -> void:
	var body: ScriptedPartyBody = ScriptedPartyBody.new()
	body.wire(_rig.hits)
	body.land(LANDING)
	_tick_back_on_harm()
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_tick_harm_calls(), 0, "no tick harmed anyone")
	assert_eq(_rig.faults().size(), _ticks.tried, "every tick tried inside the step is refused")
	for fault: String in _rig.faults():
		assert_true(fault.contains(String(Hits.FAULT_STRIKE_IN_PROGRESS)), fault)


func test_after_a_refused_tick_the_next_tick_is_taken() -> void:
	_tick_back_on_harm()
	_ticks.tick_now(_aldith, TICK)
	_rig.receivers.on_take_harm = Callable()
	_rig.next_frame()
	_ticks.tick_now(_aldith, TICK)
	assert_eq(_tick_harm_calls(), 2, "the second tick, from outside, is taken")
	assert_eq(_rig.receivers.health_of(_aldith), HEALTH - 2 * TICK, "both ticks' harm")


# ---- A tick's strike is Conditions rule 12's direct strike ----

func test_a_tick_is_a_direct_strike_from_the_world_that_rolls_nothing_and_never_staggers() -> void:
	var staggers: Array[BearerId] = []
	_rig.hits.staggered.connect(func(receiver: BearerId) -> void: staggers.append(receiver))
	var reports: Array[BlowAccount] = []
	_rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void: reports.append(report))
	_rig.stats.set_stat(_aldith, Hits.STAT_ARMOUR, HEALTH)
	_ticks.tick_now(_aldith, TICK)
	if assert_eq(reports.size(), 1, "one strike resolved"):
		assert_eq(reports[0].shape, Strike.Shape.DIRECT, "direct")
		assert_null(reports[0].striker, "struck by the world")
		assert_eq(reports[0].reason, StandInConditionTicks.TICK_REASON, "the kind's reason word")
	assert_eq(_rig.receivers.health_of(_aldith), HEALTH - TICK, "armour does not meet it")
	assert_eq(staggers.size(), 0, "a tick never staggers")
	assert_eq(_rig.chance.ints_drawn, 1, "one draw, the harm roll; no quality roll")
	assert_eq(_rig.chance.floats_drawn, 0, "no quality roll")

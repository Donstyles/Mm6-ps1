## Hits story 029 (TR-hits-017): a frame's strikes resolve in issue order against that frame's
## bodies; a striker killed earlier in the frame still strikes, one that went down in an earlier
## frame is refused; a receiver killed earlier in the frame is touched for 0, and from the next frame
## it is not touched (GDD rules 2 and 27, Edge Cases; AC-42, AC-56; rulings R26 and R72; ADR-0018
## Decision 4: the went-down list holds every bearer Hits saw go down this frame, and Decision 5:
## `strike_fault` refuses a striker down since an earlier frame; ADR-0004 Decision 2: `w1_heroes`
## before `w2_creatures` before `w4_shots`).
##
## Hero actions, Creature behaviour and the roster are not built: a real `FrameLoop` runs the steps,
## a hero's release is a strike from `w1_heroes`, a stand-in creature's is a strike from
## `w2_creatures`, and the receivers are the rig's `RecordingReceivers` (a creature dies at health 0,
## as the roster's receiver answers `can_be_harmed` false once it is dead).
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const WOLF: int = 1
const BEAR: int = 2
## One world step, seconds (60 Hz).
const STEP: float = 1.0 / 60.0
## AC-42: a health each side's blow puts down. Aldith's starting armour (4) leaves 6 of the default
## harm (`HitsStrikes.HARM`, 10), more than this.
const ALDITH_LOW_HEALTH: int = 5
## AC-42 and AC-56: the stand-in's health.
const WOLF_HEALTH: int = 10
## A health no strike here can take.
const HIGH_HEALTH: int = 100
## AC-56: each reach's harm, low and high.
const HARM_AC56: int = 20
## AC-56's reaches carry the most jolt and a push, so "neither staggered nor pushed" means
## something; the stand-in's footing is 0.
const JOLT_ALL: int = Strike.JOLT_MAX
const PUSH: float = 4.0
## The stand-in's feet, 1 m in front of the striker facing north (-z).
const WOLF_FEET: Vector3 = Vector3(0.0, 0.0, -1.0)
## A second stand-in 1 m further on, which a shot reaching past the wolf would meet.
const BEAR_FEET: Vector3 = Vector3(0.0, 0.0, -2.0)
## The shot's start: 0.15 m short of the wolf's body padded by the shot's radius, so it meets the
## wolf in the frame's one step.
const SHOT_START: Vector3 = Vector3(0.0, 1.0, -0.4)
## A creature facing south (+z), toward the party at the origin.
const FACING_SOUTH: float = PI

var _rig: HitsRig
var _loop: FrameLoop
var _wolf: BearerId
var _bear: BearerId
var _aldith: BearerId
## The strikes each step issues in its next run, in order; emptied when issued.
var _hero_blows: Array[Strike] = []
var _creature_blows: Array[Strike] = []
var _hero_issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
var _creature_issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
var _resolved: Array[BlowAccount] = []
var _whiffs: int = 0
var _staggers: int = 0


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_rig.full_first_party()
	_wolf = BearerId.for_creature(WOLF)
	_bear = BearerId.for_creature(BEAR)
	_aldith = BearerId.hero(ALDITH)
	_rig.receivers.set_health(_wolf, WOLF_HEALTH)
	_rig.receivers.set_side(_wolf, HitsStrikes.SIDE_HOSTILE)
	_rig.registry.set_body(_wolf, WOLF_FEET, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.hits.strike_resolved.connect(_on_resolved)
	_rig.hits.whiffed.connect(_on_whiffed)
	_rig.hits.staggered.connect(_on_staggered)
	var source: ManualClockSource = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	source.set_next(STEP, STEP)
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, source, _rig.clocks, Log.new(_rig.log_sink), false)
	_loop.add_step(&"w1_heroes", _heroes_release)
	_loop.add_step(&"w2_creatures", _creatures_strike)
	_loop.add_step(&"w4_shots", _rig.hits.step_shots)


func after_each() -> void:
	_rig.release()
	_rig = null
	if _loop != null:
		_loop.free()
		_loop = null
	super()


func _heroes_release(_clocks: ClockView) -> void:
	for blow: Strike in _hero_blows:
		_rig.hits.strike(blow)
	_hero_blows.clear()


func _creatures_strike(_clocks: ClockView) -> void:
	for blow: Strike in _creature_blows:
		_rig.hits.strike(blow)
	_creature_blows.clear()


func _on_resolved(account: BlowAccount) -> void:
	_resolved.append(account)


func _on_whiffed(_blow: Strike) -> void:
	_whiffs += 1


func _on_staggered(_receiver: BearerId) -> void:
	_staggers += 1


# A hero's release: a direct strike by Aldith naming `named`, rolling no quality.
func _hero_direct(named: BearerId) -> Strike:
	var blow: Strike = HitsStrikes.direct([named], _hero_issuer, _aldith)
	blow.rolls_quality = false
	return blow


# The stand-in wolf's strike: a direct strike naming `named`, rolling no quality.
func _wolf_direct(named: BearerId) -> Strike:
	var blow: Strike = HitsStrikes.direct([named], _creature_issuer, _wolf)
	blow.rolls_quality = false
	return blow


# AC-56's reach: Aldith at the origin facing north, harm 20 to 20, no quality, the most jolt, a push.
func _reach_ac56() -> Strike:
	var blow: Strike = HitsStrikes.reach(_hero_issuer)
	blow.striker = _aldith
	HitsStrikes.sides_for(blow)
	blow.rolls_quality = false
	blow.harm_low = HARM_AC56
	blow.harm_high = HARM_AC56
	blow.jolt = JOLT_ALL
	blow.push = PUSH
	return blow


func _harm_calls_on(bearer: BearerId) -> int:
	var count: int = 0
	for call: Array in _rig.receivers.harm_calls:
		if (call[0] as BearerId).equals(bearer):
			count += 1
	return count


# ---- AC-42 (rule 27; ruling R26) ----

func test_ac42_a_hero_and_a_creature_that_put_each_other_down_in_one_frame_both_go_down() -> void:
	_rig.receivers.set_health(_aldith, ALDITH_LOW_HEALTH)
	_hero_blows.append(_hero_direct(_wolf))
	_creature_blows.append(_wolf_direct(_aldith))

	_loop.run_frames(1, STEP)

	assert_eq(_rig.receivers.health_of(_wolf), 0, "the creature went down")
	assert_eq(_rig.receivers.health_of(_aldith), 0, "the hero went down")
	if assert_eq(_hero_issuer.answers.size(), 1, "the hero's strike is answered"):
		assert_true(_hero_issuer.answers[0].hits[0].went_down, "the hero's hit put the creature down")
	if assert_eq(_creature_issuer.answers.size(), 1, "the creature's strike, issued after it died, is answered"):
		assert_true(_creature_issuer.answers[0].touched, "the creature's strike touched")
		assert_true(_creature_issuer.answers[0].hits[0].went_down, "the creature's hit put the hero down")
	assert_eq(_rig.faults(), PackedStringArray(), "nothing refused")


func test_ac42_a_creature_killed_by_a_release_earlier_in_the_frame_still_lands_its_reach() -> void:
	_rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	_hero_blows.append(_hero_direct(_wolf))
	var reach: Strike = HitsStrikes.reach(_creature_issuer)
	reach.striker = _wolf
	HitsStrikes.sides_for(reach)
	reach.rolls_quality = false
	reach.feet = WOLF_FEET
	reach.facing = FACING_SOUTH
	reach.striker_radius = HitsStrikes.STAND_IN_RADIUS
	_creature_blows.append(reach)

	_loop.run_frames(1, STEP)

	assert_eq(_rig.receivers.health_of(_wolf), 0, "the release killed the creature in W1")
	if assert_eq(_creature_issuer.answers.size(), 1, "its strike in W2 is accepted and answered"):
		var answer: StrikeAnswer = _creature_issuer.answers[0]
		assert_true(answer.touched, "it resolves on the party")
		if assert_eq(answer.hits.size(), 1, "one hero takes the blow"):
			assert_gt_zero(answer.hits[0].harm_taken, "the hero takes harm")
	assert_eq(_rig.faults(), PackedStringArray(), "nothing refused")


func test_ac42_a_creature_that_died_in_the_frame_before_is_refused() -> void:
	_hero_blows.append(_hero_direct(_wolf))
	_loop.run_frames(1, STEP)
	assert_eq(_rig.receivers.health_of(_wolf), 0, "the creature died in frame F")
	var harm_before: int = _rig.receivers.harm_calls.size()
	_creature_blows.append(_wolf_direct(_aldith))

	_loop.run_frames(1, STEP)

	assert_eq(_creature_issuer.answers.size(), 0, "a refused strike is not answered")
	assert_eq(_rig.receivers.harm_calls.size(), harm_before, "nobody is harmed")
	var faults: PackedStringArray = _rig.faults()
	if assert_eq(faults.size(), 1, "one fault"):
		assert_true(faults[0].begins_with("strike refused (%s)" % HitsRules.FAULT_STRIKER_DOWN),
				"refused as a striker down since an earlier frame: %s" % faults[0])


func test_ac42_a_hero_down_since_the_frame_before_is_refused_too() -> void:
	_rig.receivers.set_health(_aldith, ALDITH_LOW_HEALTH)
	_creature_blows.append(_wolf_direct(_aldith))
	_loop.run_frames(1, STEP)
	assert_eq(_rig.receivers.health_of(_aldith), 0, "the hero went Down in frame F")
	_hero_blows.append(_hero_direct(_wolf))

	_loop.run_frames(1, STEP)

	assert_eq(_hero_issuer.answers.size(), 0, "a refused strike is not answered")
	assert_eq(_rig.receivers.health_of(_wolf), WOLF_HEALTH, "the creature is not harmed")
	var faults: PackedStringArray = _rig.faults()
	if assert_eq(faults.size(), 1, "one fault"):
		assert_true(faults[0].begins_with("strike refused (%s)" % HitsRules.FAULT_STRIKER_DOWN),
				"refused as a striker down since an earlier frame: %s" % faults[0])


# ---- AC-56 (rules 2 and 27; ruling R72) ----

func test_ac56_a_creature_killed_earlier_in_the_frame_is_touched_for_0_by_the_next_reach() -> void:
	_hero_blows.append(_reach_ac56())
	_hero_blows.append(_reach_ac56())

	_loop.run_frames(1, STEP)

	assert_eq(_rig.receivers.health_of(_wolf), 0, "the first reach killed it")
	assert_eq(_harm_calls_on(_wolf), 1, "\"take harm\" is called once, for the first reach only")
	if assert_eq(_hero_issuer.answers.size(), 2, "both reaches answered"):
		var first: StrikeAnswer = _hero_issuer.answers[0]
		var second: StrikeAnswer = _hero_issuer.answers[1]
		assert_true(first.hits[0].went_down, "the first hit killed it")
		assert_true(second.touched, "the second is not \"touched nothing\"")
		if assert_eq(second.hits.size(), 1, "the second lists the creature as a hit"):
			var hit: HitResult = second.hits[0]
			assert_true(hit.receiver.equals(_wolf), "the hit is on the creature")
			assert_eq(hit.harm_taken, 0, "harm taken 0")
			assert_eq(hit.harm_worked, 0, "no harm worked out")
			assert_eq(hit.quality, HitResult.Quality.NONE, "no quality rolled")
			assert_false(hit.staggered, "not staggered")
			assert_false(hit.pushed, "not pushed")
			assert_false(hit.went_down, "it did not go down again")
	assert_eq(_whiffs, 0, "no whiff is announced")
	assert_eq(_staggers, 0, "no stagger is announced (the first hit put it down)")
	assert_eq(_rig.creature_push.pushes.size(), 1, "only the killing hit pushes")
	assert_eq(_resolved.size(), 2, "both strikes resolved")


func test_ac56_from_the_next_frame_the_dead_creature_is_not_touched_and_the_reach_whiffs() -> void:
	_hero_blows.append(_reach_ac56())
	_loop.run_frames(1, STEP)
	assert_eq(_rig.receivers.health_of(_wolf), 0, "killed in frame F")
	_hero_blows.append(_reach_ac56())

	_loop.run_frames(1, STEP)

	if assert_eq(_hero_issuer.answers.size(), 2, "both reaches answered"):
		assert_false(_hero_issuer.answers[1].touched, "in F + 1 it touches nothing")
		assert_eq(_hero_issuer.answers[1].hits.size(), 0, "no hit")
	assert_eq(_whiffs, 1, "a whiff is announced")
	assert_eq(_harm_calls_on(_wolf), 1, "no second \"take harm\"")


func test_ac56_a_shot_meeting_a_creature_killed_earlier_in_the_frame_stops_there_for_0() -> void:
	_rig.receivers.set_health(_bear, HIGH_HEALTH)
	_rig.registry.set_body(_bear, BEAR_FEET, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	var shot_issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var killing: Strike = _hero_direct(_wolf)
	killing.harm_low = HARM_AC56
	killing.harm_high = HARM_AC56
	_hero_blows.append(killing)
	var shot: Strike = HitsStrikes.shot(SHOT_START, Vector3(0.0, 0.0, -1.0), shot_issuer, _aldith)
	shot.rolls_quality = false
	_hero_blows.append(shot)

	_loop.run_frames(1, STEP)

	assert_eq(_rig.receivers.health_of(_wolf), 0, "the release killed the wolf in W1")
	if assert_eq(shot_issuer.answers.size(), 1, "the shot met something in this frame's W4"):
		var answer: StrikeAnswer = shot_issuer.answers[0]
		assert_true(answer.touched, "it touched")
		if assert_eq(answer.hits.size(), 1, "one hit"):
			assert_true(answer.hits[0].receiver.equals(_wolf), "on the dead wolf")
			assert_eq(answer.hits[0].harm_taken, 0, "for 0")
	assert_eq(_harm_calls_on(_wolf), 1, "no second \"take harm\" on the wolf")
	assert_eq(_rig.receivers.health_of(_bear), HIGH_HEALTH, "it stopped at the wolf, short of the bear")


func assert_gt_zero(value: int, message: String) -> bool:
	return assert_true(value > 0, "%s: expected above 0, got %d" % [message, value])

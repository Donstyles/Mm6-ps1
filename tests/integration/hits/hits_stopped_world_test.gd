## Hits story 017 (TR-hits-017, TR-hits-012): while the world is Stopped a shot in flight does not
## move and flies on afterwards, a strike issued is refused and reported, and the Stopped time does
## not count toward `stagger_rest` (GDD rules 8, 21, 27; AC-14, AC-32; ADR-0004 Decisions 2 and 10;
## ADR-0018 Decision 5).
##
## The frame is a real `FrameLoop` driven by `run_frames` over a `ManualClockSource` (ADR-0004
## D10), which writes what Game flow writes for a level in force: Running is a world step of the
## frame's time and `world_running` true; Stopped is a world step of 0, level STOPPED and
## `world_running` false. Strikes are handed in `w1_heroes`, shots step in `w4_shots`. Hits runs
## over a real `PhysicsWorldQuery` and `MoverRegistry` in `HitsTestPlace`.
extends "res://tests/support/test_case.gd"

const CORM: int = HitsRig.CORM
## Stand-ins' numbers.
const WOLF: int = 1
const PUP: int = 2
const STAND_IN_HEALTH: int = 100
const HERO_HEALTH: int = 30
## The party's body height (Party movement and camera, rule 1).
const PARTY_HEIGHT: float = 1.8
## AC-11's shot: it leaves 0.9 m above the party's feet at a stand-in 10 m ahead and touches it
## 0.4775 s after it left (hits_shots_in_place_test.gd works the figure out).
const SHOT_HEIGHT: float = 0.9
const AHEAD: float = 10.0
const AC11_CONTACT_TIME: float = 0.4775
## AC-14: the shot flies this long before the world is Stopped, short of its contact time.
const FLOWN_BEFORE_STOP: float = 0.2
## AC-14: how long the level in force is Stopped.
const STOPPED_SHOT: float = 2.0
## AC-32: how long the world is Stopped between the two blows.
const STOPPED_REST: float = 5.0
## AC-32: the second blow lands this far before and after `stagger_rest` ends (1.4 s and 1.6 s
## at the GDD's 1.5 s).
const REST_MARGIN: float = 0.1
## AC-31's club: a jolt that a stand-in's footing of 0 meets at any quality but glancing.
const CLUB_JOLT: int = 50
## The step of a 60 Hz frame.
const FRAME_60: float = 1.0 / 60.0
## Times: a float guard, not a design value.
const EPS: float = 0.001
## Supplied rolls for a direct blow on a creature: a solid quality roll, then harm.
const QUALITY_SOLID: int = 50
## A frame cap no shot here reaches.
const FRAMES_MAX: int = 600

var _place: HitsTestPlace
var _rig: HitsRig
var _loop: FrameLoop
var _source: ManualClockSource
var _issuer: RecordingStrikeIssuer
var _to_hand: Array[Strike] = []
var _resolved: Array[BlowAccount] = []
var _told_staggered: Array[BearerId] = []
var _rest: float


func before_each() -> void:
	_place = HitsTestPlace.new()
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, _place.query)
	_place.setup(_rig.registry, Log.new(_rig.log_sink))
	_rig.first_party(HERO_HEALTH)
	_source = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, _source, _rig.clocks, Log.new(_rig.log_sink), false)
	_loop.add_step(&"w1_heroes", _hand_strikes)
	_loop.add_step(&"w4_shots", _rig.hits.step_shots)
	_issuer = RecordingStrikeIssuer.new()
	_to_hand.clear()
	_resolved.clear()
	_told_staggered.clear()
	_rest = HitsStrikes.tuning().stagger_rest
	_rig.hits.strike_resolved.connect(_on_resolved)
	_rig.hits.staggered.connect(_on_staggered)


func after_each() -> void:
	_rig.release()
	_rig = null
	_loop.free()
	_loop = null
	_place.free_all()
	_place = null


func _hand_strikes(_clocks: ClockView) -> void:
	for blow: Strike in _to_hand:
		_rig.hits.strike(blow)
	_to_hand.clear()


func _on_resolved(account: BlowAccount) -> void:
	_resolved.append(account)


func _on_staggered(receiver: BearerId) -> void:
	_told_staggered.append(receiver)


## Runs `seconds` of Running frames at 60 Hz; `blow`, when given, is handed in the first.
func _run(seconds: float, blow: Strike = null) -> void:
	if blow != null:
		_to_hand.append(blow)
	_source.set_next(FRAME_60, FRAME_60)
	_loop.run_frames(_frames_in(seconds), FRAME_60)


## Runs `seconds` of Stopped frames at 60 Hz; `blow`, when given, is handed in the first.
func _stop(seconds: float, blow: Strike = null) -> void:
	if blow != null:
		_to_hand.append(blow)
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)
	_loop.run_frames(_frames_in(seconds), FRAME_60)


static func _frames_in(seconds: float) -> int:
	return roundi(seconds / FRAME_60)


func _stand_in(number: int, feet: Vector3) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_rig.registry.set_body(id, feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.receivers.set_health(id, STAND_IN_HEALTH)
	_rig.receivers.set_side(id, HitsStrikes.SIDE_HOSTILE)
	return id


## Corm's direct blow on `receiver` with AC-31's club jolt; its rolls are supplied first.
func _club(receiver: BearerId) -> Strike:
	_rig.chance.ints.append_array([QUALITY_SOLID, HitsStrikes.HARM])
	var named: Array[BearerId] = [receiver]
	var blow: Strike = HitsStrikes.direct(named, _issuer, BearerId.hero(CORM))
	blow.jolt = CLUB_JOLT
	return blow


func _staggered_count(receiver: BearerId) -> int:
	var count: int = 0
	for told: BearerId in _told_staggered:
		if told.equals(receiver):
			count += 1
	return count


func _has_fault(fault: StringName) -> bool:
	for text: String in _rig.faults():
		if text.contains(String(fault)):
			return true
	return false


# ---- AC-14 (rules 8 and 27): a Stopped world holds a shot and refuses a strike ----

func test_ac14_a_shot_does_not_move_while_stopped_and_flies_on_afterwards() -> void:
	_rig.registry.set_body(BearerId.party(), HitsTestPlace.OPEN, HitsStrikes.PARTY_BODY_RADIUS,
			PARTY_HEIGHT)
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	var start: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, 0.0, 0.0, SHOT_HEIGHT)
	var aim: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD) \
			+ Vector3.UP * HitsStrikes.STAND_IN_HEIGHT * 0.5
	var shot: Strike = HitsStrikes.shot(start, aim - start, _issuer, BearerId.hero(CORM))
	_rig.chance.ints.append_array([QUALITY_SOLID, HitsStrikes.HARM])
	var world_before: float = _rig.clocks.world_time()
	var interface_before: float = _rig.clocks.interface_time()

	_run(FLOWN_BEFORE_STOP, shot)
	assert_eq(_issuer.answers.size(), 0, "in flight when the world stops")
	var world_at_stop: float = _rig.clocks.world_time()
	_stop(STOPPED_SHOT)
	assert_eq(_issuer.answers.size(), 0, "a Stopped world: the shot has not arrived")
	assert_almost_eq(_rig.clocks.world_time(), world_at_stop, EPS, "no world time passed")
	assert_eq(_rig.receivers.health_of(wolf), STAND_IN_HEALTH, "the wolf is untouched while Stopped")

	var frames: int = 0
	while _issuer.answers.is_empty() and frames < FRAMES_MAX:
		_run(FRAME_60)
		frames += 1
	assert_eq(_issuer.answers.size(), 1, "it flies on afterwards and lands")
	if _issuer.answers.size() != 1:
		return
	assert_true(_issuer.answers[0].touched, "it touched the wolf")
	assert_eq(_issuer.answers[0].hits[0].receiver.describe(), wolf.describe())
	var flown: float = _rig.clocks.world_time() - world_before
	assert_true(flown - FRAME_60 < AC11_CONTACT_TIME + EPS and AC11_CONTACT_TIME <= flown + EPS,
			"landed on the world clock in the step holding %.4f s of flight, not earlier: flew %.4f s"
			% [AC11_CONTACT_TIME, flown])
	assert_almost_eq(_rig.clocks.interface_time() - interface_before, flown + STOPPED_SHOT, EPS,
			"the 2 s Stopped passed on the interface clock only")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac14_a_strike_issued_while_stopped_is_refused_and_reported() -> void:
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	_run(FRAME_60)

	_stop(STOPPED_SHOT, _club(wolf))

	assert_true(_has_fault(HitsRules.FAULT_WORLD_NOT_RUNNING), "reported: %s" % [_rig.faults()])
	assert_eq(_rig.log_sink.fault_count(), 1, "one fault")
	assert_eq(_rig.receivers.health_of(wolf), STAND_IN_HEALTH, "nothing touched")
	assert_eq(_issuer.answers.size(), 0, "a refused strike is not answered")
	assert_eq(_resolved.size(), 0, "nothing announced")
	assert_eq(_rig.chance.ints_drawn, 0, "nothing drawn")


func test_ac14_a_shot_loosed_while_stopped_is_refused_and_never_flies() -> void:
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	var start: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, 0.0, 0.0, SHOT_HEIGHT)
	var aim: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD) \
			+ Vector3.UP * HitsStrikes.STAND_IN_HEIGHT * 0.5

	_stop(FRAME_60, HitsStrikes.shot(start, aim - start, _issuer, BearerId.hero(CORM)))
	_run(1.0)

	assert_true(_has_fault(HitsRules.FAULT_WORLD_NOT_RUNNING), "reported: %s" % [_rig.faults()])
	assert_eq(_issuer.answers.size(), 0, "never taken into flight, never answered")
	assert_eq(_rig.receivers.health_of(wolf), STAND_IN_HEALTH)


func test_ac14_a_strike_after_the_world_runs_again_is_taken() -> void:
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	_stop(STOPPED_SHOT)

	_run(FRAME_60, _club(wolf))

	assert_eq(_rig.faults(), PackedStringArray())
	assert_eq(_issuer.answers.size(), 1, "answered")
	assert_eq(_rig.receivers.health_of(wolf), STAND_IN_HEALTH - HitsStrikes.HARM)


# ---- AC-32 (rule 21): stagger_rest on the world clock ----

func test_ac32_a_second_blow_before_stagger_rest_harms_and_does_not_stagger() -> void:
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	_run(FRAME_60, _club(wolf))
	assert_eq(_staggered_count(wolf), 1, "the first blow staggers at time 0")

	_run(_rest - REST_MARGIN - FRAME_60)
	_run(FRAME_60, _club(wolf))

	assert_eq(_rig.receivers.health_of(wolf), STAND_IN_HEALTH - 2 * HitsStrikes.HARM, "it does its harm")
	assert_eq(_staggered_count(wolf), 1, "1.4 s after: resting, not staggered")
	assert_eq(_issuer.answers.size(), 2)
	if _issuer.answers.size() == 2:
		assert_false(_issuer.answers[1].hits[0].staggered, "the hit says not staggered")


func test_ac32_a_second_blow_after_stagger_rest_staggers() -> void:
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	_run(FRAME_60, _club(wolf))

	_run(_rest + REST_MARGIN - FRAME_60)
	_run(FRAME_60, _club(wolf))

	assert_eq(_staggered_count(wolf), 2, "1.6 s after: staggered again")


func test_ac32_five_stopped_seconds_between_do_not_count() -> void:
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	_run(FRAME_60, _club(wolf))
	var half: float = (_rest - REST_MARGIN) * 0.5

	_run(half)
	_stop(STOPPED_REST)
	_run(half - FRAME_60)
	_run(FRAME_60, _club(wolf))
	assert_eq(_staggered_count(wolf), 1, "1.4 world seconds (6.4 on the interface clock): resting")

	_run(2.0 * REST_MARGIN - FRAME_60)
	_run(FRAME_60, _club(wolf))
	assert_eq(_staggered_count(wolf), 2, "1.6 world seconds after the first stagger: staggered")
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac32_the_rest_belongs_to_the_receiver_it_staggered() -> void:
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	var pup: BearerId = _stand_in(PUP, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD, 2.0))
	_run(FRAME_60, _club(wolf))

	_run(_rest - REST_MARGIN - FRAME_60)
	_run(FRAME_60, _club(pup))

	assert_eq(_staggered_count(pup), 1, "the wolf's rest does not hold the pup")

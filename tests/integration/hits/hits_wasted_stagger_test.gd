## Hits story 031 (TR-hits-012): a stagger that lands in the frame a creature's tell ends is still
## announced, and its `stagger_rest` still runs (GDD rule 21, AC-55; ruling R43: Hits decides and
## announces a stagger whatever the receiver was doing; what it costs is the receiver's owner's).
## ADR-0006: `staggered(receiver)` reaches Creature behaviour as a D handler, deferred to the one
## `Deferrer` and drained after the phase; ADR-0004 Decision 2: `w1_heroes` before `w2_creatures`.
##
## Creature behaviour is not built. `_StandInTell` below is this test's stand-in for it, not a
## class of any epic: its tell ends in a frame it is given and releases its strike in `w2_creatures`
## of that frame, and it hears `staggered` as a D handler. A stagger it hears in the frame its tell
## ends is wasted for it (the release still happens), which is the case AC-55 names.
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const WOLF: int = 1
## One world step, seconds (60 Hz).
const STEP: float = 1.0 / 60.0
## AC-55: the second blow comes this long after the first, world seconds.
const SECOND_BLOW_AFTER: float = 1.0
## The control blow comes this far past `stagger_rest`, world seconds.
const PAST_REST: float = 0.1
## The stand-in's footing; every blow here has jolt equal to it, so its jolt meets the footing.
const WOLF_FOOTING: int = 40
## A health no blow here can take.
const HIGH_HEALTH: int = 100


## The test's stand-in for Creature behaviour's tell and its `staggered` handler (ADR-0006: D).
class _StandInTell:
	extends RefCounted
	## The frame index the tell ends in; its strike is released in `w2_creatures` of that frame.
	var ends_in_frame: int = -1
	## The strike the tell releases.
	var blow: Strike
	## The frame index the release happened in; -1 before.
	var released_in_frame: int = -1
	## The frame indexes in which a drained `staggered` reached it, in order.
	var staggers_heard: Array[int] = []
	## How many staggers it heard in the frame its tell ended (wasted: the release still happened).
	var wasted: int = 0
	var _creature: BearerId
	var _hits: Hits
	var _clocks: ClockView
	var _deferrer: Deferrer

	func _init(creature: BearerId, hits: Hits, clocks: ClockView, deferrer: Deferrer) -> void:
		_creature = creature
		_hits = hits
		_clocks = clocks
		_deferrer = deferrer

	## `w2_creatures`: a tell that ends this frame releases, whatever staggered it earlier.
	func step(clocks: ClockView) -> void:
		if clocks.frame_index() == ends_in_frame and blow != null:
			released_in_frame = clocks.frame_index()
			_hits.strike(blow)
			blow = null

	## ADR-0006's `staggered` row, Creature behaviour D: defers to the drain.
	func on_staggered(receiver: BearerId) -> void:
		if receiver.equals(_creature):
			_deferrer.defer(_take_stagger)

	func _take_stagger() -> void:
		var frame: int = _clocks.frame_index()
		staggers_heard.append(frame)
		if frame == ends_in_frame:
			wasted += 1


var _rig: HitsRig
var _loop: FrameLoop
var _source: ManualClockSource
var _wolf: BearerId
var _aldith: BearerId
var _tell: _StandInTell
var _hero_blow: Strike = null
var _hero_issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
var _staggered_frames: Array[int] = []


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_rig.full_first_party()
	_wolf = BearerId.for_creature(WOLF)
	_aldith = BearerId.hero(ALDITH)
	_rig.receivers.set_health(_wolf, HIGH_HEALTH)
	_rig.receivers.set_side(_wolf, HitsStrikes.SIDE_HOSTILE)
	_rig.stats.set_stat(_wolf, Hits.STAT_FOOTING, WOLF_FOOTING)
	_tell = _StandInTell.new(_wolf, _rig.hits, _rig.clocks, _rig.deferrer)
	_rig.hits.staggered.connect(_tell.on_staggered)
	_rig.hits.staggered.connect(_on_staggered)
	_source = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	_source.set_next(STEP, STEP)
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, _source, _rig.clocks, Log.new(_rig.log_sink), false)
	_loop.add_step(&"w1_heroes", _hero_releases)
	_loop.add_step(&"w2_creatures", _tell.step)


func after_each() -> void:
	_rig.release()
	_rig = null
	_tell = null
	if _loop != null:
		_loop.free()
		_loop = null
	super()


func _hero_releases(_clocks: ClockView) -> void:
	if _hero_blow != null:
		_rig.hits.strike(_hero_blow)
		_hero_blow = null


func _on_staggered(_receiver: BearerId) -> void:
	_staggered_frames.append(_rig.clocks.frame_index())


# A hero's blow on the wolf whose jolt meets its footing, rolling no quality (solid, multiplier 1).
func _telling_jolt() -> Strike:
	var blow: Strike = HitsStrikes.direct([_wolf], _hero_issuer, _aldith)
	blow.rolls_quality = false
	blow.jolt = WOLF_FOOTING
	return blow


# Runs one frame whose world step is `seconds`.
func _run_frame_of(seconds: float) -> void:
	_source.set_next(seconds, seconds)
	_loop.run_frames(1, seconds)


func _last_hit_staggered() -> bool:
	var answers: Array[StrikeAnswer] = _hero_issuer.answers
	return not answers.is_empty() and answers[answers.size() - 1].hits[0].staggered


func test_ac55_a_stagger_in_the_frame_a_tell_ends_is_announced_and_the_tell_still_releases() -> void:
	var frame_f: int = _rig.clocks.frame_index() + 1
	_tell.ends_in_frame = frame_f
	_tell.blow = HitsStrikes.direct([_aldith], null, _wolf)
	_hero_blow = _telling_jolt()

	_run_frame_of(STEP)

	assert_eq(_rig.clocks.frame_index(), frame_f, "one frame ran: F")
	assert_eq(_staggered_frames, [frame_f] as Array[int], "\"staggered\" is announced once, in F")
	assert_true(_last_hit_staggered(), "the hit says staggered")
	assert_eq(_tell.staggers_heard, [frame_f] as Array[int], "Creature behaviour hears it at F's drain")
	assert_eq(_tell.wasted, 1, "for the creature it is wasted: its tell ends in F")
	assert_eq(_tell.released_in_frame, frame_f, "the tell still releases in F")
	assert_eq(_rig.receivers.harm_calls.size(), 2, "the hero's blow and the tell's strike both land")


func test_ac55_a_second_blow_1_s_after_a_wasted_stagger_does_not_stagger() -> void:
	assert_true(SECOND_BLOW_AFTER < HitsStrikes.tuning().stagger_rest,
			"AC-55's 1.0 s falls inside the data's stagger_rest")
	_tell.ends_in_frame = _rig.clocks.frame_index() + 1
	_tell.blow = HitsStrikes.direct([_aldith], null, _wolf)
	_hero_blow = _telling_jolt()
	_run_frame_of(STEP)
	assert_eq(_tell.wasted, 1, "the first stagger was wasted")

	_hero_blow = _telling_jolt()
	_run_frame_of(SECOND_BLOW_AFTER)

	assert_eq(_hero_issuer.answers.size(), 2, "the second blow landed")
	assert_false(_last_hit_staggered(), "the second blow does not stagger: stagger_rest runs")
	assert_eq(_staggered_frames.size(), 1, "no second \"staggered\"")
	assert_eq(_rig.receivers.harm_calls.size(), 3, "it still harms")


func test_ac55_control_a_blow_past_stagger_rest_after_a_wasted_stagger_staggers_again() -> void:
	var rest: float = HitsStrikes.tuning().stagger_rest
	_tell.ends_in_frame = _rig.clocks.frame_index() + 1
	_tell.blow = HitsStrikes.direct([_aldith], null, _wolf)
	_hero_blow = _telling_jolt()
	_run_frame_of(STEP)

	_hero_blow = _telling_jolt()
	_run_frame_of(rest + PAST_REST)

	assert_true(_last_hit_staggered(), "past stagger_rest the same blow staggers again")
	assert_eq(_staggered_frames.size(), 2, "a second \"staggered\"")

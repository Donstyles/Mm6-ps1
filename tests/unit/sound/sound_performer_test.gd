## Sound story 031 (TR-sound-004): a request marked `performer` plays on through a Staged mode while
## the other world sounds are held; Pause over it holds both (GDD rule 6; Edge Cases; AC-08;
## ADR-0012 Decision 6 and its 2026-12-13 note: the performer clock is decided each frame). A
## hand-driven loop over `RecordingVoiceOutput` and a `ManualClockSource` writing the level through
## a `ClockWriter`; no Game flow.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const VOICES: int = 44
const TAKE_S: float = 30.0
const INTO_S: float = 1.0
const STAGED_S: float = 2.0
const PAUSED_S: float = 1.0

var _view: ClockView
var _source: ManualClockSource
var _out: RecordingVoiceOutput
var _sink: RecordingLogSink
var _chance: FixedChance
var _loader: ToneTakeLoader
var _listener: FakeListenerView
var _query: FakeWorldQuery
var _sound: Sound
var _asks: SoundRequests
var _request: SoundRequest
var _knobs: SoundTuning


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null


func _build() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.world", {"min_gap": 0.0}),
		SoundDefs.def_row("test.actor", {"min_gap": 0.0}),
		SoundDefs.def_row("test.stage", {"clock": "stage", "min_gap": 0.0}),
		SoundDefs.def_row("test.ui", {"group": "interface", "clock": "interface"}),
	]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var defs: Array[SoundDef] = []
	defs.assign(harness.catalog.records(&"sound_defs"))
	var profiles: Array[SoundProfile] = []
	profiles.assign(harness.catalog.records(&"sound_profiles"))
	var rooms: Array[SoundRoom] = []
	rooms.assign(harness.catalog.records(&"sound_rooms"))
	_knobs = harness.catalog.knobs(&"sound_knobs") as SoundTuning
	_view = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_view))
	_out = RecordingVoiceOutput.new(VOICES, true, _view)
	_listener = FakeListenerView.new()
	_query = FakeWorldQuery.new()
	_loader = ToneTakeLoader.new()
	_loader.default_length = TAKE_S
	_chance = FixedChance.new()
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _out, _loader, _listener,
			_query, _chance, Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_run()
	_source.advance(FRAME)


func _run() -> void:
	_source.set_next(FRAME, FRAME)


## A Staged mode: the world is not running, the stage clock goes on.
func _stage() -> void:
	_source.set_next(0.0, FRAME, 1.0, ClockView.Level.STAGED, false)


## Pause: the level in force is Stopped.
func _pause() -> void:
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)


## Running again, inside the resume delay: the world clock is still held.
func _resuming() -> void:
	_source.set_next(0.0, FRAME, 1.0, ClockView.Level.RUNNING, false)


func _frame() -> void:
	_source.advance(FRAME)
	_sound.present(_view)


func _frames(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		_frame()


func _place_of(sound_name: StringName) -> float:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name:
			return row.place_s
	return -1.0


## Plays the non-performer `test.world` and the performer `test.actor` while Running.
func _two_playing() -> Array[SoundHandle]:
	_build()
	var other: SoundHandle = _asks.play(&"test.world", _request)
	_request.performer = true
	var actor: SoundHandle = _asks.play(&"test.actor", _request)
	_request.reset()
	_sound.present(_view)
	_frames(INTO_S)
	assert_eq(other.state(), SoundHandle.State.PLAYING)
	assert_eq(actor.state(), SoundHandle.State.PLAYING)
	return [other, actor] as Array[SoundHandle]


func test_ac08_the_performer_plays_through_staged_both_hold_under_pause_both_go_on_after() -> void:
	var both: Array[SoundHandle] = _two_playing()
	var other: SoundHandle = both[0]
	var actor: SoundHandle = both[1]
	_stage()
	_frames(STAGED_S)
	assert_eq(actor.state(), SoundHandle.State.PLAYING, "Staged: the performer's sound is Playing")
	assert_eq(other.state(), SoundHandle.State.HELD, "Staged: the other world sound is Held")
	_pause()
	_frames(PAUSED_S)
	assert_eq(actor.state(), SoundHandle.State.HELD, "Pause over Staged: the performer's sound is Held")
	assert_eq(other.state(), SoundHandle.State.HELD, "Pause over Staged: the other is Held")
	_stage()
	_frame()
	assert_eq(actor.state(), SoundHandle.State.PLAYING, "Pause left: the performer's sound plays again")
	assert_eq(other.state(), SoundHandle.State.HELD, "Pause left: the other is still Held")
	_run()
	_frame()
	assert_eq(actor.state(), SoundHandle.State.PLAYING, "Staged left: Playing")
	assert_eq(other.state(), SoundHandle.State.PLAYING, "Staged left: Playing")
	assert_eq(_sink.fault_count(), 0, "nothing reported")


func test_through_staged_the_performers_place_goes_on_and_the_others_is_kept() -> void:
	var both: Array[SoundHandle] = _two_playing()
	var other_at_stage: float = _place_of(&"test.world")
	var actor_at_stage: float = _place_of(&"test.actor")
	_stage()
	_frames(STAGED_S)
	assert_almost_eq(_place_of(&"test.actor"), actor_at_stage + STAGED_S, FRAME + 0.0001,
			"the performer's place went on with the stage clock")
	assert_almost_eq(_place_of(&"test.world"), other_at_stage, _knobs.hold_fade + FRAME,
			"the other's place is kept within hold_fade")
	assert_true(both[1]._gain > 0.0, "the performer is heard")


func test_a_performer_asked_while_staged_is_answered_and_a_world_sound_is_refused() -> void:
	_build()
	_stage()
	_frame()
	_request.performer = true
	var actor: SoundHandle = _asks.play(&"test.actor", _request)
	_request.reset()
	var other: SoundHandle = _asks.play(&"test.world", _request)
	assert_eq(actor.state(), SoundHandle.State.PLAYING, "on the stage clock while Staged (rule 7 by _clock_of)")
	assert_eq(other.state(), SoundHandle.State.REFUSED)
	assert_eq(other.refusal(), &"clock_stopped")
	assert_eq(_sink.fault_count(), 1, "only the world sound is reported")
	_sound.present(_view)
	_frames(INTO_S)
	assert_eq(actor.state(), SoundHandle.State.PLAYING, "plays on through Staged")


func test_a_performer_asked_while_staged_plays_on_under_the_world_clock_once_running() -> void:
	_build()
	_stage()
	_frame()
	_request.performer = true
	var actor: SoundHandle = _asks.play(&"test.actor", _request)
	_request.reset()
	_sound.present(_view)
	_frames(INTO_S)
	_run()
	_frame()
	assert_eq(actor.state(), SoundHandle.State.PLAYING, "the entrance ended: plays on")
	_pause()
	_frame()
	assert_eq(actor.state(), SoundHandle.State.HELD, "on the world clock now: held by a stop")


func test_performer_has_no_effect_on_stage_or_interface_definitions() -> void:
	_build()
	_request.performer = true
	var staged: SoundHandle = _asks.play(&"test.stage", _request)
	var ui: SoundHandle = _asks.play(&"test.ui", _request)
	_request.reset()
	_sound.present(_view)
	_frames(INTO_S)
	_resuming()
	_frames(INTO_S)
	assert_eq(staged.state(), SoundHandle.State.PLAYING,
			"a stage definition stays on the stage clock while Running with the world held")
	_pause()
	_frames(INTO_S)
	assert_eq(staged.state(), SoundHandle.State.HELD, "and is held by a stop")
	assert_eq(ui.state(), SoundHandle.State.PLAYING, "an interface definition is never held")

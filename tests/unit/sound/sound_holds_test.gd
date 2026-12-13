## Sound story 010 (TR-sound-004): world sounds are held when their clock stops and go on from the
## same place, and world requests are refused while it is stopped (GDD rules 6, 7; States; AC-07,
## AC-10, AC-30; ADR-0012 Decisions 6 and 8, Validation 4 and 6). A hand-driven loop over
## `RecordingVoiceOutput` and a `ManualClockSource` writing through a `ClockWriter`.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const VOICES: int = 44
const TAKE_S: float = 3.0
const INTO_S: float = 1.0
const STOPPED_S: float = 5.0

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
		SoundDefs.def_row("test.ui", {"group": "interface"}),
		SoundDefs.def_row("test.music", {"group": "music"}),
		SoundDefs.def_row("voice.test.rise", {"group": "voices", "clock": "interface"}),
		SoundDefs.def_row("test.pitched", {"takes_pitch": true, "min_gap": 0.0}),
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


func _stop_world() -> void:
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)


func _frame() -> void:
	_source.advance(FRAME)
	_sound.present(_view)


func _place_of(sound_name: StringName) -> float:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name:
			return row.place_s
	return -1.0


func _count(calls: Array[VoiceCall], kind: VoiceCall.Kind) -> int:
	var count: int = 0
	for call: VoiceCall in calls:
		if call.kind == kind:
			count += 1
	return count


func test_ac07_a_world_sound_is_held_through_a_stop_and_goes_on_from_its_place() -> void:
	_build()
	var world: SoundHandle = _asks.play(&"test.world", _request)
	_sound.present(_view)
	for i: int in roundi(INTO_S / FRAME):
		_frame()
	var place_at_stop: float = _place_of(&"test.world")
	assert_almost_eq(place_at_stop, INTO_S, FRAME + 0.0001, "1.0 s into its take")
	_stop_world()
	_frame()
	var ui: SoundHandle = _asks.play(&"test.ui", _request)
	var music: SoundHandle = _asks.play(&"test.music", _request)
	assert_eq(ui.state(), SoundHandle.State.PLAYING, "an Interface sound asked for while Stopped")
	assert_eq(music.state(), SoundHandle.State.PLAYING, "a Music sound asked for while Stopped")
	_sound.present(_view)
	var held_throughout: bool = true
	for i: int in roundi(STOPPED_S / FRAME):
		_frame()
		held_throughout = held_throughout and world.state() == SoundHandle.State.HELD
		assert_ne(ui.state(), SoundHandle.State.HELD)
		assert_ne(music.state(), SoundHandle.State.HELD)
	assert_true(held_throughout, "Held throughout the stop")
	assert_eq(ui.state(), SoundHandle.State.ENDED, "played to its end")
	assert_eq(music.state(), SoundHandle.State.ENDED, "played to its end")
	assert_almost_eq(_place_of(&"test.world"), place_at_stop, _knobs.hold_fade + FRAME, "its place is kept")
	_run()
	_frame()
	assert_eq(world.state(), SoundHandle.State.PLAYING, "it goes on")
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	assert_eq(_count(calls, VoiceCall.Kind.START), 3, "its own start, the Interface's and the Music's: not restarted")
	var paused: Array[float] = []
	for call: VoiceCall in calls:
		if call.kind == VoiceCall.Kind.PAUSED:
			paused.append(call.values[0])
	assert_eq(paused, [1.0, 0.0] as Array[float], "paused once when silent, released once")


func test_ac10_a_world_sound_asked_while_stopped_is_refused_reported_and_never_starts() -> void:
	_build()
	_stop_world()
	_frame()
	var world: SoundHandle = _asks.play(&"test.world", _request)
	assert_eq(world.state(), SoundHandle.State.REFUSED)
	assert_eq(world.refusal(), &"clock_stopped")
	assert_eq(_sink.fault_count(), 1, "reported")
	var reported: int = _sink.entries.size()
	var line: SoundHandle = _asks.play(&"voice.test.rise", _request)
	assert_eq(line.state(), SoundHandle.State.PLAYING, "a hero's line states the interface clock")
	assert_eq(_sink.entries.size(), reported, "and nothing is reported")
	_sound.present(_view)
	_run()
	for i: int in 30:
		_frame()
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	assert_eq(_count(calls, VoiceCall.Kind.START), 1, "only the line: the refused sound does not start")


func test_ac30_a_world_sound_fading_when_the_world_stops_ends_within_steal_fade() -> void:
	_build()
	var world: SoundHandle = _asks.play(&"test.world", _request)
	_sound.present(_view)
	_frame()
	_asks.stop(world)
	assert_eq(world.state(), SoundHandle.State.FADING)
	_stop_world()
	var frames: int = 0
	while world.state() != SoundHandle.State.ENDED and frames < 60:
		_frame()
		frames += 1
		assert_ne(world.state(), SoundHandle.State.HELD, "never held half faded")
	assert_eq(world.state(), SoundHandle.State.ENDED)
	assert_le(frames * FRAME, _knobs.steal_fade + FRAME, "Ended within steal_fade on the interface clock")
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	assert_eq(_count(calls, VoiceCall.Kind.PAUSED), 0, "a fading voice is never paused")


func test_a_single_ends_when_its_reckoned_place_reaches_its_length_at_three_pitches() -> void:
	_build()
	for pitch: float in [0.5, 1.0, 2.0]:
		_request.pitch = pitch
		var handle: SoundHandle = _asks.play(&"test.pitched", _request)
		_sound.present(_view)
		var frames: int = 0
		while handle.state() != SoundHandle.State.ENDED and frames < 1000:
			_frame()
			frames += 1
		assert_almost_eq(frames * FRAME, TAKE_S / pitch, FRAME + 0.0001, "pitch %.1f" % pitch)

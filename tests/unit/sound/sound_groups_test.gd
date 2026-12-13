## Sound story 008 (TR-sound-002): each of the five groups is a gain on every voice, and a group or
## Master at step 0 refuses singles and sleeps loops (GDD rules 3, 4; AC-03; ADR-0012 Decisions 3
## and 5). A hand-driven loop over `RecordingVoiceOutput`.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const VOICES: int = 44
## Formula 1 at step 5 of 10 with `slider_range_db` 40 (AC-03).
const HALF_STEP_GAIN: float = 0.1
const FULL: int = 10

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


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null


func _build() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.voice", {"group": "voices"}),
		SoundDefs.def_row("test.blow", {"group": "effects"}),
		SoundDefs.def_row("test.wind", {"group": "ambience"}),
		SoundDefs.def_row("test.hum", {"group": "effects", "loop": true}),
	]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var defs: Array[SoundDef] = []
	defs.assign(harness.catalog.records(&"sound_defs"))
	var profiles: Array[SoundProfile] = []
	profiles.assign(harness.catalog.records(&"sound_profiles"))
	var rooms: Array[SoundRoom] = []
	rooms.assign(harness.catalog.records(&"sound_rooms"))
	var knobs: SoundTuning = harness.catalog.knobs(&"sound_knobs") as SoundTuning
	_view = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_view))
	_source.set_next(FRAME, FRAME)
	_out = RecordingVoiceOutput.new(VOICES, true, _view)
	_listener = FakeListenerView.new()
	_query = FakeWorldQuery.new()
	_loader = ToneTakeLoader.new()
	_loader.default_length = 2.0
	_chance = FixedChance.new()
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, knobs, 4, _out, _loader, _listener,
			_query, _chance, Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_source.advance(FRAME)


func _options(master: int, effects: int, voices: int) -> SoundOptions:
	var options: SoundOptions = SoundOptions.new()
	options.master_volume = master
	options.music_volume = FULL
	options.effects_volume = effects
	options.voices_volume = voices
	options.interface_volume = FULL
	return options


## One frame: the clocks move on, then Sound's step.
func _frame() -> void:
	_source.advance(FRAME)
	_sound.present(_view)


func _calls() -> Array[VoiceCall]:
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	return calls


func _used_voices() -> int:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	var used: int = 0
	for row: VoiceLevel in levels:
		if row.sound_name != &"":
			used += 1
	return used


func test_voices_at_step_zero_refuses_a_voices_single_and_an_effects_single_plays() -> void:
	_build()
	_sound.set_options(_options(FULL, FULL, 0))
	_frame()
	var voice: SoundHandle = _asks.play(&"test.voice", _request)
	var blow: SoundHandle = _asks.play(&"test.blow", _request)
	assert_eq(voice.state(), SoundHandle.State.REFUSED, "Voices at step 0")
	assert_eq(voice.refusal(), &"volume_zero")
	assert_eq(blow.state(), SoundHandle.State.PLAYING, "Effects at step 10")
	_sound.present(_view)
	assert_eq(_used_voices(), 1, "only the Effects sound takes a voice")


func test_effects_at_five_and_master_at_ten_multiply_an_ambience_gain_by_a_tenth() -> void:
	_build()
	_sound.set_options(_options(FULL, 5, FULL))
	_frame()
	_calls()
	_asks.play(&"test.wind", _request)
	_sound.present(_view)
	var calls: Array[VoiceCall] = _calls()
	assert_eq(calls.size(), 1)
	if calls.size() == 1:
		assert_almost_eq(calls[0].values[2], HALF_STEP_GAIN, 0.0001, "the Effects option governs Ambience")


func test_set_options_only_stores_and_the_next_step_applies_it_to_a_playing_voice() -> void:
	_build()
	_asks.play(&"test.blow", _request)
	_sound.present(_view)
	_calls()
	_sound.set_options(_options(FULL, 5, FULL))
	assert_eq(_calls().size(), 0, "set_options makes no output call")
	_frame()
	var calls: Array[VoiceCall] = _calls()
	assert_eq(calls.size(), 1)
	if calls.size() == 1:
		assert_eq(calls[0].kind, VoiceCall.Kind.GAIN)
		assert_almost_eq(calls[0].values[0], HALF_STEP_GAIN, 0.0001)


func test_master_at_zero_sleeps_a_playing_loop_with_no_voice_and_refuses_an_effects_single() -> void:
	_build()
	var hum: SoundHandle = _asks.play(&"test.hum", _request)
	_sound.present(_view)
	assert_eq(hum.state(), SoundHandle.State.PLAYING)
	assert_eq(_used_voices(), 1)
	_sound.set_options(_options(0, FULL, FULL))
	_frame()
	assert_eq(hum.state(), SoundHandle.State.SLEEPING, "a loop under Master at step 0 sleeps")
	assert_eq(_used_voices(), 0, "and uses no voice")
	var blow: SoundHandle = _asks.play(&"test.blow", _request)
	assert_eq(blow.state(), SoundHandle.State.REFUSED)
	assert_eq(blow.refusal(), &"volume_zero")
	var wind_loop_request: SoundHandle = _asks.play(&"test.hum", _request)
	assert_eq(wind_loop_request.state(), SoundHandle.State.SLEEPING, "a loop asked for at step 0 sleeps")


func test_from_options_reads_the_seven_sound_options() -> void:
	var view: FixedOptions = FixedOptions.new()
	view.put(&"sound.master_volume", 9)
	view.put(&"sound.music_volume", 8)
	view.put(&"sound.effects_volume", 7)
	view.put(&"sound.voices_volume", 6)
	view.put(&"sound.interface_volume", 5)
	view.put(&"sound.output_mode", &"mono")
	view.put(&"sound.mute_in_background", false)
	var options: SoundOptions = SoundOptions.from_options(view)
	assert_eq(options.master_volume, 9)
	assert_eq(options.music_volume, 8)
	assert_eq(options.effects_volume, 7)
	assert_eq(options.voices_volume, 6)
	assert_eq(options.interface_volume, 5)
	assert_eq(options.output_mode, SoundOptions.OutputMode.MONO)
	assert_eq(options.mute_in_background, false)

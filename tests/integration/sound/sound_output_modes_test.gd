## Sound story 016 (TR-sound-014): Mono centres every sound, mute in background fades the mix while
## places go on, and a missing device never stops the game (GDD rules 22, 23; AC-25; ADR-0012
## Decision 9). Runs on the recording output; the real-machine device check is by hand.
extends "res://tests/support/test_case.gd"

const STEP: float = 0.01
const VOICES: int = 44
const LONG_S: float = 100.0
const FADE_FRAMES: int = 22

var _view: ClockView
var _source: ManualClockSource
var _out: RecordingVoiceOutput
var _sink: RecordingLogSink
var _loader: ToneTakeLoader
var _listener: FakeListenerView
var _sound: Sound
var _asks: SoundRequests
var _heard: Array[SoundAnnouncement] = []


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null
	_heard.clear()


func _on_requested(announced: SoundAnnouncement) -> void:
	_heard.append(announced)


func _build(device: bool = true) -> void:
	var rows: Array = [
		SoundDefs.def_row("test.placed_loop", {"loop": true, "placement": "placed", "profile": "medium", "min_gap": 0.0}),
		SoundDefs.def_row("test.hum", {"loop": true, "min_gap": 0.0}),
		SoundDefs.def_row("test.single", {"min_gap": 0.0}),
		SoundDefs.def_row("test.tell", {"importance": "tell", "visible_equivalent": "hud_test", "min_gap": 0.0}),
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
	_out = RecordingVoiceOutput.new(VOICES, device, _view)
	_listener = FakeListenerView.new()
	_loader = ToneTakeLoader.new()
	_loader.default_length = LONG_S
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, knobs, 4, _out, _loader, _listener,
			FakeWorldQuery.new(), FixedChance.new(), Log.new(_sink))
	_asks = _sound.requests()
	_asks.sound_requested.connect(_on_requested)
	_source.set_next(STEP, STEP)
	_source.advance(STEP)


func _frames(count: int) -> void:
	for i: int in count:
		_source.advance(STEP)
		_sound.present(_view)


func _options(mono: bool, mute: bool) -> void:
	var options: SoundOptions = SoundOptions.new()
	options.master_volume = 10
	options.music_volume = 10
	options.effects_volume = 10
	options.voices_volume = 10
	options.interface_volume = 10
	options.output_mode = SoundOptions.OutputMode.MONO if mono else SoundOptions.OutputMode.STEREO
	options.mute_in_background = mute
	_sound.set_options(options)


func _row_of(sound_name: StringName) -> VoiceLevel:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name:
			return row
	return null


func _placed() -> SoundRequest:
	var request: SoundRequest = SoundRequest.new()
	request.position = Vector3(10.0, 0.0, 0.0)
	request.has_position = true
	request.source_key = &"src"
	return request


func _mono_calls() -> Array[float]:
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	var found: Array[float] = []
	for call: VoiceCall in calls:
		if call.kind == VoiceCall.Kind.MONO:
			found.append(call.values[0])
	return found


func test_ac25_mono_gives_every_sound_a_pan_of_0_and_turns_the_sum_on() -> void:
	_build()
	_options(true, true)
	_asks.play(&"test.placed_loop", _placed())
	_asks.play(&"test.single", SoundRequest.new())
	_frames(2)
	assert_almost_eq(_row_of(&"test.placed_loop").lean, 0.0, 0.0001, "placed")
	assert_almost_eq(_row_of(&"test.single").lean, 0.0, 0.0001, "flat")
	assert_eq(_mono_calls(), [1.0] as Array[float], "the mono sum is on")


func test_ac25_changed_from_stereo_to_mono_the_pan_is_0_the_next_frame() -> void:
	_build()
	_options(false, true)
	_asks.play(&"test.placed_loop", _placed())
	_frames(3)
	assert_almost_eq(_row_of(&"test.placed_loop").lean, 0.8, 0.001, "sin 90 x pan_width in Stereo")
	_options(true, true)
	_frames(1)
	assert_almost_eq(_row_of(&"test.placed_loop").lean, 0.0, 0.0001, "0 in the next frame")


func test_ac25_focus_lost_silences_the_mix_within_focus_fade_and_places_go_on() -> void:
	_build()
	_options(false, true)
	_asks.play(&"test.hum", SoundRequest.new())
	_frames(3)
	var gain_before: float = _row_of(&"test.hum").gain
	var place_before: float = _row_of(&"test.hum").place_s
	assert_true(gain_before > 0.0)
	_sound._on_focus_lost()
	_frames(FADE_FRAMES)
	assert_almost_eq(_row_of(&"test.hum").gain, 0.0, 0.0001, "silent within focus_fade")
	assert_true(_row_of(&"test.hum").place_s > place_before + 0.15, "the place went on moving")
	_sound._on_focus_regained()
	_frames(FADE_FRAMES)
	assert_almost_eq(_row_of(&"test.hum").gain, gain_before, 0.0001, "back the same way")


func test_ac25_mute_in_background_off_leaves_the_mix_alone() -> void:
	_build()
	_options(false, false)
	_asks.play(&"test.hum", SoundRequest.new())
	_frames(3)
	var gain_before: float = _row_of(&"test.hum").gain
	_sound._on_focus_lost()
	_frames(FADE_FRAMES)
	assert_almost_eq(_row_of(&"test.hum").gain, gain_before, 0.0001)


func test_ac25_with_no_device_every_request_is_accepted_and_no_fault_is_reported() -> void:
	_build(false)
	_options(false, true)
	var hum: SoundHandle = _asks.play(&"test.hum", SoundRequest.new())
	var single: SoundHandle = _asks.play(&"test.single", SoundRequest.new())
	_asks.play(&"test.tell", SoundRequest.new())
	_frames(2)
	assert_eq(hum.state(), SoundHandle.State.PLAYING)
	assert_eq(single.state(), SoundHandle.State.PLAYING)
	assert_eq(_heard.size(), 1, "the tell is announced")
	assert_false(_heard[0].heard, "and not heard")
	assert_eq(_sink.entries.size(), 0, "no fault")


func test_ac25_when_a_device_appears_the_loop_is_heard_without_a_restart() -> void:
	_build(false)
	_options(false, true)
	_asks.play(&"test.hum", SoundRequest.new())
	_frames(3)
	_out.set_device(true)
	_asks.play(&"test.tell", SoundRequest.new())
	_frames(2)
	assert_true(_row_of(&"test.hum").gain > 0.0, "the loop plays at its level")
	assert_eq(_row_of(&"test.hum").state, SoundHandle.State.PLAYING)
	assert_true(_heard[_heard.size() - 1].heard, "a new tell is heard")

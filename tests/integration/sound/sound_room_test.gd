## Sound story 025 (TR-sound-009): the one Room bus takes the listener's room values, moves them in
## a straight line over `room_change_time`, feeds only the groups that take room sound, and drops
## its tail while Stopped (GDD rule 14; AC-17; ADR-0012 Decisions 9 and 11). Runs the real
## `EngineVoiceOutput` and `VoiceBusPool` on the Dummy driver under a test prefix, with a settable
## `FakeListenerView` as the stand-in for a baked place's room view. Reads engine state back only.
extends "res://tests/support/test_case.gd"

const PREFIX: StringName = &"snd_room_"
const STEP: float = 0.01
const LONG_S: float = 100.0
const DB_TOLERANCE: float = 0.1
const SETTLE_FRAMES: int = 130

var _sink: RecordingLogSink
var _view: ClockView
var _source: ManualClockSource
var _listener: FakeListenerView
var _pool: VoiceBusPool
var _output: EngineVoiceOutput
var _sound: Sound
var _asks: SoundRequests
var _knobs: SoundTuning
var _buses_before: int = 0


func before_each() -> void:
	_buses_before = AudioServer.bus_count


func after_each() -> void:
	if _sound != null:
		_sound.teardown()
		_output.teardown()
		_pool.teardown()
		_sound.get_parent().remove_child(_sound)
		_sound.free()
		_sound = null
	for index: int in range(AudioServer.bus_count - 1, -1, -1):
		if String(AudioServer.get_bus_name(index)).begins_with(PREFIX):
			AudioServer.remove_bus(index)
	assert_eq(AudioServer.bus_count, _buses_before, "no bus is left")


func _build() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.fx", {"loop": true, "placement": "placed", "profile": "medium", "min_gap": 0.0}),
		SoundDefs.def_row("test.ui", {"group": "interface", "clock": "interface", "loop": true, "min_gap": 0.0}),
		SoundDefs.def_row("test.music", {"group": "music", "clock": "interface", "loop": true, "min_gap": 0.0}),
		SoundDefs.def_row("test.line", {"group": "voices", "clock": "interface", "min_gap": 0.0}),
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
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	var voices: int = _knobs.max_voices + _knobs.fade_spare_voices + _knobs.interface_voices + _knobs.music_voices
	_pool = VoiceBusPool.new(PREFIX, voices, _knobs.output_ceiling, _knobs.limiter_release, logger)
	_output = EngineVoiceOutput.new(_pool, logger)
	_view = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_view))
	_listener = FakeListenerView.new()
	var loader: ToneTakeLoader = ToneTakeLoader.new()
	loader.default_length = LONG_S
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _output, loader, _listener,
			FakeWorldQuery.new(), FixedChance.new(), logger)
	scene_root.add_child(_sound)
	_asks = _sound.requests()
	_source.set_next(STEP, STEP)
	_source.advance(STEP)


func _frames(count: int) -> void:
	for i: int in count:
		_source.advance(STEP)
		_sound.present(_view)


func _ask_all() -> void:
	var request: SoundRequest = SoundRequest.new()
	request.has_position = true
	request.position = Vector3(0.0, 0.0, -5.0)
	request.source_key = &"fx"
	_asks.play(&"test.fx", request)
	request.reset()
	request.source_key = &"ui"
	_asks.play(&"test.ui", request)
	request.source_key = &"music"
	_asks.play(&"test.music", request)


func _reverb() -> AudioEffectReverb:
	return AudioServer.get_bus_effect(AudioServer.get_bus_index(_pool.room_bus()), 0) as AudioEffectReverb


func _room_gain() -> float:
	return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(_pool.room_bus()))


## The send of the voice playing `sound_name`, read back from the engine: true when it is Room.
func _sends_to_room(sound_name: StringName) -> bool:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name and row.state != SoundHandle.State.ENDED:
			var bus: int = AudioServer.get_bus_index(_pool.voice_bus(row.voice))
			var engine_room: bool = AudioServer.get_bus_send(bus) == _pool.room_bus()
			assert_eq(engine_room, row.to_room, "levels and engine agree for %s" % sound_name)
			return engine_room
	fail("%s is not playing" % sound_name)
	return false


func _wet_db() -> float:
	return linear_to_db(_reverb().wet)


func test_ac17_stone_hall_reads_its_values_and_only_the_effects_sound_feeds_the_room() -> void:
	_build()
	_ask_all()
	_listener.room = &"stone_hall"
	_frames(SETTLE_FRAMES)
	var reverb: AudioEffectReverb = _reverb()
	assert_almost_eq(_wet_db(), -12.0, DB_TOLERANCE, "wet_db")
	assert_almost_eq(reverb.room_size * _knobs.decay_full_s, 2.0, 0.001, "decay_s")
	assert_almost_eq(reverb.damping, 0.3, 0.001, "damping")
	assert_true(_sends_to_room(&"test.fx"), "Effects feeds the echo")
	assert_false(_sends_to_room(&"test.ui"), "Interface does not")
	assert_false(_sends_to_room(&"test.music"), "music does not")


func test_ac17_open_air_falls_in_a_straight_line_to_minus_60_db_then_nothing_feeds_the_room() -> void:
	_build()
	_ask_all()
	_listener.room = &"stone_hall"
	_frames(SETTLE_FRAMES)
	_listener.room = &"open_air"
	var half: int = roundi(_knobs.room_change_time / STEP / 2.0)
	_frames(half)
	assert_almost_eq(_wet_db(), -36.0, 1.0, "half way down the line")
	assert_true(_sends_to_room(&"test.fx"), "still feeds while it dies away")
	_frames(half + 5)
	assert_true(_reverb().wet < db_to_linear(-59.0), "wet_db reached -60: %s" % _reverb().wet)
	assert_false(_sends_to_room(&"test.fx"), "then no sound sends to Room")


func test_ac17_an_id_the_table_does_not_hold_is_open_air_and_reported_once() -> void:
	_build()
	_ask_all()
	_listener.room = &"nowhere"
	_frames(SETTLE_FRAMES)
	assert_false(_sends_to_room(&"test.fx"))
	var reports: int = 0
	for entry: Array in _sink.entries:
		if entry[1] == &"sound" and String(entry[2]).contains("nowhere"):
			reports += 1
	assert_eq(reports, 1, "one report")


func test_ac17_stopped_silences_the_room_bus_drops_the_tail_and_a_line_sends_dry() -> void:
	_build()
	_ask_all()
	_listener.room = &"stone_hall"
	_frames(SETTLE_FRAMES)
	var request: SoundRequest = SoundRequest.new()
	request.source_key = &"hero"
	_asks.play(&"test.line", request)
	_frames(2)
	assert_true(_sends_to_room(&"test.line"), "a line sends to Room when running")
	assert_almost_eq(_room_gain(), 1.0, 0.001, "Room bus open")
	var before: AudioEffectReverb = _reverb()
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)
	var fade_frames: int = ceili(_knobs.hold_fade / STEP) + 2
	_frames(fade_frames)
	assert_eq(_room_gain(), 0.0, "Room bus gain is 0 within hold_fade")
	assert_false(_sends_to_room(&"test.line"), "the line goes Dry")
	assert_true(_reverb() != before, "a new reverb replaced the old one: the tail is dropped")
	assert_almost_eq(_wet_db(), -12.0, DB_TOLERANCE, "the new reverb has the room's values")
	request.source_key = &"hero2"
	_asks.play(&"test.line", request)
	_frames(2)
	_source.set_next(STEP, STEP)
	_frames(fade_frames)
	assert_almost_eq(_room_gain(), 1.0, 0.001, "the gain returns over hold_fade")

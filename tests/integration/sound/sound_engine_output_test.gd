## Sound story 007 (TR-sound-019, TR-sound-014): the real Boot builds Sound at stage 10 on the
## engine output on the Dummy driver, it is set up before `add_child`, runs `PROCESS_MODE_ALWAYS`,
## answers a request with no device and logs no fault, its voices read back as `levels()` says, and
## teardown leaves its connections, its players and its buses gone (ADR-0012 Decisions 4, 15, 16;
## ADR-0005 Decision 9 stage 10 (c)). No assertion reads the peak meter, `playing` or the place.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _ASKED: StringName = &"options.sample_master"
const FRAME: float = 1.0 / 60.0
const VOICES: int = 44
const BUSES_MADE: int = 47

var _buses_before: int = 0
var _app: App = null


func before_each() -> void:
	_buses_before = AudioServer.bus_count


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null


func _boot() -> App:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = memory
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	_app = app
	return app


func _players(sound: Sound) -> Array[AudioStreamPlayer]:
	var out: Array[AudioStreamPlayer] = []
	for child: Node in sound.get_children():
		var player: AudioStreamPlayer = child as AudioStreamPlayer
		if player != null:
			out.append(player)
	return out


func test_stage_ten_sound_runs_always_with_its_players_under_it_on_dummy() -> void:
	var services: Services = _boot().services()

	var sound: Sound = services.sound
	assert_not_null(sound)
	assert_eq(sound.process_mode, Node.PROCESS_MODE_ALWAYS)
	assert_true(sound.is_inside_tree())
	assert_eq(_players(sound).size(), VOICES, "set up before add_child: _ready attached the pool")
	assert_eq(AudioServer.bus_count, _buses_before + BUSES_MADE)
	assert_eq(AudioServer.get_driver_name(), "Dummy")
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)


func test_an_interface_sound_is_answered_and_each_voice_reads_back_as_levels_say() -> void:
	var services: Services = _boot().services()
	var sound: Sound = services.sound
	var request: SoundRequest = SoundRequest.new()

	var handle: SoundHandle = sound.requests().play(_ASKED, request)
	services.frame_loop.run_frames(3, FRAME)

	assert_ne(handle.state(), SoundHandle.State.REFUSED, str(handle.refusal()))
	var rows: Array[VoiceLevel] = []
	sound.levels(rows)
	assert_eq(rows.size(), VOICES)
	var players: Array[AudioStreamPlayer] = _players(sound)
	var busy: int = 0
	for row: VoiceLevel in rows:
		var player: AudioStreamPlayer = players[row.voice]
		var bus: int = AudioServer.get_bus_index(player.bus)
		var panner: AudioEffectPanner = AudioServer.get_bus_effect(bus, 0) as AudioEffectPanner
		assert_almost_eq(panner.pan, row.lean, 0.0001, "pan of voice %d" % row.voice)
		var room: bool = AudioServer.get_bus_send(bus).ends_with("room")
		assert_eq(room, row.to_room, "send of voice %d" % row.voice)
		assert_eq(player.stream_paused, row.is_held, "pause of voice %d" % row.voice)
		if row.sound_name != &"":
			if row.sound_name == _ASKED:
				busy += 1
			assert_almost_eq(player.volume_linear, row.gain, 0.0001, "gain of voice %d" % row.voice)
			assert_almost_eq(player.pitch_scale, row.pitch, 0.0001, "pitch of voice %d" % row.voice)
	assert_eq(busy, 1, "the asked sound holds one voice (the Title's arrival cue, rule 41, may hold another)")
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0, "no device is no fault")


func test_teardown_drops_the_connections_frees_the_players_and_removes_the_buses() -> void:
	var app: App = _boot()
	var services: Services = app.services()
	var sound: Sound = services.sound
	var players: Array[AudioStreamPlayer] = _players(sound)
	assert_ge(sound.get_incoming_connections().size(), 1)

	app.teardown_modules()

	assert_eq(sound.get_incoming_connections().size(), 0, "Sound's connections are gone")
	for player: AudioStreamPlayer in players:
		assert_false(is_instance_valid(player), "a player was not freed")
	assert_eq(AudioServer.bus_count, _buses_before, "bus_count is back to its value before Boot")
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)


func test_the_four_handlers_only_record_and_area_left_is_a_direct_call() -> void:
	var sound: Sound = _boot().services().sound

	sound._on_focus_lost()
	assert_false(sound.has_focus_recorded())
	sound._on_focus_regained()
	assert_true(sound.has_focus_recorded())
	sound._on_area_left(&"somewhere")
	assert_true(sound.area_left_recorded())

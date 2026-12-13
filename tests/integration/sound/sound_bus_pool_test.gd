## Sound story 004 (TR-sound-015, TR-sound-019, TR-sound-021): the voice bus pool is built in code
## under a prefix, with the limiter on Sound's own out bus, and removes exactly its own buses
## (ADR-0012 Decisions 2, 4, 12, 16; Validation 11 and 13). Runs on the Dummy driver and reads
## engine state back; never a meter, `playing` or a playback position.
extends "res://tests/support/test_case.gd"

const PREFIX: StringName = &"snd_test_"

var _knobs: Dictionary = SoundDefs.knobs()
var _sink: RecordingLogSink
var _logger: Log
var _pool: VoiceBusPool
var _output: EngineVoiceOutput
var _buses_before: int = 0


func before_each() -> void:
	_sink = RecordingLogSink.new()
	_logger = Log.new(_sink)
	_buses_before = AudioServer.bus_count


func after_each() -> void:
	if _output != null:
		_output.teardown()
	_output = null
	_pool = null
	# Decision 16: one failed test never leaks a bus into the next.
	for index: int in range(AudioServer.bus_count - 1, -1, -1):
		if String(AudioServer.get_bus_name(index)).begins_with(PREFIX):
			AudioServer.remove_bus(index)


func _voices() -> int:
	return _knobs["max_voices"] + _knobs["fade_spare_voices"] + _knobs["interface_voices"] + _knobs["music_voices"]


func _build() -> void:
	_pool = VoiceBusPool.new(PREFIX, _voices(), _knobs["output_ceiling"], _knobs["limiter_release"], _logger)
	_output = EngineVoiceOutput.new(_pool, _logger)
	_output.attach(scene_root)


func _index(bus_name: String) -> int:
	return AudioServer.get_bus_index(PREFIX + bus_name)


func test_the_buses_are_named_and_sent_as_decision_2_lays_out() -> void:
	_build()
	assert_eq(_voices(), 44)
	assert_eq(_output.voice_count(), 44)
	assert_eq(AudioServer.bus_count, _buses_before + 47)
	assert_eq(_pool.out_bus(), &"snd_test_out")
	assert_eq(_pool.room_bus(), &"snd_test_room")
	assert_eq(_pool.dry_bus(), &"snd_test_dry")
	assert_eq(_pool.voice_bus(0), &"snd_test_v00")
	assert_eq(_pool.voice_bus(43), &"snd_test_v43")
	assert_eq(AudioServer.get_bus_send(_index("out")), &"Master")
	assert_eq(AudioServer.get_bus_send(_index("room")), _pool.out_bus())
	assert_eq(AudioServer.get_bus_send(_index("dry")), _pool.out_bus())
	for voice: int in 44:
		var index: int = AudioServer.get_bus_index(_pool.voice_bus(voice))
		assert_ne(index, -1, str(voice))
		assert_eq(AudioServer.get_bus_send(index), _pool.dry_bus(), str(voice))
		assert_eq(AudioServer.get_bus_effect_count(index), 1, str(voice))
		var panner: AudioEffectPanner = AudioServer.get_bus_effect(index, 0) as AudioEffectPanner
		assert_not_null(panner, str(voice))
		if panner != null:
			assert_eq(panner.pan, 0.0, str(voice))
	assert_eq(_sink.fault_count(), 0)


func test_the_limiter_and_stereo_enhance_sit_on_the_out_bus_and_master_has_none() -> void:
	var master_effects: int = AudioServer.get_bus_effect_count(0)
	_build()
	var out: int = _index("out")
	assert_eq(AudioServer.get_bus_effect_count(out), 2)
	var enhance: AudioEffectStereoEnhance = AudioServer.get_bus_effect(out, 0) as AudioEffectStereoEnhance
	assert_not_null(enhance)
	if enhance != null:
		assert_eq(enhance.pan_pullout, 0.0)
	assert_false(AudioServer.is_bus_effect_enabled(out, 0), "StereoEnhance is off in Stereo")
	var limiter: AudioEffectHardLimiter = AudioServer.get_bus_effect(out, 1) as AudioEffectHardLimiter
	assert_not_null(limiter)
	if limiter != null:
		assert_almost_eq(limiter.ceiling_db, _knobs["output_ceiling"], 0.0001)
		assert_almost_eq(limiter.release, _knobs["limiter_release"], 0.0001)
		assert_eq(limiter.pre_gain_db, 0.0)
	var room: int = _index("room")
	assert_eq(AudioServer.get_bus_effect_count(room), 1)
	var reverb: AudioEffectReverb = AudioServer.get_bus_effect(room, 0) as AudioEffectReverb
	assert_not_null(reverb)
	if reverb != null:
		assert_eq(reverb.dry, 1.0)
	assert_eq(AudioServer.get_bus_effect_count(_index("dry")), 0)
	assert_eq(AudioServer.get_bus_effect_count(0), master_effects, "Master keeps no effects of ours")


func test_every_player_reads_back_its_voice_bus() -> void:
	_build()
	var players: int = 0
	for child: Node in scene_root.get_children():
		var player: AudioStreamPlayer = child as AudioStreamPlayer
		if player == null:
			continue
		assert_eq(player.bus, _pool.voice_bus(players), str(players))
		assert_eq(player.max_polyphony, 1)
		players += 1
	assert_eq(players, 44)


# A short silent take made in memory; no file is read.
func _tone() -> AudioStreamWAV:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = _knobs["period_rate"]
	var data: PackedByteArray = PackedByteArray()
	data.resize(2 * int(_knobs["period_rate"]))
	stream.data = data
	return stream


func test_pushes_are_read_back_as_engine_state() -> void:
	_build()
	_output.start(3, _tone(), 0.0, 1.0, 1.0, 0.0, false)
	assert_not_null((scene_root.get_child(3) as AudioStreamPlayer).stream)
	_output.set_gain(3, 0.25)
	_output.set_lean(3, -0.5)
	_output.set_to_room(3, true)
	_output.set_pitch(3, 1.5)
	_output.set_paused(3, true)
	_output.set_room(0.3, 0.5, 0.4, 80.0)
	_output.set_mono(true)
	var player: AudioStreamPlayer = scene_root.get_child(3) as AudioStreamPlayer
	assert_almost_eq(player.volume_linear, 0.25, 0.0001)
	assert_almost_eq(player.pitch_scale, 1.5, 0.0001)
	assert_true(player.stream_paused)
	var voice: int = AudioServer.get_bus_index(_pool.voice_bus(3))
	assert_almost_eq((AudioServer.get_bus_effect(voice, 0) as AudioEffectPanner).pan, -0.5, 0.0001)
	assert_eq(AudioServer.get_bus_send(voice), _pool.room_bus())
	var reverb: AudioEffectReverb = AudioServer.get_bus_effect(_index("room"), 0) as AudioEffectReverb
	assert_almost_eq(reverb.wet, 0.3, 0.0001)
	assert_almost_eq(reverb.room_size, 0.5, 0.0001)
	assert_almost_eq(reverb.damping, 0.4, 0.0001)
	assert_almost_eq(reverb.predelay_msec, 80.0, 0.0001)
	assert_true(AudioServer.is_bus_effect_enabled(_index("out"), 0), "Mono turns StereoEnhance on")
	assert_false(_output.has_device(), "the Dummy driver is no device")
	assert_eq(_sink.fault_count(), 0)
	# A stopped playback is dropped by the engine's audio thread on its next mix (about 23 ms on
	# Dummy); left to exit it is reported as a leak. Real time, so the thread gets its turn.
	_output.teardown()
	OS.delay_msec(100)


func test_init_faults_and_makes_nothing_when_a_bus_already_carries_the_prefix() -> void:
	_build()
	var count: int = AudioServer.bus_count
	var second: VoiceBusPool = VoiceBusPool.new(PREFIX, _voices(), _knobs["output_ceiling"], _knobs["limiter_release"], _logger)
	assert_eq(_sink.fault_count(), 1)
	assert_eq(AudioServer.bus_count, count)
	second.teardown()
	assert_eq(AudioServer.bus_count, count, "a pool that made nothing removes nothing")


func test_teardown_removes_exactly_its_own_buses_and_is_safe_twice() -> void:
	_build()
	_output.teardown()
	_pool.teardown()
	assert_eq(AudioServer.bus_count, _buses_before)
	_pool.teardown()
	assert_eq(AudioServer.bus_count, _buses_before)
	assert_eq(scene_root.get_child_count(), 0, "the players are freed")


func test_the_project_has_no_bus_layout_file() -> void:
	assert_false(FileAccess.file_exists("res://default_bus_layout.tres"))
	assert_false(FileAccess.get_file_as_string("res://project.godot").contains("default_bus_layout"),
			"audio/buses/default_bus_layout stays unset")

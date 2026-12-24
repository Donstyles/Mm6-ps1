## The game's device (ADR-0012 Decision 4): one `AudioStreamPlayer` per voice bus of a
## `VoiceBusPool`, added under Sound by `attach`. Writes to the engine only on change; looks every
## bus up by name (a missing name is one fault and the call does nothing).
class_name EngineVoiceOutput
extends VoiceOutput

var _pool: VoiceBusPool
var _logger: Log
var _players: Array[AudioStreamPlayer] = []
var _leans: PackedFloat32Array = PackedFloat32Array()
var _to_room: PackedByteArray = PackedByteArray()


## Builds the output over `pool`; nothing is added to the tree until `attach`.
func _init(pool: VoiceBusPool, logger: Log) -> void:
	_pool = pool
	_logger = logger
	_leans.resize(pool.voice_count())
	_to_room.resize(pool.voice_count())


## Returns how many voices the pool holds.
func voice_count() -> int:
	return _pool.voice_count()


## Returns true unless the driver is Dummy (the engine has no "device present" call).
func has_device() -> bool:
	return AudioServer.get_driver_name() != "Dummy"


## Adds one player per voice bus under `parent`, each checked to read its bus back.
func attach(parent: Node) -> void:
	for voice: int in _pool.voice_count():
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.max_polyphony = 1
		player.bus = _pool.voice_bus(voice)
		if player.bus != _pool.voice_bus(voice):
			_logger.fault(&"sound", "EngineVoiceOutput: bus %s did not read back" % _pool.voice_bus(voice))
		parent.add_child(player)
		_players.append(player)


## Starts `stream` on `voice` with every value set first.
func start(voice: int, stream: AudioStream, from: float, pitch: float, gain: float, lean: float,
		to_room: bool) -> void:
	if voice >= _players.size():
		return
	var player: AudioStreamPlayer = _players[voice]
	player.stream = stream
	set_gain(voice, gain)
	set_pitch(voice, pitch)
	set_lean(voice, lean)
	set_to_room(voice, to_room)
	player.stream_paused = false
	player.play(from)


## Halts `voice` at once.
func halt(voice: int) -> void:
	if voice < _players.size():
		_players[voice].stop()


## Sets `voice`'s `volume_linear` when it changed.
func set_gain(voice: int, gain: float) -> void:
	if voice < _players.size() and _players[voice].volume_linear != gain:
		_players[voice].volume_linear = gain


## Sets the pan of `voice`'s panner when it changed.
func set_lean(voice: int, lean: float) -> void:
	if voice >= _leans.size() or _leans[voice] == lean:
		return
	var index: int = _index(_pool.voice_bus(voice))
	if index == -1:
		return
	(AudioServer.get_bus_effect(index, 0) as AudioEffectPanner).pan = lean
	_leans[voice] = lean


## Sends `voice` to Room or Dry when it changed.
func set_to_room(voice: int, to_room: bool) -> void:
	if voice >= _to_room.size() or bool(_to_room[voice]) == to_room:
		return
	var index: int = _index(_pool.voice_bus(voice))
	if index == -1:
		return
	AudioServer.set_bus_send(index, _pool.room_bus() if to_room else _pool.dry_bus())
	_to_room[voice] = 1 if to_room else 0


## Sets `voice`'s `pitch_scale` when it changed; a pitch at or under 0 is refused with a fault.
func set_pitch(voice: int, pitch: float) -> void:
	if pitch <= 0.0:
		_logger.fault(&"sound", "EngineVoiceOutput: pitch %s is not above 0" % pitch)
		return
	if voice < _players.size() and _players[voice].pitch_scale != pitch:
		_players[voice].pitch_scale = pitch


## Sets `voice`'s `stream_paused` when it changed.
func set_paused(voice: int, paused: bool) -> void:
	if voice < _players.size() and _players[voice].stream_paused != paused:
		_players[voice].stream_paused = paused


## Sets the Room reverb's values.
func set_room(wet: float, room_size: float, damping: float, predelay_ms: float) -> void:
	var reverb: AudioEffectReverb = _reverb()
	if reverb == null:
		return
	reverb.wet = wet
	reverb.room_size = room_size
	reverb.damping = damping
	reverb.predelay_msec = predelay_ms


## Sets the Room bus's volume, linear.
func set_room_gain(gain: float) -> void:
	var index: int = _index(_pool.room_bus())
	if index != -1 and AudioServer.get_bus_volume_linear(index) != gain:
		AudioServer.set_bus_volume_linear(index, gain)


## Replaces the Room reverb with one of the same values, dropping its tail.
func drop_room_tail() -> void:
	var old: AudioEffectReverb = _reverb()
	if old == null:
		return
	var fresh: AudioEffectReverb = VoiceBusPool.new_reverb()
	fresh.wet = old.wet
	fresh.room_size = old.room_size
	fresh.damping = old.damping
	fresh.predelay_msec = old.predelay_msec
	var index: int = _index(_pool.room_bus())
	AudioServer.remove_bus_effect(index, 0)
	AudioServer.add_bus_effect(index, fresh, 0)


## Turns the out bus's StereoEnhance (the mono sum) on or off.
func set_mono(on: bool) -> void:
	var index: int = _index(_pool.out_bus())
	if index != -1 and AudioServer.is_bus_effect_enabled(index, 0) != on:
		AudioServer.set_bus_effect_enabled(index, 0, on)


## Seconds teardown waits for the audio thread after stopping a voice that was playing.
const _MIX_SETTLE_MSEC: int = 150


## Halts every voice and frees the players; safe twice. A voice stopped here is not released by the
## engine at once: the audio thread fades its playback out on its next mix and only then drops its
## hold, so a game that exits in the same frame the voice began would end with the playback and its
## stream still alive (an ObjectDB leak at exit). When a voice was playing, waits one short settle.
func teardown() -> void:
	var was_playing: bool = false
	for player: AudioStreamPlayer in _players:
		if player.playing:
			was_playing = true
		player.stop()
		if player.get_parent() != null:
			player.get_parent().remove_child(player)
		player.free()
	_players.clear()
	if was_playing:
		OS.delay_msec(_MIX_SETTLE_MSEC)


func _reverb() -> AudioEffectReverb:
	var index: int = _index(_pool.room_bus())
	if index == -1:
		return null
	return AudioServer.get_bus_effect(index, 0) as AudioEffectReverb


func _index(bus_name: StringName) -> int:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index == -1:
		_logger.fault(&"sound", "Sound bus %s is missing; call ignored" % bus_name)
	return index


## Short chapter cues also use this device boundary. Keep loop state local to the
## player and retire one-shots on the presentation tick, including after pauses.
class ClipGroup:
	var transient: Array[AudioStreamPlayer] = []

	func play(parent: Node, clip: AudioStreamOggVorbis, volume: float, loop: bool) -> AudioStreamPlayer:
		var player := AudioStreamPlayer.new()
		if clip.loop != loop:
			clip = clip.duplicate()
			clip.loop = loop
		player.stream = clip
		player.volume_db = volume
		parent.add_child(player)
		if not loop: transient.append(player)
		player.play()
		return player

	func collect() -> void:
		for i: int in range(transient.size()-1,-1,-1):
			var player := transient[i]
			if is_instance_valid(player):
				if player.playing or player.stream_paused: continue
				player.queue_free()
			transient.remove_at(i)

	func stop(parent: Node) -> void:
		transient.clear()
		for child: Node in parent.get_children():
			if child is AudioStreamPlayer:
				child.stop()
				child.stream = null


static func master_db() -> float:
	return AudioServer.get_bus_volume_db(0)


static func master_muted() -> bool:
	return AudioServer.is_bus_mute(0)


static func set_master(db: float, muted: bool) -> void:
	AudioServer.set_bus_mute(0,muted)
	AudioServer.set_bus_volume_db(0,db)

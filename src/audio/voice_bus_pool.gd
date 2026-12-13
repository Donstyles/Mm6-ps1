## Every bus Sound uses, made in code at Boot stage 10 (ADR-0012 Decision 2): prefix + `out`
## (StereoEnhance, off in Stereo, then a HardLimiter at `output_ceiling`; sends to Master), `room`
## (Reverb), `dry`, and `v00`.. one per voice (a Panner; sends to Dry). Buses are looked up by
## name, never held by index. Faults and makes nothing when a bus already carries the prefix.
class_name VoiceBusPool
extends RefCounted

const _MASTER: StringName = &"Master"

var _logger: Log
var _out: StringName
var _room: StringName
var _dry: StringName
var _voices: Array[StringName] = []
var _made: Array[StringName] = []


## Builds the layout under `prefix` with `voices` voice buses and the limiter's two values.
func _init(prefix: StringName, voices: int, ceiling_db: float, limiter_release: float, logger: Log) -> void:
	_logger = logger
	_out = StringName(prefix + "out")
	_room = StringName(prefix + "room")
	_dry = StringName(prefix + "dry")
	for voice: int in voices:
		_voices.append(StringName("%sv%02d" % [prefix, voice]))
	_voices.make_read_only()
	for index: int in AudioServer.bus_count:
		if String(AudioServer.get_bus_name(index)).begins_with(prefix):
			_logger.fault(&"sound", "VoiceBusPool: bus %s already carries the prefix %s; nothing made" % [AudioServer.get_bus_name(index), prefix])
			return
	var enhance: AudioEffectStereoEnhance = AudioEffectStereoEnhance.new()
	enhance.pan_pullout = 0.0
	var limiter: AudioEffectHardLimiter = AudioEffectHardLimiter.new()
	limiter.ceiling_db = ceiling_db
	limiter.release = limiter_release
	limiter.pre_gain_db = 0.0
	var out: int = _make(_out, _MASTER)
	AudioServer.add_bus_effect(out, enhance)
	AudioServer.add_bus_effect(out, limiter)
	AudioServer.set_bus_effect_enabled(out, 0, false)
	AudioServer.add_bus_effect(_make(_room, _out), new_reverb())
	_make(_dry, _out)
	for bus_name: StringName in _voices:
		AudioServer.add_bus_effect(_make(bus_name, _dry), AudioEffectPanner.new())


## Returns the bus name of `voice`, for example `snd_v07`.
func voice_bus(voice: int) -> StringName:
	return _voices[voice]


## Returns the number of voice buses.
func voice_count() -> int:
	return _voices.size()


## Returns the Room bus's name.
func room_bus() -> StringName:
	return _room


## Returns the Dry bus's name.
func dry_bus() -> StringName:
	return _dry


## Returns Sound's out bus's name (the limiter's).
func out_bus() -> StringName:
	return _out


## Returns a Room reverb at no echo: dry 1, wet 0 (Open air until a room is set).
static func new_reverb() -> AudioEffectReverb:
	var reverb: AudioEffectReverb = AudioEffectReverb.new()
	reverb.dry = 1.0
	reverb.wet = 0.0
	return reverb


## Removes exactly the buses this pool made; safe twice.
func teardown() -> void:
	for at: int in range(_made.size() - 1, -1, -1):
		var index: int = AudioServer.get_bus_index(_made[at])
		if index != -1:
			AudioServer.remove_bus(index)
	_made.clear()


func _make(bus_name: StringName, send: StringName) -> int:
	AudioServer.add_bus(-1)
	var index: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, send)
	_made.append(bus_name)
	return index

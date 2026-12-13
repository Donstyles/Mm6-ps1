## System 36, Sound playback and mix (design/gdd/sound-playback-and-mix.md; ADR-0012). Built by App
## at stage 10: `setup`, then added under App (AudioRoot). Holds every rule and touches no engine
## audio API: each step it pushes what each voice should be to its `VoiceOutput` (Decision 4).
## Built so far: asking by name with the GDD's outcomes in order (rules 1, 1a; story 005), and
## same-frame starts with pending starts ranked by rule 18 (rule 27; story 006).
class_name Sound
extends Node

## Rule 1a's range of a request's `pitch` (GDD rule 1a: 0.5 is an octave down, 2.0 an octave up).
const PITCH_LOWEST: float = 0.5
## See `PITCH_LOWEST`.
const PITCH_HIGHEST: float = 2.0
## A reckoned place this close to a take's end counts as the end (float sums of frame steps).
const END_SLACK_S: float = 0.000001

const _TAG: StringName = &"sound"
const _NO_VOICE: int = -1

var _clocks: ClockView
var _defs: Dictionary[StringName, SoundDef] = {}
var _profiles: Dictionary[StringName, SoundProfile] = {}
var _rooms: Array[SoundRoom] = []
var _knobs: SoundTuning
var _party_size: int = 0
var _output: VoiceOutput
var _takes: TakeLoader
var _listener: ListenerView
var _query: WorldQuery
var _chance: ChanceSource
var _log: Log
var _queue: SoundRequestQueue
var _takes_loaded: bool = false
var _streams: Dictionary[StringName, Array] = {}
var _last_take: Dictionary[StringName, int] = {}
var _reported_unknown: Dictionary[StringName, bool] = {}
var _reported_past_end: Dictionary[StringName, bool] = {}
var _reported_not_taken: Dictionary[StringName, bool] = {}
var _loops: Dictionary[StringName, Dictionary] = {}
var _voice_owner: Array[SoundHandle] = []
var _free_ring: PackedInt32Array = PackedInt32Array()
var _free_head: int = 0
var _free_count: int = 0
var _sleeping: Array[SoundHandle] = []
var _next_order: int = 0


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Stores references (ADR-0005) and makes the request queue. `party_size` is fixed for the run
## (Decision 9).
func setup(clocks: ClockView, defs: Array[SoundDef], profiles: Array[SoundProfile],
		rooms: Array[SoundRoom], knobs: SoundTuning, party_size: int, output: VoiceOutput,
		takes: TakeLoader, listener: ListenerView, query: WorldQuery, chance: ChanceSource,
		logger: Log) -> void:
	_clocks = clocks
	for def: SoundDef in defs:
		_defs[def.id] = def
	for profile: SoundProfile in profiles:
		_profiles[profile.id] = profile
	_rooms = rooms
	_knobs = knobs
	_party_size = party_size
	_output = output
	_takes = takes
	_listener = listener
	_query = query
	_chance = chance
	_log = logger
	_queue = SoundRequestQueue.new(_answer, _stop, _place)
	var voices: int = output.voice_count()
	_voice_owner.resize(voices)
	_free_ring.resize(voices)
	for voice: int in voices:
		_free_ring[voice] = voice
	_free_head = 0
	_free_count = voices


func _ready() -> void:
	_load_takes()
	_output.attach(self)


## The game's `SoundRequests`, the `SoundRequestQueue` Sound owns.
func requests() -> SoundRequests:
	return _queue


## Sound's step in f6_present, after HUD and Combat presentation (ADR-0004 Decision 2): reckons
## each voice's place, ends singles at their end, finishes fades, then starts this frame's pending
## starts in call order (rule 27) and emits the announcement burst.
func present(clocks: ClockView) -> void:
	var step: float = clocks.interface_step()
	for voice: int in _voice_owner.size():
		var handle: SoundHandle = _voice_owner[voice]
		if handle != null:
			_advance(handle, step)
	for handle: SoundHandle in _queue.pending:
		_start(handle)
	_queue.pending.clear()
	_queue.emit_burst()


## Refills `out` with one row per voice (Decision 16); rows are made only when the count differs.
func levels(out: Array[VoiceLevel]) -> void:
	if out.size() != _voice_owner.size():
		out.clear()
		for voice: int in _voice_owner.size():
			var row: VoiceLevel = VoiceLevel.new()
			row.voice = voice
			out.append(row)
	for voice: int in _voice_owner.size():
		var row: VoiceLevel = out[voice]
		var handle: SoundHandle = _voice_owner[voice]
		row.sound_name = handle._def.id if handle != null else &""
		row.state = handle._state if handle != null else SoundHandle.State.ENDED
		row.gain = handle._gain if handle != null else 0.0
		row.lean = handle._lean if handle != null else 0.0
		row.pitch = handle._pitch if handle != null else 1.0
		row.place_s = handle._place_s if handle != null else 0.0


## Decides one request at once, in the GDD's order (Decision 5). Called only by the queue.
func _answer(sound_name: StringName, request: SoundRequest) -> SoundHandle:
	_load_takes()
	var def: SoundDef = _defs.get(sound_name)
	if def == null:
		if not _reported_unknown.has(sound_name):
			_reported_unknown[sound_name] = true
			_log.warn(_TAG, "no sound is named %s; it plays nothing" % sound_name)
		return SoundHandle.new(SoundHandle.State.REFUSED, &"unknown_name")
	if def.placement == SoundKinds.Placement.SLOT and (request.slot < 1 or request.slot > _party_size):
		_log.fault(_TAG, "%s asked for slot %d; slots are 1 to %d" % [sound_name, request.slot, _party_size])
		return SoundHandle.new(SoundHandle.State.REFUSED, &"bad_request")
	if def.placement == SoundKinds.Placement.PLACED and not request.has_position:
		_log.fault(_TAG, "%s is Placed and was asked for with no position" % sound_name)
		return SoundHandle.new(SoundHandle.State.REFUSED, &"bad_request")
	var same_loop: SoundHandle = _loop_of(def, request.source_key)
	if same_loop != null:
		return same_loop
	var takes: Array = _streams[sound_name]
	var take: AudioStream = takes[_pick_take(sound_name, takes.size())]
	var length_s: float = take.get_length()
	var from: float = 0.0
	if def.takes_from and not def.loop and request.from > 0.0:
		if request.from >= length_s:
			if not _reported_past_end.has(sound_name):
				_reported_past_end[sound_name] = true
				_log.warn(_TAG, "%s asked from %.3f s, at or past its take's end (%.3f s)" % [sound_name, request.from, length_s])
			return SoundHandle.new(SoundHandle.State.REFUSED, &"past_end")
		from = request.from
	var untaken: bool = (request.pitch != 1.0 and not def.takes_pitch) or (request.from != 0.0 and not def.takes_from)
	if untaken and not _reported_not_taken.has(sound_name):
		_reported_not_taken[sound_name] = true
		_log.warn(_TAG, "%s does not take pitch or from; played without them" % sound_name)
	var pitch: float = request.pitch if def.takes_pitch else 1.0
	if pitch < PITCH_LOWEST or pitch > PITCH_HIGHEST:
		_log.warn(_TAG, "%s asked at pitch %.3f; held to %.1f to %.1f" % [sound_name, pitch, PITCH_LOWEST, PITCH_HIGHEST])
		pitch = clampf(pitch, PITCH_LOWEST, PITCH_HIGHEST)
	if def.pitch_spread > 0.0:
		pitch *= pow(2.0, _spread(def.pitch_spread) / 12.0)
	var handle: SoundHandle = SoundHandle.new(SoundHandle.State.PLAYING)
	handle._def = def
	handle._stream = take
	handle._length_s = length_s
	handle._from = from
	handle._pitch = pitch
	handle._take_db = _spread(def.level_spread) if def.level_spread > 0.0 else 0.0
	handle._source_key = request.source_key
	handle._slot = request.slot
	handle._position = request.position
	handle._loudness = _loudness(handle)
	handle._order = _next_order
	_next_order += 1
	_remember_loop(handle)
	if not _admit(handle):
		if def.loop:
			handle._state = SoundHandle.State.SLEEPING
			_sleeping.append(handle)
		else:
			handle._state = SoundHandle.State.REFUSED
			handle._refusal = &"no_voice"
		return handle
	_queue.pending.append(handle)
	return handle


## Rule 18 at the call: counts the share's live voices (not fading) and pending starts; when full,
## the new sound displaces the weakest if it is more important, or as important and louder; a
## Critical sound is never refused. A pending start's loudness is its own at the call, unblocked
## (Decision 5). The full shares, reserve and fade spare are story 009's.
func _admit(handle: SoundHandle) -> bool:
	var share: int = _share_of(handle._def.group)
	var critical: bool = handle._def.importance == SoundKinds.Importance.CRITICAL
	var count: int = 0
	var weakest: SoundHandle = null
	for live: SoundHandle in _voice_owner:
		if live != null and live._state != SoundHandle.State.FADING and _share_of(live._def.group) == share:
			count += 1
			weakest = _weaker(weakest, live)
	for pending: SoundHandle in _queue.pending:
		if _share_of(pending._def.group) == share:
			count += 1
			weakest = _weaker(weakest, pending)
	if count < _share_cap(share, critical):
		return true
	if weakest == null or not (critical or _beats(handle, weakest)):
		return false
	_displace(weakest)
	return true


## Displaced: a pending start never takes a voice; a live voice fades over `steal_fade`, then a
## single Ends and a loop sleeps. Final in call order (Decision 5).
func _displace(handle: SoundHandle) -> void:
	var at: int = _queue.pending.find(handle)
	if at >= 0:
		_queue.pending.remove_at(at)
		_drop_pending(handle)
	else:
		_fade(handle, _knobs.steal_fade,
				SoundHandle.State.SLEEPING if handle._def.loop else SoundHandle.State.ENDED)


## The weaker of `a` and `b` by rule 18: lower importance, then quieter, then older; among Critical
## sounds the older. `a` may be null.
func _weaker(a: SoundHandle, b: SoundHandle) -> SoundHandle:
	if a == null:
		return b
	if a._def.importance != b._def.importance:
		return a if a._def.importance < b._def.importance else b
	if a._def.importance != SoundKinds.Importance.CRITICAL and a._loudness != b._loudness:
		return a if a._loudness < b._loudness else b
	return a if a._order < b._order else b


## True when `incoming` displaces `weakest` (rule 18).
func _beats(incoming: SoundHandle, weakest: SoundHandle) -> bool:
	if incoming._def.importance != weakest._def.importance:
		return incoming._def.importance > weakest._def.importance
	return incoming._loudness > weakest._loudness


## Rule 18's shares: 0 counted (Ambience, Effects, Voices), 1 Interface, 2 Music.
func _share_of(group: SoundKinds.Group) -> int:
	match group:
		SoundKinds.Group.INTERFACE:
			return 1
		SoundKinds.Group.MUSIC:
			return 2
		_:
			return 0


## How many of a share may play: the counted share keeps `critical_reserve` for Critical sounds.
func _share_cap(share: int, critical: bool) -> int:
	match share:
		1:
			return _knobs.interface_voices
		2:
			return _knobs.music_voices
		_:
			return _knobs.max_voices if critical else _knobs.max_voices - _knobs.critical_reserve


## Stops `handle`: a pending start Ends now with no call; a voice fades, then Ends (Decision 5).
func _stop(handle: SoundHandle, source_gone: bool) -> void:
	_forget_loop(handle)
	var at: int = _queue.pending.find(handle)
	if at >= 0:
		_queue.pending.remove_at(at)
		handle._state = SoundHandle.State.ENDED
	elif handle._voice != _NO_VOICE and handle._state != SoundHandle.State.FADING:
		_fade(handle, _knobs.unload_fade if source_gone else _knobs.steal_fade, SoundHandle.State.ENDED)
	elif handle._state == SoundHandle.State.SLEEPING:
		_sleeping.erase(handle)
		handle._state = SoundHandle.State.ENDED


## Moves a Placed sound's source; ignored for other placements.
func _place(handle: SoundHandle, position: Vector3) -> void:
	if handle._def != null and handle._def.placement == SoundKinds.Placement.PLACED:
		handle._position = position


## Loads every definition's takes once; a missing take is dropped with one warn, and a definition
## left with none is removed, so it is rule 1's unknown name (Decision 13). Run from `_ready`, or
## at the first request when Sound has no tree (unit tests).
func _load_takes() -> void:
	if _takes_loaded:
		return
	_takes_loaded = true
	var emptied: Array[StringName] = []
	for sound_name: StringName in _defs:
		var loaded: Array[AudioStream] = []
		for path: String in _defs[sound_name].takes:
			var stream: AudioStream = _takes.load_take(path)
			if stream == null:
				_log.warn(_TAG, "take %s of %s is missing; dropped" % [path, sound_name])
			else:
				loaded.append(stream)
		if loaded.is_empty():
			emptied.append(sound_name)
		else:
			_streams[sound_name] = loaded
	for sound_name: StringName in emptied:
		_defs.erase(sound_name)


## Rule 15: a take at random, never the last one again.
func _pick_take(sound_name: StringName, count: int) -> int:
	if count <= 1:
		return 0
	var last: int = _last_take.get(sound_name, -1)
	var pick: int = _chance.next_int(0, count - 2 if last >= 0 else count - 1)
	if last >= 0 and pick >= last:
		pick += 1
	_last_take[sound_name] = pick
	return pick


## A uniform draw from -`width` to +`width` (rule 15).
func _spread(width: float) -> float:
	return (2.0 * _chance.next_float() - 1.0) * width


## Formula 6 without the sliders (rule 18), unblocked and before lowering, at the call.
func _loudness(handle: SoundHandle) -> float:
	var near_gain: float = 1.0
	if handle._def.placement == SoundKinds.Placement.PLACED:
		var profile: SoundProfile = _profiles.get(handle._def.profile)
		if profile != null:
			var d: float = _listener.listener_transform().origin.distance_to(handle._position)
			near_gain = SoundFormulas.distance_gain(d, profile.near, profile.far, _knobs.falloff_power)
	return SoundFormulas.voice_gain(handle._def.level_db, handle._take_db, 0.0, 0.0, 0.0, near_gain, 1.0, 1.0)


## Reckons a voice's place (Decision 8), ends a single at its end, wraps a loop, runs a fade.
func _advance(handle: SoundHandle, step: float) -> void:
	handle._place_s += step * handle._pitch
	if handle._state == SoundHandle.State.FADING:
		handle._fade_left -= step
		if handle._fade_left <= 0.0:
			_output.halt(handle._voice)
			_free_voice(handle)
			handle._state = handle._after_fade
			if handle._state == SoundHandle.State.SLEEPING:
				_sleeping.append(handle)
			else:
				_forget_loop(handle)
			return
		_output.set_gain(handle._voice, handle._gain * handle._fade_left / handle._fade_total)
	if handle._def.loop:
		if handle._length_s > 0.0 and handle._place_s >= handle._length_s:
			handle._place_s = fmod(handle._place_s, handle._length_s)
	elif handle._place_s >= handle._length_s - END_SLACK_S:
		_free_voice(handle)
		handle._state = SoundHandle.State.ENDED
		_forget_loop(handle)


## Starts a pending start on the free voice ended longest ago (Decision 8).
func _start(handle: SoundHandle) -> void:
	var voice: int = _take_voice()
	if voice == _NO_VOICE:
		_halt_oldest_fading()
		voice = _take_voice()
	if voice == _NO_VOICE:
		_log.fault(_TAG, "no voice free to start %s" % handle._def.id)
		_drop_pending(handle)
		return
	_voice_owner[voice] = handle
	handle._voice = voice
	handle._place_s = handle._from
	handle._gain = handle._loudness
	_output.start(voice, handle._stream, handle._from, handle._pitch, handle._gain, handle._lean, false)


## A pending start that will never take a voice: a single Ends, a loop sleeps (Decision 5).
func _drop_pending(handle: SoundHandle) -> void:
	if handle._def.loop:
		handle._state = SoundHandle.State.SLEEPING
		_sleeping.append(handle)
	else:
		handle._state = SoundHandle.State.ENDED
		_forget_loop(handle)


## Fades `handle`'s voice over `seconds`, then puts it in `after`.
func _fade(handle: SoundHandle, seconds: float, after: SoundHandle.State) -> void:
	handle._state = SoundHandle.State.FADING
	handle._fade_total = maxf(seconds, END_SLACK_S)
	handle._fade_left = handle._fade_total
	handle._after_fade = after


func _halt_oldest_fading() -> void:
	var oldest: SoundHandle = null
	for handle: SoundHandle in _voice_owner:
		if handle != null and handle._state == SoundHandle.State.FADING:
			if oldest == null or handle._order < oldest._order:
				oldest = handle
	if oldest != null:
		_output.halt(oldest._voice)
		_free_voice(oldest)
		oldest._state = oldest._after_fade
		if oldest._state == SoundHandle.State.SLEEPING:
			_sleeping.append(oldest)


func _take_voice() -> int:
	if _free_count == 0:
		return _NO_VOICE
	var voice: int = _free_ring[_free_head]
	_free_head = (_free_head + 1) % _free_ring.size()
	_free_count -= 1
	return voice


func _free_voice(handle: SoundHandle) -> void:
	_voice_owner[handle._voice] = null
	_free_ring[(_free_head + _free_count) % _free_ring.size()] = handle._voice
	_free_count += 1
	handle._voice = _NO_VOICE


func _loop_of(def: SoundDef, source_key: StringName) -> SoundHandle:
	if not def.loop or source_key == &"" or not _loops.has(def.id):
		return null
	return _loops[def.id].get(source_key) as SoundHandle


func _remember_loop(handle: SoundHandle) -> void:
	if not handle._def.loop or handle._source_key == &"":
		return
	if not _loops.has(handle._def.id):
		_loops[handle._def.id] = {}
	_loops[handle._def.id][handle._source_key] = handle


func _forget_loop(handle: SoundHandle) -> void:
	if handle._def == null or not handle._def.loop or not _loops.has(handle._def.id):
		return
	var by_source: Dictionary = _loops[handle._def.id]
	if by_source.get(handle._source_key) == handle:
		by_source.erase(handle._source_key)

## System 36, Sound playback and mix (design/gdd/sound-playback-and-mix.md; ADR-0012). Built by App
## at stage 10: `setup`, then added under App (AudioRoot). Holds every rule and touches no engine
## audio API: each step it pushes what each voice should be to its `VoiceOutput` (Decision 4).
## Built so far: asking by name with the GDD's outcomes in order (rules 1, 1a; story 005), and
## same-frame starts with pending starts ranked by rule 18 (rule 27; story 006); the five groups'
## gains and step 0 (rules 3, 4; story 008); the fade spare and sleeping loops' rechecks and
## wakes (rule 18; story 009); holds and resumes on three clocks, and rule 7's refusal (rules 6,
## 7; story 010); takes never twice running and spreads, read back from `levels()` (rule 15;
## story 012); `min_gap` and `max_instances` by name and one Voices line per speaker (rules 16,
## 17; story 013); music cut under a Stopped level outside the no-world modes (rule 9; story 011);
## Slot and Party leans, distance with a moving source and loops that sleep beyond `far` (rules 10,
## 11, 13; story 022); walls, one ray at a Placed start and rechecks within `wall_rays_max` (rule 12;
## story 023; story 024's bounds); the one Room bus and sends (rule 14; story 025); sources that go
## away and leaving a place (rule 26; story 026); `follows_world_speed` and standstill (rule 8;
## story 030).
class_name Sound
extends Node

## Rule 1a's range of a request's `pitch` (GDD rule 1a: 0.5 is an octave down, 2.0 an octave up).
const PITCH_LOWEST: float = 0.5
## See `PITCH_LOWEST`.
const PITCH_HIGHEST: float = 2.0
## A reckoned place this close to a take's end counts as the end (float sums of frame steps).
const END_SLACK_S: float = 0.000001

## Rule 14: where an echo's `wet_db` ends in Open air (the GDD's figure, not a tuning knob).
const ROOM_OPEN_AIR_DB: float = -60.0
## The engine reverb's own pre-delay in ms, passed when a room row sets none (Decision 11: other
## settings at the engine's defaults).
const ROOM_DEFAULT_PREDELAY_MS: float = 150.0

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
## Rule 16: each name's last start, on its own clock's time. Cleared on `area_left` (story 026).
var _last_start: Dictionary[StringName, float] = {}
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
var _pending_options: SoundOptions = null
var _recheck_left: float = 0.0
## Each group's slider gain times Master's (formula 1), indexed by `SoundKinds.Group`; 1 until the
## first `set_options` reaches a step.
var _group_gain: PackedFloat32Array = PackedFloat32Array()
## `TopState.base_mode_id` of the last recorded `top_changed`; `&""` (no world) before the first.
var _base_mode: StringName = &""
## Rule 9's cut as it stands, in dB: moves toward `held_music_cut` or 0 on the interface clock.
var _held_music_db: float = 0.0
## Rule 23's focus flag as last recorded (`focus_lost` / `focus_regained`); the gain it drives is a
## later story's.
var _focused: bool = true
## Rule 26: `area_left` was recorded and the next step has not yet ended the place's sounds.
var _area_left_recorded: bool = false
## `_held_music_db` as a linear gain, applied to the Music group only.
var _music_cut_gain: float = 1.0
## Formula 5's `duck_db` as it stands (0 to the deepest depth), worked out once a frame in `present`.
var _duck_db: float = 0.0
## Rule 23: the Mono option as last applied, and `mute_in_background`.
var _mono: bool = false
var _mute_in_background: bool = false
## Rule 23's focus gain, 1 to 0 over `focus_fade` while the window is away and muting is on.
var _focus_gain: float = 1.0
## The handles behind this frame's announcements, same order as the queue's `announcements`.
var _announced: Array[SoundHandle] = []
## `_duck_db` as a linear gain, applied to sounds of importance 1 or 2 outside Interface (rule 19).
var _duck_gain: float = 1.0
## The interface clock summed over Sound's own steps, for rechecks (rule 12, rule 18).
var _now: float = 0.0
## How many sleeping loops were tried for waking so far (story 024 reads it).
var _sleeping_checks: int = 0
## Reused by every wall ray (ADR-0010: caller-owned, never made per call).
var _ray_hit: RayHit = RayHit.new()
## Rule 14: the room in force (null: Open air or a room with no echo) and the three values as they
## stand, moving in a straight line from `_room_from` to `_room_to` as `_room_t` goes 0 to 1.
var _room_target: SoundRoom = null
var _room_from: Vector3 = Vector3(ROOM_OPEN_AIR_DB, 0.0, 0.0)
var _room_to: Vector3 = Vector3(ROOM_OPEN_AIR_DB, 0.0, 0.0)
var _room_now: Vector3 = Vector3(ROOM_OPEN_AIR_DB, 0.0, 0.0)
var _room_t: float = 1.0
var _room_snap: bool = false
var _room_pushed: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 0.0, ROOM_DEFAULT_PREDELAY_MS])
var _room_reported: Dictionary[StringName, bool] = {}
## True while the echo is above Open air's floor, so sounds that take room sound feed it.
var _room_active: bool = false
## The Room bus's Stopped hold gain, 1 to 0 over `hold_fade`; the tail is dropped once it is 0.
var _room_hold: float = 1.0
var _room_tail_dropped: bool = false
var _room_gain_pushed: float = 1.0
var _stopped: bool = false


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
	_group_gain.resize(SoundKinds.Group.size())
	_group_gain.fill(1.0)
	_recheck_left = knobs.recheck_time


func _ready() -> void:
	_load_takes()
	_output.attach(self)


## Connected by App to `ModeRequests.top_changed` (ADR-0012 Decision 9): records only the top's
## base mode. Sound keeps no copy of the mode stack.
func _on_top_changed(top: TopState) -> void:
	_base_mode = top.base_mode_id


## Connected by App to `InputActions.focus_lost` (ADR-0012 Decision 15): only records the flag.
func _on_focus_lost() -> void:
	_focused = false


## Connected by App to `InputActions.focus_regained`: only records the flag.
func _on_focus_regained() -> void:
	_focused = true


## Rule 26's "leave the place", for `WorldStructure.area_left` (its wire row waits for the world
## structure epic, Decision 15): only records; the next step ends the place's sounds
## (`_leave_place`, Decision 14).
func _on_area_left(_place_name: StringName) -> void:
	_area_left_recorded = true


## True while the window is recorded as focused (the default before any focus signal).
func has_focus_recorded() -> bool:
	return _focused


## True from `_on_area_left` until the next step has ended the old place's sounds.
func area_left_recorded() -> bool:
	return _area_left_recorded


## True while options were handed and no step has applied them yet.
func options_pending() -> bool:
	return _pending_options != null


## The base mode last recorded from `top_changed`; `&""` before the first.
func base_mode_recorded() -> StringName:
	return _base_mode


## The chance source Sound was set up with (the `sound.takes` presentation stream in the game).
func chance_source() -> ChanceSource:
	return _chance


## ADR-0012 Decision 15's first two steps, then App's list does the rest in reverse build order:
## drops every incoming connection, clears the queue, the voices and the loops. The output then
## halts and frees the players (`EngineVoiceOutput.teardown`) and the pool removes its buses.
## Safe to call twice.
func teardown() -> void:
	for connection: Dictionary in get_incoming_connections():
		var source: Signal = connection["signal"]
		var handler: Callable = connection["callable"]
		if source.is_connected(handler):
			source.disconnect(handler)
	if _queue != null:
		_queue.pending.clear()
		_queue.announcements.clear()
	_announced.clear()
	_voice_owner.fill(null)
	_sleeping.clear()
	_loops.clear()
	_pending_options = null


## The game's `SoundRequests`, the `SoundRequestQueue` Sound owns.
func requests() -> SoundRequests:
	return _queue


## Called only by App's `OptionsHandout` (ADR-0015 Decision 8): once at the end of Boot stage 10,
## then on each change. Only stores; the next `present` applies it. No signal, no engine call.
func set_options(options: SoundOptions) -> void:
	_pending_options = options


## Sound's step in f6_present, after HUD and Combat presentation (ADR-0004 Decision 2): applies
## stored options, reckons each voice's place, ends singles at their end, finishes fades, starts
## this frame's pending starts in call order (rule 27), tries the sleeping loops every
## `recheck_time` (rule 18), then emits the announcement burst.
func present(clocks: ClockView) -> void:
	if _pending_options != null:
		_apply_options(_pending_options)
		_pending_options = null
	if _area_left_recorded:
		_area_left_recorded = false
		_leave_place()
	var step: float = clocks.interface_step()
	_now += step
	_step_music_cut(step)
	_step_duck(step)
	_step_focus(step)
	_step_room(step)
	for voice: int in _voice_owner.size():
		var handle: SoundHandle = _voice_owner[voice]
		if handle != null:
			_advance(handle, step)
	_recheck_walls()
	for handle: SoundHandle in _queue.pending:
		_start(handle)
	_queue.pending.clear()
	_recheck(step)
	_mark_heard()
	_queue.emit_burst()
	_announced.clear()


## How many times a sleeping loop was tried for waking (its distance looked at) so far. For tests
## of rule 18's bound: each loop at most once per `recheck_time`.
func sleeping_checks() -> int:
	return _sleeping_checks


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
		row.pitch = handle._pitch_out if handle != null else 1.0
		row.place_s = handle._place_s if handle != null else 0.0
		row.take = handle._take if handle != null else 0
		row.take_db = handle._take_db if handle != null else 0.0
		row.is_held = handle != null and handle._state == SoundHandle.State.HELD
		row.blocked = handle != null and handle._blocked
		row.to_room = handle != null and handle._to_room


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
	if _clock_held(_clock_for(def, request.performer)):
		_log.fault(_TAG, "%s asked for while its clock is stopped; refused (rule 7)" % sound_name)
		return SoundHandle.new(SoundHandle.State.REFUSED, &"clock_stopped")
	var same_loop: SoundHandle = _loop_of(def, request.source_key)
	if same_loop != null:
		return same_loop
	var takes: Array = _streams[sound_name]
	var take_at: int = _pick_take(sound_name, takes.size())
	var take: AudioStream = takes[take_at]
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
	handle._take = take_at
	handle._length_s = length_s
	handle._from = from
	handle._pitch = pitch
	handle._take_db = _spread(def.level_spread) if def.level_spread > 0.0 else 0.0
	handle._source_key = request.source_key
	handle._performer = request.performer
	handle._slot = request.slot
	handle._position = request.position
	handle._loudness = _loudness(handle)
	handle._order = _next_order
	_next_order += 1
	if _beyond_far(handle):
		if def.loop:
			_remember_loop(handle)
			_commit_take(handle)
			handle._state = SoundHandle.State.SLEEPING
			_sleeping.append(handle)
		else:
			handle._state = SoundHandle.State.REFUSED
			handle._refusal = &"beyond_far"
		return handle
	if _group_gain[def.group] == 0.0:
		if not _inside_gap(def):
			_announce(handle)
		if def.loop:
			_remember_loop(handle)
			_commit_take(handle)
			handle._state = SoundHandle.State.SLEEPING
			_sleeping.append(handle)
		else:
			handle._state = SoundHandle.State.REFUSED
			handle._refusal = &"volume_zero"
		return handle
	if _inside_gap(def):
		handle._state = SoundHandle.State.REFUSED
		handle._refusal = &"min_gap"
		return handle
	_announce(handle)
	var line: SoundHandle = _line_of(def, request.source_key)
	if line != null:
		if line._def.importance > def.importance:
			handle._state = SoundHandle.State.REFUSED
			handle._refusal = &"line_taken"
			return handle
		_stop(line, false)
	_limit_instances(def)
	_remember_loop(handle)
	if not _admit(handle):
		if def.loop:
			_commit_take(handle)
			handle._state = SoundHandle.State.SLEEPING
			_sleeping.append(handle)
		else:
			handle._state = SoundHandle.State.REFUSED
			handle._refusal = &"no_voice"
		return handle
	_commit_take(handle)
	_last_start[def.id] = _clock_time(def.clock)
	_queue.pending.append(handle)
	return handle


## Rule 16: true when `def`'s last start is less than its `min_gap` ago on its own clock. Dropped
## and not reported (Decision 5).
func _inside_gap(def: SoundDef) -> bool:
	if def.min_gap <= 0.0 or not _last_start.has(def.id):
		return false
	return _clock_time(def.clock) - _last_start[def.id] < def.min_gap - END_SLACK_S


## Rule 17: the Voices line a speaker (`source_key`) has playing or pending, not fading; null when
## none, when `def` is not in Voices, or when the request names no speaker.
func _line_of(def: SoundDef, source_key: StringName) -> SoundHandle:
	if def.group != SoundKinds.Group.VOICES or source_key == &"":
		return null
	for live: SoundHandle in _voice_owner:
		if live != null and live._state != SoundHandle.State.FADING and _is_line(live, source_key):
			return live
	for pending: SoundHandle in _queue.pending:
		if _is_line(pending, source_key):
			return pending
	return null


func _is_line(handle: SoundHandle, source_key: StringName) -> bool:
	return handle._def.group == SoundKinds.Group.VOICES and handle._source_key == source_key


## Rule 16: while `def`'s name has `max_instances` heard or pending (not fading), its oldest is
## stopped: a voice fades over `steal_fade`, a pending start Ends now.
func _limit_instances(def: SoundDef) -> void:
	var count: int = _instances_of(def.id)
	while count >= def.max_instances:
		var oldest: SoundHandle = _instances_of_oldest(def.id)
		if oldest == null:
			return
		_stop(oldest, false)
		count -= 1


func _instances_of(sound_name: StringName) -> int:
	var count: int = 0
	for live: SoundHandle in _voice_owner:
		if live != null and live._state != SoundHandle.State.FADING and live._def.id == sound_name:
			count += 1
	for pending: SoundHandle in _queue.pending:
		if pending._def.id == sound_name:
			count += 1
	return count


func _instances_of_oldest(sound_name: StringName) -> SoundHandle:
	var oldest: SoundHandle = null
	for live: SoundHandle in _voice_owner:
		if live != null and live._state != SoundHandle.State.FADING and live._def.id == sound_name:
			if oldest == null or live._order < oldest._order:
				oldest = live
	for pending: SoundHandle in _queue.pending:
		if pending._def.id == sound_name and (oldest == null or pending._order < oldest._order):
			oldest = pending
	return oldest


## The time of `clock` now, for rule 16's gap.
func _clock_time(clock: SoundKinds.Clock) -> float:
	match clock:
		SoundKinds.Clock.WORLD:
			return _clocks.world_time()
		SoundKinds.Clock.STAGE:
			return _clocks.stage_time()
		_:
			return _clocks.interface_time()


## Rule 18 at the call: counts the share's live voices (not fading) and pending starts; when full,
## the new sound displaces the weakest if it is more important, or as important and louder; a
## Critical sound is never refused. A pending start's loudness is its own at the call, unblocked
## (Decision 5). A displaced live voice moves to the fade spare (`_keep_fade_spare`).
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
		_keep_fade_spare()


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
		_keep_fade_spare()
	elif handle._state == SoundHandle.State.SLEEPING:
		_sleeping.erase(handle)
		handle._state = SoundHandle.State.ENDED


## Rule 26 and Decision 14, the step after `area_left`: every world and stage sound ends at once,
## held, fading and pending ones included (a halt from silence is never heard); sleeping ones are
## forgotten; `min_gap`'s per-name starts and the one-loop-per-source table lose the old place.
## Interface sounds play on. `max_instances` counts live voices, so it starts again from none.
func _leave_place() -> void:
	for voice: int in _voice_owner.size():
		var handle: SoundHandle = _voice_owner[voice]
		if handle != null and _clock_of(handle) != SoundKinds.Clock.INTERFACE:
			_output.halt(voice)
			_free_voice(handle)
			_end_now(handle)
	var at: int = _queue.pending.size() - 1
	while at >= 0:
		if _clock_of(_queue.pending[at]) != SoundKinds.Clock.INTERFACE:
			_end_now(_queue.pending[at])
			_queue.pending.remove_at(at)
		at -= 1
	at = _sleeping.size() - 1
	while at >= 0:
		if _clock_of(_sleeping[at]) != SoundKinds.Clock.INTERFACE:
			_end_now(_sleeping[at])
			_sleeping.remove_at(at)
		at -= 1
	_last_start.clear()


func _end_now(handle: SoundHandle) -> void:
	handle._state = SoundHandle.State.ENDED
	_forget_loop(handle)


## The clock `handle` plays on now, decided each frame (rule 6; ADR-0012 Decision 6 and its
## 2026-12-13 note): its definition's, except that a world-clock voice asked as a `performer` is on
## the stage clock while the level in force is not Running.
func _clock_of(handle: SoundHandle) -> SoundKinds.Clock:
	return _clock_for(handle._def, handle._performer)


## `_clock_of`'s rule for a definition and a request's `performer`, also used by `_answer`'s rule 7
## check before the handle is made. `performer` has no effect on interface or stage definitions.
func _clock_for(def: SoundDef, performer: bool) -> SoundKinds.Clock:
	if performer and def.clock == SoundKinds.Clock.WORLD \
			and _clocks.level_in_force() != ClockView.Level.RUNNING:
		return SoundKinds.Clock.STAGE
	return def.clock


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


## Rule 15: a take at random from the `sound.takes` stream, never the last one heard again. Not
## recorded as the last until the answer is not Refused (`_commit_take`).
func _pick_take(sound_name: StringName, count: int) -> int:
	if count <= 1:
		return 0
	var last: int = _last_take.get(sound_name, -1)
	var pick: int = _chance.next_int(0, count - 2 if last >= 0 else count - 1)
	if last >= 0 and pick >= last:
		pick += 1
	return pick


## Records `handle`'s take as its name's last, once the answer is Playing or Sleeping (rule 15).
func _commit_take(handle: SoundHandle) -> void:
	_last_take[handle._def.id] = handle._take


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


## Reckons a voice's place on the interface clock x pitch x its speed (rule 8) while it is not
## paused (Decision 8),
## ends a single at its end, wraps a loop, runs a fade, a hold and a wake. A voice Fading out keeps
## fading on the interface clock and is never held (Decision 6; States).
func _advance(handle: SoundHandle, step: float) -> void:
	if handle._state == SoundHandle.State.FADING:
		if not handle._paused:
			handle._place_s += step * handle._pitch * _speed_of(handle)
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
		_output.set_gain(handle._voice, handle._gain * _focus_gain * handle._fade_left / handle._fade_total)
	else:
		if handle._def.loop and _group_gain[handle._def.group] == 0.0:
			_sleep_now(handle)
			return
		if handle._def.placement == SoundKinds.Placement.PLACED:
			if handle._def.loop and _beyond_far(handle):
				_sleep_now(handle)
				return
			handle._loudness = _loudness(handle)
			_step_blocked(handle, step)
		var held: bool = _clock_held(_clock_of(handle))
		var hold_step: float = step / maxf(_knobs.hold_fade, END_SLACK_S)
		if held:
			handle._state = SoundHandle.State.HELD
			handle._hold_gain = maxf(handle._hold_gain - hold_step, 0.0)
		else:
			handle._state = SoundHandle.State.PLAYING
			handle._hold_gain = minf(handle._hold_gain + hold_step, 1.0)
		var speed: float = _speed_of(handle)
		_write_paused(handle, (held and handle._hold_gain == 0.0) or (speed <= 0.0 and not held))
		if speed > 0.0:
			_push_pitch(handle, speed)
		_update_send(handle)
		if handle._paused:
			return
		handle._place_s += step * handle._pitch * speed
		var target: float = handle._loudness * _mix_gain(handle._def.group) * _duck_of(handle) \
				* handle._hold_gain * db_to_linear(handle._blocked_db)
		if handle._wake_left > 0.0:
			handle._wake_left = maxf(handle._wake_left - step, 0.0)
			target *= 1.0 - handle._wake_left / handle._wake_total
		if target != handle._gain:
			handle._gain = target
			_output.set_gain(handle._voice, target)
		var lean: float = _lean_of(handle)
		if lean != handle._lean:
			handle._lean = lean
			_output.set_lean(handle._voice, lean)
	if handle._paused:
		return
	if handle._def.loop:
		if handle._length_s > 0.0 and handle._place_s >= handle._length_s:
			handle._place_s = fmod(handle._place_s, handle._length_s)
	elif handle._place_s >= handle._length_s - END_SLACK_S:
		_free_voice(handle)
		handle._state = SoundHandle.State.ENDED
		_forget_loop(handle)


## Rule 6 and Decision 6: world is held while `world_running()` is false, stage while the level in
## force is Stopped, interface never.
func _clock_held(clock: SoundKinds.Clock) -> bool:
	match clock:
		SoundKinds.Clock.WORLD:
			return not _clocks.world_running()
		SoundKinds.Clock.STAGE:
			return _clocks.level_in_force() == ClockView.Level.STOPPED
		_:
			return false


## Rule 8 and Decision 7: a voice on the world clock whose definition states `follows_world_speed`
## goes at `world_speed()`; every other voice at 1. 0 means it stands still (a pause, not a hold).
func _speed_of(handle: SoundHandle) -> float:
	if handle._def.follows_world_speed and _clock_of(handle) == SoundKinds.Clock.WORLD:
		return _clocks.world_speed()
	return 1.0


## Decision 7: pushes `pitch x speed` when it changed; `speed` is above 0 (the engine refuses a
## `pitch_scale` of 0, so speed 0 is the pause instead).
func _push_pitch(handle: SoundHandle, speed: float) -> void:
	var pitch: float = handle._pitch * speed
	if pitch != handle._pitch_out:
		handle._pitch_out = pitch
		_output.set_pitch(handle._voice, pitch)


## The pitch a voice starts at, and its standstill from the start when its speed is 0 (rule 8).
func _start_pitch(handle: SoundHandle) -> float:
	var speed: float = _speed_of(handle)
	handle._pitch_out = handle._pitch * speed if speed > 0.0 else handle._pitch
	return handle._pitch_out


## The one writer of a voice's pause: `stream_paused = held OR standing_still` (Decision 6 and 7):
## held once the hold gain is 0, standing still while a following voice's speed is 0. Writes only
## on change.
func _write_paused(handle: SoundHandle, paused: bool) -> void:
	if paused != handle._paused:
		handle._paused = paused
		_output.set_paused(handle._voice, paused)


## Rule 9: while the level in force is Stopped and the recorded base mode is not a no-world mode
## (an empty one counts as no-world), the cut moves toward `held_music_cut` at the rate that
## reaches it in `duck_attack`; otherwise back toward 0 at the rate that lifts it in `duck_release`.
func _step_music_cut(step: float) -> void:
	var cutting: bool = _clocks.level_in_force() == ClockView.Level.STOPPED \
			and _base_mode != &"" and not _knobs.no_world_modes.has(_base_mode)
	var target: float = _knobs.held_music_cut if cutting else 0.0
	if _held_music_db == target:
		return
	var depth: float = absf(_knobs.held_music_cut)
	if target < _held_music_db:
		_held_music_db = maxf(target, _held_music_db - depth * step / maxf(_knobs.duck_attack, END_SLACK_S))
	else:
		_held_music_db = minf(target, _held_music_db + depth * step / maxf(_knobs.duck_release, END_SLACK_S))
	_music_cut_gain = db_to_linear(_held_music_db)


## Rule 23: the focus gain moves to 0 while the window is away and `mute_in_background` is on, else
## to 1, over `focus_fade` on the interface clock. The Room bus follows it. Places go on meanwhile.
func _step_focus(step: float) -> void:
	var target: float = 0.0 if (not _focused and _mute_in_background) else 1.0
	if _focus_gain == target:
		return
	var move: float = step / maxf(_knobs.focus_fade, END_SLACK_S)
	_focus_gain = maxf(target, _focus_gain - move) if target < _focus_gain else minf(target, _focus_gain + move)


## Rules 10, 13, 23 and formulas 2 and 4: a voice's lean. 0 in Mono, for Flat and for Party; a Slot
## sound leans by formula 2 and a Placed sound by `sin(angle) x pan_width`.
func _lean_of(handle: SoundHandle) -> float:
	if _mono:
		return 0.0
	if handle._def.placement == SoundKinds.Placement.SLOT:
		return SoundFormulas.slot_pan(handle._slot, _party_size, _knobs.party_pan_width)
	if handle._def.placement != SoundKinds.Placement.PLACED:
		return 0.0
	var angle: float = SoundFormulas.angle_deg(_listener.listener_transform(), handle._position)
	return SoundFormulas.pan(angle, _knobs.pan_width)


## Rule 21: queues the announcement of a Tell-or-above request that passed rules 1, 7, 11 and 16.
## `heard` is settled in this frame's step (`_mark_heard`).
func _announce(handle: SoundHandle) -> void:
	var def: SoundDef = handle._def
	if def.importance < SoundKinds.Importance.TELL:
		return
	var announced: SoundAnnouncement = SoundAnnouncement.new()
	announced.sound_name = def.id
	announced.caption_key = def.caption_key
	announced.importance = def.importance
	announced.group = def.group
	announced.placement = def.placement
	announced.source_key = handle._source_key
	announced.slot = handle._slot if def.placement == SoundKinds.Placement.SLOT else 0
	if def.placement == SoundKinds.Placement.PLACED:
		announced.angle_deg = SoundFormulas.angle_deg(_listener.listener_transform(), handle._position)
	announced.ear_gain = handle._loudness
	_queue.announcements.append(announced)
	_announced.append(handle)


## Rule 21: `heard` is true only when the sound took a voice and plays, its group and Master are
## above step 0, a device is present, and the window is not muted in the background.
func _mark_heard() -> void:
	var muted: bool = _mute_in_background and not _focused
	for at: int in _announced.size():
		var handle: SoundHandle = _announced[at]
		_queue.announcements[at].heard = handle._voice != _NO_VOICE \
				and handle._state == SoundHandle.State.PLAYING \
				and _group_gain[handle._def.group] > 0.0 and _output.has_device() and not muted


## Rule 11: true when a Placed sound is at or beyond its profile's `far` from the listener.
func _beyond_far(handle: SoundHandle) -> bool:
	if handle._def.placement != SoundKinds.Placement.PLACED:
		return false
	var profile: SoundProfile = _profiles.get(handle._def.profile)
	if profile == null:
		return false
	return _listener.listener_transform().origin.distance_to(handle._position) >= profile.far


## Formula 5, once a frame: the deepest `duck_depth` among the sounds Playing (or about to start
## this frame) of importance 3 or more in any group whose `ear_gain` is at or above
## `duck_gain_floor`; 0 when none. Depths are never added. The value moves at a steady rate on the
## interface clock: down at the rate that reaches the deepest depth in `duck_attack`, back up at the
## rate that lifts it in `duck_release`.
func _step_duck(step: float) -> void:
	var target: float = 0.0
	for handle: SoundHandle in _voice_owner:
		if handle != null and handle._state == SoundHandle.State.PLAYING:
			target = minf(target, _duck_depth_of(handle))
	for handle: SoundHandle in _queue.pending:
		target = minf(target, _duck_depth_of(handle))
	if _duck_db == target:
		return
	var deepest: float = absf(minf(minf(_knobs.duck_depth_tell, _knobs.duck_depth_signature), _knobs.duck_depth_critical))
	if target < _duck_db:
		_duck_db = maxf(target, _duck_db - deepest * step / maxf(_knobs.duck_attack, END_SLACK_S))
	else:
		_duck_db = minf(target, _duck_db + deepest * step / maxf(_knobs.duck_release, END_SLACK_S))
	_duck_gain = db_to_linear(_duck_db)


## The depth in dB `handle` asks for: 0 under Tell, or under `duck_gain_floor` at the ear.
func _duck_depth_of(handle: SoundHandle) -> float:
	var importance: SoundKinds.Importance = handle._def.importance
	if importance < SoundKinds.Importance.TELL or _ear_gain(handle) < _knobs.duck_gain_floor:
		return 0.0
	match importance:
		SoundKinds.Importance.CRITICAL:
			return _knobs.duck_depth_critical
		SoundKinds.Importance.SIGNATURE:
			return _knobs.duck_depth_signature
		_:
			return _knobs.duck_depth_tell


## Formula 5's `ear_gain`: level, take and distance, before any lowering and before the sliders.
## A Placed sound's distance is taken now, from its current position.
func _ear_gain(handle: SoundHandle) -> float:
	if handle._def.placement == SoundKinds.Placement.PLACED:
		return _loudness(handle) * db_to_linear(handle._blocked_db)
	return handle._loudness


## Rule 19: the lowering that applies to `handle`: importance 1 or 2 and not Interface.
func _duck_of(handle: SoundHandle) -> float:
	if handle._def.importance <= SoundKinds.Importance.ACTION and handle._def.group != SoundKinds.Group.INTERFACE:
		return _duck_gain
	return 1.0


## A group's mix gain: its sliders (rules 3, 4) and, for Music, rule 9's cut.
func _mix_gain(group: SoundKinds.Group) -> float:
	if group == SoundKinds.Group.MUSIC:
		return _group_gain[group] * _music_cut_gain * _focus_gain
	return _group_gain[group] * _focus_gain


## Rules 3 and 4: each group's slider gain times Master's, from formula 1 (Decision 3).
func _apply_options(options: SoundOptions) -> void:
	var steps: int = _knobs.volume_steps
	var range_db: float = _knobs.slider_range_db
	var master: float = SoundFormulas.slider_gain(options.master_volume, steps, range_db)
	var effects: float = SoundFormulas.slider_gain(options.effects_volume, steps, range_db) * master
	_group_gain[SoundKinds.Group.MUSIC] = SoundFormulas.slider_gain(options.music_volume, steps, range_db) * master
	_group_gain[SoundKinds.Group.AMBIENCE] = effects
	_group_gain[SoundKinds.Group.EFFECTS] = effects
	_group_gain[SoundKinds.Group.VOICES] = SoundFormulas.slider_gain(options.voices_volume, steps, range_db) * master
	_group_gain[SoundKinds.Group.INTERFACE] = SoundFormulas.slider_gain(options.interface_volume, steps, range_db) * master
	_mute_in_background = options.mute_in_background
	var mono: bool = options.output_mode == SoundOptions.OutputMode.MONO
	if mono != _mono:
		_mono = mono
		_output.set_mono(mono)


## A live loop that sleeps now (its group or Master at step 0): halted, its voice freed (States).
func _sleep_now(handle: SoundHandle) -> void:
	_output.halt(handle._voice)
	_free_voice(handle)
	handle._state = SoundHandle.State.SLEEPING
	_sleeping.append(handle)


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
	handle._hold_gain = 1.0
	handle._lean = _lean_of(handle)
	_try_wall(handle, true)
	handle._gain = handle._loudness * _mix_gain(handle._def.group) * _duck_of(handle) * db_to_linear(handle._blocked_db)
	handle._to_room = _send_of(handle)
	_output.start(voice, handle._stream, handle._from, _start_pitch(handle), handle._gain, handle._lean, handle._to_room)
	_write_paused(handle, _speed_of(handle) <= 0.0)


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
		else:
			_forget_loop(oldest)


## Decision 8's fade spare: while more voices fade than `fade_spare_voices`, the oldest fading voice
## is halted at once (the engine's short ramp).
func _keep_fade_spare() -> void:
	var fading: int = 0
	for handle: SoundHandle in _voice_owner:
		if handle != null and handle._state == SoundHandle.State.FADING:
			fading += 1
	while fading > _knobs.fade_spare_voices:
		_halt_oldest_fading()
		fading -= 1


## Rule 18: every `recheck_time` on the interface clock each sleeping loop, oldest first, wakes when
## its group and Master are above step 0 and its share has room and a voice is free.
func _recheck(step: float) -> void:
	_recheck_left -= step
	if _recheck_left > 0.0:
		return
	_recheck_left = maxf(_recheck_left + _knobs.recheck_time, 0.0)
	if _recheck_left == 0.0:
		_recheck_left = _knobs.recheck_time
	var at: int = 0
	while at < _sleeping.size():
		var handle: SoundHandle = _sleeping[at]
		if _can_wake(handle):
			_sleeping.remove_at(at)
			_wake(handle)
		else:
			at += 1


func _can_wake(handle: SoundHandle) -> bool:
	_sleeping_checks += 1
	if _beyond_far(handle) or _free_count == 0 or _group_gain[handle._def.group] == 0.0 or _clock_held(_clock_of(handle)):
		return false
	var share: int = _share_of(handle._def.group)
	var count: int = 0
	for live: SoundHandle in _voice_owner:
		if live != null and live._state != SoundHandle.State.FADING and _share_of(live._def.group) == share:
			count += 1
	return count < _share_cap(share, handle._def.importance == SoundKinds.Importance.CRITICAL)


## A sleeping loop wakes on the free voice ended longest ago, from a random place drawn from the
## takes stream, rising from silence over `wake_fade` (States; Decision 8).
func _wake(handle: SoundHandle) -> void:
	var voice: int = _take_voice()
	_voice_owner[voice] = handle
	handle._voice = voice
	handle._state = SoundHandle.State.PLAYING
	handle._hold_gain = 1.0
	handle._place_s = _chance.next_float() * handle._length_s
	handle._wake_total = maxf(_knobs.wake_fade, END_SLACK_S)
	handle._wake_left = handle._wake_total
	handle._gain = 0.0
	handle._loudness = _loudness(handle)
	_try_wall(handle, true)
	handle._to_room = _send_of(handle)
	_output.start(voice, handle._stream, handle._place_s, _start_pitch(handle), 0.0, handle._lean, handle._to_room)
	_write_paused(handle, _speed_of(handle) <= 0.0)


func _take_voice() -> int:
	if _free_count == 0:
		return _NO_VOICE
	var voice: int = _free_ring[_free_head]
	_free_head = (_free_head + 1) % _free_ring.size()
	_free_count -= 1
	return voice


func _free_voice(handle: SoundHandle) -> void:
	_write_paused(handle, false)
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


## Rule 12: one world ray from the listener to a Placed sound's source with `MASK_WORLD`; any hit,
## NOT_LOADED included, is a wall. A sound that carries through walls is never tried. At a start
## (`jump`) the cut is taken at once; the next recheck falls due `recheck_time` later.
func _try_wall(handle: SoundHandle, jump: bool) -> void:
	var def: SoundDef = handle._def
	if def.placement != SoundKinds.Placement.PLACED or def.through_walls or _query == null:
		return
	handle._blocked = _query.ray(_listener.listener_transform().origin, handle._position,
			WorldQuery.MASK_WORLD, _ray_hit)
	handle._next_wall = _now + _knobs.recheck_time
	if jump:
		handle._blocked_db = _knobs.blocked_cut if handle._blocked else 0.0


## Rule 12 and Decision 10: at most `wall_rays_max` rechecks a frame, in the order they fell due,
## each Playing Placed sound at most once per `recheck_time`; none for a sleeping loop. A late
## recheck keeps its last answer meanwhile.
func _recheck_walls() -> void:
	for _ray: int in _knobs.wall_rays_max:
		var due: SoundHandle = null
		for handle: SoundHandle in _voice_owner:
			if handle == null or handle._state != SoundHandle.State.PLAYING or handle._next_wall > _now:
				continue
			if handle._def.placement != SoundKinds.Placement.PLACED or handle._def.through_walls:
				continue
			if due == null or handle._next_wall < due._next_wall:
				due = handle
		if due == null:
			return
		_try_wall(due, false)


## Rule 12: the cut moves in a straight line, reaching `blocked_cut` or 0 in `blocked_fade`.
func _step_blocked(handle: SoundHandle, step: float) -> void:
	var target: float = _knobs.blocked_cut if handle._blocked else 0.0
	if handle._blocked_db == target:
		return
	var move: float = absf(_knobs.blocked_cut) * step / maxf(_knobs.blocked_fade, END_SLACK_S)
	if target < handle._blocked_db:
		handle._blocked_db = maxf(target, handle._blocked_db - move)
	else:
		handle._blocked_db = minf(target, handle._blocked_db + move)


## Rule 14 (Decision 11): the room the listener is in, its three values moved in a straight line over
## `room_change_time`, the Room bus's hold, and the tail dropped once while Stopped. To or from Open
## air only `wet_db` moves (to or from -60 dB); the others change at once.
func _step_room(step: float) -> void:
	_stopped = _clocks.level_in_force() == ClockView.Level.STOPPED
	var room: SoundRoom = _room_in_force()
	if room != _room_target:
		_room_target = room
		_room_from = _room_now
		var from_open: bool = _room_now.x <= ROOM_OPEN_AIR_DB
		if room == null:
			_room_to = Vector3(ROOM_OPEN_AIR_DB, _room_now.y, _room_now.z)
			_room_snap = true
		else:
			_room_to = Vector3(room.wet_db, room.decay_s if room.decay_s_set else 0.0,
					room.damping if room.damping_set else 0.0)
			_room_snap = from_open
		_room_t = 0.0
	if _room_t < 1.0:
		_room_t = minf(_room_t + step / maxf(_knobs.room_change_time, END_SLACK_S), 1.0)
		if _room_t >= 1.0:
			_room_now = _room_to
		else:
			var along: Vector3 = _room_from.lerp(_room_to, _room_t)
			_room_now = Vector3(along.x, _room_to.y if _room_snap else along.y, _room_to.z if _room_snap else along.z)
	_room_active = _room_now.x > ROOM_OPEN_AIR_DB
	_push_room()
	_step_room_hold(step)


## The room sound in force: null for no id, an id the table does not hold (reported once), or a room
## with no echo.
func _room_in_force() -> SoundRoom:
	var id: StringName = _listener.room_sound_id()
	if id == &"":
		return null
	for room: SoundRoom in _rooms:
		if room.id == id:
			return room if room.wet_db_set else null
	if not _room_reported.has(id):
		_room_reported[id] = true
		_log.warn(_TAG, "no room sound is named %s; Open air is used" % id)
	return null


## Pushes the reverb's values when they changed: `wet` from `wet_db`, `room_size` from `decay_s`
## over `decay_full_s`, a room row's by-ear overrides replacing the worked values.
func _push_room() -> void:
	var wet: float = 0.0 if _room_now.x <= ROOM_OPEN_AIR_DB else db_to_linear(_room_now.x)
	var size: float = clampf(_room_now.y / maxf(_knobs.decay_full_s, END_SLACK_S), 0.0, 1.0)
	var damping: float = _room_now.z
	var predelay: float = ROOM_DEFAULT_PREDELAY_MS
	if _room_target != null and _room_active:
		wet = _room_target.reverb_wet if _room_target.reverb_wet_set else wet
		size = _room_target.reverb_room_size if _room_target.reverb_room_size_set else size
		predelay = _room_target.reverb_predelay_ms if _room_target.reverb_predelay_ms_set else predelay
	if wet == _room_pushed[0] and size == _room_pushed[1] and damping == _room_pushed[2] and predelay == _room_pushed[3]:
		return
	_room_pushed[0] = wet
	_room_pushed[1] = size
	_room_pushed[2] = damping
	_room_pushed[3] = predelay
	_output.set_room(wet, size, damping, predelay)


## The Room bus's gain is the Stopped hold times the focus gain; it steps to 0 over `hold_fade` while
## Stopped, then the reverb is replaced once (the tail goes), and it returns over `hold_fade`.
func _step_room_hold(step: float) -> void:
	var move: float = step / maxf(_knobs.hold_fade, END_SLACK_S)
	_room_hold = maxf(_room_hold - move, 0.0) if _stopped else minf(_room_hold + move, 1.0)
	var gain: float = _room_hold * _focus_gain
	if gain != _room_gain_pushed:
		_room_gain_pushed = gain
		_output.set_room_gain(gain)
	if _room_hold == 0.0 and not _room_tail_dropped:
		_room_tail_dropped = true
		_output.drop_room_tail()
	elif _room_hold > 0.0:
		_room_tail_dropped = false


## Decision 9's send: Room when the group takes room sound (not Interface, not Music) and the echo
## is on; interface-clock Voices go Dry while Stopped.
func _send_of(handle: SoundHandle) -> bool:
	var group: SoundKinds.Group = handle._def.group
	if not _room_active or group == SoundKinds.Group.INTERFACE or group == SoundKinds.Group.MUSIC:
		return false
	return not (group == SoundKinds.Group.VOICES and handle._def.clock == SoundKinds.Clock.INTERFACE and _stopped)


func _update_send(handle: SoundHandle) -> void:
	var to_room: bool = _send_of(handle)
	if to_room != handle._to_room:
		handle._to_room = to_room
		_output.set_to_room(handle._voice, to_room)

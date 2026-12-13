## Sound story 023 (TR-sound-008): a wall between a placed sound and the listener lowers it by
## `blocked_cut`, checked by one world ray at the start and then every `recheck_time`, at most
## `wall_rays_max` a frame (GDD rule 12; AC-16; ADR-0012 Decision 10).
extends "res://tests/support/test_case.gd"

const STEP: float = 0.01
const VOICES: int = 48
const LONG_S: float = 100.0
const DB_TOLERANCE: float = 0.05
const NAMES: Array[String] = ["test.w0", "test.w1", "test.w2", "test.w3"]


## A `FakeWorldQuery` that keeps where each ray ended and on which frame it was asked.
class LoggingQuery extends FakeWorldQuery:
	var ends: Array[Vector3] = []
	var frame_of: Array[int] = []
	var frame: int = 0

	func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool:
		ends.append(to)
		frame_of.append(frame)
		return super.ray(from, to, mask, out)


var _view: ClockView
var _source: ManualClockSource
var _out: RecordingVoiceOutput
var _listener: FakeListenerView
var _query: LoggingQuery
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


func _row(id: String, overrides: Dictionary) -> Dictionary:
	var row: Dictionary = {"min_gap": 0.0, "visible_equivalent": "hud_test"}
	row.merge(overrides, true)
	return SoundDefs.def_row(id, row)


func _build(knob_overrides: Dictionary = {}, step: float = STEP) -> void:
	var placed: Dictionary = {"placement": "placed", "profile": "medium"}
	var rows: Array = [
		_row("test.loop", placed.merged({"loop": true})),
		_row("test.carrier", placed.merged({"loop": true, "through_walls": true})),
		_row("test.tell", placed.merged({"importance": "tell"})),
		_row("test.detail", {"importance": "detail", "loop": true}),
	]
	for sound_name: String in NAMES:
		rows.append(_row(sound_name, placed.merged({"loop": true, "max_instances": 8})))
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows, knob_overrides))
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
	_query = LoggingQuery.new()
	var loader: ToneTakeLoader = ToneTakeLoader.new()
	loader.default_length = LONG_S
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _out, loader, _listener,
			_query, FixedChance.new(), Log.new(RecordingLogSink.new()))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_source.set_next(step, step)
	_source.advance(step)
	_step = step


var _step: float = STEP


func _frames(count: int) -> void:
	for i: int in count:
		_query.frame += 1
		_source.advance(_step)
		_sound.present(_view)


func _place_at(sound_name: StringName, x: float, key: StringName = &"a") -> SoundHandle:
	_request.reset()
	_request.has_position = true
	_request.position = Vector3(x, 0.0, 0.0)
	_request.source_key = key
	return _asks.play(sound_name, _request)


func _gain_of(sound_name: StringName) -> float:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name and row.state != SoundHandle.State.ENDED:
			return row.gain
	return -1.0


func _settle_frames() -> int:
	return ceili((_knobs.recheck_time + _knobs.blocked_fade) / _step) + 3


func test_ac16_a_wall_lowers_a_loop_by_9_db_within_recheck_time_plus_blocked_fade_and_goes() -> void:
	_build()
	_place_at(&"test.loop", 5.0)
	_frames(3)
	var open: float = _gain_of(&"test.loop")
	assert_true(open > 0.0, "playing")
	_query.hit = true
	_frames(_settle_frames())
	assert_almost_eq(linear_to_db(_gain_of(&"test.loop") / open), -9.0, DB_TOLERANCE, "blocked")
	_query.hit = false
	_frames(_settle_frames())
	assert_almost_eq(_gain_of(&"test.loop"), open, 0.001, "cut gone")


func test_ac16_the_cut_is_a_fade_not_a_step() -> void:
	_build()
	_place_at(&"test.loop", 5.0)
	_frames(3)
	var open: float = _gain_of(&"test.loop")
	_query.hit = true
	var lowest_step: float = 0.0
	var last: float = open
	for i: int in _settle_frames():
		_frames(1)
		lowest_step = maxf(lowest_step, last - _gain_of(&"test.loop"))
		last = _gain_of(&"test.loop")
	assert_true(lowest_step < open * 0.1, "no frame drops it more than a tenth: %s" % lowest_step)


func test_ac16_a_loop_that_carries_through_walls_is_not_lowered() -> void:
	_build()
	_query.hit = true
	_place_at(&"test.carrier", 5.0)
	_frames(_settle_frames())
	assert_almost_eq(_gain_of(&"test.carrier"), SoundFormulas.distance_gain(5.0, 2.0, 30.0, 2.0), 0.001, "not lowered")
	assert_eq(_query.ends.size(), 0, "no ray for it")


func test_ac16_a_sound_that_starts_behind_a_wall_starts_lowered() -> void:
	_build()
	_query.hit = true
	_place_at(&"test.loop", 5.0)
	_frames(1)
	var level: float = SoundFormulas.distance_gain(5.0, 2.0, 30.0, 2.0)
	assert_almost_eq(linear_to_db(_gain_of(&"test.loop") / level), -9.0, DB_TOLERANCE, "lowered at its first frame")


func test_ac16_a_not_loaded_hit_is_a_wall_too() -> void:
	_build()
	_query.hit = true
	_query.kind = WorldQuery.HitKind.NOT_LOADED
	_place_at(&"test.loop", 5.0)
	_frames(1)
	var level: float = SoundFormulas.distance_gain(5.0, 2.0, 30.0, 2.0)
	assert_almost_eq(linear_to_db(_gain_of(&"test.loop") / level), -9.0, DB_TOLERANCE, "NOT_LOADED is a wall")


func test_ac16_a_blocked_tell_lowers_nothing_when_it_is_under_the_floor_blocked() -> void:
	_build()
	_request.reset()
	_asks.play(&"test.detail", _request)
	_place_at(&"test.tell", 23.0)
	_frames(10)
	assert_almost_eq(linear_to_db(_gain_of(&"test.detail")), -4.0, DB_TOLERANCE, "in the open the Tell lowers 4 dB")
	_query.hit = true
	_frames(_settle_frames() + 50)
	assert_almost_eq(linear_to_db(_gain_of(&"test.detail")), 0.0, DB_TOLERANCE, "blocked: duck_db 0")


func test_ac16_32_starts_in_one_step_get_32_rays() -> void:
	_build({"max_voices": 34, "critical_reserve": 2})
	for at: int in 32:
		_place_at(StringName(NAMES[at % 4]), 3.0 + 0.5 * at, StringName("s%d" % at))
	_frames(1)
	assert_eq(_query.ends.size(), 32, "one ray each in the starting step")


func test_ac16_rechecks_keep_to_the_rate_and_the_ray_budget() -> void:
	var step: float = 1.0 / 60.0
	_build({"max_voices": 34, "critical_reserve": 2}, step)
	for at: int in 32:
		_place_at(StringName(NAMES[at % 4]), 3.0 + 0.5 * at, StringName("s%d" % at))
	_frames(1)
	var starts: int = _query.ends.size()
	_frames(150)
	var per_frame: Dictionary[int, int] = {}
	var last_at: Dictionary[Vector3, float] = {}
	var counts: Dictionary[Vector3, int] = {}
	for at: int in range(starts, _query.ends.size()):
		per_frame[_query.frame_of[at]] = per_frame.get(_query.frame_of[at], 0) + 1
	for at: int in _query.ends.size():
		var end: Vector3 = _query.ends[at]
		var time_s: float = _query.frame_of[at] * step
		counts[end] = counts.get(end, 0) + 1
		if last_at.has(end):
			assert_ge(time_s - last_at[end], _knobs.recheck_time - 0.0001, "one ray per recheck_time at %s" % end)
		last_at[end] = time_s
	for frame: int in per_frame:
		assert_le(float(per_frame[frame]), float(_knobs.wall_rays_max), "frame %d" % frame)
	assert_eq(counts.size(), 32, "32 distinct sounds tried")
	for end: Vector3 in counts:
		assert_ge(float(counts[end]), 5.0, "rechecked again and again: %s" % end)

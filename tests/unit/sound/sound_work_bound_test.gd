## Sound story 024 (TR-sound-023, TR-sound-021): over 600 frames each Playing Placed sound's wall
## line is tried at most once per `recheck_time`, none for a Sleeping loop, each Sleeping loop's
## distance at most once per `recheck_time`, and the device never holds more voices than the pool
## (GDD rule 18; AC-35; ADR-0012 Decisions 8 and 10).
extends "res://tests/support/test_case.gd"

const STEP: float = 1.0 / 60.0
const FRAMES: int = 600
const VOICES: int = 64
const LONG_S: float = 1000.0
const PLAYING: int = 32
const SLEEPING: int = 100
const NAMES: Array[String] = ["test.w0", "test.w1", "test.w2", "test.w3"]
const MOST_VOICES: int = 44
const SLACK: float = 0.0001


## A `FakeWorldQuery` that keeps where each ray ended and when it was asked.
class LoggingQuery extends FakeWorldQuery:
	var ends: Array[Vector3] = []
	var times: Array[float] = []
	var now: float = 0.0

	func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool:
		ends.append(to)
		times.append(now)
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
var _frame: int = 0


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null


func _build() -> void:
	var placed: Dictionary = {"placement": "placed", "profile": "medium", "loop": true, "min_gap": 0.0}
	var rows: Array = [SoundDefs.def_row("test.far", placed)]
	for sound_name: String in NAMES:
		rows.append(SoundDefs.def_row(sound_name, placed.merged({"max_instances": 8})))
	for at: int in 5:
		rows.append(SoundDefs.def_row("test.ui%d" % at, {"group": "interface", "clock": "interface", "min_gap": 0.0, "max_instances": 8}))
	for at: int in 2:
		rows.append(SoundDefs.def_row("test.mu%d" % at, {"group": "music", "clock": "interface", "min_gap": 0.0, "max_instances": 8}))
	var files: Dictionary = SoundDefs.files(rows, {"max_voices": 34, "critical_reserve": 2})
	var harness: DataHarness = SoundDefs.load_files(files)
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
	_source.set_next(STEP, STEP)
	_source.advance(STEP)


func _ask(sound_name: StringName, x: float, key: StringName) -> SoundHandle:
	_request.reset()
	_request.has_position = true
	_request.position = Vector3(x, 0.0, 0.0)
	_request.source_key = key
	return _asks.play(sound_name, _request)


func _voices_in_use() -> int:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	var used: int = 0
	for row: VoiceLevel in levels:
		if row.sound_name != &"":
			used += 1
	return used


func _pool_pressure() -> void:
	_request.reset()
	for at: int in 40:
		_asks.play(StringName("test.ui%d" % (at % 5)), _request)
	for at: int in 12:
		_asks.play(StringName("test.mu%d" % (at % 2)), _request)


func test_ac35_wall_and_distance_checks_keep_to_their_rates_and_the_pool_holds() -> void:
	_build()
	for at: int in PLAYING:
		_ask(StringName(NAMES[at % 4]), 3.0 + 0.5 * at, StringName("p%d" % at))
	var sleepers: Array[SoundHandle] = []
	for at: int in SLEEPING:
		sleepers.append(_ask(&"test.far", 100.0 + at, StringName("z%d" % at)))
	_sound.present(_view)
	for sleeper: SoundHandle in sleepers:
		assert_eq(sleeper.state(), SoundHandle.State.SLEEPING)
	var most: int = 0
	var checks_by_frame: Array[int] = []
	var last_checks: int = _sound.sleeping_checks()
	for frame: int in FRAMES:
		_query.now = (frame + 1) * STEP
		_source.advance(STEP)
		if frame % 60 == 0:
			_pool_pressure()
		_sound.present(_view)
		most = maxi(most, _voices_in_use())
		checks_by_frame.append(_sound.sleeping_checks() - last_checks)
		last_checks = _sound.sleeping_checks()
	assert_le(float(most), float(MOST_VOICES), "the device never holds more than the pool")
	assert_ge(float(most), 32.0, "the pool was in use")
	# Wall lines: none for a sleeping loop (their ends are 100 m and more); once per recheck_time.
	var seen: Dictionary[Vector3, float] = {}
	for at: int in _query.ends.size():
		var end: Vector3 = _query.ends[at]
		assert_true(end.x < 50.0, "no wall line for a Sleeping loop: %s" % end)
		if seen.has(end):
			assert_ge(_query.times[at] - seen[end], _knobs.recheck_time - SLACK, "wall line gap at %s" % end)
		seen[end] = _query.times[at]
	assert_eq(seen.size(), PLAYING, "every Playing Placed sound was tried")
	# Distances of Sleeping loops: each tried at most once in any recheck_time, so no window of
	# recheck_time holds more than one pass over them.
	var window: int = floori(_knobs.recheck_time / STEP + 0.0001)
	var total: int = 0
	for frame: int in checks_by_frame.size():
		total += checks_by_frame[frame]
		if frame >= window:
			total -= checks_by_frame[frame - window]
		assert_le(float(total), float(SLEEPING), "distance checks in a 0.25 s window, frame %d" % frame)
	var all: int = 0
	for count: int in checks_by_frame:
		all += count
	assert_ge(float(all), float(SLEEPING * 30), "the loops were tried again and again")

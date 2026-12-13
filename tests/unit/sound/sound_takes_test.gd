## Sound story 012 (TR-sound-010): a definition with several takes never plays one twice running,
## pitch and level spread stay within the definition's spreads, and a fixed seed gives the same
## sequence (GDD rule 15; AC-18; ADR-0012 Decision 8; ADR-0005 Decision 7). Read from `levels()`.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const VOICES: int = 44
const ASKS: int = 100
const TAKE_S: float = 1.0
const PITCH_SPREAD: float = 2.0
const LEVEL_SPREAD: float = 3.0
const SLACK: float = 0.000001

var _view: ClockView
var _source: ManualClockSource
var _out: RecordingVoiceOutput
var _sink: RecordingLogSink
var _loader: ToneTakeLoader
var _listener: FakeListenerView
var _query: FakeWorldQuery
var _sound: Sound
var _asks: SoundRequests
var _request: SoundRequest
var _knobs: SoundTuning
var _defs: Array[SoundDef] = []
var _profiles: Array[SoundProfile] = []
var _rooms: Array[SoundRoom] = []
var _streams: ChanceStreams


func after_each() -> void:
	_drop_sound()
	_streams = null


func _drop_sound() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null


func _load() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.three", {"takes": ["test.take_a", "test.take_b", "test.take_c"],
				"pitch_spread": PITCH_SPREAD, "level_spread": LEVEL_SPREAD, "takes_from": true, "min_gap": 0.0}),
	]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	_defs.assign(harness.catalog.records(&"sound_defs"))
	_profiles.assign(harness.catalog.records(&"sound_profiles"))
	_rooms.assign(harness.catalog.records(&"sound_rooms"))
	_knobs = harness.catalog.knobs(&"sound_knobs") as SoundTuning


func _build(chance: ChanceSource) -> void:
	_drop_sound()
	_view = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_view))
	_source.set_next(FRAME, FRAME)
	_source.advance(FRAME)
	_out = RecordingVoiceOutput.new(VOICES, true, _view)
	_listener = FakeListenerView.new()
	_query = FakeWorldQuery.new()
	_loader = ToneTakeLoader.new()
	_loader.default_length = TAKE_S
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, _defs, _profiles, _rooms, _knobs, 4, _out, _loader, _listener,
			_query, chance, Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()


## The `sound.takes` presentation stream, seeded from `takes_seed` (ADR-0005 Decision 7).
func _seeded() -> ChanceSource:
	_streams = ChanceStreams.new(Log.new(RecordingLogSink.new()))
	return _streams.presentation_stream(&"sound.takes", _knobs.takes_seed)


func _frame() -> void:
	_source.advance(FRAME)
	_sound.present(_view)


## Asks once and returns the Playing row's [take, pitch, take_db]; stops the sound after.
func _ask_once() -> Array[float]:
	var handle: SoundHandle = _asks.play(&"test.three", _request)
	_frame()
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	var heard: Array[float] = []
	for row: VoiceLevel in levels:
		if row.sound_name == &"test.three" and row.state == SoundHandle.State.PLAYING:
			heard = [float(row.take), row.pitch, row.take_db]
	_asks.stop(handle)
	return heard


func _run_asks() -> Array:
	var sequence: Array = []
	for i: int in ASKS:
		sequence.append(_ask_once())
	return sequence


func test_ac18_a_hundred_asks_never_repeat_a_take_and_stay_within_their_spreads() -> void:
	_load()
	_build(_seeded())
	var sequence: Array = _run_asks()
	assert_eq(sequence.size(), ASKS)
	var lowest_pitch: float = pow(2.0, -PITCH_SPREAD / 12.0)
	var highest_pitch: float = pow(2.0, PITCH_SPREAD / 12.0)
	var seen: Dictionary[int, bool] = {}
	var last: int = -1
	for heard: Array[float] in sequence:
		assert_eq(heard.size(), 3, "each ask is heard")
		if heard.size() != 3:
			return
		var take: int = int(heard[0])
		assert_ne(take, last, "never the same take twice running")
		last = take
		seen[take] = true
		assert_true(heard[1] >= lowest_pitch - SLACK and heard[1] <= highest_pitch + SLACK, "pitch %f within the spread" % heard[1])
		assert_true(absf(heard[2]) <= LEVEL_SPREAD + SLACK, "level %f within the spread" % heard[2])
	assert_eq(seen.size(), 3, "all three takes are heard")


func test_ac18_a_second_run_with_the_same_seed_gives_the_same_sequence() -> void:
	_load()
	_build(_seeded())
	var first: Array = _run_asks()
	_build(_seeded())
	var second: Array = _run_asks()
	assert_eq(second, first, "the same seed, the same takes, pitches and levels")


func test_a_refused_ask_does_not_count_as_the_last_take() -> void:
	_load()
	var chance: FixedChance = FixedChance.new()
	chance.ints = [0, 1, 0]
	_build(chance)
	var first: Array[float] = _ask_once()
	_request.from = TAKE_S + 1.0
	var refused: SoundHandle = _asks.play(&"test.three", _request)
	assert_eq(refused.refusal(), &"past_end")
	_request.from = 0.0
	var third: Array[float] = _ask_once()
	assert_ne(third[0], first[0], "the take heard after a refused ask is not the last one heard")

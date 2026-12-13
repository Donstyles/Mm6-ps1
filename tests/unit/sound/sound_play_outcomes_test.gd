## Sound story 005 (TR-sound-001): a sound is asked for by name through `SoundRequests`, and `play`
## answers at once with the GDD's outcomes in order (GDD rules 1, 1a, 2; AC-01, AC-18a; ADR-0012
## Decisions 4 and 5, Validation 2). Sound runs with no tree, buses or driver.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const CLOSE: float = 0.0001
const VOICES: int = 44

var _view: ClockView
var _source: ManualClockSource
var _out: RecordingVoiceOutput
var _sink: RecordingLogSink
var _chance: FixedChance
var _loader: ToneTakeLoader
var _listener: FakeListenerView
var _query: FakeWorldQuery
var _sound: Sound
var _asks: SoundRequests


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null


func _build(rows: Array) -> void:
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var defs: Array[SoundDef] = []
	defs.assign(harness.catalog.records(&"sound_defs"))
	var profiles: Array[SoundProfile] = []
	profiles.assign(harness.catalog.records(&"sound_profiles"))
	var rooms: Array[SoundRoom] = []
	rooms.assign(harness.catalog.records(&"sound_rooms"))
	var knobs: SoundTuning = harness.catalog.knobs(&"sound_knobs") as SoundTuning
	_view = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_view))
	_out = RecordingVoiceOutput.new(VOICES, true, _view)
	_sink = RecordingLogSink.new()
	_chance = FixedChance.new()
	_loader = ToneTakeLoader.new()
	_listener = FakeListenerView.new()
	_query = FakeWorldQuery.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, knobs, 4, _out, _loader, _listener,
			_query, _chance, Log.new(_sink))
	_asks = _sound.requests()
	_source.advance(FRAME)


func _ask(sound_name: StringName, pitch: float = 1.0, from: float = 0.0) -> SoundHandle:
	var request: SoundRequest = SoundRequest.new()
	request.pitch = pitch
	request.from = from
	return _asks.play(sound_name, request)


func _step() -> void:
	_sound.present(_view)
	_source.advance(FRAME)


func _starts() -> Array[VoiceCall]:
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	var starts: Array[VoiceCall] = []
	for call: VoiceCall in calls:
		if call.kind == VoiceCall.Kind.START:
			starts.append(call)
	return starts


func _reports_naming(text: String) -> int:
	var count: int = 0
	for entry: Array in _sink.entries:
		if String(entry[2]).contains(text):
			count += 1
	return count


## The started call's `from` and `pitch` (values are from, pitch, gain, lean, to_room).
func _only_start() -> VoiceCall:
	_step()
	var starts: Array[VoiceCall] = _starts()
	assert_eq(starts.size(), 1, "one start")
	return starts[0] if starts.size() == 1 else null


func _bend_rows(spread: float = 0.0) -> Array:
	return [
		SoundDefs.def_row("test.bend", {"takes_pitch": true, "takes_from": true, "pitch_spread": spread, "min_gap": 0.0}),
		SoundDefs.def_row("test.plain", {"min_gap": 0.0}),
	]


func test_a_known_name_is_playing_and_an_unknown_one_is_refused_and_reported_once() -> void:
	_build([SoundDefs.def_row("test.a", {"min_gap": 0.0})])
	var known: SoundHandle = _ask(&"test.a")
	assert_eq(known.state(), SoundHandle.State.PLAYING)
	assert_eq(known.refusal(), &"")
	for i: int in 3:
		var missing: SoundHandle = _ask(&"test.missing")
		assert_not_null(missing, "never null")
		assert_eq(missing.state(), SoundHandle.State.REFUSED)
		assert_eq(missing.refusal(), &"unknown_name")
	assert_eq(_reports_naming("test.missing"), 1, "one report for the name")
	assert_eq(_sink.entries[0][0], Log.Level.WARN)
	assert_eq(_starts().size(), 0, "nothing reaches the device at the call")
	_step()
	var starts: Array[VoiceCall] = _starts()
	assert_eq(starts.size(), 1, "only test.a starts")


func test_pitch_0_6_plays_at_0_6_and_lasts_1_67_s() -> void:
	_build(_bend_rows())
	var bent: SoundHandle = _ask(&"test.bend", 0.6)
	var start: VoiceCall = _only_start()
	if start == null:
		return
	assert_almost_eq(start.values[1], 0.6, CLOSE)
	assert_almost_eq(start.values[0], 0.0, CLOSE)
	for i: int in 99:
		_step()
	assert_eq(bent.state(), SoundHandle.State.PLAYING, "still playing at 1.65 s")
	_step()
	assert_eq(bent.state(), SoundHandle.State.ENDED, "ended at 1.67 s")
	assert_eq(_reports_naming("test.bend"), 0)


func test_pitch_spread_multiplies_by_two_to_the_fixed_spread_over_12() -> void:
	_build(_bend_rows(2.0))
	_chance.floats = [0.75]
	_ask(&"test.bend", 0.6)
	var start: VoiceCall = _only_start()
	if start == null:
		return
	var spread: float = (2.0 * 0.75 - 1.0) * 2.0
	assert_almost_eq(start.values[1], 0.6 * pow(2.0, spread / 12.0), CLOSE)


func test_a_pitch_outside_0_5_to_2_is_held_to_its_end_with_one_report() -> void:
	_build(_bend_rows())
	assert_eq(_ask(&"test.bend", 0.4).state(), SoundHandle.State.PLAYING)
	var low: VoiceCall = _only_start()
	assert_eq(_reports_naming("test.bend"), 1)
	_ask(&"test.bend", 2.5)
	var high: VoiceCall = _only_start()
	assert_eq(_reports_naming("test.bend"), 2, "one report each")
	if low == null or high == null:
		return
	assert_almost_eq(low.values[1], 0.5, CLOSE)
	assert_almost_eq(high.values[1], 2.0, CLOSE)


func test_from_0_4_starts_0_4_s_in_and_from_1_0_is_refused_and_reported() -> void:
	_build(_bend_rows())
	_ask(&"test.bend", 1.0, 0.4)
	var start: VoiceCall = _only_start()
	if start != null:
		assert_almost_eq(start.values[0], 0.4, CLOSE)
	assert_eq(_reports_naming("test.bend"), 0)
	var late: SoundHandle = _ask(&"test.bend", 1.0, 1.0)
	assert_eq(late.state(), SoundHandle.State.REFUSED)
	assert_eq(late.refusal(), &"past_end")
	assert_eq(_reports_naming("test.bend"), 1)
	_step()
	assert_eq(_starts().size(), 0, "a refused sound never starts")


func test_pitch_and_from_on_a_definition_that_does_not_take_them_are_dropped_reported_once() -> void:
	_build(_bend_rows())
	for i: int in 2:
		assert_eq(_ask(&"test.plain", 0.6, 0.4).state(), SoundHandle.State.PLAYING)
		var start: VoiceCall = _only_start()
		if start != null:
			assert_almost_eq(start.values[1], 1.0, CLOSE, "speed 1")
			assert_almost_eq(start.values[0], 0.0, CLOSE, "from its start")
		assert_eq(_reports_naming("test.plain"), 1, "one report for the name, none the second time")


func test_a_bad_slot_or_a_placed_request_with_no_position_is_refused_as_a_fault() -> void:
	_build([
		SoundDefs.def_row("test.slot", {"placement": "slot"}),
		SoundDefs.def_row("test.placed", {"placement": "placed", "profile": "medium"}),
	])
	var request: SoundRequest = SoundRequest.new()
	request.slot = 5
	var slot: SoundHandle = _asks.play(&"test.slot", request)
	assert_eq(slot.refusal(), &"bad_request")
	request.reset()
	var placed: SoundHandle = _asks.play(&"test.placed", request)
	assert_eq(placed.state(), SoundHandle.State.REFUSED)
	assert_eq(placed.refusal(), &"bad_request")
	assert_eq(_sink.fault_count(), 2)
	request.slot = 2
	assert_eq(_asks.play(&"test.slot", request).state(), SoundHandle.State.PLAYING)


func test_a_second_loop_of_one_name_for_one_source_returns_the_first_handle() -> void:
	_build([SoundDefs.def_row("test.hum", {"loop": true, "min_gap": 0.0})])
	var request: SoundRequest = SoundRequest.new()
	request.source_key = &"creature_7"
	var first: SoundHandle = _asks.play(&"test.hum", request)
	assert_eq(_asks.play(&"test.hum", request), first)
	request.source_key = &"creature_8"
	assert_ne(_asks.play(&"test.hum", request), first, "another source gets its own")
	_step()
	assert_eq(_starts().size(), 2)

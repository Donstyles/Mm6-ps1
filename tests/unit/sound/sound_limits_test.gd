## Sound story 013 (TR-sound-011): `min_gap` and `max_instances` limit each sound by name, the gap
## counted on the sound's own clock, with the knobs' defaults for a definition that names none; and
## one Voices line per speaker (GDD rules 16, 17; AC-19, AC-20; ADR-0012 Decisions 5 and 13).
extends "res://tests/support/test_case.gd"

const STEP: float = 0.01
const VOICES: int = 44
const LIMITED_S: float = 1.0
const DEFAULT_S: float = 2.0
const PILE: int = 20
const STOPPED_S: float = 5.0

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
var _request: SoundRequest
var _knobs: SoundTuning


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null


func _build() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.limited", {"min_gap": 0.1, "max_instances": 2}),
		SoundDefs.def_row("test.default"),
		SoundDefs.def_row("voice.test.action", {"group": "voices", "clock": "interface", "min_gap": 0.0}),
		SoundDefs.def_row("voice.test.detail", {"group": "voices", "clock": "interface", "importance": "detail", "min_gap": 0.0}),
	]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))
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
	_query = FakeWorldQuery.new()
	_loader = ToneTakeLoader.new()
	_loader.default_length = LIMITED_S
	_loader.lengths["test.test_default"] = DEFAULT_S
	_chance = FixedChance.new()
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _out, _loader, _listener,
			_query, _chance, Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_run()
	_source.advance(STEP)


func _run() -> void:
	_source.set_next(STEP, STEP)


func _frames(count: int) -> void:
	for i: int in count:
		_source.advance(STEP)
		_sound.present(_view)


## Asks `PILE` times in one frame and returns the answers.
func _pile(sound_name: StringName) -> Array[SoundHandle]:
	var answers: Array[SoundHandle] = []
	for i: int in PILE:
		answers.append(_asks.play(sound_name, _request))
	return answers


func _count(handles: Array[SoundHandle], state: SoundHandle.State) -> int:
	var count: int = 0
	for handle: SoundHandle in handles:
		if handle.state() == state:
			count += 1
	return count


func test_ac19_twenty_asks_in_one_frame_play_one_and_nothing_is_reported() -> void:
	_build()
	var answers: Array[SoundHandle] = _pile(&"test.limited")
	_frames(1)
	assert_eq(_count(answers, SoundHandle.State.PLAYING), 1, "one plays")
	assert_eq(answers[1].refusal(), &"min_gap", "a repeat inside min_gap is dropped")
	assert_eq(_sink.entries.size(), 0, "nothing is reported")


func test_ac19_at_0_30_s_the_first_fades_and_two_play() -> void:
	_build()
	var first: SoundHandle = _asks.play(&"test.limited", _request)
	_frames(15)
	var second: SoundHandle = _asks.play(&"test.limited", _request)
	_frames(15)
	var third: SoundHandle = _asks.play(&"test.limited", _request)
	_frames(1)
	assert_eq(first.state(), SoundHandle.State.FADING, "the oldest fades over steal_fade")
	assert_eq(second.state(), SoundHandle.State.PLAYING)
	assert_eq(third.state(), SoundHandle.State.PLAYING)


func test_ac19_the_gap_counts_on_the_sounds_own_clock_across_a_stop() -> void:
	_build()
	var first: SoundHandle = _asks.play(&"test.limited", _request)
	_frames(2)
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)
	_frames(roundi(STOPPED_S / STEP))
	_run()
	_frames(3)
	assert_ne(first.state(), SoundHandle.State.REFUSED)
	var again: SoundHandle = _asks.play(&"test.limited", _request)
	assert_eq(again.refusal(), &"min_gap", "0.05 s of world time after the first is dropped")


func test_ac19_a_definition_with_no_limits_takes_the_defaults() -> void:
	_build()
	var answers: Array[SoundHandle] = _pile(&"test.default")
	_frames(1)
	assert_eq(_count(answers, SoundHandle.State.PLAYING), 1, "one plays")
	var first: SoundHandle = answers[0]
	var later: Array[SoundHandle] = []
	for frames: int in [2, 3, 6, 6, 6]:
		_frames(frames)
		later.append(_asks.play(&"test.default", _request))
	_frames(1)
	assert_eq(later[0].refusal(), &"min_gap", "0.03 s is inside default_min_gap")
	assert_eq(_count(later, SoundHandle.State.PLAYING), 4, "0.06, 0.12, 0.18 and 0.24 s start")
	assert_eq(first.state(), SoundHandle.State.FADING, "at 0.24 s the first fades: default_max_instances")
	assert_eq(_sink.entries.size(), 0, "nothing is reported")


func test_ac20_a_lower_line_is_dropped_and_a_line_as_important_replaces() -> void:
	_build()
	_request.source_key = &"hero_1"
	var action: SoundHandle = _asks.play(&"voice.test.action", _request)
	_frames(2)
	var detail: SoundHandle = _asks.play(&"voice.test.detail", _request)
	assert_eq(detail.state(), SoundHandle.State.REFUSED, "a Detail line under an Action line")
	assert_eq(detail.refusal(), &"line_taken")
	_frames(2)
	var replacing: SoundHandle = _asks.play(&"voice.test.action", _request)
	_frames(1)
	assert_eq(action.state(), SoundHandle.State.FADING, "the first fades")
	assert_eq(replacing.state(), SoundHandle.State.PLAYING, "the new line plays")


func test_ac20_two_speakers_each_play_a_line() -> void:
	_build()
	_request.source_key = &"hero_1"
	var one: SoundHandle = _asks.play(&"voice.test.action", _request)
	_request.source_key = &"hero_2"
	var two: SoundHandle = _asks.play(&"voice.test.detail", _request)
	_frames(1)
	assert_eq(one.state(), SoundHandle.State.PLAYING)
	assert_eq(two.state(), SoundHandle.State.PLAYING)

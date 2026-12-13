## Sound story 009 (TR-sound-003, TR-sound-021): the voice budget ranks by importance, then
## quietness, then age, keeps a reserve for Critical and never refuses Critical (GDD rules 5, 18;
## States; AC-05, AC-06, AC-06a; ADR-0012 Decision 8, Validation 3). The knobs are built with
## `SoundTuning.from_row`, past the schema's ranges, because the criteria name `max_voices` 4 and 2,
## `critical_reserve` 1 and `interface_voices` 2 (story 009 notes).
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const VOICES: int = 16
const TAKE_S: float = 1.0
const WAKE_AT: float = 0.5
const FULL: int = 10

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


func _row(id: String, importance: String, gain: float, group: String = "effects",
		loop: bool = false) -> Dictionary:
	var row: Dictionary = SoundDefs.def_row(id, {"importance": importance, "level_db": linear_to_db(gain),
			"group": group, "loop": loop, "min_gap": 0.0, "max_instances": 8})
	if importance == "critical":
		row["visible_equivalent"] = "figures"
	return row


func _build(max_voices: int, interface_voices: int = 6, fade_spare: int = 4) -> void:
	var rows: Array = [
		_row("test.d02", "detail", 0.2), _row("test.d03", "detail", 0.3),
		_row("test.d04", "detail", 0.4), _row("test.d05", "detail", 0.5),
		_row("test.d06", "detail", 0.6), _row("test.act", "action", 1.0),
		_row("test.crit", "critical", 1.0), _row("test.crit_quiet", "critical", 0.1),
		_row("test.dloop", "detail", 0.5, "effects", true),
		_row("test.flat20", "detail", 0.1), _row("test.voice10", "detail", db_to_linear(-10.0), "voices"),
		_row("test.ui_d02", "detail", 0.2, "interface"), _row("test.ui_d04", "detail", 0.4, "interface"),
		_row("test.ui_act", "action", 1.0, "interface"),
	]
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows))
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var defs: Array[SoundDef] = []
	defs.assign(harness.catalog.records(&"sound_defs"))
	var profiles: Array[SoundProfile] = []
	profiles.assign(harness.catalog.records(&"sound_profiles"))
	var rooms: Array[SoundRoom] = []
	rooms.assign(harness.catalog.records(&"sound_rooms"))
	var overrides: Dictionary = {}
	overrides["max_voices"] = max_voices
	overrides["critical_reserve"] = 1
	overrides["interface_voices"] = interface_voices
	overrides["fade_spare_voices"] = fade_spare
	_knobs = SoundTuning.from_row(SoundDefs.knobs(overrides))
	_view = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_view))
	_source.set_next(FRAME, FRAME)
	_out = RecordingVoiceOutput.new(VOICES, true, _view)
	_listener = FakeListenerView.new()
	_query = FakeWorldQuery.new()
	_loader = ToneTakeLoader.new()
	_loader.default_length = TAKE_S
	_chance = FixedChance.new()
	_chance.floats = [WAKE_AT]
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _out, _loader, _listener,
			_query, _chance, Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_source.advance(FRAME)


func _ask(sound_name: StringName) -> SoundHandle:
	return _asks.play(sound_name, _request)


func _frame() -> void:
	_source.advance(FRAME)
	_sound.present(_view)
	assert_le(_used_voices(), _out.voice_count(), "live voices never exceed the output's count")


func _used_voices() -> int:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	var used: int = 0
	for row: VoiceLevel in levels:
		if row.sound_name != &"":
			used += 1
	return used


func test_ac05_the_quietest_detail_fades_for_an_action_and_critical_takes_the_reserve() -> void:
	_build(4)
	var d02: SoundHandle = _ask(&"test.d02")
	var d04: SoundHandle = _ask(&"test.d04")
	var d06: SoundHandle = _ask(&"test.d06")
	_frame()
	var act: SoundHandle = _ask(&"test.act")
	assert_eq(d02.state(), SoundHandle.State.FADING, "the 0.2 Detail is weakest")
	assert_eq(act.state(), SoundHandle.State.PLAYING)
	_frame()
	var d03: SoundHandle = _ask(&"test.d03")
	assert_eq(d03.state(), SoundHandle.State.REFUSED, "quieter than every Detail playing")
	assert_eq(d03.refusal(), &"no_voice")
	var d05: SoundHandle = _ask(&"test.d05")
	assert_eq(d04.state(), SoundHandle.State.FADING, "the 0.4 Detail is now weakest")
	assert_eq(d05.state(), SoundHandle.State.PLAYING)
	_frame()
	var crit: SoundHandle = _ask(&"test.crit")
	assert_eq(crit.state(), SoundHandle.State.PLAYING, "the reserve is Critical's")
	for kept: SoundHandle in [d06, act, d05]:
		assert_eq(kept.state(), SoundHandle.State.PLAYING, "nothing was replaced")


func test_ac06_among_critical_the_oldest_fades_and_critical_is_never_refused() -> void:
	_build(2)
	var first: SoundHandle = _ask(&"test.crit")
	_frame()
	var second: SoundHandle = _ask(&"test.crit")
	_frame()
	var third: SoundHandle = _ask(&"test.crit")
	assert_eq(first.state(), SoundHandle.State.FADING, "the older of the two")
	assert_eq(third.state(), SoundHandle.State.PLAYING)
	_frame()
	var fourth: SoundHandle = _ask(&"test.crit_quiet")
	assert_eq(fourth.state(), SoundHandle.State.PLAYING, "quieter, and still never refused")
	assert_eq(second.state(), SoundHandle.State.FADING, "now the older of the two playing")
	assert_eq(third.state(), SoundHandle.State.PLAYING)


func test_ac06_a_beaten_loop_sleeps_and_plays_within_recheck_and_wake_fade_of_a_free_voice() -> void:
	_build(2)
	var act: SoundHandle = _ask(&"test.act")
	_frame()
	var loop: SoundHandle = _ask(&"test.dloop")
	assert_eq(loop.state(), SoundHandle.State.SLEEPING, "a loop that lost the comparison")
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	calls.clear()
	var guard: int = 0
	while act.state() != SoundHandle.State.ENDED and guard < 600:
		_frame()
		guard += 1
	var freed_at: float = _view.interface_time()
	while loop.state() != SoundHandle.State.PLAYING and guard < 600:
		_frame()
		guard += 1
	assert_eq(loop.state(), SoundHandle.State.PLAYING, "woken")
	assert_le(_view.interface_time() - freed_at, _knobs.recheck_time + _knobs.wake_fade,
			"within recheck_time + wake_fade")
	_out.take_calls(calls)
	var starts: int = 0
	for call: VoiceCall in calls:
		if call.kind == VoiceCall.Kind.START:
			starts += 1
			assert_almost_eq(call.values[0], WAKE_AT * TAKE_S, 0.0001, "from a random place")
			assert_almost_eq(call.values[2], 0.0, 0.0001, "rising from silence over wake_fade")
	assert_eq(starts, 1)
	var rise_frames: int = ceili(_knobs.wake_fade / FRAME) + 1
	for i: int in rise_frames:
		_frame()
	calls.clear()
	_out.take_calls(calls)
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == &"test.dloop":
			assert_almost_eq(row.gain, 0.5, 0.0001, "risen to its level")


func test_ac06_a_displaced_loop_fades_then_sleeps_and_a_displaced_single_ends() -> void:
	_build(2)
	var loop: SoundHandle = _ask(&"test.dloop")
	_frame()
	var act: SoundHandle = _ask(&"test.act")
	assert_eq(loop.state(), SoundHandle.State.FADING)
	for i: int in ceili(_knobs.steal_fade / FRAME) + 1:
		_frame()
	assert_eq(loop.state(), SoundHandle.State.SLEEPING, "a displaced loop sleeps, not Ended")
	_asks.stop(act)
	for i: int in ceili(_knobs.steal_fade / FRAME) + 1:
		_frame()
	var single: SoundHandle = _ask(&"test.d05")
	_frame()
	_ask(&"test.act")
	assert_eq(single.state(), SoundHandle.State.FADING)
	for i: int in ceili(_knobs.steal_fade / FRAME) + 1:
		_frame()
	assert_eq(single.state(), SoundHandle.State.ENDED, "a displaced single Ends")


func test_ac06_the_interface_share_ranks_alone_and_leaves_the_counted_share_untouched() -> void:
	_build(4, 2)
	var counted: Array[SoundHandle] = [_ask(&"test.d02"), _ask(&"test.d04"), _ask(&"test.d06")]
	var ui_quiet: SoundHandle = _ask(&"test.ui_d02")
	var ui_loud: SoundHandle = _ask(&"test.ui_d04")
	_frame()
	var ui_act: SoundHandle = _ask(&"test.ui_act")
	assert_eq(ui_quiet.state(), SoundHandle.State.FADING, "the quieter Interface sound")
	assert_eq(ui_loud.state(), SoundHandle.State.PLAYING)
	assert_eq(ui_act.state(), SoundHandle.State.PLAYING)
	for handle: SoundHandle in counted:
		assert_eq(handle.state(), SoundHandle.State.PLAYING, "the counted share is untouched")


func test_ac06a_the_comparison_leaves_out_the_sliders() -> void:
	_build(4)
	var options: SoundOptions = SoundOptions.new()
	options.master_volume = FULL
	options.music_volume = FULL
	options.effects_volume = FULL
	options.voices_volume = 1
	options.interface_volume = FULL
	_sound.set_options(options)
	var oldest: SoundHandle = _ask(&"test.flat20")
	var others: Array[SoundHandle] = [_ask(&"test.flat20"), _ask(&"test.flat20")]
	_frame()
	var voice: SoundHandle = _ask(&"test.voice10")
	assert_eq(voice.state(), SoundHandle.State.PLAYING, "-10 dB against -20 dB, not -46")
	assert_eq(oldest.state(), SoundHandle.State.FADING, "the oldest of the three")
	for handle: SoundHandle in others:
		assert_eq(handle.state(), SoundHandle.State.PLAYING)


func test_a_displaced_voice_past_the_fade_spare_halts_the_oldest_fading_at_once() -> void:
	_build(4, 6, 1)
	var d02: SoundHandle = _ask(&"test.d02")
	var d04: SoundHandle = _ask(&"test.d04")
	_ask(&"test.d06")
	_frame()
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	_ask(&"test.act")
	assert_eq(d02.state(), SoundHandle.State.FADING)
	_ask(&"test.act")
	assert_eq(d04.state(), SoundHandle.State.FADING, "the next weakest moves to the fade spare")
	assert_eq(d02.state(), SoundHandle.State.ENDED, "the spare of 1 is full: the oldest fading halts")
	calls.clear()
	_out.take_calls(calls)
	var halts: int = 0
	for call: VoiceCall in calls:
		if call.kind == VoiceCall.Kind.HALT:
			halts += 1
	assert_eq(halts, 1, "halted at once, the engine's short ramp")

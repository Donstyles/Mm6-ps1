## Sound story 006 (TR-sound-018): a sound asked for in frame N starts in frame N, and a pending start
## displaced in its frame never takes a voice (GDD rules 18, 27; AC-29; ADR-0012 Decision 5,
## Validation 8). A hand-driven loop over `RecordingVoiceOutput`.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
## max_voices 16 with critical_reserve 2: 14 counted voices for sounds below Critical.
const MAX_VOICES: int = 16
const CRITICAL_RESERVE: int = 2
const VOICES: int = 28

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


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null


func _row(id: String, importance: String, level_db: float, loop: bool = false) -> Dictionary:
	return SoundDefs.def_row(id, {"importance": importance, "level_db": level_db, "loop": loop,
			"min_gap": 0.0, "max_instances": 8})


func _build() -> void:
	var rows: Array = [
		_row("test.a", "action", 0.0), _row("test.bed", "action", 0.0), _row("test.bed_b", "action", 0.0),
		_row("test.faint_bed", "detail", -24.0), _row("test.hum", "action", -20.0, true),
		_row("test.quiet", "action", -18.0), _row("test.mid", "action", -6.0),
		_row("test.quiet_hum", "action", -18.0, true),
	]
	var overrides: Dictionary = {}
	overrides["max_voices"] = MAX_VOICES
	overrides["critical_reserve"] = CRITICAL_RESERVE
	var harness: DataHarness = SoundDefs.load_files(SoundDefs.files(rows, overrides))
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
	_listener = FakeListenerView.new()
	_query = FakeWorldQuery.new()
	_sound = Sound.new()
	_loader = ToneTakeLoader.new()
	_chance = FixedChance.new()
	_sink = RecordingLogSink.new()
	_sound.setup(_view, defs, profiles, rooms, knobs, 4, _out, _loader, _listener,
			_query, _chance, Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_source.advance(FRAME)


func _ask(sound_name: StringName) -> SoundHandle:
	return _asks.play(sound_name, _request)


func _calls() -> Array[VoiceCall]:
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	return calls


func _starts_of(calls: Array[VoiceCall]) -> int:
	var count: int = 0
	for call: VoiceCall in calls:
		if call.kind == VoiceCall.Kind.START:
			count += 1
	return count


func test_a_sound_asked_for_in_frame_n_is_started_in_frame_n() -> void:
	_build()
	_source.advance(FRAME)
	var asked_in: int = _view.frame_index()
	var handle: SoundHandle = _ask(&"test.a")
	_sound.present(_view)
	assert_eq(handle.state(), SoundHandle.State.PLAYING)
	var calls: Array[VoiceCall] = _calls()
	assert_eq(calls.size(), 1)
	if calls.size() == 1:
		assert_eq(calls[0].kind, VoiceCall.Kind.START)
		assert_eq(calls[0].frame, asked_in, "zero frames later")


func test_twelve_requests_with_three_voices_free_rank_against_pending_starts() -> void:
	_build()
	var faint_bed: SoundHandle = _ask(&"test.faint_bed")
	for i: int in 10:
		_ask(&"test.bed" if i < 5 else &"test.bed_b")
	_sound.present(_view)
	assert_eq(_starts_of(_calls()), 11, "11 of 14 counted voices live; 3 free")
	_source.advance(FRAME)

	var hum: SoundHandle = _ask(&"test.hum")
	var quiet_1: SoundHandle = _ask(&"test.quiet")
	var quiet_2: SoundHandle = _ask(&"test.quiet")
	var quiet_3: SoundHandle = _ask(&"test.quiet")
	assert_eq(faint_bed.state(), SoundHandle.State.FADING, "the Detail bed is weakest: displaced by quiet_3")
	var mids: Array[SoundHandle] = []
	for i: int in 4:
		mids.append(_ask(&"test.mid"))
	assert_eq(hum.state(), SoundHandle.State.SLEEPING, "a pending loop displaced in its frame sleeps")
	assert_eq(quiet_1.state(), SoundHandle.State.ENDED, "pending singles displaced in their frame end")
	assert_eq(quiet_2.state(), SoundHandle.State.ENDED)
	assert_eq(quiet_3.state(), SoundHandle.State.ENDED, "itself displaced later")
	assert_eq(faint_bed.state(), SoundHandle.State.FADING, "a live voice once displaced stays displaced")
	var late: Array[SoundHandle] = [_ask(&"test.quiet"), _ask(&"test.quiet"), _ask(&"test.quiet")]
	for handle: SoundHandle in late:
		assert_eq(handle.state(), SoundHandle.State.REFUSED, "quieter than every counted sound")
		assert_eq(handle.refusal(), &"no_voice")
	var late_loop: SoundHandle = _ask(&"test.quiet_hum")
	assert_eq(late_loop.state(), SoundHandle.State.SLEEPING, "a loop not started sleeps")

	_sound.present(_view)
	var calls: Array[VoiceCall] = _calls()
	assert_eq(_starts_of(calls), 4, "only the four mids take voices")
	for call: VoiceCall in calls:
		assert_eq(call.kind == VoiceCall.Kind.START or call.kind == VoiceCall.Kind.GAIN, true,
				"no halt: the displaced bed fades")
	for handle: SoundHandle in mids:
		assert_eq(handle.state(), SoundHandle.State.PLAYING)
	assert_eq(hum.state(), SoundHandle.State.SLEEPING)
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	var counted: int = 0
	for row: VoiceLevel in levels:
		if row.state == SoundHandle.State.PLAYING:
			counted += 1
	assert_eq(counted, 14, "never above the counted share")


func test_stop_on_a_pending_start_ends_it_with_no_call() -> void:
	_build()
	var handle: SoundHandle = _ask(&"test.a")
	_asks.stop(handle)
	assert_eq(handle.state(), SoundHandle.State.ENDED)
	_sound.present(_view)
	assert_eq(_calls().size(), 0)

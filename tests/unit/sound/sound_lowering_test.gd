## Sound story 014 (TR-sound-012): a heard Tell, Signature or Critical lowers what matters less by
## formula 5, the deepest only, once a frame, moving at a steady rate, and only while its loudness
## at the ear is at or above `duck_gain_floor` (GDD rule 19; AC-21, AC-21a; ADR-0012 Decision 9).
extends "res://tests/support/test_case.gd"

const STEP: float = 0.01
const VOICES: int = 44
const LONG_S: float = 100.0
const SHORT_S: float = 0.3
const ATTACK_FRAMES: int = 6
const RELEASE_FRAMES: int = 45
const DB_TOLERANCE: float = 0.05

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


func _row(id: String, overrides: Dictionary) -> Dictionary:
	var row: Dictionary = {"min_gap": 0.0, "visible_equivalent": "hud_test"}
	row.merge(overrides, true)
	return SoundDefs.def_row(id, row)


func _build() -> void:
	var rows: Array = [
		_row("test.detail_loop", {"importance": "detail", "loop": true}),
		_row("test.action", {}),
		_row("test.fx_detail", {"importance": "detail"}),
		_row("test.music_detail", {"importance": "detail", "group": "music"}),
		_row("test.music_signature", {"importance": "signature", "group": "music"}),
		_row("test.tell", {"importance": "tell"}),
		_row("test.critical", {"importance": "critical"}),
		_row("test.ui_critical", {"importance": "critical", "group": "interface", "clock": "interface"}),
		_row("test.ui_tell", {"importance": "tell", "group": "interface", "clock": "interface"}),
		_row("test.ui_detail", {"importance": "detail", "group": "interface", "clock": "interface"}),
		_row("test.placed_tell", {"importance": "tell", "placement": "placed", "profile": "medium"}),
	]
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
	_listener = FakeListenerView.new()
	_query = FakeWorldQuery.new()
	_loader = ToneTakeLoader.new()
	_loader.default_length = LONG_S
	for short: String in ["tell", "critical", "ui_critical", "ui_tell"]:
		_loader.lengths["res://assets/audio/test/test_%s.wav" % short] = SHORT_S
	_chance = FixedChance.new()
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, knobs, 4, _out, _loader, _listener,
			_query, _chance, Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_source.set_next(STEP, STEP)
	_source.advance(STEP)


func _frames(count: int) -> void:
	for i: int in count:
		_source.advance(STEP)
		_sound.present(_view)


func _gain_of(sound_name: StringName) -> float:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name and row.state != SoundHandle.State.ENDED:
			return row.gain
	return -1.0


func _db(gain: float) -> float:
	return linear_to_db(gain)


func _expect_db(sound_name: StringName, expected_db: float, label: String) -> void:
	var gain: float = _gain_of(sound_name)
	assert_true(gain > 0.0, "%s is playing" % label)
	assert_almost_eq(_db(gain), expected_db, DB_TOLERANCE, label)


func test_ac21_a_tell_lowers_three_by_4_db_a_critical_makes_it_10_not_14_and_it_lifts() -> void:
	_build()
	_asks.play(&"test.detail_loop", _request)
	_asks.play(&"test.action", _request)
	_asks.play(&"test.music_detail", _request)
	_frames(2)
	_expect_db(&"test.detail_loop", 0.0, "loop before")
	_asks.play(&"test.tell", _request)
	_frames(ATTACK_FRAMES)
	_expect_db(&"test.detail_loop", -4.0, "Detail loop under a Tell")
	_expect_db(&"test.action", -4.0, "Action sound under a Tell")
	_expect_db(&"test.music_detail", -4.0, "music cue under a Tell")
	_expect_db(&"test.tell", 0.0, "the Tell is not lowered")
	_asks.play(&"test.critical", _request)
	_frames(ATTACK_FRAMES)
	_expect_db(&"test.detail_loop", -10.0, "Critical too: 10 dB, not 14")
	_expect_db(&"test.action", -10.0, "Action under both")
	_frames(30)
	_frames(RELEASE_FRAMES)
	assert_eq(_gain_of(&"test.tell"), -1.0, "both ended")
	_expect_db(&"test.detail_loop", 0.0, "lowering gone within duck_release")
	_expect_db(&"test.music_detail", 0.0, "music lifted")


func test_ac21_the_lowering_moves_at_a_steady_rate_not_in_one_step() -> void:
	_build()
	_asks.play(&"test.fx_detail", _request)
	_frames(2)
	_asks.play(&"test.tell", _request)
	_frames(1)
	var partway: float = _db(_gain_of(&"test.fx_detail"))
	assert_true(partway < -0.5 and partway > -3.9, "partway to -4 dB after 1 frame, got %f" % partway)


func test_ac21_a_signature_music_cue_is_not_lowered_by_a_tell_and_lowers_by_8() -> void:
	_build()
	_asks.play(&"test.fx_detail", _request)
	_asks.play(&"test.music_signature", _request)
	_frames(2)
	_asks.play(&"test.tell", _request)
	_frames(ATTACK_FRAMES)
	_expect_db(&"test.music_signature", 0.0, "Signature music cue is not lowered by a Tell")
	_expect_db(&"test.fx_detail", -8.0, "Detail Effects sound under a Signature: 8 dB")
	_asks.play(&"test.music_detail", _request)
	_frames(ATTACK_FRAMES)
	_expect_db(&"test.music_detail", -8.0, "Detail music cue under a Signature")


func test_ac21_interface_sounds_are_never_lowered_but_an_interface_critical_lowers_by_10() -> void:
	_build()
	_asks.play(&"test.fx_detail", _request)
	_asks.play(&"test.ui_detail", _request)
	_frames(2)
	_asks.play(&"test.ui_critical", _request)
	_frames(ATTACK_FRAMES)
	_expect_db(&"test.fx_detail", -10.0, "Effects Detail under an Interface Critical")
	_expect_db(&"test.ui_detail", 0.0, "Interface Detail never lowered")
	_frames(30 + RELEASE_FRAMES)
	_asks.play(&"test.ui_tell", _request)
	_frames(ATTACK_FRAMES)
	_expect_db(&"test.fx_detail", -4.0, "Effects Detail under an Interface Tell")
	_expect_db(&"test.ui_detail", 0.0, "Interface Detail not lowered by a Tell")


func _placed_tell_at(metres: float, effects_step: int) -> float:
	_build()
	var options: SoundOptions = SoundOptions.new()
	options.master_volume = 10
	options.music_volume = 10
	options.effects_volume = effects_step
	options.voices_volume = 10
	options.interface_volume = 10
	_sound.set_options(options)
	_asks.play(&"test.fx_detail", _request)
	_frames(2)
	var before: float = _gain_of(&"test.fx_detail")
	var placed: SoundRequest = SoundRequest.new()
	placed.position = Vector3(0.0, 0.0, -metres)
	placed.has_position = true
	var handle: SoundHandle = _asks.play(&"test.placed_tell", placed)
	assert_eq(handle.state(), SoundHandle.State.PLAYING, "the placed Tell plays")
	_frames(ATTACK_FRAMES)
	return _db(_gain_of(&"test.fx_detail") / before)


func test_ac21a_a_placed_tell_at_25_m_lowers_nothing() -> void:
	assert_almost_eq(_placed_tell_at(25.0, 10), 0.0, DB_TOLERANCE, "under the floor")


func test_ac21a_a_placed_tell_at_23_m_lowers_by_4_db() -> void:
	assert_almost_eq(_placed_tell_at(23.0, 10), -4.0, DB_TOLERANCE, "over the floor")


func test_ac21a_the_effects_slider_at_1_changes_neither_answer() -> void:
	assert_almost_eq(_placed_tell_at(25.0, 1), 0.0, DB_TOLERANCE, "25 m, slider 1")
	after_each()
	assert_almost_eq(_placed_tell_at(23.0, 1), -4.0, DB_TOLERANCE, "23 m, slider 1")

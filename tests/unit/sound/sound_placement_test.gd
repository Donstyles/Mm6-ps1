## Sound story 022 (TR-sound-007): Slot, Party and Placed sounds lean and fade by formulas 2 to 4,
## a single beyond `far` is refused and a loop sleeps and wakes when the listener comes back in range
## (GDD rules 10, 11, 13; AC-13, AC-14, AC-15; ADR-0012 Decisions 9 and 14).
extends "res://tests/support/test_case.gd"

const STEP: float = 0.01
const VOICES: int = 44
const LONG_S: float = 100.0
const TOLERANCE: float = 0.0001
const DISTANCES: Array[float] = [1.0, 2.0, 9.0, 16.0]
const GAINS: Array[float] = [1.0, 1.0, 0.5625, 0.25]
const ANGLES: Array[float] = [0.0, 30.0, 90.0, 180.0, -90.0]
const PANS: Array[float] = [0.0, 0.4, 0.8, 0.0, -0.8]

var _view: ClockView
var _source: ManualClockSource
var _out: RecordingVoiceOutput
var _sink: RecordingLogSink
var _listener: FakeListenerView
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


func _build(knob_overrides: Dictionary = {}) -> void:
	var rows: Array = [
		SoundDefs.def_row("test.slot", {"placement": "slot", "min_gap": 0.0, "max_instances": 8}),
		SoundDefs.def_row("test.party", {"placement": "party", "min_gap": 0.0}),
		SoundDefs.def_row("test.single", {"placement": "placed", "profile": "medium", "min_gap": 0.0}),
		SoundDefs.def_row("test.loop", {"placement": "placed", "profile": "medium", "loop": true, "min_gap": 0.0}),
	]
	for at: int in 5:
		rows.append(SoundDefs.def_row("test.p%d" % at, {"placement": "placed", "profile": "medium", "min_gap": 0.0}))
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
	var loader: ToneTakeLoader = ToneTakeLoader.new()
	loader.default_length = LONG_S
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _out, loader, _listener,
			FakeWorldQuery.new(), FixedChance.new(), Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_source.set_next(STEP, STEP)
	_source.advance(STEP)


func _frames(count: int) -> void:
	for i: int in count:
		_source.advance(STEP)
		_sound.present(_view)


func _rows_of(sound_name: StringName) -> Array[VoiceLevel]:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	var found: Array[VoiceLevel] = []
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name and row.state != SoundHandle.State.ENDED:
			found.append(row)
	return found


func _ask_slots() -> Array[float]:
	for slot: int in range(1, 5):
		_request.reset()
		_request.slot = slot
		_asks.play(&"test.slot", _request)
	_frames(1)
	var leans: Array[float] = []
	for row: VoiceLevel in _rows_of(&"test.slot"):
		leans.append(row.lean)
	return leans


func test_ac13_slots_lean_by_formula_2_at_width_0_6() -> void:
	_build()
	var leans: Array[float] = _ask_slots()
	assert_eq(leans.size(), 4, "four slot sounds")
	var expected: Array[float] = [-0.45, -0.15, 0.15, 0.45]
	for at: int in leans.size():
		assert_almost_eq(leans[at], expected[at], TOLERANCE, "slot %d" % (at + 1))


func test_ac13_slots_all_lean_0_at_width_0() -> void:
	_build({"party_pan_width": 0.0})
	for lean: float in _ask_slots():
		assert_eq(lean, 0.0, "centre")


func test_ac13_slot_0_and_5_are_refused_and_reported() -> void:
	_build()
	for slot: int in [0, 5]:
		_request.reset()
		_request.slot = slot
		var handle: SoundHandle = _asks.play(&"test.slot", _request)
		assert_eq(handle.state(), SoundHandle.State.REFUSED, "slot %d" % slot)
		assert_eq(handle.refusal(), &"bad_request")
	assert_eq(_sink.fault_count(), 2, "both reported")


func test_ac13_a_party_sound_is_centred_at_full_distance_gain() -> void:
	_build()
	_listener.transform = Transform3D(Basis.IDENTITY, Vector3(50.0, 0.0, 0.0))
	_request.reset()
	_asks.play(&"test.party", _request)
	_frames(2)
	var rows: Array[VoiceLevel] = _rows_of(&"test.party")
	assert_eq(rows.size(), 1, "playing")
	assert_eq(rows[0].lean, 0.0, "centre")
	assert_eq(rows[0].gain, 1.0, "no distance fade")


func test_ac14_a_source_leans_by_its_angle_at_pan_width_0_8() -> void:
	_build()
	for at: int in ANGLES.size():
		var angle: float = deg_to_rad(ANGLES[at])
		_request.reset()
		_request.has_position = true
		_request.position = Vector3(sin(angle) * 10.0, 0.0, -cos(angle) * 10.0)
		_asks.play(StringName("test.p%d" % at), _request)
	_frames(1)
	for at: int in ANGLES.size():
		var rows: Array[VoiceLevel] = _rows_of(StringName("test.p%d" % at))
		assert_eq(rows.size(), 1, "playing at %d" % at)
		assert_almost_eq(rows[0].lean, PANS[at], TOLERANCE, "angle %s" % ANGLES[at])


func test_ac14_a_turn_moves_the_lean_and_a_source_at_the_listener_is_centred() -> void:
	_build()
	_request.reset()
	_request.has_position = true
	_request.position = Vector3(0.0, 0.0, -10.0)
	_asks.play(&"test.p0", _request)
	_request.position = Vector3.ZERO
	_asks.play(&"test.p1", _request)
	_frames(1)
	assert_almost_eq(_rows_of(&"test.p0")[0].lean, 0.0, TOLERANCE, "ahead")
	_listener.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), Vector3.ZERO)
	_frames(1)
	assert_almost_eq(_rows_of(&"test.p0")[0].lean, 0.8, TOLERANCE, "after a 90 degree left turn")
	var here: Array[VoiceLevel] = _rows_of(&"test.p1")
	assert_eq(here[0].lean, 0.0, "at the listener")
	assert_eq(here[0].gain, 1.0, "full gain at the listener")


func test_ac15_distance_gain_on_the_medium_profile() -> void:
	_build()
	for at: int in DISTANCES.size():
		_request.reset()
		_request.has_position = true
		_request.position = Vector3(0.0, 0.0, -DISTANCES[at])
		_asks.play(StringName("test.p%d" % at), _request)
	_frames(1)
	for at: int in DISTANCES.size():
		assert_almost_eq(_rows_of(StringName("test.p%d" % at))[0].gain, GAINS[at], TOLERANCE, "%s m" % DISTANCES[at])
	assert_eq(SoundFormulas.distance_gain(30.0, 2.0, 30.0, 2.0), 0.0, "gone at 30 m")


func test_ac15_a_single_at_31_m_is_refused() -> void:
	_build()
	_request.reset()
	_request.has_position = true
	_request.position = Vector3(0.0, 0.0, -31.0)
	var handle: SoundHandle = _asks.play(&"test.single", _request)
	assert_eq(handle.state(), SoundHandle.State.REFUSED)
	assert_eq(handle.refusal(), &"beyond_far")


func test_ac15_a_moving_source_fades_as_it_goes() -> void:
	_build()
	_request.reset()
	_request.has_position = true
	_request.position = Vector3(0.0, 0.0, -2.0)
	var handle: SoundHandle = _asks.play(&"test.single", _request)
	_frames(1)
	assert_almost_eq(_rows_of(&"test.single")[0].gain, 1.0, TOLERANCE, "near")
	_asks.place(handle, Vector3(0.0, 0.0, -16.0))
	_frames(1)
	assert_almost_eq(_rows_of(&"test.single")[0].gain, 0.25, TOLERANCE, "moved to 16 m")


func test_ac15_a_loop_at_31_m_sleeps_and_wakes_when_the_listener_reaches_20_m() -> void:
	_build()
	_request.reset()
	_request.has_position = true
	_request.source_key = &"far_source"
	_request.position = Vector3(0.0, 0.0, -31.0)
	var handle: SoundHandle = _asks.play(&"test.loop", _request)
	assert_eq(handle.state(), SoundHandle.State.SLEEPING, "asked far away")
	_frames(30)
	assert_eq(handle.state(), SoundHandle.State.SLEEPING, "still asleep")
	assert_eq(_rows_of(&"test.loop").size(), 0, "no voice")
	_listener.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -11.0))
	var limit: int = ceili((_knobs.recheck_time + _knobs.wake_fade) / STEP) + 2
	var woke_at: int = -1
	for at: int in limit:
		_frames(1)
		if handle.state() == SoundHandle.State.PLAYING:
			woke_at = at
			break
	assert_ge(float(woke_at), 0.0, "woke within recheck_time + wake_fade")


func test_a_loop_that_drifts_beyond_far_sleeps_and_frees_its_voice() -> void:
	_build()
	_request.reset()
	_request.has_position = true
	_request.source_key = &"drifter"
	_request.position = Vector3(0.0, 0.0, -5.0)
	var handle: SoundHandle = _asks.play(&"test.loop", _request)
	_frames(2)
	assert_eq(handle.state(), SoundHandle.State.PLAYING)
	_asks.place(handle, Vector3(0.0, 0.0, -40.0))
	_frames(2)
	assert_eq(handle.state(), SoundHandle.State.SLEEPING)
	assert_eq(_rows_of(&"test.loop").size(), 0, "voice freed")

## Sound story 030 (TR-sound-005): only definitions with `follows_world_speed` on the world clock
## change speed with the world, and at speed 0 they stand still without being Held; importance
## alone makes nothing follow; a world sound's `min_gap` counts world time (GDD rules 6, 8; AC-11;
## ADR-0012 Decision 7, Validation 5). A hand-driven loop over `RecordingVoiceOutput` and a
## `ManualClockSource` writing through a `ClockWriter`.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const VOICES: int = 44
const TAKE_S: float = 10.0
const LOOP_S: float = 1.0
const SLOW: float = 0.2
const HALF: float = 0.5
const SLOW_FOR_S: float = 0.3
const STILL_FOR_S: float = 0.5
const HALF_FOR_S: float = 0.4
const WIND_STILL_FOR_S: float = 0.3
const GAP_S: float = 0.5
const GAP_EARLY_REAL_S: float = 0.6
const GAP_DUE_REAL_S: float = 2.5
const LOOP_HALF_FOR_S: float = 2.4
const PLACE_TOLERANCE: float = 0.0001

var _view: ClockView
var _source: ManualClockSource
var _out: RecordingVoiceOutput
var _sink: RecordingLogSink
var _sound: Sound
var _asks: SoundRequests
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


func _build() -> void:
	var rows: Array = [
		_row("test.action", {}),
		_row("test.tell", {"importance": "tell"}),
		_row("test.gapped", {"min_gap": GAP_S}),
		_row("creature.test.windup", {"importance": "tell", "follows_world_speed": true}),
		_row("act.test.windup", {"follows_world_speed": true}),
		_row("test.ui_tell", {"group": "interface", "importance": "tell", "follows_world_speed": true}),
		_row("test.stage_follows", {"clock": "stage", "follows_world_speed": true}),
		_row("test.follow_loop", {"loop": true, "follows_world_speed": true}),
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
	var loader: ToneTakeLoader = ToneTakeLoader.new()
	loader.default_length = TAKE_S
	loader.lengths["res://assets/audio/test/test_follow_loop.wav"] = LOOP_S
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _out, loader, FakeListenerView.new(),
			FakeWorldQuery.new(), FixedChance.new(), Log.new(_sink))
	_asks = _sound.requests()
	_speed(1.0)
	_source.advance(FRAME)


## The world runs at `speed`: its step is the frame's times `speed`, as Game flow writes it.
func _speed(speed: float) -> void:
	_source.set_next(FRAME * speed, FRAME, speed)


func _frames_for(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		_source.advance(FRAME)
		_sound.present(_view)


func _play(sound_name: StringName) -> SoundHandle:
	var handle: SoundHandle = _asks.play(sound_name, SoundRequest.new())
	assert_eq(handle.state(), SoundHandle.State.PLAYING, "%s plays" % sound_name)
	return handle


func _row_of(sound_name: StringName) -> VoiceLevel:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name:
			return row
	return null


func _place_of(sound_name: StringName) -> float:
	return _row_of(sound_name).place_s


func _calls_of(kind: VoiceCall.Kind, voice: int) -> Array[float]:
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	var values: Array[float] = []
	for call: VoiceCall in calls:
		if call.kind == kind and call.voice == voice:
			values.append(call.values[0])
	return values


func test_ac11_an_action_world_sound_without_the_field_keeps_pitch_and_moves_on_through_speed_0() -> void:
	_build()
	var action: SoundHandle = _play(&"test.action")
	_sound.present(_view)
	var voice: int = _row_of(&"test.action").voice
	var start: float = _place_of(&"test.action")
	_calls_of(VoiceCall.Kind.PITCH, voice)
	_speed(SLOW)
	_frames_for(SLOW_FOR_S)
	_speed(0.0)
	var still_ok: bool = true
	for i: int in roundi(STILL_FOR_S / FRAME):
		_frames_for(FRAME)
		still_ok = still_ok and action.state() == SoundHandle.State.PLAYING
	assert_true(still_ok, "stays Playing, never Held")
	assert_eq(_row_of(&"test.action").pitch, 1.0, "its pitch is unchanged")
	assert_almost_eq(_place_of(&"test.action") - start, SLOW_FOR_S + STILL_FOR_S, PLACE_TOLERANCE, "moved on by 0.8 s")
	assert_eq(_calls_of(VoiceCall.Kind.PITCH, voice).size(), 0, "no pitch was pushed")


func test_ac11_a_world_sounds_min_gap_counts_world_time() -> void:
	_build()
	_play(&"test.gapped")
	_sound.present(_view)
	_speed(SLOW)
	_frames_for(GAP_EARLY_REAL_S)
	var early: SoundHandle = _asks.play(&"test.gapped", SoundRequest.new())
	assert_eq(early.refusal(), &"min_gap", "0.6 s real is 0.12 s of world time: not started")
	_frames_for(GAP_DUE_REAL_S - GAP_EARLY_REAL_S)
	var due: SoundHandle = _asks.play(&"test.gapped", SoundRequest.new())
	assert_eq(due.state(), SoundHandle.State.PLAYING, "2.5 s real is 0.5 s of world time: it plays")


func test_ac11_a_tell_without_the_field_is_unchanged_at_half_speed() -> void:
	_build()
	_play(&"test.tell")
	_sound.present(_view)
	var start: float = _place_of(&"test.tell")
	_speed(HALF)
	_frames_for(HALF_FOR_S)
	assert_eq(_row_of(&"test.tell").pitch, 1.0, "importance alone does not make a sound follow")
	assert_almost_eq(_place_of(&"test.tell") - start, HALF_FOR_S, PLACE_TOLERANCE, "at its own speed")


func test_ac11_a_creatures_windup_follows_world_speed_and_stands_still_at_0_unheld() -> void:
	_windup_follows(&"creature.test.windup")


func test_ac11_a_heros_windup_follows_world_speed_and_stands_still_at_0_unheld() -> void:
	_windup_follows(&"act.test.windup")


func _windup_follows(sound_name: StringName) -> void:
	_build()
	var windup: SoundHandle = _play(sound_name)
	var ui: SoundHandle = _play(&"test.ui_tell")
	var stage: SoundHandle = _play(&"test.stage_follows")
	_sound.present(_view)
	var voice: int = _row_of(sound_name).voice
	var start: float = _place_of(sound_name)
	var ui_start: float = _place_of(&"test.ui_tell")
	var stage_start: float = _place_of(&"test.stage_follows")
	_calls_of(VoiceCall.Kind.PITCH, voice)
	_speed(HALF)
	_frames_for(HALF_FOR_S)
	var moved: float = _place_of(sound_name) - start
	assert_almost_eq(moved, HALF_FOR_S * HALF, PLACE_TOLERANCE, "0.2 s moved on in 0.4 s at speed 0.5")
	assert_almost_eq(_row_of(sound_name).pitch, HALF, PLACE_TOLERANCE, "its speed was 0.5")
	assert_eq(_calls_of(VoiceCall.Kind.PITCH, voice), [HALF] as Array[float], "pushed once")
	_speed(0.0)
	_frames_for(FRAME)
	var still_at: float = _place_of(sound_name)
	var not_held: bool = true
	for i: int in roundi(WIND_STILL_FOR_S / FRAME):
		_frames_for(FRAME)
		not_held = not_held and windup.state() == SoundHandle.State.PLAYING and not _row_of(sound_name).is_held
	assert_true(not_held, "stands still without being Held")
	assert_eq(_place_of(sound_name), still_at, "its place does not move")
	assert_true(_row_of(sound_name).pitch > 0.0, "pitch is never 0")
	var paused: Array[VoiceCall] = []
	_out.take_calls(paused)
	var pauses: Array[float] = []
	var gains_on_voice: int = 0
	for call: VoiceCall in paused:
		if call.voice != voice:
			continue
		if call.kind == VoiceCall.Kind.PAUSED:
			pauses.append(call.values[0])
		elif call.kind == VoiceCall.Kind.GAIN:
			gains_on_voice += 1
		elif call.kind == VoiceCall.Kind.PITCH:
			fail("a pitch was pushed at speed 0: %s" % str(call.values))
	assert_eq(pauses, [1.0] as Array[float], "paused once, with no designed fade")
	assert_eq(gains_on_voice, 0, "no fade: its gain was not touched")
	_speed(1.0)
	_frames_for(FRAME)
	assert_eq(_calls_of(VoiceCall.Kind.PAUSED, voice), [0.0] as Array[float], "released when the speed returns")
	assert_almost_eq(_row_of(sound_name).pitch, 1.0, PLACE_TOLERANCE, "back to its own pitch")
	assert_true(_place_of(sound_name) > still_at, "goes on")
	var real: float = HALF_FOR_S + FRAME + WIND_STILL_FOR_S + FRAME
	assert_eq(ui.state(), SoundHandle.State.PLAYING)
	assert_almost_eq(_place_of(&"test.ui_tell") - ui_start, real, PLACE_TOLERANCE, "an Interface Tell plays on at its own speed")
	assert_eq(_row_of(&"test.ui_tell").pitch, 1.0)
	assert_eq(stage.state(), SoundHandle.State.PLAYING)
	assert_almost_eq(_place_of(&"test.stage_follows") - stage_start, real, PLACE_TOLERANCE, "the field does nothing on the stage clock")
	assert_eq(_sink.entries.size(), 0, "nothing reported")


func test_ac11_a_following_loops_place_wraps_at_its_loop_points() -> void:
	_build()
	_play(&"test.follow_loop")
	_sound.present(_view)
	var start: float = _place_of(&"test.follow_loop")
	_speed(HALF)
	_frames_for(LOOP_HALF_FOR_S)
	var expected: float = fmod(start + LOOP_HALF_FOR_S * HALF, LOOP_S)
	assert_almost_eq(_place_of(&"test.follow_loop"), expected, PLACE_TOLERANCE, "1.2 s on wraps to 0.2 s")
	assert_true(_place_of(&"test.follow_loop") < LOOP_S, "inside the loop")

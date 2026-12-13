## Sound story 026 (TR-sound-017): a removed source's loop fades out over `unload_fade` while its
## single plays out at the last position; `area_left` ends every world and stage sound in the next
## step, held and sleeping ones included, unheard, while interface voices play on, and clears the
## per-name and per-source tables; nothing of Sound is saved (GDD rule 26; AC-28; ADR-0012
## Decision 14, Validation 10). A hand-driven loop over `RecordingVoiceOutput` and a
## `ManualClockSource` writing through a `ClockWriter`; `_on_area_left` is called directly.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const VOICES: int = 44
const LOOP_S: float = 2.0
const SINGLE_S: float = 1.0
const BEFORE_REMOVAL_S: float = 0.2
const LONG_GAP_S: float = 2.0
const SOURCE: StringName = &"creature_1"
const NEAR_SOURCE: Vector3 = Vector3(2.0, 0.0, -3.0)
const FAR_SOURCE: Vector3 = Vector3(0.0, 0.0, -1000.0)
## Method-name parts a save system would look for; Sound must expose none of them.
const SAVE_WORDS: Array[String] = ["save", "serial", "persist", "snapshot", "to_dict", "save_data", "restore"]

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


func _build() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.loop", {"placement": "placed", "profile": "medium", "loop": true, "min_gap": 0.0}),
		SoundDefs.def_row("test.single", {"placement": "placed", "profile": "medium", "min_gap": 0.0}),
		SoundDefs.def_row("test.world", {"min_gap": 0.0}),
		SoundDefs.def_row("test.stage", {"clock": "stage", "min_gap": 0.0}),
		SoundDefs.def_row("test.gapped", {"min_gap": LONG_GAP_S, "max_instances": 1}),
		SoundDefs.def_row("test.ui_loop", {"group": "interface", "loop": true, "min_gap": 0.0}),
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
	loader.default_length = LOOP_S
	loader.lengths["res://assets/audio/test/test_single.wav"] = SINGLE_S
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _out, loader, FakeListenerView.new(),
			FakeWorldQuery.new(), FixedChance.new(), Log.new(_sink))
	_asks = _sound.requests()
	_run()
	_source.advance(FRAME)


func _run() -> void:
	_source.set_next(FRAME, FRAME)


func _stop_world() -> void:
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)


func _frame() -> void:
	_source.advance(FRAME)
	_sound.present(_view)


func _play(sound_name: StringName, source_key: StringName = &"", position: Vector3 = NEAR_SOURCE) -> SoundHandle:
	var request: SoundRequest = SoundRequest.new()
	request.source_key = source_key
	request.position = position
	request.has_position = true
	return _asks.play(sound_name, request)


func _row_of(sound_name: StringName) -> VoiceLevel:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name:
			return row
	return null


func test_ac28_a_removed_sources_loop_fades_over_unload_fade_and_its_single_plays_out() -> void:
	_build()
	var loop: SoundHandle = _play(&"test.loop", SOURCE)
	var single: SoundHandle = _play(&"test.single", SOURCE)
	_sound.present(_view)
	for i: int in roundi(BEFORE_REMOVAL_S / FRAME):
		_frame()
	assert_eq(loop.state(), SoundHandle.State.PLAYING)
	assert_eq(single.state(), SoundHandle.State.PLAYING)
	var lean_before: float = _row_of(&"test.single").lean
	_asks.stop(loop, true)
	var frames_to_end: int = 0
	while loop.state() != SoundHandle.State.ENDED and frames_to_end < 600:
		_frame()
		frames_to_end += 1
		if loop.state() != SoundHandle.State.ENDED:
			assert_eq(loop.state(), SoundHandle.State.FADING, "fading out until it ends")
	assert_eq(loop.state(), SoundHandle.State.ENDED, "the loop has Ended")
	assert_true(frames_to_end * FRAME <= _knobs.unload_fade + FRAME, "within unload_fade")
	assert_true(frames_to_end * FRAME >= _knobs.unload_fade - FRAME,
			"over unload_fade (%.3f s), not steal_fade: ended after %.3f s" % [_knobs.unload_fade, frames_to_end * FRAME])
	assert_eq(single.state(), SoundHandle.State.PLAYING, "the single plays on")
	assert_almost_eq(_row_of(&"test.single").lean, lean_before, 0.000001, "at the source's last position")
	var played: float = BEFORE_REMOVAL_S + frames_to_end * FRAME
	while single.state() == SoundHandle.State.PLAYING and played < SINGLE_S + 1.0:
		_frame()
		played += FRAME
	assert_eq(single.state(), SoundHandle.State.ENDED, "the single played to its end")
	assert_almost_eq(played, SINGLE_S, 2.0 * FRAME, "at its own length, not cut short")


func test_ac28_area_left_ends_every_world_and_stage_sound_in_the_next_step_unheard() -> void:
	_build()
	var world: SoundHandle = _play(&"test.world")
	var loop: SoundHandle = _play(&"test.loop", SOURCE)
	var stage: SoundHandle = _play(&"test.stage")
	var sleeper: SoundHandle = _play(&"test.loop", &"creature_2", FAR_SOURCE)
	var gapped: SoundHandle = _play(&"test.gapped")
	_sound.present(_view)
	assert_eq(sleeper.state(), SoundHandle.State.SLEEPING, "beyond far, so asleep")
	_stop_world()
	for i: int in roundi((_knobs.hold_fade + 0.1) / FRAME):
		_frame()
	var ui: SoundHandle = _play(&"test.ui_loop", &"menu")
	_frame()
	for held: SoundHandle in [world, loop, stage]:
		assert_eq(held.state(), SoundHandle.State.HELD, "Held under the stop")
	assert_eq(ui.state(), SoundHandle.State.PLAYING)
	var held_voices: Array[int] = []
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.is_held:
			held_voices.append(row.voice)
	assert_eq(held_voices.size(), 4, "the three, and the gapped world single")
	var ui_place: float = _row_of(&"test.ui_loop").place_s
	var drained: Array[VoiceCall] = []
	_out.take_calls(drained)

	_sound._on_area_left(&"old_place")
	assert_eq(world.state(), SoundHandle.State.HELD, "the handler only records")
	_frame()

	for gone: SoundHandle in [world, loop, stage, gapped, sleeper]:
		assert_eq(gone.state(), SoundHandle.State.ENDED, "Ended in the next step")
	assert_eq(ui.state(), SoundHandle.State.PLAYING, "interface voices play on")
	assert_true(_row_of(&"test.ui_loop").place_s > ui_place, "and move on")
	var calls: Array[VoiceCall] = []
	_out.take_calls(calls)
	var halted: Array[int] = []
	for call: VoiceCall in calls:
		if not held_voices.has(call.voice):
			continue
		match call.kind:
			VoiceCall.Kind.HALT:
				halted.append(call.voice)
			VoiceCall.Kind.GAIN:
				assert_eq(call.values[0], 0.0, "no held sound rose: none was heard")
			VoiceCall.Kind.START:
				fail("voice %d was started again" % call.voice)
			VoiceCall.Kind.PAUSED:
				assert_true(halted.has(call.voice),
						"voice %d was released before it was halted: it could be heard" % call.voice)
	halted.sort()
	held_voices.sort()
	assert_eq(halted, held_voices, "each held voice halted at once")
	assert_null(_row_of(&"test.world"), "its voice is free")

	_run()
	_frame()
	var again: SoundHandle = _play(&"test.loop", SOURCE)
	assert_ne(again, loop, "a second loop for an old source_key gets a new handle")
	assert_eq(again.state(), SoundHandle.State.PLAYING)
	var gapped_again: SoundHandle = _play(&"test.gapped")
	assert_eq(gapped_again.state(), SoundHandle.State.PLAYING, "min_gap was reset")
	var gapped_third: SoundHandle = _play(&"test.gapped")
	assert_eq(gapped_third.refusal(), &"min_gap", "and counts again from the new start")
	_frame()
	assert_eq(gapped_again.state(), SoundHandle.State.PLAYING, "max_instances 1 counts nothing from the old place")
	assert_eq(_sink.fault_count(), 0)


func test_ac28_area_left_recorded_once_clears_once() -> void:
	_build()
	var world: SoundHandle = _play(&"test.world")
	_frame()
	_sound._on_area_left(&"old_place")
	assert_true(_sound.area_left_recorded(), "recorded until the next step")
	_frame()
	assert_false(_sound.area_left_recorded(), "the step has left the place")
	assert_eq(world.state(), SoundHandle.State.ENDED)
	var next: SoundHandle = _play(&"test.world")
	_frame()
	_frame()
	assert_eq(next.state(), SoundHandle.State.PLAYING, "a later step does not end the new place's sounds")


func test_ac28_sound_holds_nothing_a_save_could_read() -> void:
	_build()
	for method: Dictionary in _sound.get_method_list():
		var method_name: String = String(method["name"]).to_lower()
		for word: String in SAVE_WORDS:
			assert_false(method_name.contains(word), "Sound exposes %s, which a save could read" % method_name)
	assert_eq(_sound.get_groups().size(), 0, "Sound joins no group a save could walk")

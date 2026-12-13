## Sound story 015 (TR-sound-022, TR-sound-013): a Tell-or-above request that passes rules 1, 7, 11
## and 16 is announced in its frame's Sound step, heard or not; one that fails them is not
## (GDD rules 20, 21; AC-23; ADR-0012 Decision 5).
extends "res://tests/support/test_case.gd"

const STEP: float = 0.01
const VOICES: int = 44
const LONG_S: float = 100.0

var _view: ClockView
var _source: ManualClockSource
var _out: RecordingVoiceOutput
var _sink: RecordingLogSink
var _loader: ToneTakeLoader
var _listener: FakeListenerView
var _sound: Sound
var _asks: SoundRequests
var _request: SoundRequest
var _heard: Array[SoundAnnouncement] = []


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null
	_heard.clear()


func _on_requested(announced: SoundAnnouncement) -> void:
	_heard.append(announced)


func _row(id: String, overrides: Dictionary) -> Dictionary:
	var row: Dictionary = {"min_gap": 0.0, "visible_equivalent": "hud_test"}
	row.merge(overrides, true)
	return SoundDefs.def_row(id, row)


func _build(device: bool = true) -> void:
	var rows: Array = [
		_row("test.tell", {"importance": "tell"}),
		_row("test.gapped", {"importance": "tell", "min_gap": 0.5}),
		_row("test.world_tell", {"importance": "tell", "clock": "world"}),
		_row("test.placed_tell", {"importance": "tell", "placement": "placed", "profile": "medium"}),
		_row("test.action", {}),
		_row("test.critical", {"importance": "critical"}),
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
	_out = RecordingVoiceOutput.new(VOICES, device, _view)
	_listener = FakeListenerView.new()
	_loader = ToneTakeLoader.new()
	_loader.default_length = LONG_S
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, knobs, 4, _out, _loader, _listener,
			FakeWorldQuery.new(), FixedChance.new(), Log.new(_sink))
	_asks = _sound.requests()
	_asks.sound_requested.connect(_on_requested)
	_request = SoundRequest.new()
	_source.set_next(STEP, STEP)
	_source.advance(STEP)


func _frames(count: int) -> void:
	for i: int in count:
		_source.advance(STEP)
		_sound.present(_view)


func _options(master: int, mute: bool) -> void:
	var options: SoundOptions = SoundOptions.new()
	options.master_volume = master
	options.music_volume = 10
	options.effects_volume = 10
	options.voices_volume = 10
	options.interface_volume = 10
	options.mute_in_background = mute
	_sound.set_options(options)


func _placed_at(x: float, z: float) -> SoundRequest:
	var placed: SoundRequest = SoundRequest.new()
	placed.position = Vector3(x, 0.0, z)
	placed.has_position = true
	return placed


func test_ac23_a_tell_is_announced_in_its_frame_with_name_importance_source_and_direction() -> void:
	_build()
	_request.source_key = &"creature_1"
	var handle: SoundHandle = _asks.play(&"test.placed_tell", _placed_at(10.0, 0.0))
	assert_eq(handle.state(), SoundHandle.State.PLAYING)
	assert_eq(_heard.size(), 0, "nothing is emitted before Sound's step")
	_frames(1)
	assert_eq(_heard.size(), 1, "one announcement in that frame")
	var announced: SoundAnnouncement = _heard[0]
	assert_eq(announced.sound_name, &"test.placed_tell")
	assert_eq(announced.importance, SoundKinds.Importance.TELL)
	assert_eq(announced.placement, SoundKinds.Placement.PLACED)
	assert_almost_eq(announced.angle_deg, 90.0, 0.01, "to the right of a view facing -Z")
	assert_true(announced.heard, "heard")


func test_ac23_the_source_and_the_order_of_requests_are_kept() -> void:
	_build()
	_request.source_key = &"hero_2"
	_asks.play(&"test.tell", _request)
	_asks.play(&"test.critical", _request)
	_frames(1)
	assert_eq(_heard.size(), 2)
	assert_eq(_heard[0].sound_name, &"test.tell", "in request order")
	assert_eq(_heard[1].sound_name, &"test.critical")
	assert_eq(_heard[0].source_key, &"hero_2")


func test_ac23_an_action_sound_is_not_announced() -> void:
	_build()
	_asks.play(&"test.action", _request)
	_frames(1)
	assert_eq(_heard.size(), 0)


func test_ac23_master_at_0_still_announces_and_it_is_not_heard() -> void:
	_build()
	_options(0, true)
	_frames(1)
	var handle: SoundHandle = _asks.play(&"test.tell", _request)
	_frames(1)
	assert_eq(handle.state(), SoundHandle.State.REFUSED)
	assert_eq(_heard.size(), 1, "announced")
	assert_false(_heard[0].heard, "not heard")


func test_ac23_no_device_still_announces_and_it_is_not_heard() -> void:
	_build(false)
	_asks.play(&"test.tell", _request)
	_frames(1)
	assert_eq(_heard.size(), 1)
	assert_false(_heard[0].heard)
	assert_eq(_sink.entries.size(), 0, "no fault is reported")


func test_ac23_the_window_in_the_background_still_announces_and_it_is_not_heard() -> void:
	_build()
	_options(10, true)
	_frames(1)
	_sound._on_focus_lost()
	_asks.play(&"test.tell", _request)
	_frames(1)
	assert_eq(_heard.size(), 1)
	assert_false(_heard[0].heard)


func test_ac23_beyond_far_inside_min_gap_or_a_stopped_clock_announce_nothing() -> void:
	_build()
	var far: SoundHandle = _asks.play(&"test.placed_tell", _placed_at(0.0, -31.0))
	assert_eq(far.refusal(), &"beyond_far")
	_asks.play(&"test.gapped", _request)
	var repeat: SoundHandle = _asks.play(&"test.gapped", _request)
	assert_eq(repeat.refusal(), &"min_gap")
	_frames(1)
	assert_eq(_heard.size(), 1, "only the first gapped one")
	assert_eq(_heard[0].sound_name, &"test.gapped")
	_heard.clear()
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)
	_frames(1)
	var stopped: SoundHandle = _asks.play(&"test.world_tell", _request)
	assert_eq(stopped.refusal(), &"clock_stopped")
	_frames(1)
	assert_eq(_heard.size(), 0, "nothing for a stopped clock")

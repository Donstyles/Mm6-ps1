## Sound story 011 (TR-sound-006): while the level in force is Stopped the Music group is lowered
## by `held_music_cut`, except in the "no world" modes, where nothing is cut (GDD rule 9; AC-12;
## ADR-0012 Decision 9, Validation 7). Driven by recorded `TopState`s and a `ClockWriter`; no
## Game flow.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0
const VOICES: int = 44
const TAKE_S: float = 30.0
const GAIN_TOLERANCE: float = 0.0001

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
var _top: TopState


func after_each() -> void:
	if _sound != null:
		_sound.free()
		_sound = null
	_asks = null
	_out = null


func _build() -> void:
	var rows: Array = [
		SoundDefs.def_row("test.music", {"group": "music"}),
		SoundDefs.def_row("test.effect", {"min_gap": 0.0}),
		SoundDefs.def_row("test.ui", {"group": "interface"}),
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
	_loader.default_length = TAKE_S
	_chance = FixedChance.new()
	_sink = RecordingLogSink.new()
	_sound = Sound.new()
	_sound.setup(_view, defs, profiles, rooms, _knobs, 4, _out, _loader, _listener,
			_query, _chance, Log.new(_sink))
	_asks = _sound.requests()
	_request = SoundRequest.new()
	_top = TopState.new()
	_enter(&"exploring", &"exploring", false)


## Records a `TopState` as Game flow would announce it, and sets the next frame's clocks.
func _enter(mode_id: StringName, base_mode_id: StringName, stopped: bool) -> void:
	_top.mode_id = mode_id
	_top.base_mode_id = base_mode_id
	_sound._on_top_changed(_top)
	if stopped:
		_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)
	else:
		_source.set_next(FRAME, FRAME)


func _frames(count: int) -> void:
	for i: int in count:
		_source.advance(FRAME)
		_sound.present(_view)


func _gain_of(sound_name: StringName) -> float:
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	for row: VoiceLevel in levels:
		if row.sound_name == sound_name:
			return row.gain
	return -1.0


## Plays the music and an effect in Exploring and returns the music's uncut gain.
func _music_playing() -> float:
	_asks.play(&"test.music", _request)
	_frames(2)
	var uncut: float = _gain_of(&"test.music")
	assert_almost_eq(uncut, db_to_linear(0.0), GAIN_TOLERANCE, "uncut in Exploring")
	return uncut


func test_ac12_pause_cuts_music_within_duck_attack_and_leaving_lifts_it_within_duck_release() -> void:
	_build()
	var uncut: float = _music_playing()
	var cut: float = uncut * db_to_linear(_knobs.held_music_cut)
	_enter(&"pause", &"exploring", true)
	_frames(1)
	assert_true(_gain_of(&"test.music") < uncut, "the cut starts at once")
	assert_true(_gain_of(&"test.music") > cut + GAIN_TOLERANCE, "and moves at a rate, not in a jump")
	_frames(ceili(_knobs.duck_attack / FRAME))
	assert_almost_eq(_gain_of(&"test.music"), cut, GAIN_TOLERANCE, "6 dB lower within duck_attack")
	_enter(&"exploring", &"exploring", false)
	_frames(1)
	assert_true(_gain_of(&"test.music") < uncut - GAIN_TOLERANCE, "lifted over duck_release, not at once")
	_frames(ceili(_knobs.duck_release / FRAME))
	assert_almost_eq(_gain_of(&"test.music"), uncut, GAIN_TOLERANCE, "back within duck_release")


func test_ac12_only_music_is_cut() -> void:
	_build()
	_music_playing()
	_enter(&"pause", &"exploring", true)
	_asks.play(&"test.effect", _request)
	_frames(1)
	_enter(&"exploring", &"exploring", false)
	_asks.play(&"test.effect", _request)
	_frames(1)
	_enter(&"pause", &"exploring", true)
	_asks.play(&"test.ui", _request)
	_frames(ceili(_knobs.duck_attack / FRAME) + 1)
	assert_almost_eq(_gain_of(&"test.ui"), db_to_linear(0.0), GAIN_TOLERANCE, "an Interface sound is not cut")
	var levels: Array[VoiceLevel] = []
	_sound.levels(levels)
	var held: int = 0
	for row: VoiceLevel in levels:
		if row.is_held:
			held += 1
	assert_eq(held, 1, "the world effect's row reads held; the music's does not")


func test_ac12_title_with_the_level_stopped_cuts_nothing() -> void:
	_build()
	var uncut: float = _music_playing()
	_enter(&"title", &"title", true)
	_frames(ceili(_knobs.duck_attack / FRAME) + 2)
	assert_almost_eq(_gain_of(&"test.music"), uncut, GAIN_TOLERANCE, "no cut on the Title")


func test_ac12_an_empty_base_mode_counts_as_no_world() -> void:
	_build()
	var uncut: float = _music_playing()
	_enter(&"", &"", true)
	_frames(ceili(_knobs.duck_attack / FRAME) + 2)
	assert_almost_eq(_gain_of(&"test.music"), uncut, GAIN_TOLERANCE, "an empty base mode is no-world")

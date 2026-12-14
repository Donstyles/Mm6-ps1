## Sound story 035 (TR-sound-017; GDD rule 26, AC-28's wiring half; ADR-0012 Decisions 14 and 15;
## ADR-0006 Decisions 4 and 5; ADR-0008 Decision 8; ADR-0005 stage 11 and teardown order): App wires
## World structure's `area_left` to Sound, so leaving a place ends its world and stage sounds in that
## frame while interface sounds play on. Booted headless in the run's throwaway `user://` on the
## shipped data with the Title row taken out (world-structure story 013's launch path), and with the
## three test definitions of `tests/fixtures/sound/world_and_stage_test_defs.json` added to the
## sound definitions in memory: the shipped data has no world-clock or stage-clock sound yet. The
## Dummy audio driver plays nothing; Sound's handle states and voice table are the observation
## (story 007, story 033). World structure and Sound are read through `get` and held as Object
## (tests/README.md leak traps). `_LOADING_FRAMES` is a hang guard, never a count.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _SOUND_DEFS: String = "res://assets/data/sound/sound_defs.json"
const _TEST_DEFS: String = "res://tests/fixtures/sound/world_and_stage_test_defs.json"
const _LAUNCH: StringName = &"gate_court"
const _WORLD_LOOP: StringName = &"test.world_loop"
const _STAGE_SINGLE: StringName = &"test.stage_single"
const _INTERFACE_SINGLE: StringName = &"test.interface_single"
const _SOURCE: StringName = &"test_source"
const _ASKER: StringName = &"sound_story_035"
## A hang guard for a Loading (threaded files finish on engine frames).
const _LOADING_FRAMES: int = 900
## The one fault this suite's data makes on purpose: with the Title row taken out, the kit refuses
## the title owner's screen (title-screen epic).
const _TITLE_REFUSED: String = "screen 'title' refused: mode unknown to Game flow ('title')"

const _BUS_PREFIX: StringName = &"s035_"

var _apps: Array[App] = []
## The Services of a test that ran the Boot stages one by one; torn down in `after_each`.
var _staged: Services = null
var _saved_size: Vector2i = Vector2i.ZERO
var _saved_min: Vector2i = Vector2i.ZERO
## Bumped before each awaited frame, so a hearing can say which frame it was in.
var _frame_index: int = 0
## Each `area_left` heard by the test's own listener, connected after Sound's:
## `[place_name, _frame_index, area_left_recorded(), world state, stage state, interface state]`.
var _heard: Array[Array] = []
var _sound: Object = null
var _handles: Array[SoundHandle] = []


func before_each() -> void:
	frame_limit = 3000
	_heard.clear()
	_handles.clear()
	_frame_index = 0
	var window: Window = scene_root.get_window()
	_saved_size = window.size
	_saved_min = window.min_size


func after_each() -> void:
	for app: App in _apps:
		if is_instance_valid(app):
			app.teardown_modules()
	_apps.clear()
	if _staged != null:
		for index: int in range(_staged.built.size() - 1, -1, -1):
			var module: Object = _staged.built[index]
			if module != null and is_instance_valid(module) and module.has_method(&"teardown"):
				module.call(&"teardown")
		_staged = null
	if scene_root != null and scene_root.is_inside_tree():
		var window: Window = scene_root.get_window()
		window.min_size = _saved_min
		window.size = _saved_size
	_sound = null
	_handles.clear()


# The shipped data and text in memory, the Title row taken out of the mode table, and the test
# definitions added to Sound's.
func _memory() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var modes: Dictionary = JSON.parse_string(memory.read_text(_MODES_FILE))
	var kept: Array = []
	for row: Dictionary in modes["rows"]:
		if row["mode_id"] != "title":
			kept.append(row)
	modes["rows"] = kept
	memory.put(_MODES_FILE, JSON.stringify(modes))
	var defs: Dictionary = JSON.parse_string(memory.read_text(_SOUND_DEFS))
	var added: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_TEST_DEFS))
	(defs["rows"] as Array).append_array(added["rows"])
	memory.put(_SOUND_DEFS, JSON.stringify(defs))
	return memory


func _boot(source: DataSource) -> App:
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.data_source = source
	var app: App = App.new()
	app.setup(services)
	scene_root.add_child(app)
	_apps.append(app)
	return app


func _sink(services: Services) -> RecordingLogSink:
	return services.log_sink as RecordingLogSink


func _fault_lines(services: Services) -> Array[String]:
	var out: Array[String] = []
	for entry: Array in _sink(services).entries:
		if entry[0] == Log.Level.FAULT and entry[2] != _TITLE_REFUSED:
			out.append(entry[2] as String)
	return out


# Runs frames until `mode_id` is on top or the guard runs out; per frame calls `watch`.
func _run_until_top(services: Services, mode_id: StringName, watch: Callable = Callable()) -> bool:
	for frame: int in _LOADING_FRAMES:
		_frame_index += 1
		await frames(1)
		if watch.is_valid():
			watch.call()
		if services.game_flow.top().mode_id == mode_id:
			return true
	return false


func _play(sound_name: StringName, source_key: StringName = &"") -> SoundHandle:
	var request: SoundRequest = SoundRequest.new()
	request.source_key = source_key
	var asks: Object = _sound.call(&"requests")
	return asks.call(&"play", sound_name, request) as SoundHandle


func _voice_of(handle: SoundHandle) -> int:
	return handle.get(&"_voice")


func _owns_a_voice(handle: SoundHandle) -> bool:
	var owners: Array = _sound.get(&"_voice_owner")
	for owner: Variant in owners:
		if owner != null and is_same(owner, handle):
			return true
	return false


## Records only (ADR-0006 Decision 5): what the test sees when `area_left` reaches it, after Sound.
func _on_area_left_heard(place_name: StringName) -> void:
	var states: Array = [place_name, _frame_index, _sound.call(&"area_left_recorded")]
	for handle: SoundHandle in _handles:
		states.append(handle.state())
	_heard.append(states)


# ---- AC-2: leaving the place ends its world and stage sounds in that frame ----------------------

func test_leaving_gate_court_ends_world_and_stage_sounds_in_that_frame_and_interface_plays_on() -> void:
	# Arrange: the launch to Exploring in gate_court, then one sound of each clock playing.
	var app: App = _boot(_memory())
	var services: Services = app.services()
	var world: Object = services.get(&"world")
	_sound = services.get(&"sound")
	if world == null or _sound == null:
		fail("World structure or Sound not built")
		return
	assert_true(await _run_until_top(services, &"exploring"), "the launch reaches Exploring")
	var loop: SoundHandle = _play(_WORLD_LOOP, _SOURCE)
	var stage: SoundHandle = _play(_STAGE_SINGLE)
	_handles.assign([loop, stage])
	_frame_index += 1
	await frames(1)
	assert_eq(loop.state(), SoundHandle.State.PLAYING, "world loop started")
	assert_eq(stage.state(), SoundHandle.State.PLAYING, "stage single started")
	assert_ge(_voice_of(loop), 0, "the world loop holds a voice")
	assert_ge(_voice_of(stage), 0, "the stage single holds a voice")
	Signal(world, &"area_left").connect(_on_area_left_heard)
	var asker: ModeAsker = ModeAsker.new(_ASKER)
	# Act 1: Pause over Exploring holds the world (rule 10).
	assert_eq(services.game_flow.request(&"pause", asker).answer, RequestAnswer.Answer.YES, "Pause asked")
	assert_true(await _run_until_top(services, &"pause"), "Pause on top")
	assert_eq(loop.state(), SoundHandle.State.HELD, "the world loop is held under Pause")
	# The interface single starts now, so it is mid-play when the place is left.
	var interface: SoundHandle = _play(_INTERFACE_SINGLE)
	_handles.append(interface)
	# Act 2: a Loading asked from Pause that leaves and loads gate_court again.
	var leave_tasks: Array[LoadingTask] = [world.call(&"leave_place_task", _LAUNCH) as LoadingTask]
	var tasks: Array[LoadingTask] = [world.call(&"load_place_task", _LAUNCH) as LoadingTask]
	assert_eq(services.game_flow.request_loading(leave_tasks, tasks, &"exploring", asker).answer,
			RequestAnswer.Answer.YES, "Loading asked from Pause")
	var checked: Array[bool] = [false]
	var faded_in: Array[String] = []
	var watch: Callable = func() -> void:
		if _heard.is_empty():
			return
		if not checked[0]:
			checked[0] = true
			assert_eq(_heard[0][1], _frame_index, "area_left was emitted in the frame just run")
			# Assert: that frame's f6_present ended them.
			assert_eq(loop.state(), SoundHandle.State.ENDED, "world loop ended in that frame")
			assert_eq(stage.state(), SoundHandle.State.ENDED, "stage single ended in that frame")
			assert_eq(_voice_of(loop), -1, "the world loop's voice was halted and freed")
			assert_eq(_voice_of(stage), -1, "the stage single's voice was halted and freed")
			assert_eq(interface.state(), SoundHandle.State.PLAYING, "the interface single plays on")
			assert_ge(_voice_of(interface), 0, "the interface single keeps its voice")
			assert_false(_sound.call(&"area_left_recorded"), "recorded is false after that present")
		for handle: SoundHandle in [loop, stage]:
			if handle.state() != SoundHandle.State.ENDED or _owns_a_voice(handle):
				faded_in.append("frame %d: %s" % [_frame_index, handle.state()])
	assert_true(await _run_until_top(services, &"exploring", watch), "the Loading ends in Exploring")
	# Assert
	assert_eq(_heard.size(), 1, "area_left emitted once: %s" % [_heard])
	if _heard.size() == 1:
		assert_eq(_heard[0][0], _LAUNCH, "for gate_court")
		assert_true(_heard[0][2], "area_left_recorded() true between the emit and that present")
		assert_eq(_heard[0][3], SoundHandle.State.HELD, "the world loop was still held at the emit")
		assert_true(_heard[0][4] != SoundHandle.State.ENDED, "the stage single was not ended at the emit")
		assert_eq(_heard[0][5], SoundHandle.State.PLAYING, "the interface single was playing at the emit")
	assert_true(checked[0], "the leave frame was checked")
	assert_eq(faded_in, [] as Array[String], "no ended world or stage sound came back")
	var again: SoundHandle = _play(_WORLD_LOOP, _SOURCE)
	assert_false(is_same(again, loop), "a new loop for the old source_key is a new handle")
	assert_eq(again.state(), SoundHandle.State.PLAYING)
	assert_eq(_fault_lines(services), [] as Array[String])


# ---- AC-3: no world, no row; teardown leaves none -----------------------------------------------

# Every shipped schema but World structure's, so its knobs record is missing and World structure
# is not built (Boot would stop at stage 2 on the missing file, so the stages run one by one, as
# `app_builds_world_display_and_render_bridge_test.gd` runs them).
func _services_without_world(sink: RecordingLogSink) -> Services:
	var schemas: Array[Schema] = []
	for schema: Schema in BootStages.shipped_schemas():
		if not schema is WorldSchema:
			schemas.append(schema)
	var services: Services = Services.new()
	services.log_sink = sink
	services.logger = Log.new(sink)
	services.clock_view = ClockView.new()
	services.clock_writer = ClockWriter.new(services.clock_view)
	services.chance = ChanceStreams.new(services.logger)
	services.data_source = ResDataSource.new()
	services.data = DataCatalog.new(services.data_source, services.logger, false)
	services.data.load_all(BootStages.DATA_ROOT, schemas)
	var core: CoreKnobs = services.data.knobs(&"core_knobs") as CoreKnobs
	services.deferrer = Deferrer.new(core.deferred_calls_max, services.logger)
	return services


func test_with_no_world_structure_wire_sound_connects_its_three_rows_and_logs_no_fault() -> void:
	# Arrange: the world knobs record missing, so World structure is not built.
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_without_world(sink)
	_staged = services
	var stages: BootStages = BootStages.new()
	stages.stage_3(services, ValidationReport.new())
	stages.stage_4(services)
	stages.stage_5(services)
	stages.stage_6(services, scene_root, App.make_bindings_source)
	stages.stage_7(services)
	stages.stage_9(services, scene_root)
	stages.stage_10(services, scene_root, FixedWindowSize.new(Vector2i(1280, 720)), _BUS_PREFIX)
	assert_true(services.get(&"world") == null, "World structure is not built")
	_sound = services.get(&"sound")
	if _sound == null:
		fail("Sound not built")
		return
	var before: int = sink.entries.size()
	# Act
	stages.stage_11(services)
	# Assert
	var wired: Array = services.wiring.wired_with(&"wire_sound")
	assert_eq(wired.size(), 4, "wire_sound was called with four arguments")
	if wired.size() == 4:
		assert_true(wired[3] == null, "with no World structure")
	assert_true(services.game_flow.top_changed.is_connected(Callable(_sound, &"_on_top_changed")))
	assert_true(services.input.focus_lost.is_connected(Callable(_sound, &"_on_focus_lost")))
	assert_true(services.input.focus_regained.is_connected(Callable(_sound, &"_on_focus_regained")))
	assert_eq(_sound.get_incoming_connections().size(), 3, "Sound hears its three other rows only")
	assert_eq(WireCheck.check(services.wiring, &"wire_sound"), [])
	var logged: Array[String] = []
	for at: int in range(before, sink.entries.size()):
		logged.append(str(sink.entries[at]))
	assert_eq(logged, [] as Array[String], "stage 11 logs nothing")


func test_teardown_leaves_area_left_with_no_connection_and_logs_nothing() -> void:
	# Arrange
	var app: App = _boot(_memory())
	var services: Services = app.services()
	var world: Object = services.get(&"world")
	_sound = services.get(&"sound")
	if world == null or _sound == null:
		fail("World structure or Sound not built")
		return
	assert_true(await _run_until_top(services, &"exploring"), "the launch reaches Exploring")
	var built: Array = services.built
	var world_at: int = built.find(world)
	var sound_at: int = built.find(_sound)
	assert_true(world_at >= 0 and sound_at >= 0, "both are in built")
	assert_eq(Signal(world, &"area_left").get_connections().size(), 1, "wired before teardown")
	# Act: App's teardown order (reverse build, as `close_if_asked` runs it), watched at each step.
	var left_after: Dictionary = {}
	var logged_by: Dictionary = {}
	for index: int in range(built.size() - 1, -1, -1):
		var module: Object = built[index]
		if module == services.frame_loop or not module.has_method(&"teardown"):
			continue
		var entries_before: int = _sink(services).entries.size()
		module.call(&"teardown")
		if index == world_at or index == sound_at:
			var who: String = "world" if index == world_at else "sound"
			left_after[who] = Signal(world, &"area_left").get_connections().size()
			logged_by[who] = _sink(services).entries.size() - entries_before
	# Assert
	assert_eq(left_after.get("sound", -1), 0, "after Sound's teardown area_left reaches nothing")
	assert_eq(left_after.get("world", -1), 0, "after World structure's teardown area_left has none")
	assert_eq(logged_by.get("sound", -1), 0, "Sound's teardown logs nothing")
	assert_eq(logged_by.get("world", -1), 0, "World structure's teardown logs nothing")
	assert_eq(_sound.get_incoming_connections().size(), 0, "nothing still reaches Sound")
	assert_eq(_fault_lines(services), [] as Array[String])

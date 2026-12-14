## Interface kit story 044 (AC-1 to AC-3; TR-ui-003, TR-ui-004, TR-ui-005, TR-ui-008, TR-ui-015;
## Interface foundation rules 10, 11, 19, 20, 42 and 43; ADR-0011 Decisions 1 and 6; ADR-0004
## Decision 5): App builds `LoadingOwner` at Boot stage 10 (f) after the title's owner, and the
## launch Loading (Title row taken out, world-structure story 013's test data) shows the Loading
## sheet on its first frame, focus on the status line, the input context Blocked, the working mark
## turning one position every `working_step` of interface time while the world is Stopped, and the
## sheet gone on the first Exploring frame. Services are read through `get` and held as `Object`
## where the leak traps ask it (tests/README.md). The threaded loads finish on engine frames:
## `_LOADING_FRAMES` is a hang guard, never a count.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _OPTIONS_FILE: String = "res://assets/data/ui/ui_options.json"
const _LOADING_TEXT: String = "res://assets/text/en/loading.json"
const _FRAME_TIME: float = 1.0 / 60.0
const _LOADING_FRAMES: int = 900
const _WORDS_KEY: StringName = &"loading.working"
## The one fault the launch-path data makes on purpose: with the Title row out, the title is refused.
const _TITLE_REFUSED: String = "screen 'title' refused: mode unknown to Game flow ('title')"

var _apps: Array[App] = []


func before_each() -> void:
	frame_limit = 2400


func after_each() -> void:
	for app: App in _apps:
		if is_instance_valid(app):
			app.teardown_modules()
	_apps.clear()
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# The shipped data and text in memory; `without_title` takes the Title row out of the mode table,
# `drop` leaves those paths out, and `motion_off` ships `ui.motion` false.
func _memory(without_title: bool, drop: Array[String] = [], motion_off: bool = false) -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			if not drop.has(path):
				memory.put(path, real.read_text(path))
	if without_title:
		var modes: Dictionary = JSON.parse_string(memory.read_text(_MODES_FILE))
		var kept: Array = []
		for row: Dictionary in modes["rows"]:
			if row["mode_id"] != "title":
				kept.append(row)
		modes["rows"] = kept
		memory.put(_MODES_FILE, JSON.stringify(modes))
	if motion_off:
		var options: Dictionary = JSON.parse_string(memory.read_text(_OPTIONS_FILE))
		for row: Dictionary in options["rows"]:
			if row.get("id", "") == "ui.motion":
				row["default_flag"] = false
		memory.put(_OPTIONS_FILE, JSON.stringify(options))
	return memory


func _boot(source: DataSource, by_hand: bool) -> App:
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.data_source = source
	var app: App = App.new()
	app.setup(services)
	scene_root.add_child(app)
	_apps.append(app)
	if by_hand and app.services().frame_loop != null:
		app.services().frame_loop.set_process(false)
	return app


func _faults(services: Services, allow_title_refused: bool) -> Array[String]:
	var out: Array[String] = []
	for entry: Array in (services.log_sink as RecordingLogSink).entries:
		if entry[0] == Log.Level.FAULT and not (allow_title_refused and entry[2] == _TITLE_REFUSED):
			out.append(entry[2] as String)
	return out


func _lines_naming(services: Services, word: String) -> Array[String]:
	var out: Array[String] = []
	for entry: Array in (services.log_sink as RecordingLogSink).entries:
		if String(entry[2]).contains(word):
			out.append(entry[2] as String)
	return out


func _report_lines_naming(app: App, word: String) -> Array[String]:
	var out: Array[String] = []
	for entry: ReportEntry in app.boot_report().entries():
		if entry.as_line().contains(word):
			out.append(entry.as_line())
	return out


func _state_of(states: Array[PieceState], piece_id: StringName) -> PieceState:
	for state: PieceState in states:
		if state.piece_id == piece_id:
			return state
	return null


func _mark(root: Node) -> KitWorkingMark:
	return Screens.find_piece(root, LoadingScreen.MARK_ID) as KitWorkingMark


# ---- AC-1: defined at Boot ---------------------------------------------------------------------

func test_boot_builds_the_loading_owner_after_the_titles_and_defines_its_sheet_for_loading() -> void:
	# Act
	var app: App = _boot(_memory(false), true)
	var services: Services = app.services()
	# Assert
	var owner: Object = services.get(&"loading_owner")
	assert_true(owner is LoadingOwner, "services.loading_owner holds a LoadingOwner")
	if not owner is LoadingOwner:
		return
	var handle: ScreenHandle = services.kit.screens().handle_of(&"loading")
	assert_not_null(handle, "the kit took the Loading sheet")
	if handle == null:
		return
	assert_true(is_same(owner.call(&"handle"), handle), "the owner keeps the handle")
	assert_eq(handle.def().mode_id, &"loading")
	assert_eq(handle.def().form, ScreenDef.Form.SHEET)
	assert_eq(handle.def().back_at_last, ScreenDef.BACK_NOTHING)
	assert_eq(handle.def().first_piece, &"working_line")
	assert_true(handle.def().is_sealed())
	assert_eq(owner.call(&"builds"), 1)
	var at_title: int = services.built.find(services.get(&"title_owner"))
	assert_true(at_title >= 0, "the title's owner is built")
	assert_eq(services.built.find(owner), at_title + 1, "straight after the title's owner")
	assert_eq(services.built.count(owner), 1)
	assert_eq(_faults(services, false), [] as Array[String])


func test_stage_10_checks_the_sheets_key_and_english_has_words_for_it() -> void:
	# Act
	var app: App = _boot(_memory(false), true)
	var services: Services = app.services()
	# Assert
	var owner: Object = services.get(&"loading_owner")
	assert_true(owner != null, "built")
	if owner == null:
		return
	assert_eq(owner.call(&"text_keys"), [_WORDS_KEY] as Array[StringName])
	assert_eq(services.text.line(_WORDS_KEY), "Loading")
	assert_eq(_report_lines_naming(app, String(_WORDS_KEY)), [] as Array[String], "no WARNING")


func test_with_the_words_file_gone_stage_10_warns_for_the_sheets_key() -> void:
	# Arrange: English with no `loading` table, so stage 10's check is what names the key
	var app: App = _boot(_memory(false, [_LOADING_TEXT] as Array[String]), true)
	# Assert
	var warnings: Array[String] = []
	for entry: ReportEntry in app.boot_report().entries():
		if entry.as_line().contains(String(_WORDS_KEY)) and entry.outcome == ValidationReport.Outcome.WARNING:
			warnings.append(entry.as_line())
	assert_eq(warnings.size(), 1, "one WARNING for loading.working: %s" % [warnings])


func test_with_no_kit_no_loading_owner_is_built_and_nothing_is_logged_for_it() -> void:
	# Arrange: stage 10 with Settings, Input and Game flow not built, so the kit is not built
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = Services.new()
	services.log_sink = sink
	services.logger = Log.new(sink)
	services.world_state = WorldState.new(services.logger)
	# Act
	BootStages.new().stage_10(services, scene_root, FixedWindowSize.new(Vector2i(1280, 720)))
	# Assert
	assert_true(services.get(&"kit") == null, "no kit")
	assert_true(services.get(&"loading_owner") == null, "no Loading owner")
	for module: Object in services.built:
		assert_false(module is LoadingOwner, "no LoadingOwner in built")
	assert_eq(_lines_naming(services, "loading"), [] as Array[String])
	for module: Object in services.built:
		if module.has_method(&"teardown"):
			module.call(&"teardown")


# ---- AC-2 and AC-3: the launch Loading ---------------------------------------------------------

## What the launch run saw, frame by frame, from Loading's first frame to Exploring's first.
class Seen:
	extends RefCounted
	var loading_frames: int = 0
	var first_ok: bool = false
	var first_notes: Array[String] = []
	var positions: Array[int] = []
	var interface_times: Array[float] = []
	var world_times: Array[float] = []
	var contexts: Array[StringName] = []
	var focus_ids: Array[StringName] = []
	var events_seen: int = 0
	var exploring_root_parent: Object = null
	var exploring_hand_shown: bool = true
	var reached_exploring: bool = false
	var first_arrival_offset: Vector2 = Vector2.ONE
	var first_motion_on: bool = true


func _run_launch(services: Services, root: KitScreen, press_on: int) -> Seen:
	var seen: Seen = Seen.new()
	var screens_layer: Node = services.kit.get_node(^"Screens")
	var over_world: CanvasItem = services.kit.get_node(^"OverWorld") as CanvasItem
	var clocks: ClockView = services.clock_view
	var events: Array[ActionEvent] = []
	for frame: int in _LOADING_FRAMES:
		if seen.loading_frames == press_on:
			_press_enter()
		await frames(1)
		var top: StringName = services.game_flow.top().mode_id
		if top == &"loading":
			seen.loading_frames += 1
			var mark: KitWorkingMark = _mark(root)
			seen.positions.append(mark.position() if mark != null else -1)
			seen.interface_times.append(clocks.interface_time())
			seen.world_times.append(clocks.world_time())
			seen.contexts.append(services.input.live_context())
			var focused: KitPiece = services.kit.focus().focused()
			seen.focus_ids.append(focused.piece_id if focused != null else &"")
			services.input.events(events)
			seen.events_seen += events.size()
			if seen.loading_frames == 1:
				seen.first_ok = root.get_parent() == screens_layer and not over_world.visible \
						and services.kit.screens().top() != null \
						and services.kit.screens().top().root() == root
				seen.first_notes.append("parent=%s over_world=%s" % [root.get_parent(), over_world.visible])
				seen.first_motion_on = services.kit.parts().units.motion_on()
				var slip: Control = Screens.find_piece(root, LoadingScreen.SLIP_ID)
				seen.first_arrival_offset = slip.offset_transform_position \
						if slip.offset_transform_enabled else Vector2.ZERO
		elif top == &"exploring":
			seen.reached_exploring = true
			seen.exploring_root_parent = root.get_parent()
			seen.exploring_hand_shown = services.kit.focus().hand().visible \
					and services.kit.focus().focused() != null \
					and root.is_ancestor_of(services.kit.focus().focused())
			break
	return seen


# One `Enter` press and release through the engine's input, as a player's would come.
func _press_enter() -> void:
	for pressed: bool in [true, false]:
		var key: InputEventKey = InputEventKey.new()
		key.keycode = KEY_ENTER
		key.physical_keycode = KEY_ENTER
		key.pressed = pressed
		Input.parse_input_event(key)


func test_the_launch_loading_shows_the_sheet_whole_on_its_first_frame_and_drops_it_for_exploring() -> void:
	# Arrange
	var app: App = _boot(_memory(true), false)
	var services: Services = app.services()
	var owner: Object = services.get(&"loading_owner")
	assert_true(owner != null, "built on the launch path")
	if owner == null:
		return
	var root: KitScreen = (owner.call(&"handle") as ScreenHandle).root()
	# Act
	var seen: Seen = await _run_launch(services, root, 2)
	# Assert
	print("INFO    loading: %d frames, mark positions %s" % [seen.loading_frames, seen.positions])
	assert_true(seen.reached_exploring, "Exploring within the guard")
	assert_true(seen.loading_frames > 0, "Loading ran")
	assert_true(seen.first_ok, "first Loading frame: the root under Screens, on top, OverWorld hidden %s"
			% [seen.first_notes])
	for at: int in seen.focus_ids.size():
		assert_eq(seen.focus_ids[at], &"working_line", "focus on the line at Loading frame %d" % (at + 1))
		assert_eq(seen.contexts[at], &"blocked", "input context Blocked at Loading frame %d" % (at + 1))
	assert_eq(seen.events_seen, 0, "no press reached the interface while Loading")
	assert_true(seen.exploring_root_parent == null, "first Exploring frame: the root is out of Screens")
	assert_false(seen.exploring_hand_shown, "no hand beside a Loading piece on Exploring's first frame")
	assert_eq(_faults(services, true), [] as Array[String])


func test_the_line_takes_focus_cannot_act_is_never_unavailable_and_describes_its_words() -> void:
	# Arrange
	var app: App = _boot(_memory(true), true)
	var services: Services = app.services()
	var owner: Object = services.get(&"loading_owner")
	if owner == null:
		fail("no Loading owner")
		return
	var root: KitScreen = (owner.call(&"handle") as ScreenHandle).root()
	var line: KitPiece = Screens.find_piece(root, LoadingScreen.LINE_ID)
	# Act
	services.frame_loop.run_frames(2, _FRAME_TIME)
	line.set_unavailable(true, &"ui.kit_sheet.reason")
	var states: Array[PieceState] = []
	root.describe(states)
	# Assert
	assert_eq(services.game_flow.top().mode_id, &"loading")
	assert_true(line is KitStatusLine, "the line is a KitStatusLine")
	assert_eq(line.piece_kind(), &"status_line")
	assert_true(line.takes_focus(), "takes focus")
	assert_false(line.can_act(), "cannot act")
	assert_false(line.is_unavailable(), "never Unavailable")
	var state: PieceState = _state_of(states, LoadingScreen.LINE_ID)
	assert_not_null(state, "described")
	if state != null:
		assert_eq(state.words, "Loading")
		assert_true(state.focusable)
		assert_eq(state.reason, "", "no reason said")
		assert_eq(state.look, KitPiece.Look.FOCUSED)
	# Story 046 (rule 7, amended 2026-12-14): with focus it is drawn as at Rest, with no hand.
	var choice: KitChoice = line as KitChoice
	assert_true(choice != null and choice.hand_side() == &"none", "no brass hand lies beside it")
	assert_false(services.kit.focus().hand().visible, "the one hand is hidden")


func test_the_mark_steps_once_every_working_step_through_all_8_positions_with_the_world_stopped() -> void:
	await _check_the_mark_turns(false)


func test_with_motion_off_the_mark_turns_the_same_and_the_sheet_is_in_place_on_its_first_frame() -> void:
	await _check_the_mark_turns(true)


# AC-3: the launch Loading, frame by frame; `motion_off` ships `ui.motion` false.
func _check_the_mark_turns(motion_off: bool) -> void:
	# Arrange
	var app: App = _boot(_memory(true, [] as Array[String], motion_off), false)
	var services: Services = app.services()
	var owner: Object = services.get(&"loading_owner")
	if owner == null:
		fail("no Loading owner")
		return
	var root: KitScreen = (owner.call(&"handle") as ScreenHandle).root()
	var step: float = services.kit.parts().units.knobs().working_step
	# Act
	var seen: Seen = await _run_launch(services, root, -1)
	# Assert
	print("INFO    loading (motion %s): %d frames, positions %s" % [not motion_off, seen.loading_frames,
			seen.positions])
	assert_true(seen.loading_frames > 0, "Loading ran")
	if seen.loading_frames == 0:
		return
	assert_eq(seen.first_motion_on, not motion_off, "ui.motion on Loading's first frame, as shipped")
	var start: float = seen.interface_times[0]
	var wrong: Array[String] = []
	var distinct: Dictionary = {}
	for at: int in seen.positions.size():
		var since: float = seen.interface_times[at] - start
		var want: int = UiFormulas.working_position(since, step, KitWorkingMark.POSITIONS)
		if seen.positions[at] != want:
			wrong.append("frame %d at %.4f s: %d, want %d" % [at + 1, since, seen.positions[at], want])
		if since < 1.0:
			distinct[seen.positions[at]] = true
		if seen.world_times[at] != seen.world_times[0]:
			wrong.append("frame %d: world time moved" % (at + 1))
	assert_eq(wrong, [] as Array[String], "the mark follows the interface clock")
	var loading_s: float = seen.interface_times[seen.interface_times.size() - 1] - start
	if loading_s >= 1.0 - _FRAME_TIME:
		assert_eq(distinct.size(), KitWorkingMark.POSITIONS, "all 8 positions in Loading's first second")
	else:
		assert_true(distinct.size() >= mini(KitWorkingMark.POSITIONS, int(loading_s / step) + 1),
				"every position the %.3f s of Loading reached" % loading_s)
	if motion_off:
		assert_eq(seen.first_arrival_offset, Vector2.ZERO, "in place on its first frame")


# ---- Story 046: the line reads on a vellum slip and shows no hand ------------------------------

# The launch path's data with `words` as English's `loading.working`.
func _memory_with_words(words: String) -> MemoryDataSource:
	var memory: MemoryDataSource = _memory(true)
	var table: Dictionary = JSON.parse_string(memory.read_text(_LOADING_TEXT))
	table["entries"][String(_WORDS_KEY)]["words"] = words
	memory.put(_LOADING_TEXT, JSON.stringify(table))
	return memory


# Boots the launch path on `source` by hand and runs two frames, so the Loading sheet is laid out.
func _shown_loading(source: DataSource) -> KitScreen:
	var app: App = _boot(source, true)
	var owner: Object = app.services().get(&"loading_owner")
	if owner == null:
		return null
	app.services().frame_loop.run_frames(2, _FRAME_TIME)
	return (owner.call(&"handle") as ScreenHandle).root()


func test_story_046_the_shipped_status_line_focused_row_is_its_rest_row() -> void:
	# Arrange: the rows exactly as shipped
	var shipped: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/ui/ui_look.json"))
	var rows: Dictionary = {}
	for row: Dictionary in shipped["rows"]:
		if row["kind"] == "status_line":
			var copy: Dictionary = row.duplicate(true)
			copy.erase("state")
			rows[row["state"]] = copy
	# Assert (AC-71)
	assert_true(rows.has("rest") and rows.has("focused"), "a Rest and a Focused row: %s" % [rows.keys()])
	assert_eq(rows.get("focused"), rows.get("rest"), "the Focused row equals the Rest row")
	var focused: Dictionary = rows.get("focused", {})
	assert_eq(focused.get("ink"), "ink")
	assert_eq(focused.get("ground"), "vellum")
	for key: String in ["stroke", "stroke_u", "hand", "hand_gap_u"]:
		assert_false(focused.has(key), "no %s" % key)


func test_story_046_with_focus_the_line_is_drawn_as_at_rest_with_no_hand_madder_or_stroke() -> void:
	# Arrange
	var root: KitScreen = _shown_loading(_memory(true))
	if root == null:
		fail("no Loading sheet")
		return
	var line: KitStatusLine = Screens.find_piece(root, LoadingScreen.LINE_ID) as KitStatusLine
	var hand: KitHand = _apps[0].services().kit.focus().hand()
	# Assert: focus is on it, and the look drawn is the Rest look
	assert_eq(line.look(), KitPiece.Look.FOCUSED, "focus is on the line (a reader is told)")
	assert_eq(line.drawn_look(), KitPiece.Look.REST, "drawn as at Rest")
	var focused_ink: Color = line.ink_color()
	var focused_words_px: float = line.drawn_width_px()
	var focused_left_u: float = line.words_left_u()
	assert_eq(focused_ink, _apps[0].services().kit.parts().look.ink(&"ink"), "ink, not madder")
	assert_eq(line.stroke_kind(), &"none")
	assert_eq(line.stroke_px(), 0, "no stroke")
	assert_eq(line.hand_side(), &"none")
	assert_eq(line.hand_rect_u(), Rect2(), "no hand rect")
	assert_false(hand.visible, "the one hand is hidden")
	# Act: the same line at Rest
	line.set_look(KitPiece.Look.REST)
	# Assert: the same box drawn
	assert_eq(line.ink_color(), focused_ink)
	assert_eq(line.drawn_width_px(), focused_words_px)
	assert_eq(line.stroke_px(), 0)
	assert_eq(line.words_left_u(), focused_left_u, "the words in the same place")


func test_story_046_the_line_lies_on_a_vellum_slip_that_arrives_with_it() -> void:
	# Arrange
	var root: KitScreen = _shown_loading(_memory(true))
	if root == null:
		fail("no Loading sheet")
		return
	var slip: KitPlate = root.get_node_or_null(^"Slip") as KitPlate
	var line: KitPiece = Screens.find_piece(root, LoadingScreen.LINE_ID)
	# Assert (AC-3)
	assert_not_null(slip, "a KitPlate named Slip")
	if slip == null:
		return
	assert_eq(slip.piece_id, LoadingScreen.SLIP_ID)
	assert_eq(slip.look_kind, &"plate")
	assert_eq(slip.entry_now().ground, &"vellum", "its ground is vellum")
	assert_true(line.get_parent() == slip, "the line is the slip's child")
	assert_eq(slip.anchor_to, KitPiece.AnchorTo.SHEET)
	assert_eq(slip.place_u, Rect2(256, 164, 128, 32), "English fits the starting slip")
	assert_eq(line.place_u, Rect2(260, 170, 120, 20))
	assert_true(slip.rect_u().encloses(line.rect_u()), "the line inside the slip")
	assert_eq(root.arrival_path, ^"Slip")
	assert_true(root.arrival_content() == slip, "the slip and its line arrive together")
	assert_false((line as KitLettered).is_shortened(), "Loading is whole")


func test_story_046_the_slip_grows_about_its_middle_to_fit_longer_words() -> void:
	# Arrange: a translation about four times as long as English
	var root: KitScreen = _shown_loading(_memory_with_words("Loading the court of the gate"))
	if root == null:
		fail("no Loading sheet")
		return
	var slip: KitPiece = Screens.find_piece(root, LoadingScreen.SLIP_ID)
	var line: KitLettered = Screens.find_piece(root, LoadingScreen.LINE_ID) as KitLettered
	# Assert
	assert_true(slip.place_u.size.x > 128.0 and slip.place_u.size.x < 280.0, "grown, under the cap: %s" % slip.place_u)
	assert_almost_eq(slip.place_u.get_center().x, 320.0, 0.001, "centred in the sheet frame")
	assert_eq(slip.place_u.size.y, 32.0)
	assert_eq(line.place_u.size.x, slip.place_u.size.x - 8.0, "the line keeps its 4-unit inset each side")
	assert_true(slip.rect_u().encloses(line.rect_u()), "the line inside the slip")
	assert_false(line.is_shortened(), "the words fit in full")


func test_story_046_the_slip_is_capped_at_280_units_and_longer_words_end_in_an_ellipsis() -> void:
	# Arrange
	var words: String = "Loading the court of the gate, the roads about it and every hall beyond its walls"
	var root: KitScreen = _shown_loading(_memory_with_words(words))
	if root == null:
		fail("no Loading sheet")
		return
	var slip: KitPiece = Screens.find_piece(root, LoadingScreen.SLIP_ID)
	var line: KitLettered = Screens.find_piece(root, LoadingScreen.LINE_ID) as KitLettered
	# Assert
	assert_eq(slip.place_u, Rect2(180, 164, 280, 32), "capped at 280 units, centred")
	assert_true(slip.rect_u().encloses(line.rect_u()), "the line inside the slip")
	assert_true(line.is_shortened(), "rule 37: the words end in an ellipsis")

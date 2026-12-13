## Interface kit story 018 (TR-ui-006, TR-ui-007; Interface foundation rules 13 and 16, AC-18,
## AC-19, AC-22, AC-23; ADR-0011 Decision 5): the pointer takes focus only after `pointer_wake`
## units of movement, `navigate` wins over it, a click acts on release over the piece it was pressed
## on, and one act a frame by the order the events arrived (lead ruling 2, 2026-12-13). A test sheet
## holds a list of five rows; real Game flow, hand-driven `FrameLoop`, `ScriptedInputActions`,
## `RecordingSoundRequests`, `FixedWindowSize`.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
## A window the player dragged smaller (the resize case).
const SMALLER: Vector2i = Vector2i(1280, 720)
const FRAME_TIME: float = 0.1
const TEST_MODE: StringName = &"test_sheet"
const ROWS: Array[StringName] = [&"row_1", &"row_2", &"row_3", &"row_4", &"row_5"]
const ROW_WORDS: StringName = &"ui.kit_sheet.choice"
## The list's place in units on the sheet (the root fills the canvas from its origin).
const LIST_AT: Vector2 = Vector2(40.0, 20.0)
## Each row's height and the step between rows, in units.
const ROW_SIZE: Vector2 = Vector2(200.0, 20.0)
const ROW_STEP: float = 30.0
## A spot in units over no piece.
const NOWHERE_U: Vector2 = Vector2(400.0, 300.0)


## A test sheet: records every act as "action:piece_id".
class TestSheet:
	extends KitScreen

	var acts: Array[String] = []

	func _act(action: StringName, piece: KitPiece, _event: ActionEvent) -> bool:
		acts.append("%s:%s" % [action, piece.piece_id if piece != null else &""])
		return true


## Asks for the sheet from its own step on a chosen frame, as an owner does.
class TestOwner:
	extends RefCounted

	var handle: ScreenHandle = null
	var ask_on: int = -1

	func step(clocks: ClockView) -> void:
		if clocks.frame_index() == ask_on and handle != null:
			handle.open()


var _logger: Log = null
var _view: ClockView = null
var _flow: GameFlow = null
var _loop: FrameLoop = null
var _input: ScriptedInputActions = null
var _sounds: RecordingSoundRequests = null
var _window: FixedWindowSize = null
var _kit: Kit = null
var _owner: TestOwner = null
var _sheet: TestSheet = null
# The pointer's window pixel now.
var _at_px: Vector2 = Vector2.ZERO


func before_each() -> void:
	_logger = Log.new(RecordingLogSink.new())
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, _logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": TEST_MODE})]
	_flow = GameFlow.new(rows, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, _logger)
	_input = ScriptedInputActions.new()
	_sounds = RecordingSoundRequests.new()
	_window = FixedWindowSize.new(WINDOW)
	_build_kit(rows)
	_owner = TestOwner.new()
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, _logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f2_input", _input.read_input)
	_loop.add_step(&"f2_input", _kit.step_interface)
	_loop.add_step(&"f2_input", _owner.step)
	_loop.add_step(&"f6_present", _kit.present)
	_flow.start(&"exploring", [] as Array[LoadingTask], &"")
	_loop.run_frames(1, FRAME_TIME)
	_sheet = _make_sheet()
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = TEST_MODE
	def.mode_id = TEST_MODE
	def.form = ScreenDef.Form.SHEET
	def.first_piece = ROWS[0]
	def.back_at_last = ScreenDef.BACK_CLOSES
	_owner.handle = _kit.screens().define(def, _sheet, ModeAsker.new(&"test_owner"))


func after_each() -> void:
	if _kit != null:
		_kit.teardown()
	if _flow != null:
		_flow.teardown()
	if _loop != null:
		_loop.free()


func _build_kit(rows: Array[ModeRow]) -> void:
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files())
	var knobs: KitKnobs = harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var entries: Array[KitLookEntry] = []
	entries.assign(harness.catalog.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(harness.catalog.records(&"ui_grounds"))
	var text: Text = Text.new(ResDataSource.new(), _logger)
	text.load_language(&"en", ValidationReport.new())
	var parts: KitParts = KitParts.new()
	parts.units = UiUnits.new(knobs)
	parts.text = text
	parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, _logger)
	parts.input = _input
	parts.logger = _logger
	var mode_ids: Array[StringName] = []
	for row: ModeRow in rows:
		mode_ids.append(row.mode_id)
	_kit = Kit.new()
	_kit.setup(parts, _window, _flow, _input, _sounds, mode_ids)
	_flow.mode_changed.connect(_kit._on_mode_changed)
	_flow.top_changed.connect(_kit._on_top_changed)
	_flow.asker_told.connect(_kit._on_asker_told)
	_input.focus_lost.connect(_kit._on_focus_lost)
	scene_root.add_child(_kit)


func _make_sheet() -> TestSheet:
	var sheet: TestSheet = TestSheet.new()
	sheet.name = &"TestSheet"
	sheet.piece_id = &"test_sheet"
	var list: KitList = KitList.new()
	list.name = &"List"
	list.piece_id = &"list"
	list.place_u = Rect2(LIST_AT, Vector2(ROW_SIZE.x, ROW_STEP * ROWS.size()))
	sheet.add_child(list)
	for index: int in ROWS.size():
		var row: KitChoice = KitChoice.new()
		row.name = String(ROWS[index])
		row.piece_id = ROWS[index]
		row.text_key = ROW_WORDS
		row.place_u = Rect2(Vector2(0.0, ROW_STEP * index), ROW_SIZE)
		list.add_child(row)
	sheet.setup_pieces(_kit.parts())
	return sheet


# Opens the sheet (two frames: asked, then shown) and forgets the opening's cues.
func _open_sheet() -> void:
	_owner.ask_on = _view.frame_index() + 1
	_loop.run_frames(2, FRAME_TIME)
	_sounds.calls.clear()


# The centre of row `index` in units, from the layout the sheet is given.
func _row_centre_u(index: int) -> Vector2:
	return LIST_AT + Vector2(0.0, ROW_STEP * index) + ROW_SIZE * 0.5


func _scale() -> float:
	return _kit.parts().units.ui_scale()


# Rests the free pointer at `point_u` (units at the current scale), with no frame run.
func _rest_at(point_u: Vector2) -> void:
	_at_px = point_u * _scale()
	_input.set_pointer(PointerState.Mode.FREE, _at_px)


# Moves the free pointer `delta_u` units and runs one frame.
func _move(delta_u: Vector2) -> void:
	_at_px += delta_u * _scale()
	_input.set_pointer(PointerState.Mode.FREE, _at_px)
	_loop.run_frames(1, FRAME_TIME)


func _focused_id() -> StringName:
	var piece: KitPiece = _kit.focus().focused()
	return piece.piece_id if piece != null else &""


func _cues() -> Array[StringName]:
	var out: Array[StringName] = []
	for call: Array in _sounds.calls:
		if call[0] == &"play":
			out.append(call[1])
	return out


# Wakes the pointer onto row `index` (3 units of movement, past `pointer_wake` 2) and clears cues.
func _wake_onto(index: int) -> void:
	_rest_at(_row_centre_u(index) - Vector2(3.0, 0.0))
	_loop.run_frames(1, FRAME_TIME)
	_move(Vector2(3.0, 0.0))
	_sounds.calls.clear()


func _left_press_at(point_u: Vector2, stamp: float) -> void:
	_input.pointer_press(MOUSE_BUTTON_LEFT, point_u * _scale(), stamp)


func _left_release_at(point_u: Vector2, stamp: float) -> void:
	_input.pointer_release(MOUSE_BUTTON_LEFT, point_u * _scale(), stamp)


# --- Hover (rule 13; AC-18, AC-19) ---------------------------------------------------------

func test_pointer_a_screen_opened_under_a_resting_pointer_wakes_only_past_pointer_wake() -> void:
	_rest_at(_row_centre_u(3))
	_loop.run_frames(1, FRAME_TIME)
	_open_sheet()
	assert_eq(_focused_id(), ROWS[0], "opened under a resting pointer: the first piece")
	_move(Vector2(1.0, 0.0))
	assert_eq(_focused_id(), ROWS[0], "1 unit of movement is under pointer_wake")
	_move(Vector2(2.0, 0.0))
	assert_eq(_focused_id(), ROWS[3], "3 units in all, still over the fourth row")


func test_pointer_once_woken_each_move_onto_a_row_takes_focus() -> void:
	_open_sheet()
	_wake_onto(1)
	assert_eq(_focused_id(), ROWS[1])
	_move(Vector2(0.0, ROW_STEP))
	assert_eq(_focused_id(), ROWS[2], "the sum is kept while the pointer moves focus")


func test_pointer_movement_onto_nothing_leaves_focus() -> void:
	_open_sheet()
	_wake_onto(2)
	_move(NOWHERE_U - _at_px / _scale())
	assert_eq(_focused_id(), ROWS[2])


func test_pointer_navigate_under_a_resting_pointer_keeps_focus_where_navigate_put_it() -> void:
	_open_sheet()
	_wake_onto(1)
	var expected: Array[StringName] = [ROWS[2], ROWS[3], ROWS[4]]
	for want: StringName in expected:
		_input.fire_navigate(ActionEvent.Dir.DOWN, false, _view.interface_time())
		_loop.run_frames(1, FRAME_TIME)
		assert_eq(_focused_id(), want, "after navigate down")
		_loop.run_frames(1, FRAME_TIME)
		assert_eq(_focused_id(), want, "a frame later, the pointer still resting on row 2")


func test_pointer_navigate_and_movement_in_one_frame_navigate_wins() -> void:
	_open_sheet()
	_wake_onto(1)
	_input.fire_navigate(ActionEvent.Dir.UP, false, _view.interface_time())
	_move(Vector2(0.0, ROW_STEP * 2.0))
	assert_eq(_focused_id(), ROWS[0], "navigate up wins over the move onto row 4")
	_move(Vector2(1.0, 0.0))
	assert_eq(_focused_id(), ROWS[0], "navigate moved focus: the sum starts again")


func test_pointer_a_resize_under_a_resting_pointer_moves_no_focus() -> void:
	_rest_at(_row_centre_u(3))
	_loop.run_frames(1, FRAME_TIME)
	_open_sheet()
	_move(Vector2(1.5, 0.0))
	assert_eq(_focused_id(), ROWS[0])
	# The window shrinks; the pointer's window pixel changes in the same frame, as the OS reports.
	_window.set_pixels(SMALLER)
	_at_px = _at_px * (float(SMALLER.x) / float(WINDOW.x))
	_input.set_pointer(PointerState.Mode.FREE, _at_px)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_focused_id(), ROWS[0], "a resize is no movement")
	_move(Vector2(1.0, 0.0))
	assert_eq(_focused_id(), ROWS[0], "the refill reset the sum: 1 unit is under pointer_wake")


func test_pointer_while_looking_takes_no_focus() -> void:
	_open_sheet()
	_input.set_pointer(PointerState.Mode.LOOKING, _row_centre_u(2) * _scale())
	_loop.run_frames(1, FRAME_TIME)
	_input.set_pointer(PointerState.Mode.LOOKING, _row_centre_u(3) * _scale())
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_focused_id(), ROWS[0])


# --- Clicks (rule 16; AC-22) ---------------------------------------------------------------

func test_pointer_down_on_a_and_up_on_b_acts_neither() -> void:
	_open_sheet()
	_left_press_at(_row_centre_u(2), _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_focused_id(), ROWS[2], "the press focuses at once, whatever the pointer's rest")
	_left_release_at(_row_centre_u(4), _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_sheet.acts, [] as Array[String])
	assert_eq(_cues(), [] as Array[StringName])


func test_pointer_down_and_up_on_a_acts_a_once_on_the_release() -> void:
	_open_sheet()
	_left_press_at(_row_centre_u(2), _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_sheet.acts, [] as Array[String], "nothing acts on the press")
	_left_release_at(_row_centre_u(2), _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_sheet.acts, ["confirm:row_3"] as Array[String])
	assert_eq(_cues(), [Kit.CONFIRM_CUE] as Array[StringName])
	_loop.run_frames(2, FRAME_TIME)
	assert_eq(_sheet.acts.size(), 1, "once")


func test_pointer_a_right_click_acts_nothing() -> void:
	_open_sheet()
	_input.pointer_press(MOUSE_BUTTON_RIGHT, _row_centre_u(2) * _scale(), _view.interface_time())
	_input.pointer_release(MOUSE_BUTTON_RIGHT, _row_centre_u(2) * _scale(), _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_sheet.acts, [] as Array[String])
	assert_eq(_focused_id(), ROWS[0])


func test_pointer_a_press_held_over_a_focus_loss_acts_nothing_on_release() -> void:
	_open_sheet()
	_left_press_at(_row_centre_u(2), _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	_input.queue_focus_lost()
	_loop.run_frames(1, FRAME_TIME)
	_left_release_at(_row_centre_u(2), _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_sheet.acts, [] as Array[String])


# --- One act a frame, by order (rule 16, R62; AC-23; lead ruling 2) -------------------------

func test_pointer_a_click_released_after_confirm_in_one_frame_is_dropped() -> void:
	_open_sheet()
	_left_press_at(_row_centre_u(2), 9.990)
	_input.press(&"confirm", 10.000)
	_left_release_at(_row_centre_u(2), 10.004)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_sheet.acts, ["confirm:row_1"] as Array[String], "only confirm acts")
	assert_eq(_focused_id(), ROWS[0], "the dropped click's press changes nothing")
	assert_eq(_cues(), [Kit.CONFIRM_CUE] as Array[StringName], "one cue, confirm's")


func test_pointer_a_click_released_before_confirm_in_one_frame_acts_alone() -> void:
	_open_sheet()
	_left_press_at(_row_centre_u(2), 9.995)
	_left_release_at(_row_centre_u(2), 9.998)
	_input.press(&"confirm", 10.000)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_sheet.acts, ["confirm:row_3"] as Array[String], "only the click acts")
	assert_eq(_focused_id(), ROWS[2])
	assert_eq(_cues(), [Kit.CONFIRM_CUE] as Array[StringName], "one cue, the click's")


func test_pointer_confirm_and_click_with_one_stamp_act_by_arrival_order() -> void:
	_open_sheet()
	_input.press(&"confirm", 10.000)
	_left_press_at(_row_centre_u(2), 10.000)
	_left_release_at(_row_centre_u(2), 10.000)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_sheet.acts, ["confirm:row_1"] as Array[String], "confirm arrived first: only it acts")
	assert_eq(_focused_id(), ROWS[0])
	assert_eq(_cues(), [Kit.CONFIRM_CUE] as Array[StringName])

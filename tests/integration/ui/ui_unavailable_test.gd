## Interface kit story 011 (TR-ui-005, TR-ui-007; Interface foundation rule 8, AC-10; ADR-0011
## Decision 3 and Decision 6 steps 5 and 6; ADR-0012 Decision 5): a test sheet with a list of three
## rows whose second is Unavailable, focus on the first, the real Game flow in a hand-driven
## `FrameLoop`, a `ScriptedInputActions` and a `RecordingSoundRequests`. `navigate` down rests on
## the second row and then the third; while the second has focus the sheet's reason line shows that
## row's reason words; `confirm` on it asks for the refusal cue once, and nothing else happens: no
## act reaches the screen and no mode changes. Steps are App's stage 12 order.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const FRAME_TIME: float = 0.1
const TEST_MODE: StringName = &"test_sheet"
const ROWS: Array[StringName] = [&"row_1", &"row_2", &"row_3"]
const ROW_WORDS: StringName = &"ui.kit_sheet.choice"
const REASON: StringName = &"ui.kit_sheet.reason"


## The test sheet: a list of three rows and a reason line; records every act it is given.
class TestSheet:
	extends KitScreen

	var acts: Array[StringName] = []

	func _act(action: StringName, _piece: KitPiece, _event: ActionEvent) -> bool:
		acts.append(action)
		return true


## Asks for the sheet from its own step on a chosen frame, as an owner does.
class TestOwner:
	extends RefCounted

	var handle: ScreenHandle = null
	var ask_on: int = -1

	func step(clocks: ClockView) -> void:
		if clocks.frame_index() == ask_on and handle != null:
			handle.open()


var _sink: RecordingLogSink = null
var _logger: Log = null
var _view: ClockView = null
var _flow: GameFlow = null
var _loop: FrameLoop = null
var _input: ScriptedInputActions = null
var _sounds: RecordingSoundRequests = null
var _text: Text = null
var _kit: Kit = null
var _owner: TestOwner = null
var _sheet: TestSheet = null


func before_each() -> void:
	_sink = RecordingLogSink.new()
	_logger = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, _logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": TEST_MODE})]
	_flow = GameFlow.new(rows, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, _logger)
	_input = ScriptedInputActions.new()
	_sounds = RecordingSoundRequests.new()
	_text = Text.new(ResDataSource.new(), _logger)
	_text.load_language(&"en", ValidationReport.new())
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
	_owner.ask_on = _view.frame_index() + 1
	_loop.run_frames(2, FRAME_TIME)
	_sounds.calls.clear()  # the arrival cue of the opening, no press opened it (rule 41, story 017)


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
	var parts: KitParts = KitParts.new()
	parts.units = UiUnits.new(knobs)
	parts.text = _text
	parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, _logger)
	parts.input = _input
	parts.logger = _logger
	var mode_ids: Array[StringName] = []
	for row: ModeRow in rows:
		mode_ids.append(row.mode_id)
	_kit = Kit.new()
	_kit.setup(parts, FixedWindowSize.new(WINDOW), _flow, _input, _sounds, mode_ids)
	_flow.mode_changed.connect(_kit._on_mode_changed)
	_flow.top_changed.connect(_kit._on_top_changed)
	_flow.asker_told.connect(_kit._on_asker_told)
	scene_root.add_child(_kit)


func _make_sheet() -> TestSheet:
	var sheet: TestSheet = TestSheet.new()
	sheet.name = &"TestSheet"
	sheet.piece_id = &"test_sheet"
	var list: KitList = KitList.new()
	list.name = &"List"
	list.piece_id = &"list"
	list.place_u = Rect2(40.0, 20.0, 240.0, 120.0)
	sheet.add_child(list)
	for index: int in ROWS.size():
		var row: KitChoice = KitChoice.new()
		row.name = String(ROWS[index])
		row.piece_id = ROWS[index]
		row.text_key = ROW_WORDS
		row.place_u = Rect2(0.0, 40.0 * index, 200.0, 20.0)
		list.add_child(row)
	var line: KitReasonLine = KitReasonLine.new()
	line.name = &"ReasonLine"
	line.piece_id = &"reason_line"
	line.place_u = Rect2(40.0, 160.0, 400.0, 20.0)
	sheet.add_child(line)
	sheet.setup_pieces(_kit.parts())
	Screens.find_piece(sheet, ROWS[1]).set_unavailable(true, REASON)
	return sheet


func _focused_id() -> StringName:
	var piece: KitPiece = _kit.focus().focused()
	return piece.piece_id if piece != null else &""


func _reason_line() -> KitReasonLine:
	return _sheet.reason_line()


func _navigate_down() -> void:
	_input.fire_navigate(ActionEvent.Dir.DOWN, false, _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)


func test_unavailable_navigate_down_twice_rests_on_the_second_row_then_the_third() -> void:
	assert_eq(_flow.top().mode_id, TEST_MODE, "the sheet's mode is on top")
	assert_eq(_focused_id(), ROWS[0])

	_navigate_down()
	assert_eq(_focused_id(), ROWS[1], "the Unavailable row takes focus")
	assert_eq(_kit.focus().focused().drawn_look(), KitPiece.Look.UNAVAILABLE_FOCUSED)

	_navigate_down()
	assert_eq(_focused_id(), ROWS[2])
	assert_eq(_sink.fault_count(), 0)


func test_unavailable_with_focus_the_reason_line_shows_its_reason_words_and_is_empty_otherwise() -> void:
	var line: KitReasonLine = _reason_line()
	assert_not_null(line, "the sheet has a reason line")
	if line == null:
		return
	assert_eq(line.shown_key(), &"", "a usable row with focus: no reason")
	assert_eq(line.shown_words(), "")

	_navigate_down()
	assert_eq(line.shown_key(), REASON)
	assert_eq(line.shown_words(), _text.line(REASON))
	assert_false(line.shown_words().is_empty(), "the reason has words")

	_navigate_down()
	assert_eq(line.shown_key(), &"", "focus moved on: the reason line is empty again")


func test_unavailable_confirm_asks_for_the_refusal_cue_once_and_nothing_else_happens() -> void:
	_navigate_down()
	_sounds.calls.clear()  # the focus cue of the move (story 015)
	var top_before: TopState = _flow.top()
	_input.press(&"confirm", _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	_input.release(&"confirm", _view.interface_time())
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_sounds.calls.size(), 1, str(_sounds.calls))
	if _sounds.calls.size() == 1:
		assert_eq(_sounds.calls[0][0], &"play")
		assert_eq(_sounds.calls[0][1], Kit.REFUSAL_CUE)
	assert_eq(_sheet.acts.size(), 0, "no act reaches the screen")
	assert_eq(_flow.top(), top_before, "no mode change")
	assert_eq(_flow.top().mode_id, TEST_MODE)
	assert_eq(_focused_id(), ROWS[1], "focus stays on the Unavailable row")
	assert_eq(_sink.fault_count(), 0)


func test_unavailable_confirm_on_a_usable_row_asks_for_the_confirm_cue_once_and_reaches_the_screen() -> void:
	_input.press(&"confirm", _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_sounds.calls.size(), 1, str(_sounds.calls))
	if _sounds.calls.size() == 1:
		assert_eq(_sounds.calls[0][1], Kit.CONFIRM_CUE)
	assert_eq(_sheet.acts, [&"confirm"] as Array[StringName])


# Kit story 020, lead ruling 2026-12-13: the list's "nothing here" row is not a choice. `confirm`
# on it does nothing: no cue, no act, no mode change.
func test_unavailable_confirm_on_the_nothing_here_row_does_nothing() -> void:
	var list: KitList = Screens.find_piece(_sheet, &"list") as KitList
	for id: StringName in ROWS:
		Screens.find_piece(_sheet, id).free()
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_focused_id(), KitList.EMPTY_ROW_ID, "the empty list's row has focus")
	_sounds.calls.clear()
	var top_before: TopState = _flow.top()
	_input.press(&"confirm", _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	_input.release(&"confirm", _view.interface_time())
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_sounds.calls.size(), 0, "no cue: %s" % str(_sounds.calls))
	assert_eq(_sheet.acts.size(), 0, "no act reaches the screen")
	assert_eq(_flow.top(), top_before, "no mode change")
	assert_eq(_focused_id(), KitList.EMPTY_ROW_ID, "focus stays on it")
	assert_true(list.empty_row() != null and list.empty_row().visible, "it is still shown")
	assert_eq(_sink.fault_count(), 1, "one fault only: the test list has no \"nothing here\" words")


## Interface kit story 046 (AC-2; Interface foundation rules 6, 7, 11, 41 and 44, Edge Cases "If a
## screen has no piece that takes focus at all", AC-11 and AC-72; ADR-0011 Decision 6.1): a test
## sheet whose only piece that takes focus is a status line, lying on a vellum slip, is not refused
## when defined and opens with focus on the line, drawn as at Rest with no brass hand. `confirm`,
## and a left click on the line, give no Pressed look, no outcome and no cue of any kind over that
## frame and the next. Real Game flow, hand-driven `FrameLoop`, `ScriptedInputActions`,
## `RecordingSoundRequests`, the kit's test rows plus the two `status_line` rows.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const FRAME_TIME: float = 0.1
const TEST_MODE: StringName = &"status_sheet"
const LINE_ID: StringName = &"status"
const WORDS: StringName = &"ui.kit_sheet.choice"


## A test sheet that records every act the kit hands it.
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
var _kit: Kit = null
var _owner: TestOwner = null
var _sheet: TestSheet = null
var _line: KitStatusLine = null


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
	var text: Text = Text.new(ResDataSource.new(), _logger)
	text.load_language(&"en", ValidationReport.new())
	_build_kit(rows, text)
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
	_line = Screens.find_piece(_sheet, LINE_ID) as KitStatusLine
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = TEST_MODE
	def.mode_id = TEST_MODE
	def.form = ScreenDef.Form.SHEET
	def.first_piece = LINE_ID
	def.back_at_last = ScreenDef.BACK_NOTHING
	_owner.handle = _kit.screens().define(def, _sheet, ModeAsker.new(&"test_owner"))


func after_each() -> void:
	if _kit != null:
		_kit.teardown()
	if _flow != null:
		_flow.teardown()
	if _loop != null:
		_loop.free()
	if _owner != null and _owner.handle == null and is_instance_valid(_sheet):
		_sheet.free()


func _build_kit(rows: Array[ModeRow], text: Text) -> void:
	var look_rows: Array = KitLookRows.look_rows()
	look_rows.append(KitLookRows.look_row("status_line", "rest"))
	look_rows.append(KitLookRows.look_row("status_line", "focused"))
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files(look_rows))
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
	parts.text = text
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


# The sheet: a plate (the slip) holding the one status line; nothing else takes focus.
func _make_sheet() -> TestSheet:
	var sheet: TestSheet = TestSheet.new()
	sheet.name = &"StatusSheet"
	sheet.piece_id = &"status_sheet"
	var slip: KitPlate = KitPlate.new()
	slip.name = &"Slip"
	slip.piece_id = &"slip"
	slip.place_u = Rect2(256.0, 164.0, 128.0, 32.0)
	slip.anchor_to = KitPiece.AnchorTo.SHEET
	sheet.add_child(slip)
	var line: KitStatusLine = KitStatusLine.new()
	line.name = &"Status"
	line.piece_id = LINE_ID
	line.text_key = WORDS
	line.place_u = Rect2(260.0, 170.0, 120.0, 20.0)
	line.anchor_to = KitPiece.AnchorTo.SHEET
	slip.add_child(line)
	sheet.setup_pieces(_kit.parts())
	return sheet


# Opens the sheet on the next frame and clears the cues its opening asked (the arrival cue).
func _open_sheet() -> void:
	_owner.ask_on = _view.frame_index() + 1
	_loop.run_frames(2, FRAME_TIME)
	_sounds.calls.clear()


func _cues() -> Array[StringName]:
	var out: Array[StringName] = []
	for call: Array in _sounds.calls:
		if call[0] == &"play":
			out.append(call[1])
	return out


func _focused_id() -> StringName:
	var piece: KitPiece = _kit.focus().focused()
	return piece.piece_id if piece != null else &""


# What a frame shows of the line: its drawn look, its look set, the hand and the cues so far.
func _frame_notes() -> String:
	return "drawn=%d look=%d hand=%s stroke=%d cues=%s acts=%s top=%s" % [_line.drawn_look(), _line.look(),
			_kit.focus().hand().visible, _line.stroke_px(), _cues(), _sheet.acts, _flow.top().mode_id]


# AC-2: on the frame of the press and the next, nothing: Rest drawn, no hand, no act, no cue.
func _assert_silent(over: Array[String]) -> void:
	var want: String = "drawn=%d look=%d hand=false stroke=0 cues=[] acts=[] top=%s" % [KitPiece.Look.REST,
			KitPiece.Look.FOCUSED, TEST_MODE]
	assert_eq(over, [want, want] as Array[String], "the press frame and the next")
	assert_eq(_focused_id(), LINE_ID, "focus stays on the line")
	assert_eq(_sink.fault_count(), 0)


func test_a_sheet_whose_only_focusable_piece_is_a_status_line_is_not_refused_and_opens_on_it() -> void:
	# Assert: defined
	assert_not_null(_owner.handle, "not refused")
	assert_eq(_sink.fault_count(), 0, str(_sink.entries))
	# Act
	_open_sheet()
	# Assert: open with focus on the line, drawn as at Rest, no hand
	assert_eq(_flow.top().mode_id, TEST_MODE)
	assert_eq(_focused_id(), LINE_ID)
	assert_eq(_line.look(), KitPiece.Look.FOCUSED)
	assert_eq(_line.drawn_look(), KitPiece.Look.REST)
	assert_eq(_line.ink_color(), _kit.parts().look.ink(&"ink"), "ink, not madder")
	assert_false(_kit.focus().hand().visible, "no brass hand")


func test_confirm_on_the_status_line_gives_no_look_no_outcome_and_no_cue_over_two_frames() -> void:
	# Arrange
	_open_sheet()
	var seen: Array[String] = []
	# Act: the press frame, then the next
	_input.press(&"confirm", _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	seen.append(_frame_notes())
	_input.release(&"confirm", _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	seen.append(_frame_notes())
	# Assert
	_assert_silent(seen)


func test_a_click_on_the_status_line_gives_no_look_no_outcome_and_no_cue_over_two_frames() -> void:
	# Arrange
	_open_sheet()
	var at_px: Vector2 = _line.rect_u().get_center() * _kit.parts().units.ui_scale()
	_input.set_pointer(PointerState.Mode.FREE, at_px)
	var seen: Array[String] = []
	# Act: press and release over the line in one frame, then the next
	_input.pointer_press(MOUSE_BUTTON_LEFT, at_px, _view.interface_time())
	_input.pointer_release(MOUSE_BUTTON_LEFT, at_px, _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	seen.append(_frame_notes())
	_loop.run_frames(1, FRAME_TIME)
	seen.append(_frame_notes())
	# Assert
	_assert_silent(seen)

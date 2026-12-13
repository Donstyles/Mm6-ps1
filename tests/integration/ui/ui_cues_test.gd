## Interface kit story 015 (TR-ui-014, TR-ui-016; Interface foundation rules 41 and 44, AC-55 and
## AC-59; ADR-0011 Decision 6 step 6; ADR-0012 Decision 5): the kit asks Sound for exactly one
## Interface cue per moment, on the frame the press is read, from its own step. A test sheet holds
## a list of three rows (the second Unavailable) and a stepper; a second test sheet is opened by
## `confirm` on the third row. Real Game flow, hand-driven `FrameLoop`, `ScriptedInputActions`,
## `RecordingSoundRequests`. The moments built so far: focus moved, act confirmed, `back`, refusal,
## value stepped. Page, typed, arrived, notice and message cues come with their pieces (story 015
## stays open for them).
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const FRAME_TIME: float = 0.1
const TEST_MODE: StringName = &"test_sheet"
const SECOND_MODE: StringName = &"second_sheet"
const ROWS: Array[StringName] = [&"row_1", &"row_2", &"row_3"]
const STEPPER: StringName = &"stepper"
const ROW_WORDS: StringName = &"ui.kit_sheet.choice"
const REASON: StringName = &"ui.kit_sheet.reason"


## A test sheet: records every act; `confirm` on the third row opens `opens`; `back` is used only
## while `use_back` is true.
class TestSheet:
	extends KitScreen

	var acts: Array[StringName] = []
	var opens: ScreenHandle = null
	var use_back: bool = true

	func _act(action: StringName, piece: KitPiece, _event: ActionEvent) -> bool:
		acts.append(action)
		if action == &"confirm" and piece != null and piece.piece_id == &"row_3" and opens != null:
			opens.open()
		if action == &"back":
			return use_back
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
var _second: TestSheet = null


# The cues asked while `before_each` opened the sheet.
var _opening_cues: Array[StringName] = []


func before_each() -> void:
	_sink = RecordingLogSink.new()
	_logger = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, _logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": TEST_MODE}),
			FlowFactory.row(&"service", {"mode_id": SECOND_MODE,
				"entered_from": [TEST_MODE] as Array[StringName]})]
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
	_second = _make_second()
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = TEST_MODE
	def.mode_id = TEST_MODE
	def.form = ScreenDef.Form.SHEET
	def.first_piece = ROWS[0]
	def.back_at_last = ScreenDef.BACK_CLOSES
	_owner.handle = _kit.screens().define(def, _sheet, ModeAsker.new(&"test_owner"))
	var second_def: ScreenDef = ScreenDef.new()
	second_def.screen_id = SECOND_MODE
	second_def.mode_id = SECOND_MODE
	second_def.form = ScreenDef.Form.SHEET
	second_def.first_piece = &"second_row"
	second_def.back_at_last = ScreenDef.BACK_CLOSES
	_sheet.opens = _kit.screens().define(second_def, _second, ModeAsker.new(&"second_owner"))
	_owner.ask_on = _view.frame_index() + 1
	_loop.run_frames(2, FRAME_TIME)
	# Rule 41 (story 017): a screen no press opened asks the arrival cue; kept, then cleared, so each
	# test counts only the cues of what it does.
	_opening_cues = _cues()
	_sounds.calls.clear()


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
	list.place_u = Rect2(40.0, 20.0, 240.0, 160.0)
	sheet.add_child(list)
	for index: int in ROWS.size():
		var row: KitChoice = KitChoice.new()
		row.name = String(ROWS[index])
		row.piece_id = ROWS[index]
		row.text_key = ROW_WORDS
		row.place_u = Rect2(0.0, 40.0 * index, 200.0, 20.0)
		list.add_child(row)
	var stepper: KitStepper = KitStepper.new()
	stepper.name = &"Stepper"
	stepper.piece_id = STEPPER
	stepper.value_keys = [ROW_WORDS, REASON] as Array[StringName]
	stepper.place_u = Rect2(0.0, 120.0, 200.0, 20.0)
	list.add_child(stepper)
	var line: KitReasonLine = KitReasonLine.new()
	line.name = &"ReasonLine"
	line.piece_id = &"reason_line"
	line.place_u = Rect2(40.0, 200.0, 400.0, 20.0)
	sheet.add_child(line)
	sheet.setup_pieces(_kit.parts())
	Screens.find_piece(sheet, ROWS[1]).set_unavailable(true, REASON)
	return sheet


func _make_second() -> TestSheet:
	var sheet: TestSheet = TestSheet.new()
	sheet.name = &"SecondSheet"
	sheet.piece_id = &"second_sheet"
	var row: KitChoice = KitChoice.new()
	row.name = &"SecondRow"
	row.piece_id = &"second_row"
	row.text_key = ROW_WORDS
	row.place_u = Rect2(40.0, 20.0, 200.0, 20.0)
	sheet.add_child(row)
	sheet.setup_pieces(_kit.parts())
	return sheet


func _focused_id() -> StringName:
	var piece: KitPiece = _kit.focus().focused()
	return piece.piece_id if piece != null else &""


func _cues() -> Array[StringName]:
	var out: Array[StringName] = []
	for call: Array in _sounds.calls:
		if call[0] == &"play":
			out.append(call[1])
	return out


func _navigate(dir: ActionEvent.Dir, frame_time: float = FRAME_TIME) -> void:
	_input.fire_navigate(dir, false, _view.interface_time())
	_loop.run_frames(1, frame_time)


func _press(action: StringName) -> void:
	_input.press(action, _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)
	_input.release(action, _view.interface_time())


func _go_to(piece_id: StringName) -> void:
	_kit.focus().move_to(Screens.find_piece(_sheet, piece_id), false)
	_loop.run_frames(1, FRAME_TIME)
	_sounds.calls.clear()


func test_cues_opening_the_sheet_asked_for_the_arrival_cue_alone() -> void:
	assert_eq(_flow.top().mode_id, TEST_MODE)
	assert_eq(_opening_cues, [&"ui_arrived"] as Array[StringName],
			"no press opened it: the arrival cue (rule 41); focus set by a screen opening plays no focus cue")


func test_cues_focus_moved_by_navigate_down_asks_one_focus_cue_on_that_frame() -> void:
	_navigate(ActionEvent.Dir.DOWN)
	assert_eq(_focused_id(), ROWS[1])
	assert_eq(_cues(), [Kit.FOCUS_CUE] as Array[StringName])
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_cues(), [Kit.FOCUS_CUE] as Array[StringName], "nothing more on the next frame")


func test_cues_three_focus_moves_within_the_gap_ask_one_focus_cue() -> void:
	var gap: float = _kit.parts().units.knobs().focus_cue_gap
	assert_true(gap > 0.04, "the gap covers 0.04 s")
	for move: int in 3:
		_navigate(ActionEvent.Dir.DOWN, 0.013)
	assert_eq(_focused_id(), STEPPER, "three moves made")
	assert_eq(_cues(), [Kit.FOCUS_CUE] as Array[StringName])


func test_cues_focus_moves_a_gap_apart_ask_one_cue_each() -> void:
	_navigate(ActionEvent.Dir.DOWN)
	_navigate(ActionEvent.Dir.DOWN)
	assert_eq(_cues(), [Kit.FOCUS_CUE, Kit.FOCUS_CUE] as Array[StringName])


func test_cues_a_repeat_interval_under_the_gap_lets_two_moves_that_far_apart_each_ask_a_cue() -> void:
	var gap: float = _kit.parts().units.knobs().focus_cue_gap
	var repeat: float = gap - 0.01
	var apart: float = gap - 0.005
	_input.set_nav_repeat_interval(repeat)
	_navigate(ActionEvent.Dir.DOWN, apart)
	_navigate(ActionEvent.Dir.DOWN, apart)
	assert_eq(_focused_id(), ROWS[2], "two moves made")
	assert_eq(_cues(), [Kit.FOCUS_CUE, Kit.FOCUS_CUE] as Array[StringName],
			"the gap in force is the smaller of focus_cue_gap and nav_repeat_interval (ruling 5)")


func test_cues_confirm_on_a_usable_row_asks_only_the_confirm_cue() -> void:
	_press(&"confirm")
	assert_eq(_sheet.acts, [&"confirm"] as Array[StringName])
	assert_eq(_cues(), [Kit.CONFIRM_CUE] as Array[StringName])


func test_cues_confirm_on_an_unavailable_row_asks_only_the_refusal_cue() -> void:
	_go_to(ROWS[1])
	_press(&"confirm")
	assert_eq(_sheet.acts, [] as Array[StringName])
	assert_eq(_cues(), [Kit.REFUSAL_CUE] as Array[StringName])


func test_cues_back_used_by_the_screen_asks_one_back_cue() -> void:
	_press(&"back")
	assert_eq(_sheet.acts, [&"back"] as Array[StringName])
	assert_eq(_cues(), [Kit.BACK_CUE] as Array[StringName])


func test_cues_back_closing_the_sheet_asks_one_back_cue_over_that_frame_and_the_next() -> void:
	_sheet.use_back = false
	_press(&"back")
	_loop.run_frames(1, FRAME_TIME)
	assert_ne(_flow.top().mode_id, TEST_MODE, "the sheet closed")
	assert_eq(_cues(), [Kit.BACK_CUE] as Array[StringName])


func test_cues_secondary_asks_no_cue_of_its_own_beyond_one_press_one_cue() -> void:
	_press(&"secondary")
	assert_eq(_sheet.acts, [&"secondary"] as Array[StringName])
	assert_eq(_cues(), [Kit.CONFIRM_CUE] as Array[StringName], "secondary answers with the confirm cue")


func test_cues_right_on_a_stepper_asks_one_step_cue_and_focus_stays() -> void:
	_go_to(STEPPER)
	_navigate(ActionEvent.Dir.RIGHT)
	var stepper: KitStepper = Screens.find_piece(_sheet, STEPPER) as KitStepper
	assert_eq(stepper.value_index(), 1)
	assert_eq(_focused_id(), STEPPER)
	assert_eq(_cues(), [Kit.STEP_CUE] as Array[StringName])


func test_cues_a_confirm_that_opens_a_sheet_asks_only_the_confirm_cue_over_that_frame_and_the_next() -> void:
	_go_to(ROWS[2])
	_press(&"confirm")
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.top().mode_id, SECOND_MODE, "the second sheet opened")
	assert_eq(_focused_id(), &"second_row")
	assert_eq(_cues(), [Kit.CONFIRM_CUE] as Array[StringName])
	assert_eq(_sink.fault_count(), 0)

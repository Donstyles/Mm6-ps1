## Interface kit story 014 (TR-ui-012; Interface foundation rule 37, AC-48 and AC-50; ADR-0011
## Decision 9 "Fitting" and Decision 2 "Laying out again"). The kit sheet from the shipped look, at
## 1920 by 1080 and each text size, in English and in the test language `long40`
## (`tests/fixtures/text/long40/`, every entry at least 40% longer than the English, the sheet's
## `fit_choice` 60% longer): every one-line piece leaves room for `text_growth` more than its English
## words, no long40 words are cut but the 60% choice's, which ends in an ellipsis inside its box,
## and the sheet's pieces do not overlap. In the kit (the real Game flow in a hand-driven
## `FrameLoop`), focus on that choice shows its full words on the reason line; and a text block
## scrolled with its fortieth line at the top keeps that line's first word in view on the frame after
## each text size change. The pictures are `tests/visual/kit_sheet_fit_capture.gd`'s.
extends "res://tests/support/test_case.gd"

const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const FULL_HD: Vector2i = Vector2i(1920, 1080)
const LONG40: StringName = &"long40"
const ENGLISH: StringName = &"en"
const SIZES: Array[UiUnits.TextSize] = [UiUnits.TextSize.STANDARD, UiUnits.TextSize.LARGE,
	UiUnits.TextSize.LARGEST]
const BLOCK_PATH: NodePath = ^"Sheet/TextBlock"
const REASON_PATH: NodePath = ^"Sheet/ReasonLine"
const LABEL_PATH: NodePath = ^"Sheet/Label"
const FIT_KEY: StringName = &"ui.kit_sheet.fit_choice"
const CHOICE_KEY: StringName = &"ui.kit_sheet.choice"
const LONG_READ: StringName = &"ui.kit_sheet.long_read"
## The fortieth line, counting from 0.
const TOP_LINE: int = 39
const FRAME_TIME: float = 0.1
const TEST_MODE: StringName = &"test_sheet"
## The kit rig's pieces in units: two choices in a list, a reason line, a text block the kit
## sheet's width.
const FIT_ROW_U: Rect2 = Rect2(0.0, 0.0, 118.0, 20.0)
const PLAIN_ROW_U: Rect2 = Rect2(0.0, 40.0, 200.0, 20.0)
const LIST_U: Rect2 = Rect2(40.0, 20.0, 240.0, 80.0)
const LINE_U: Rect2 = Rect2(40.0, 120.0, 520.0, 24.0)
const BLOCK_U: Rect2 = Rect2(300.0, 20.0, 240.0, 80.0)


## The kit rig's sheet; uses every act so none falls to the kit's defaults.
class TestSheet:
	extends KitScreen

	func _act(_action: StringName, _piece: KitPiece, _event: ActionEvent) -> bool:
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
var _services: Services = null
var _parts: KitParts = null
var _sheet: KitSheet = null
var _text: Text = null
# The kit rig.
var _view: ClockView = null
var _flow: GameFlow = null
var _loop: FrameLoop = null
var _input: ScriptedInputActions = null
var _kit: Kit = null
var _owner: TestOwner = null
var _rig: TestSheet = null


func before_each() -> void:
	super.before_each()
	_sink = RecordingLogSink.new()
	_logger = Log.new(_sink)
	_services = Services.new()
	_services.log_sink = RecordingLogSink.new()
	_services.logger = Log.new(_services.log_sink)
	BootStages.new().stage_2(_services, false)
	_parts = _make_parts()


func after_each() -> void:
	if _sheet != null:
		_sheet.free()
	_sheet = null
	if _kit != null:
		_kit.teardown()
	if _flow != null:
		_flow.teardown()
	if _loop != null:
		_loop.free()
	_kit = null
	_flow = null
	_loop = null
	super.after_each()


func _make_parts() -> KitParts:
	var knobs: KitKnobs = _services.data.knobs(&"ui_knobs") as KitKnobs
	var entries: Array[KitLookEntry] = []
	entries.assign(_services.data.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(_services.data.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(_services.data.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(_services.data.records(&"ui_grounds"))
	var parts: KitParts = KitParts.new()
	parts.units = UiUnits.new(knobs)
	parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, _logger)
	parts.logger = _logger
	return parts


func _load_text(language: StringName) -> void:
	_text = Text.new(FixtureTextSource.new(), _logger)
	var report: ValidationReport = ValidationReport.new()
	_text.load_language(language, report)
	assert_eq(report.entries().size(), 0, "the %s text loads with no report" % language)
	_parts.text = _text


func _open_sheet(language: StringName) -> void:
	_load_text(language)
	_sheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	_sheet.setup(_parts)
	scene_root.add_child(_sheet)


func _lay_out(text_size: UiUnits.TextSize) -> void:
	_parts.units.refill(FULL_HD, text_size, true, false, true)
	_sheet.lay_out_sheet()


# Every lettered piece of one line on the sheet (labels, choices, the title, the reason line).
func _one_line_pieces() -> Array[KitLettered]:
	var found: Array[KitLettered] = []
	for node: Node in _sheet.find_children("*", "", true, false):
		var piece: KitLettered = node as KitLettered
		if piece != null and not piece is KitTextBlock:
			found.append(piece)
	return found


func _knobs() -> KitKnobs:
	return _parts.units.knobs()


# ---- the kit sheet --------------------------------------------------------------------------

func test_fit_the_sheet_text_block_is_as_wide_as_formula_8_allows() -> void:
	_open_sheet(ENGLISH)
	_lay_out(UiUnits.TextSize.STANDARD)
	var width_u: float = (_sheet.get_node(BLOCK_PATH) as KitTextBlock).rect_u().size.x
	assert_true(width_u >= _knobs().block_w_min and width_u <= _knobs().block_w_max,
			"the block is %.0f units wide, inside %.0f to %.0f" % [width_u, _knobs().block_w_min, _knobs().block_w_max])


func test_fit_the_reason_line_starts_where_the_other_words_start() -> void:
	_open_sheet(ENGLISH)
	_lay_out(UiUnits.TextSize.STANDARD)
	var line: KitReasonLine = _sheet.get_node(REASON_PATH) as KitReasonLine
	var label: KitLettered = _sheet.get_node(LABEL_PATH) as KitLettered
	assert_almost_eq(line.words_left_u(), label.words_left_u(), 0.001)


func test_fit_every_one_line_piece_leaves_room_for_text_growth_more_than_its_english() -> void:
	_open_sheet(ENGLISH)
	(_sheet.get_node(REASON_PATH) as KitReasonLine).show_reason(KitSheet.REASON_KEY)
	var growth: float = 1.0 + _knobs().text_growth
	for text_size: UiUnits.TextSize in SIZES:
		_lay_out(text_size)
		for piece: KitLettered in _one_line_pieces():
			assert_true(piece.full_width_px() > 0.0, "%s has words" % piece.piece_id)
			assert_true(piece.full_width_px() * growth <= piece.words_width_px(),
					"%s at size %d: %.0f px of words, room %.0f" % [piece.piece_id, text_size,
					piece.full_width_px(), piece.words_width_px()])


func test_fit_in_the_long_language_only_the_60_percent_choice_is_shortened() -> void:
	_open_sheet(LONG40)
	var fit: KitChoice = _sheet.get_node(KitSheet.FIT_PATH) as KitChoice
	var line: KitReasonLine = _sheet.get_node(REASON_PATH) as KitReasonLine
	for text_size: UiUnits.TextSize in SIZES:
		line.show_reason(KitSheet.REASON_KEY)
		_lay_out(text_size)
		for piece: KitLettered in _one_line_pieces():
			assert_true(piece.drawn_width_px() <= piece.words_width_px() + 0.5,
					"%s draws inside its box at size %d" % [piece.piece_id, text_size])
			assert_true(piece.line_height_px() <= piece.size.y, "%s's line is no taller than its box" % piece.piece_id)
			if piece == fit:
				continue
			assert_false(piece.is_shortened(), "%s holds its long40 words at size %d" % [piece.piece_id, text_size])
		assert_true(fit.is_shortened(), "the 60%% choice ends in an ellipsis at size %d" % text_size)
		assert_true(fit.drawn_width_px() < fit.full_width_px())
		assert_eq(fit.full_words(), _text.line(FIT_KEY))
		line.show_full_words(fit.full_words())
		line.lay_out(_sheet.get_node(^"Sheet").rect_u().position)
		assert_eq(line.shown_words(), _text.line(FIT_KEY))
		assert_false(line.is_shortened(), "the reason line holds the full words at size %d" % text_size)


func test_fit_long_text_block_lines_stay_inside_the_block() -> void:
	_open_sheet(LONG40)
	for text_size: UiUnits.TextSize in SIZES:
		_lay_out(text_size)
		var block: KitTextBlock = _sheet.get_node(BLOCK_PATH) as KitTextBlock
		assert_true(block.lines_shown() >= 2, "two lines or more show at size %d" % text_size)
		for index: int in block.line_count():
			assert_true(block.line_width_px(index) <= block.words_width_px() + 0.5,
					"line %d inside the block at size %d" % [index, text_size])
		var bottom: float = block.line_top_px(block.lines_shown() - 1) + block.lettering_font().get_height(block.font_px())
		assert_true(bottom <= block.size.y, "the last line shown is inside the box at size %d" % text_size)


func test_fit_no_piece_of_the_sheet_runs_under_another() -> void:
	_open_sheet(LONG40)
	_lay_out(UiUnits.TextSize.LARGEST)
	var pieces: Array[KitLettered] = _one_line_pieces()
	pieces.append(_sheet.get_node(BLOCK_PATH) as KitTextBlock)
	for a: int in pieces.size():
		for b: int in range(a + 1, pieces.size()):
			assert_false(pieces[a].rect_u().intersects(pieces[b].rect_u()),
					"%s and %s do not overlap" % [pieces[a].piece_id, pieces[b].piece_id])


# ---- in the kit -----------------------------------------------------------------------------

func _build_rig() -> void:
	_load_text(LONG40)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, _logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": TEST_MODE})]
	_flow = GameFlow.new(rows, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, _logger)
	_input = ScriptedInputActions.new()
	_parts.input = _input
	var mode_ids: Array[StringName] = []
	for row: ModeRow in rows:
		mode_ids.append(row.mode_id)
	_kit = Kit.new()
	_kit.setup(_parts, FixedWindowSize.new(FULL_HD), _flow, _input, null, mode_ids)
	_flow.mode_changed.connect(_kit._on_mode_changed)
	_flow.top_changed.connect(_kit._on_top_changed)
	_flow.asker_told.connect(_kit._on_asker_told)
	scene_root.add_child(_kit)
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
	_rig = _make_rig_sheet()
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = TEST_MODE
	def.mode_id = TEST_MODE
	def.form = ScreenDef.Form.SHEET
	def.first_piece = &"plain"
	def.back_at_last = ScreenDef.BACK_CLOSES
	_owner.handle = _kit.screens().define(def, _rig, ModeAsker.new(&"test_owner"))
	_owner.ask_on = _view.frame_index() + 1
	_loop.run_frames(2, FRAME_TIME)


func _make_rig_sheet() -> TestSheet:
	var sheet: TestSheet = TestSheet.new()
	sheet.name = &"TestSheet"
	sheet.piece_id = &"test_sheet"
	var list: KitList = KitList.new()
	list.name = &"List"
	list.piece_id = &"list"
	list.place_u = LIST_U
	sheet.add_child(list)
	list.add_child(_rig_choice(&"fit", FIT_KEY, FIT_ROW_U))
	list.add_child(_rig_choice(&"plain", CHOICE_KEY, PLAIN_ROW_U))
	var line: KitReasonLine = KitReasonLine.new()
	line.name = &"ReasonLine"
	line.piece_id = &"reason_line"
	line.place_u = LINE_U
	sheet.add_child(line)
	var block: KitTextBlock = KitTextBlock.new()
	block.name = &"Block"
	block.piece_id = &"block"
	block.place_u = BLOCK_U
	block.text_key = LONG_READ
	sheet.add_child(block)
	sheet.setup_pieces(_kit.parts())
	return sheet


func _rig_choice(id: StringName, key: StringName, place: Rect2) -> KitChoice:
	var row: KitChoice = KitChoice.new()
	row.name = String(id)
	row.piece_id = id
	row.text_key = key
	row.place_u = place
	return row


func _navigate(dir: ActionEvent.Dir) -> void:
	_input.fire_navigate(dir, false, _view.interface_time())
	_loop.run_frames(1, FRAME_TIME)


func _focused_id() -> StringName:
	var piece: KitPiece = _kit.focus().focused()
	return piece.piece_id if piece != null else &""


func test_fit_focus_on_a_shortened_choice_shows_its_full_words_on_the_reason_line() -> void:
	_build_rig()
	var line: KitReasonLine = _rig.reason_line()
	assert_eq(_focused_id(), &"plain")
	assert_eq(line.shown_words(), "", "a choice that holds its words: the reason line is empty")

	_navigate(ActionEvent.Dir.UP)
	assert_eq(_focused_id(), &"fit")
	assert_true((_kit.focus().focused() as KitLettered).is_shortened(), "the 60% choice ends in an ellipsis")
	assert_eq(line.shown_words(), _text.line(FIT_KEY), "the reason line shows it in full while it has focus")
	assert_false(line.is_shortened())

	_navigate(ActionEvent.Dir.DOWN)
	assert_eq(_focused_id(), &"plain")
	assert_eq(line.shown_words(), "", "focus moved on: the reason line is empty again")
	assert_eq(_sink.fault_count(), 0)


func test_fit_a_text_size_change_keeps_the_fortieth_lines_first_word_in_view_on_the_next_frame() -> void:
	_build_rig()
	var block: KitTextBlock = Screens.find_piece(_rig, &"block") as KitTextBlock
	for text_size: UiUnits.TextSize in [UiUnits.TextSize.LARGE, UiUnits.TextSize.LARGEST, UiUnits.TextSize.STANDARD,
			UiUnits.TextSize.LARGEST]:
		block.scroll_to_line(TOP_LINE)
		assert_eq(block.first_line(), TOP_LINE, "the fortieth line is at the top")
		var first_char: int = block.line_start_char(TOP_LINE)
		var count_before: int = block.line_count()
		_kit.set_options(text_size, true, false, true)
		_loop.run_frames(1, FRAME_TIME)
		assert_ne(block.line_count(), count_before, "the words were set again at size %d" % text_size)
		assert_true(block.char_in_view(first_char), "the first word of that line is in view at size %d" % text_size)
		assert_true(block.first_line() > 0, "the block is still scrolled")
	assert_eq(_sink.fault_count(), 0)

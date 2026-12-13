## Interface kit story 026 (TR-ui-009; Interface foundation rule 25, States and Transitions 5,
## AC-64, AC-70; ruling R88; ADR-0011 Decision 6): the real Game flow in a hand-driven `FrameLoop`
## with the kit. With `message_lines_max` 3, three messages showing and a fourth waiting: a test
## sheet open for 10 s draws no message on any frame it is shown, and the fourth shows on the first
## frame after it closes (the three ran out beneath it, on the interface clock); a base mode change
## instead drops all four, read from the recorded `mode_changed`, and the fourth is never drawn.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const FRAME_TIME: float = 0.04
const SHEET_MODE: StringName = &"test_sheet"
const SHEET_ID: StringName = &"test_sheet"
## A base mode a step may ask for from Exploring.
const BASE_MODE: StringName = &"title"
const FIRST: StringName = &"first_key"
const LINES_MAX: int = 3
## How long the sheet stays open (AC-64).
const SHEET_OPEN_S: float = 10.0
## How long to watch after a base change: past the longest message (`message_max` 8 s) twice over.
const WATCH_S: float = 20.0
## The four messages, in the order posted: three show, the fourth waits.
const KEYS: Array[StringName] = [MessageTexts.DOOR, MessageTexts.DONE, MessageTexts.LOCK, MessageTexts.LONG]
const FRAME_LIMIT: int = 1000


## A test sheet: a still root and a table holding one key.
class HoldSheet:
	extends KitScreen

	func _act(action: StringName, _piece: KitPiece, _event: ActionEvent) -> bool:
		return action == &"confirm"


## The owner: posts the four, opens and closes the sheet, or asks for a base mode, each on its frame.
class HoldOwner:
	extends RefCounted

	var handle: ScreenHandle = null
	var modes: ModeRequests = null
	var asker: ModeAsker = null
	var messages: MessageLine = null
	var post_on: int = -1
	var open_on: int = -1
	var close_on: int = -1
	var base_on: int = -1

	func step(clocks: ClockView) -> void:
		var frame: int = clocks.frame_index()
		if frame == post_on:
			for key: StringName in KEYS:
				messages.post(key)
		if frame == open_on:
			handle.open()
		if frame == close_on:
			handle.close()
		if frame == base_on:
			modes.request(BASE_MODE, asker)


var _sink: RecordingLogSink = null
var _logger: Log = null
var _view: ClockView = null
var _flow: GameFlow = null
var _loop: FrameLoop = null
var _input: ScriptedInputActions = null
var _kit: Kit = null
var _owner: HoldOwner = null
var _harness: DataHarness = null


func before_each() -> void:
	super.before_each()
	_sink = RecordingLogSink.new()
	_logger = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, _logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": SHEET_MODE}),
			FlowFactory.row(BASE_MODE, {"entered_from": [&"exploring"] as Array[StringName]})]
	_flow = GameFlow.new(rows, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, _logger)
	_input = ScriptedInputActions.new()
	_build_kit(rows)
	_owner = HoldOwner.new()
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, _logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f2_input", _input.read_input)
	_loop.add_step(&"f2_input", _kit.step_interface)
	_loop.add_step(&"f2_input", _owner.step)
	_loop.add_step(&"f6_present", _kit.present)
	_flow.start(&"exploring", [] as Array[LoadingTask], &"")
	_loop.run_frames(1, FRAME_TIME)
	_owner.modes = _flow
	_owner.asker = ModeAsker.new(&"test_owner")
	_owner.messages = _kit.messages()
	_owner.handle = _kit.screens().define(_def(), _make_sheet(), _owner.asker)


func after_each() -> void:
	if _kit != null:
		_kit.teardown()
	if _flow != null:
		_flow.teardown()
	if _loop != null:
		_loop.free()
	_loop = null
	super.after_each()


func _build_kit(rows: Array[ModeRow]) -> void:
	_harness = KitLookRows.load_files(KitLookRows.files())
	var knobs: KitKnobs = _harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var entries: Array[KitLookEntry] = []
	entries.assign(_harness.catalog.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(_harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(_harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(_harness.catalog.records(&"ui_grounds"))
	var parts: KitParts = KitParts.new()
	parts.units = UiUnits.new(knobs)
	parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, _logger)
	parts.input = _input
	parts.logger = _logger
	parts.text = MessageTexts.text(_logger)
	var mode_ids: Array[StringName] = []
	for row: ModeRow in rows:
		mode_ids.append(row.mode_id)
	_kit = Kit.new()
	_kit.setup(parts, FixedWindowSize.new(WINDOW), _flow, _input, null, mode_ids)
	_flow.mode_changed.connect(_kit._on_mode_changed)
	_flow.top_changed.connect(_kit._on_top_changed)
	_flow.asker_told.connect(_kit._on_asker_told)
	scene_root.add_child(_kit)


func _def() -> ScreenDef:
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = SHEET_ID
	def.mode_id = SHEET_MODE
	def.form = ScreenDef.Form.SHEET
	def.first_piece = FIRST
	def.back_at_last = ScreenDef.BACK_CLOSES
	return def


func _make_sheet() -> HoldSheet:
	var sheet: HoldSheet = HoldSheet.new()
	sheet.name = &"HoldSheet"
	sheet.piece_id = &"hold_sheet"
	sheet.arrival_path = ^"Table"
	var table: KitPlate = KitPlate.new()
	table.name = &"Table"
	table.piece_id = &"table"
	table.place_u = Rect2(40.0, 20.0, 560.0, 320.0)
	sheet.add_child(table)
	var key: KitChoice = KitChoice.new()
	key.name = &"Key"
	key.piece_id = FIRST
	key.place_u = Rect2(40.0, 40.0, 200.0, 20.0)
	table.add_child(key)
	sheet.setup_pieces(_kit.parts())
	return sheet


func _frame() -> void:
	_loop.run_frames(1, FRAME_TIME)


func _keys() -> Array[StringName]:
	var out: Array[StringName] = []
	_kit.messages().showing(out)
	return out


func _sheet_shown() -> bool:
	return _kit.layers().top_form() == ScreenDef.Form.SHEET


# Posts the four on the next frame and runs it: three show, the fourth waits.
func _post_four() -> void:
	assert_eq(_kit.parts().units.knobs().message_lines_max, LINES_MAX, "message_lines_max")
	_owner.post_on = _view.frame_index() + 1
	_frame()
	assert_eq(_keys(), [KEYS[0], KEYS[1], KEYS[2]] as Array[StringName], "three show")
	assert_eq(_kit.messages().waiting_count(), 1, "the fourth waits")


func test_ac_64_no_message_is_drawn_under_a_sheet_and_the_fourth_shows_on_the_frame_after_it_closes() -> void:
	_post_four()
	_owner.open_on = _view.frame_index() + 1
	var frames: int = 0
	while not _sheet_shown() and frames < FRAME_LIMIT:
		_frame()
		frames += 1
	assert_true(_sheet_shown(), "the sheet is shown")
	var shown_at: float = _view.interface_time()
	var drawn_under: int = 0
	while _view.interface_time() - shown_at < SHEET_OPEN_S and frames < FRAME_LIMIT:
		if not _keys().is_empty():
			drawn_under += 1
		_frame()
		frames += 1
	_owner.close_on = _view.frame_index() + 1
	_frame()
	assert_true(_sheet_shown(), "still shown in the frame its owner closes it")
	if not _keys().is_empty():
		drawn_under += 1
	assert_eq(drawn_under, 0, "no message drawn on any frame the sheet was shown")
	_frame()
	assert_false(_sheet_shown(), "the sheet is gone")
	assert_eq(_keys(), [KEYS[3]] as Array[StringName], "the fourth shows on the frame after it closes")
	assert_eq(_sink.fault_count(), 0)


func test_ac_70_a_base_mode_change_drops_all_four_and_the_fourth_is_never_drawn() -> void:
	_post_four()
	_owner.base_on = _view.frame_index() + 1
	_frame()
	_frame()
	assert_eq(_kit.layers().base_mode(), BASE_MODE, "the base mode changed")
	assert_eq(_keys(), [] as Array[StringName], "the three showing are dropped")
	assert_eq(_kit.messages().waiting_count(), 0, "the waiting one is dropped")
	var start: float = _view.interface_time()
	var drawn: int = 0
	var frames: int = 0
	while _view.interface_time() - start < WATCH_S and frames < FRAME_LIMIT:
		_frame()
		frames += 1
		if not _keys().is_empty():
			drawn += 1
	assert_eq(drawn, 0, "nothing drawn, then or later")
	assert_eq(_sink.fault_count(), 0)

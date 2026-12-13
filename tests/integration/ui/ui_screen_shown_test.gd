## Interface kit story 010 (TR-ui-008; Interface foundation rules 19 to 21, AC-26 and AC-28;
## ADR-0011 Decision 6 and Validation 5, first part): the real Game flow in a hand-driven
## `FrameLoop`, Exploring on top, and a test sheet bound to a test mode. The owner asks on frame N:
## nothing of the sheet is drawn on N; on N+1 its mode is on top, the whole sheet is under
## `Screens`, focus is on its first piece and a scripted `confirm` on N+1 acts. `back` at its last
## level on frame M: on M+1 the sheet is not drawn and the world clock moves. The root is built
## once across two openings. Steps are App's stage 12 order: `read_input`, then
## `kit.step_interface` in `f2_input`; `kit.present` first in `f6_present`. The test wires the
## kit's recorders as App's stage 11 will (`wire_kit`, Boot epic).
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const FRAME_TIME: float = 0.1
const TEST_MODE: StringName = &"test_sheet"
const SCREEN_ID: StringName = &"test_sheet"
const FIRST: StringName = &"second_key"


## The test sheet: a table and two keys; counts how often it is built and records every act.
class TestSheet:
	extends KitScreen

	static var built: int = 0
	var acts: Array[StringName] = []
	var act_pieces: Array[StringName] = []
	var act_frames: Array[int] = []
	var opened: int = 0
	var closed: Array[bool] = []
	var frame_now: int = -1

	func _init() -> void:
		super()
		built += 1

	func _opened() -> void:
		opened += 1

	func _closed(from_outside: bool) -> void:
		closed.append(from_outside)

	func _act(action: StringName, piece: KitPiece, _event: ActionEvent) -> bool:
		acts.append(action)
		act_pieces.append(piece.piece_id if piece != null else &"")
		act_frames.append(frame_now)
		return action == &"confirm"


## The sheet's owner: asks for it from its own step on a chosen frame, as an owner does.
class TestOwner:
	extends RefCounted

	var handle: ScreenHandle = null
	var sheet: TestSheet = null
	var ask_on: int = -1
	var answer: RequestAnswer = null

	func tick(clocks: ClockView) -> void:
		if sheet != null:
			sheet.frame_now = clocks.frame_index()

	func step(clocks: ClockView) -> void:
		if clocks.frame_index() == ask_on and handle != null:
			answer = handle.open()


var _sink: RecordingLogSink = null
var _logger: Log = null
var _view: ClockView = null
var _flow: GameFlow = null
var _loop: FrameLoop = null
var _input: ScriptedInputActions = null
var _kit: Kit = null
var _owner: TestOwner = null
var _sheet: TestSheet = null
var _handle: ScreenHandle = null
var _harness: DataHarness = null


func before_each() -> void:
	TestSheet.built = 0
	_sink = RecordingLogSink.new()
	_logger = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, _logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": TEST_MODE})]
	_flow = GameFlow.new(rows, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, _logger)
	_input = ScriptedInputActions.new()
	_build_kit(rows)
	_owner = TestOwner.new()
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, _logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f2_input", _input.read_input)
	_loop.add_step(&"f2_input", _owner.tick)
	_loop.add_step(&"f2_input", _kit.step_interface)
	_loop.add_step(&"f2_input", _owner.step)
	_loop.add_step(&"f6_present", _kit.present)
	_flow.start(&"exploring", [] as Array[LoadingTask], &"")
	_loop.run_frames(1, FRAME_TIME)
	_sheet = _make_sheet()
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = SCREEN_ID
	def.mode_id = TEST_MODE
	def.form = ScreenDef.Form.SHEET
	def.first_piece = FIRST
	def.back_at_last = ScreenDef.BACK_CLOSES
	_handle = _kit.screens().define(def, _sheet, ModeAsker.new(&"test_owner"))
	_owner.handle = _handle
	_owner.sheet = _sheet


func after_each() -> void:
	if _kit != null:
		_kit.teardown()
	if _flow != null:
		_flow.teardown()
	if _loop != null:
		_loop.free()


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
	var mode_ids: Array[StringName] = []
	for row: ModeRow in rows:
		mode_ids.append(row.mode_id)
	_kit = Kit.new()
	_kit.setup(parts, FixedWindowSize.new(WINDOW), _flow, _input, null, mode_ids)
	_flow.mode_changed.connect(_kit._on_mode_changed)
	_flow.top_changed.connect(_kit._on_top_changed)
	_flow.asker_told.connect(_kit._on_asker_told)
	scene_root.add_child(_kit)


func _make_sheet() -> TestSheet:
	var sheet: TestSheet = TestSheet.new()
	sheet.name = &"TestSheet"
	sheet.piece_id = &"test_sheet"
	var table: KitPlate = KitPlate.new()
	table.name = &"Table"
	table.piece_id = &"table"
	table.place_u = Rect2(40.0, 20.0, 560.0, 320.0)
	sheet.add_child(table)
	for index: int in 2:
		var key: KitChoice = KitChoice.new()
		key.name = &"Key%d" % index
		key.piece_id = [&"first_key", &"second_key"][index]
		key.place_u = Rect2(40.0, 40.0 + 40.0 * index, 200.0, 20.0)
		table.add_child(key)
	sheet.setup_pieces(_kit.parts())
	return sheet


func _screens_layer() -> Node:
	return _kit.get_node(^"Screens")


func _frame() -> void:
	_loop.run_frames(1, FRAME_TIME)


func _open_now() -> int:
	var n: int = _view.frame_index() + 1
	_owner.ask_on = n
	_frame()
	return n


func test_screen_shown_nothing_is_drawn_on_the_frame_it_is_asked() -> void:
	assert_not_null(_handle, "the test sheet is defined")
	_open_now()

	assert_eq(_owner.answer.answer if _owner.answer != null else -1, RequestAnswer.Answer.YES)
	assert_false(_sheet.is_inside_tree(), "nothing of it is drawn on N")
	assert_eq(_flow.top().mode_id, &"exploring")
	assert_eq(_handle.shown(), ScreenHandle.Shown.ASKED)
	assert_eq(_sink.fault_count(), 0)


func test_screen_shown_on_the_next_frame_it_is_whole_under_screens_with_focus_and_a_live_confirm() -> void:
	_open_now()
	_input.press(&"confirm", _view.interface_time())

	_frame()

	assert_eq(_flow.top().mode_id, TEST_MODE, "its mode is on top")
	assert_eq(_sheet.get_parent(), _screens_layer(), "the whole sheet is under Screens")
	assert_true(_sheet.is_visible_in_tree())
	assert_eq(_sheet.rect_u(), Rect2(Vector2.ZERO, _kit.parts().units.canvas()), "a sheet fills the canvas")
	assert_eq(_handle.shown(), ScreenHandle.Shown.OPEN)
	assert_eq(_sheet.opened, 1)
	var focused: KitPiece = _kit.focus().focused()
	assert_eq(focused.piece_id if focused != null else &"", FIRST, "focus on its first piece")
	assert_eq(_sheet.acts, [&"confirm"] as Array[StringName], "the confirm of N+1 acts")
	assert_eq(_sheet.act_pieces, [FIRST] as Array[StringName])
	assert_eq(_sheet.act_frames, [_view.frame_index()] as Array[int])
	assert_true(_kit.focus().hand().visible, "the one hand is drawn")
	assert_eq(_kit.get_child(_kit.get_child_count() - 1), _kit.focus().hand(), "hand is the last child")
	assert_eq(_kit.layers().top_form(), ScreenDef.Form.SHEET)
	assert_eq(_sink.fault_count(), 0)


func test_screen_shown_back_at_the_last_level_is_gone_the_next_frame_and_the_world_moves() -> void:
	_open_now()
	_frame()
	_frame()
	var world_before: float = _view.world_time()
	_input.press(&"back", _view.interface_time())

	_frame()

	assert_true(_sheet.is_inside_tree(), "still drawn on M")
	assert_eq(_view.world_time(), world_before, "the world held on M")
	world_before = _view.world_time()

	_frame()

	assert_false(_sheet.is_inside_tree(), "not drawn on M+1")
	assert_eq(_flow.top().mode_id, &"exploring")
	assert_eq(_handle.shown(), ScreenHandle.Shown.CLOSED)
	assert_eq(_handle.last_event(), &"")
	assert_eq(_sheet.closed, [false] as Array[bool], "closed by back, not from outside")
	assert_gt_world(world_before)
	assert_null(_kit.focus().focused(), "no focus layer is left")
	assert_false(_kit.focus().hand().visible, "no hand over the world")
	assert_eq(_kit.layers().top_form(), -1)
	assert_eq(_sink.fault_count(), 0)


func test_screen_shown_two_openings_use_the_one_root_built_once() -> void:
	_open_now()
	_frame()
	_input.press(&"back", _view.interface_time())
	_frame()
	_frame()
	assert_false(_sheet.is_inside_tree())

	_open_now()
	_frame()

	assert_eq(_sheet.get_parent(), _screens_layer(), "the kept root is shown again")
	assert_eq(_handle.root(), _sheet)
	assert_eq(TestSheet.built, 1, "built once across two openings")
	assert_eq(_sheet.opened, 2)
	var focused: KitPiece = _kit.focus().focused()
	assert_eq(focused.piece_id if focused != null else &"", FIRST)
	assert_eq(_kit.focus().layer_count(), 1)
	assert_eq(_sink.fault_count(), 0)


func test_screen_shown_navigate_on_the_open_screen_moves_the_one_focus() -> void:
	_open_now()
	_frame()
	_input.fire_navigate(ActionEvent.Dir.UP, false, _view.interface_time())

	_frame()

	var focused: KitPiece = _kit.focus().focused()
	assert_eq(focused.piece_id if focused != null else &"", &"first_key")
	assert_eq(_sink.fault_count(), 0)


func assert_gt_world(before: float) -> void:
	assert_true(_view.world_time() > before, "the world clock moves on M+1: %f then %f" % [before, _view.world_time()])

## Interface kit story 045 (TR-ui-001 interface half, TR-ui-002 to TR-ui-004, TR-ui-008; Interface
## foundation rules 3, 4, 5 and 10; ADR-0011 Decision 2): a shown sheet's root follows the canvas on
## every relayout. A test sheet shown at 1280 by 720 is, in the frame the window becomes 1440 by
## 1080, the 640 by 480 unit canvas and the whole window in pixels; in the frame it then becomes
## 2560 by 1080, the whole window again (canvas 853.33 by 360 at `ui_scale` 3). A panel shown over
## the held world keeps its own `place_u` through a resize. A sheet shown first at 1440 by 1080 is
## the whole window on its first frame. The real Game flow in a hand-driven `FrameLoop`, steps in
## App's stage 12 order, the kit's recorders wired as App's stage 11 does (as story 010's suite).
extends "res://tests/support/test_case.gd"

const LAUNCH: Vector2i = Vector2i(1280, 720)
const FOUR_THREE: Vector2i = Vector2i(1440, 1080)
const WIDE_21_9: Vector2i = Vector2i(2560, 1080)
const FRAME_TIME: float = 0.1
const SHEET_MODE: StringName = &"test_sheet"
const PANEL_MODE: StringName = &"test_panel"
const FIRST: StringName = &"first_key"
## Rule 3: on a 4:3 window the canvas is 640 by 480 units.
const CANVAS_4_3_U: Rect2 = Rect2(0.0, 0.0, 640.0, 480.0)
## 2560 by 1080: `ui_scale` is 1080 / 360 = 3, the canvas 2560 / 3 units wide.
const SCALE_21_9: float = 3.0
const CANVAS_21_9_U: Vector2 = Vector2(2560.0 / 3.0, 360.0)
const UNIT_TOLERANCE: float = 0.001
## The panel's own place: a plate in the middle of the 16:9 sheet frame.
const PANEL_PLACE_U: Rect2 = Rect2(170.0, 80.0, 300.0, 200.0)


## The sheet's and the panel's owner: asks for its screen from its own step on a chosen frame.
class TestOwner:
	extends RefCounted

	var handle: ScreenHandle = null
	var ask_on: int = -1
	var answer: RequestAnswer = null

	func step(clocks: ClockView) -> void:
		if clocks.frame_index() == ask_on and handle != null:
			answer = handle.open()


var _sink: RecordingLogSink = null
var _logger: Log = null
var _view: ClockView = null
var _flow: GameFlow = null
var _loop: FrameLoop = null
var _input: ScriptedInputActions = null
var _window: FixedWindowSize = null
var _kit: Kit = null
var _sheet_owner: TestOwner = null
var _panel_owner: TestOwner = null
var _sheet: KitScreen = null
var _panel: KitScreen = null
var _harness: DataHarness = null


func after_each() -> void:
	if _kit != null:
		_kit.teardown()
	if _flow != null:
		_flow.teardown()
	if _loop != null:
		_loop.free()


# The real Game flow on Exploring, the kit read through `window`, the test sheet and the test panel
# defined; one frame run so Exploring is on top.
func _build(window: Vector2i) -> void:
	_sink = RecordingLogSink.new()
	_logger = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, _logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": SHEET_MODE}),
			FlowFactory.row(&"conversation", {"mode_id": PANEL_MODE})]
	_flow = GameFlow.new(rows, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, _logger)
	_input = ScriptedInputActions.new()
	_window = FixedWindowSize.new(window)
	_build_kit(rows)
	_sheet_owner = TestOwner.new()
	_panel_owner = TestOwner.new()
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, _logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f2_input", _input.read_input)
	_loop.add_step(&"f2_input", _kit.step_interface)
	_loop.add_step(&"f2_input", _sheet_owner.step)
	_loop.add_step(&"f2_input", _panel_owner.step)
	_loop.add_step(&"f6_present", _kit.present)
	_flow.start(&"exploring", [] as Array[LoadingTask], &"")
	_loop.run_frames(1, FRAME_TIME)
	_sheet = _make_screen(&"test_sheet", Rect2())
	_panel = _make_screen(&"test_panel", PANEL_PLACE_U)
	_sheet_owner.handle = _kit.screens().define(_def(SHEET_MODE, ScreenDef.Form.SHEET), _sheet,
			ModeAsker.new(&"sheet_owner"))
	_panel_owner.handle = _kit.screens().define(_def(PANEL_MODE, ScreenDef.Form.PANEL), _panel,
			ModeAsker.new(&"panel_owner"))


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
	_kit.setup(parts, _window, _flow, _input, null, mode_ids)
	_flow.mode_changed.connect(_kit._on_mode_changed)
	_flow.top_changed.connect(_kit._on_top_changed)
	_flow.asker_told.connect(_kit._on_asker_told)
	scene_root.add_child(_kit)


func _def(mode_id: StringName, form: ScreenDef.Form) -> ScreenDef:
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = mode_id
	def.mode_id = mode_id
	def.form = form
	def.first_piece = FIRST
	def.back_at_last = ScreenDef.BACK_CLOSES
	return def


# A root with a table and two keys; `place_u` is the root's own place (a sheet's is the kit's).
func _make_screen(id: StringName, place_u: Rect2) -> KitScreen:
	var root: KitScreen = KitScreen.new()
	root.name = StringName(String(id).to_pascal_case())
	root.piece_id = id
	root.place_u = place_u
	var table: KitPlate = KitPlate.new()
	table.name = &"Table"
	table.piece_id = &"table"
	table.place_u = Rect2(20.0, 20.0, 260.0, 160.0)
	root.add_child(table)
	for index: int in 2:
		var key: KitChoice = KitChoice.new()
		key.name = &"Key%d" % index
		key.piece_id = [&"first_key", &"second_key"][index]
		key.place_u = Rect2(20.0, 20.0 + 40.0 * index, 200.0, 20.0)
		table.add_child(key)
	root.setup_pieces(_kit.parts())
	return root


func _frame() -> void:
	_loop.run_frames(1, FRAME_TIME)


# The owner asks on the next frame; its screen is shown in the frame after.
func _open_screen(owner: TestOwner) -> void:
	owner.ask_on = _view.frame_index() + 1
	_frame()
	_frame()


func _resize(window: Vector2i) -> void:
	_window.set_pixels(window)
	_frame()


func _whole(window: Vector2i) -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(window))


func test_sheet_fills_canvas_shown_at_1280_by_720_then_4_3_is_640_by_480_units_and_the_whole_window() -> void:
	_build(LAUNCH)
	_open_screen(_sheet_owner)
	assert_eq(_sheet_owner.handle.shown(), ScreenHandle.Shown.OPEN, "the sheet is shown")
	assert_eq(_sheet.get_global_rect(), _whole(LAUNCH), "at launch the sheet is the whole window")

	_resize(FOUR_THREE)

	assert_eq(_sheet.rect_u(), CANVAS_4_3_U, "in the resize frame the root is the 4:3 canvas")
	assert_eq(_sheet.get_global_rect(), _whole(FOUR_THREE),
			"in the resize frame the root is the whole 1440 by 1080 window")
	assert_eq(_sink.fault_count(), 0)


func test_sheet_fills_canvas_then_21_9_is_the_whole_2560_by_1080_window() -> void:
	_build(LAUNCH)
	_open_screen(_sheet_owner)
	_resize(FOUR_THREE)

	_resize(WIDE_21_9)

	assert_almost_eq(_kit.parts().units.ui_scale(), SCALE_21_9, UNIT_TOLERANCE, "ui_scale at 21:9")
	var rect_u: Rect2 = _sheet.rect_u()
	assert_eq(rect_u.position, Vector2.ZERO, "the root starts at the canvas origin")
	assert_almost_eq(rect_u.size.x, CANVAS_21_9_U.x, UNIT_TOLERANCE, "the root is the canvas wide")
	assert_almost_eq(rect_u.size.y, CANVAS_21_9_U.y, UNIT_TOLERANCE, "the root is the canvas high")
	assert_eq(_sheet.get_global_rect(), _whole(WIDE_21_9),
			"in the resize frame the root is the whole 2560 by 1080 window")
	assert_eq(_sink.fault_count(), 0)


func test_sheet_fills_canvas_a_panel_over_the_held_world_keeps_its_own_place_on_a_resize() -> void:
	_build(LAUNCH)
	_open_screen(_panel_owner)
	assert_eq(_panel_owner.handle.shown(), ScreenHandle.Shown.OPEN, "the panel is shown")
	assert_eq(_flow.top().mode_id, PANEL_MODE, "the panel's mode is on top")
	assert_true(_kit.get_node(^"OverWorld").visible, "the world's layer is not hidden under a panel")

	_resize(FOUR_THREE)

	assert_eq(_panel.place_u, PANEL_PLACE_U, "the panel keeps its own place_u")
	assert_ne(_panel.get_global_rect(), _whole(FOUR_THREE), "the panel is not stretched to the window")
	var units: UiUnits = _kit.parts().units
	assert_eq(_panel.get_global_rect(), Rect2(units.rect_px(units.anchor_rect(PANEL_PLACE_U,
			_panel.anchor_to, Vector2.ZERO))), "the panel is laid out at its own place on the new canvas")

	_resize(WIDE_21_9)

	assert_eq(_panel.place_u, PANEL_PLACE_U, "the panel keeps its own place_u at 21:9")
	assert_ne(_panel.get_global_rect(), _whole(WIDE_21_9), "the panel is not stretched at 21:9")
	assert_eq(_sink.fault_count(), 0)


func test_sheet_fills_canvas_shown_first_at_1440_by_1080_is_the_whole_window_on_its_first_frame() -> void:
	_build(FOUR_THREE)
	_sheet_owner.ask_on = _view.frame_index() + 1
	_frame()
	assert_false(_sheet.is_inside_tree(), "nothing of it is drawn on the frame it is asked")

	_frame()

	assert_eq(_sheet_owner.handle.shown(), ScreenHandle.Shown.OPEN, "the sheet is shown")
	assert_eq(_sheet.rect_u(), CANVAS_4_3_U, "on its first frame the root is the 4:3 canvas")
	assert_eq(_sheet.get_global_rect(), _whole(FOUR_THREE),
			"on its first frame the root is the whole 1440 by 1080 window")
	assert_eq(_sink.fault_count(), 0)

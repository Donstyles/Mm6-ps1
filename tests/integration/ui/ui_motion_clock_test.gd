## Interface kit stories 016 and 017 (TR-ui-015; Interface foundation formula 9, rules 42 and 43,
## AC-57; ADR-0011 Decision 6 step 4; ADR-0004 Decision 5): the real Game flow in a hand-driven
## `FrameLoop`, a test sheet over Exploring in a Stopped overlay mode. `Kit.present` sets formula
## 9's `settle` on the sheet's content (its `arrival_path`) with `offset_transform_*`, from the
## interface clock, while the world clock is held; the laid-out rect never moves. With interface
## motion off the content is in place on its first frame, the brass hand stays where it was across
## a press, and rule 41's cues are still asked. At 1920 by 1080 a unit is 3 pixels, so formula 9's
## 6.0, 2.67 and 0.67 units are drawn 18, 8 and 2 pixels above the content's place.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
## One arrival frame: formula 9's worked example steps by 0.04 s.
const FRAME_TIME: float = 0.04
const TEST_MODE: StringName = &"test_sheet"
const SCREEN_ID: StringName = &"test_sheet"
const FIRST: StringName = &"first_key"
## Formula 9's worked example at 3 pixels a unit, rounded to whole pixels (Decision 2 rule 2).
const ARRIVAL_PX: Array[float] = [-18.0, -8.0, -2.0]


## The test sheet: a still root (the ground) and a table (its content) holding two keys.
class TestSheet:
	extends KitScreen

	func _act(action: StringName, _piece: KitPiece, _event: ActionEvent) -> bool:
		return action == &"confirm"


## The sheet's owner: asks for it from its own step on a chosen frame.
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
var _table: KitPlate = null
var _handle: ScreenHandle = null
var _harness: DataHarness = null


func before_each() -> void:
	super.before_each()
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
	def.screen_id = SCREEN_ID
	def.mode_id = TEST_MODE
	def.form = ScreenDef.Form.SHEET
	def.first_piece = FIRST
	def.back_at_last = ScreenDef.BACK_CLOSES
	_handle = _kit.screens().define(def, _sheet, ModeAsker.new(&"test_owner"))
	_owner.handle = _handle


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
	sheet.arrival_path = ^"Table"
	_table = KitPlate.new()
	_table.name = &"Table"
	_table.piece_id = &"table"
	_table.place_u = Rect2(40.0, 20.0, 560.0, 320.0)
	sheet.add_child(_table)
	for index: int in 2:
		var key: KitChoice = KitChoice.new()
		key.name = &"Key%d" % index
		key.piece_id = [&"first_key", &"second_key"][index]
		key.place_u = Rect2(40.0, 40.0 + 40.0 * index, 200.0, 20.0)
		_table.add_child(key)
	sheet.setup_pieces(_kit.parts())
	return sheet


func _frame() -> void:
	_loop.run_frames(1, FRAME_TIME)


# Asks on the next frame; runs that frame and the first frame the sheet is shown.
func _open_sheet() -> void:
	_owner.ask_on = _view.frame_index() + 1
	_frame()
	_frame()


func _cues() -> Array[StringName]:
	var out: Array[StringName] = []
	for call: Array in _sounds.calls:
		if call[0] == &"play":
			out.append(call[1])
	return out


func test_arrival_settles_by_formula_9_on_the_interface_clock_with_the_world_stopped() -> void:
	_open_sheet()
	assert_true(_sheet.is_inside_tree(), "drawn whole from its first frame")
	var place: Rect2 = _table.get_global_rect()
	var world_before: float = _view.world_time()
	for index: int in ARRIVAL_PX.size():
		if index > 0:
			_frame()
		assert_true(_table.offset_transform_enabled, "frame %d: the content is offset" % index)
		assert_eq(_table.offset_transform_position, Vector2(0.0, ARRIVAL_PX[index]),
				"frame %d: above its place by formula 9" % index)
		assert_eq(_table.get_global_rect(), place, "frame %d: the laid-out rect stays" % index)
		assert_eq(_sheet.offset_transform_enabled, false, "frame %d: the ground stays" % index)
	assert_eq(_view.world_time(), world_before, "the world clock is held throughout")
	_frame()
	assert_false(_table.offset_transform_enabled, "in place at 0.12 s")
	assert_eq(_table.offset_transform_position, Vector2.ZERO)
	assert_eq(_sink.fault_count(), 0)


func test_arrival_a_second_opening_settles_again_from_the_start() -> void:
	_open_sheet()
	for i: int in 4:
		_frame()
	_handle.close()
	_frame()
	_frame()
	assert_false(_sheet.is_inside_tree(), "closed")
	_open_sheet()
	assert_eq(_table.offset_transform_position, Vector2(0.0, ARRIVAL_PX[0]), "from settle_dist again")


func test_motion_off_the_content_is_in_place_on_its_first_frame() -> void:
	_kit.set_options(UiUnits.TextSize.STANDARD, true, false, false)
	_open_sheet()
	assert_true(_sheet.is_inside_tree())
	assert_false(_table.offset_transform_enabled, "no offset with motion off")
	assert_eq(_table.offset_transform_position, Vector2.ZERO)
	assert_eq(_sink.fault_count(), 0)


func test_motion_off_the_hand_stays_and_the_cues_are_still_asked() -> void:
	_kit.set_options(UiUnits.TextSize.STANDARD, true, false, false)
	_open_sheet()
	var hand: Control = _kit.focus().hand()
	var before: Rect2 = hand.get_global_rect()
	_input.press(&"confirm", _view.interface_time())
	_frame()
	assert_eq(hand.get_global_rect(), before, "the hand beside the pressed piece is where it was")
	assert_false(hand.offset_transform_enabled, "nothing moves the hand")
	_input.fire_navigate(ActionEvent.Dir.DOWN, false, _view.interface_time())
	_frame()
	assert_eq(_cues(), [&"ui_confirm", &"ui_focus"] as Array[StringName], "rule 41's cues are asked")

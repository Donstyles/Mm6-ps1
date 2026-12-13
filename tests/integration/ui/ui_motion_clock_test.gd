## Interface kit stories 016 and 017 (TR-ui-015; Interface foundation formula 9, rules 42 and 43,
## AC-57; ADR-0011 Decision 6 step 4; ADR-0004 Decision 5): the real Game flow in a hand-driven
## `FrameLoop`, a test sheet over Exploring in a Stopped overlay mode. `Kit.present` sets formula
## 9's `settle` on the sheet's content (its `arrival_path`) with `offset_transform_*`, from the
## interface clock, while the world clock is held; the laid-out rect never moves. With interface
## motion off the content is in place on its first frame, the brass hand stays where it was across
## a press, and rule 41's cues are still asked (the arrival cue for a screen no press opened, rule 41;
## none for one a press opened). The brass hand is content (lead ruling 2026-12-13): it settles with
## its words. Rule 43 (AC-56): with a panel open, the world Stopped and again the world slowed to a
## quarter (a running panel, `ModeRequests.slow(0.25, ...)` renewed from the owner's step), a
## message of 39 characters is gone 3.84 s after it showed and the working mark turns one tick every
## 0.125 s, with motion off too. At 1920 by 1080 a unit is 3 pixels, so formula 9's 6.0, 2.67 and
## 0.67 units are drawn 18, 8 and 2 pixels above the content's place.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
## One arrival frame: formula 9's worked example steps by 0.04 s.
const FRAME_TIME: float = 0.04
const TEST_MODE: StringName = &"test_sheet"
const SCREEN_ID: StringName = &"test_sheet"
const FIRST: StringName = &"first_key"
## Formula 9's worked example at 3 pixels a unit, rounded to whole pixels (Decision 2 rule 2).
const ARRIVAL_PX: Array[float] = [-18.0, -8.0, -2.0]
## A panel over Exploring whose world runs, to be slowed; and a sheet a press on the test sheet opens.
const RUNNING_MODE: StringName = &"test_running"
const RUNNING_ID: StringName = &"test_running"
## A Stopped panel: the message line runs beneath a panel and is held only under a sheet (rule 25,
## story 026), so AC-56's message clause is checked under panels.
const PANEL_MODE: StringName = &"test_panel"
const PANEL_ID: StringName = &"test_panel"
const SECOND_MODE: StringName = &"test_second"
const SECOND_ID: StringName = &"test_second"
## The working mark's frames: a fifth of `working_step` (0.125 s), so a tick falls on a frame.
const MARK_FRAME: float = 0.025
const MARK_FRAMES: int = 80
const WORKING_STEP: float = 0.125
const MARK_POSITIONS: int = 8
## Formula 6's example: 39 characters show for 3.84 s.
const MESSAGE_S: float = 3.84
const MESSAGE_FRAME_LIMIT: int = 200
## Rule 7's slow: a quarter, asked for 1 s (the rig's `slow_max_duration`) and renewed every 20
## frames, which is under 1 s at both frame lengths here.
const QUARTER: float = 0.25
const SLOW_FOR: float = 1.0
const SLOW_RENEW: int = 20
const EPS: float = 0.0001


## The test sheet: a still root (the ground) and a table (its content) holding two keys.
class TestSheet:
	extends KitScreen

	## A sheet `confirm` opens, or null.
	var opens: ScreenHandle = null

	func _act(action: StringName, _piece: KitPiece, _event: ActionEvent) -> bool:
		if action == &"confirm" and opens != null:
			opens.open()
		return action == &"confirm"


## The sheet's owner: asks for it from its own step on a chosen frame.
class TestOwner:
	extends RefCounted

	var handle: ScreenHandle = null
	var ask_on: int = -1
	## Rule 7's slow, asked from `slow_from` on and renewed every `SLOW_RENEW` frames; -1 none.
	var modes: ModeRequests = null
	var slow_from: int = -1
	## A message posted on `post_on`.
	var messages: MessageLine = null
	var post_on: int = -1
	var post_key: StringName = &""

	func step(clocks: ClockView) -> void:
		var frame: int = clocks.frame_index()
		if frame == ask_on and handle != null:
			handle.open()
		if slow_from >= 0 and frame >= slow_from and (frame - slow_from) % SLOW_RENEW == 0:
			modes.slow(QUARTER, SLOW_FOR)
		if frame == post_on and messages != null:
			messages.post(post_key)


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
var _mark: KitWorkingMark = null
var _handle: ScreenHandle = null
var _running_handle: ScreenHandle = null
var _panel_handle: ScreenHandle = null
var _second_handle: ScreenHandle = null
var _second: TestSheet = null
var _harness: DataHarness = null


func before_each() -> void:
	super.before_each()
	_sink = RecordingLogSink.new()
	_logger = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, _logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": TEST_MODE}),
			FlowFactory.row(&"conversation", {"mode_id": RUNNING_MODE, "level": &"running"}),
			FlowFactory.row(&"conversation", {"mode_id": PANEL_MODE}),
			FlowFactory.row(&"service", {"mode_id": SECOND_MODE, "entered_from": [TEST_MODE] as Array[StringName]})]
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
	_owner.modes = _flow
	_owner.messages = _kit.messages()
	var asker: ModeAsker = ModeAsker.new(&"test_owner")
	_sheet = _make_sheet(&"TestSheet")
	_table = _sheet.get_node(^"Table") as KitPlate
	_mark = _table.get_node(^"Mark") as KitWorkingMark
	_handle = _kit.screens().define(_def(SCREEN_ID, TEST_MODE), _sheet, asker)
	_running_handle = _kit.screens().define(_def(RUNNING_ID, RUNNING_MODE, ScreenDef.Form.PANEL),
			_make_sheet(&"RunningSheet"), asker)
	_panel_handle = _kit.screens().define(_def(PANEL_ID, PANEL_MODE, ScreenDef.Form.PANEL),
			_make_sheet(&"PanelSheet"), asker)
	_second = _make_sheet(&"SecondSheet")
	_second_handle = _kit.screens().define(_def(SECOND_ID, SECOND_MODE), _second, asker)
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
	parts.text = MessageTexts.text(_logger)
	var mode_ids: Array[StringName] = []
	for row: ModeRow in rows:
		mode_ids.append(row.mode_id)
	_kit = Kit.new()
	_kit.setup(parts, FixedWindowSize.new(WINDOW), _flow, _input, _sounds, mode_ids)
	_flow.mode_changed.connect(_kit._on_mode_changed)
	_flow.top_changed.connect(_kit._on_top_changed)
	_flow.asker_told.connect(_kit._on_asker_told)
	scene_root.add_child(_kit)


func _def(screen_id: StringName, mode_id: StringName, form: ScreenDef.Form = ScreenDef.Form.SHEET) -> ScreenDef:
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = screen_id
	def.mode_id = mode_id
	def.form = form
	def.first_piece = FIRST
	def.back_at_last = ScreenDef.BACK_CLOSES
	return def


# A still root (the ground) and its table (the content) holding two keys and a working mark.
func _make_sheet(node_name: StringName) -> TestSheet:
	var sheet: TestSheet = TestSheet.new()
	sheet.name = node_name
	sheet.piece_id = &"test_sheet"
	sheet.arrival_path = ^"Table"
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
	var mark: KitWorkingMark = KitWorkingMark.new()
	mark.name = &"Mark"
	mark.piece_id = &"mark"
	mark.place_u = Rect2(520.0, 20.0, 12.0, 12.0)
	table.add_child(mark)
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
	var hand: Control = _kit.focus().hand()
	assert_true(hand.visible, "the hand is beside the first key")
	var world_before: float = _view.world_time()
	for index: int in ARRIVAL_PX.size():
		if index > 0:
			_frame()
		assert_true(_table.offset_transform_enabled, "frame %d: the content is offset" % index)
		assert_eq(_table.offset_transform_position, Vector2(0.0, ARRIVAL_PX[index]),
				"frame %d: above its place by formula 9" % index)
		assert_eq(_table.get_global_rect(), place, "frame %d: the laid-out rect stays" % index)
		assert_eq(_sheet.offset_transform_enabled, false, "frame %d: the ground stays" % index)
		assert_eq(hand.offset_transform_position, Vector2(0.0, ARRIVAL_PX[index]),
				"frame %d: the brass hand settles with its words" % index)
	assert_eq(_view.world_time(), world_before, "the world clock is held throughout")
	_frame()
	assert_false(_table.offset_transform_enabled, "in place at 0.12 s")
	assert_eq(_table.offset_transform_position, Vector2.ZERO)
	assert_false(hand.offset_transform_enabled, "the hand in place at 0.12 s")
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
	assert_eq(_cues(), [&"ui_arrived", &"ui_confirm", &"ui_focus"] as Array[StringName], "rule 41's cues are asked")


# Runs `MARK_FRAMES` frames of `MARK_FRAME`: the mark goes on one position at a time, a tick every
# `working_step` from its screen's showing (`start`), through all 8.
func _check_mark_ticks(start: float, label: String) -> void:
	assert_eq(_mark.position(), 0, "%s: position 0 on its first frame" % label)
	var ticks: Array[float] = []
	var last: int = _mark.position()
	var seen: Dictionary[int, bool] = {last: true}
	for i: int in MARK_FRAMES:
		_loop.run_frames(1, MARK_FRAME)
		if _mark.position() != last:
			assert_eq(_mark.position(), (last + 1) % MARK_POSITIONS, "%s: one tick at a time" % label)
			ticks.append(_view.interface_time() - start)
			last = _mark.position()
			seen[last] = true
	assert_eq(ticks.size(), roundi(MARK_FRAMES * MARK_FRAME / WORKING_STEP), "%s: a tick every 0.125 s" % label)
	for k: int in ticks.size():
		assert_almost_eq(ticks[k], WORKING_STEP * float(k + 1), EPS, "%s: tick %d" % [label, k + 1])
	assert_eq(seen.size(), MARK_POSITIONS, "%s: all 8 positions" % label)


# Posts formula 6's example from the owner's step on the next frame; it shows that frame and is gone
# 3.84 s of interface time later.
func _check_message_time(label: String) -> void:
	_owner.post_key = MessageTexts.DOOR
	_owner.post_on = _view.frame_index() + 1
	_frame()
	var keys: Array[StringName] = []
	_kit.messages().showing(keys)
	assert_eq(keys, [MessageTexts.DOOR] as Array[StringName], "%s: the message shows" % label)
	var shown_at: float = _view.interface_time()
	var gone_at: float = -1.0
	for i: int in MESSAGE_FRAME_LIMIT:
		_frame()
		_kit.messages().showing(keys)
		if keys.is_empty():
			gone_at = _view.interface_time()
			break
	assert_almost_eq(gone_at - shown_at, MESSAGE_S, EPS, "%s: gone 3.84 s after it showed" % label)


func _open_running_slowed() -> void:
	_owner.handle = _running_handle
	_owner.slow_from = _view.frame_index() + 1
	_open_sheet()
	_mark = (_running_handle.root().get_node(^"Table/Mark")) as KitWorkingMark


func _assert_quarter(label: String) -> void:
	assert_true(_view.world_running(), "%s: the world runs beneath the panel" % label)
	assert_almost_eq(_view.world_speed(), QUARTER, EPS, "%s: slowed to a quarter" % label)
	assert_almost_eq(_view.world_step(), QUARTER * _view.interface_step(), EPS, "%s: a quarter of the interface step" % label)


func test_working_mark_turns_a_tick_every_working_step_with_the_world_stopped() -> void:
	_open_sheet()
	var start: float = _view.interface_time()
	var world: float = _view.world_time()
	_check_mark_ticks(start, "Stopped")
	assert_eq(_view.world_time(), world, "the world clock is held")
	assert_eq(_sink.fault_count(), 0)


func test_working_mark_still_turns_with_motion_off() -> void:
	_kit.set_options(UiUnits.TextSize.STANDARD, true, false, false)
	_open_sheet()
	_check_mark_ticks(_view.interface_time(), "motion off")


func test_working_mark_turns_a_tick_every_working_step_with_the_world_slowed_to_a_quarter() -> void:
	_open_running_slowed()
	var start: float = _view.interface_time()
	_frame_at(MARK_FRAME)
	_assert_quarter("before")
	_check_mark_ticks_from(start)
	_assert_quarter("after")
	assert_eq(_sink.fault_count(), 0)


func test_message_of_39_characters_is_gone_3_84_s_after_it_showed_with_the_world_stopped() -> void:
	_owner.handle = _panel_handle
	_open_sheet()
	var world: float = _view.world_time()
	_check_message_time("Stopped")
	assert_eq(_view.world_time(), world, "the world clock is held")
	assert_eq(_sink.fault_count(), 0)


func test_message_of_39_characters_is_gone_3_84_s_after_it_showed_with_the_world_slowed_to_a_quarter() -> void:
	_open_running_slowed()
	_frame()
	_assert_quarter("before")
	_check_message_time("a quarter")
	_assert_quarter("after")
	assert_eq(_sink.fault_count(), 0)


func test_arrival_cue_is_asked_for_a_screen_no_press_opened() -> void:
	_open_sheet()
	assert_eq(_cues(), [&"ui_arrived"] as Array[StringName], "one arrival cue")
	_frame()
	assert_eq(_cues(), [&"ui_arrived"] as Array[StringName], "and only one")


func test_arrival_cue_is_not_asked_for_a_screen_a_press_opened() -> void:
	_sheet.opens = _second_handle
	_open_sheet()
	_input.press(&"confirm", _view.interface_time())
	for i: int in 3:
		_frame()
	assert_true(_second.is_inside_tree(), "the press opened the second sheet")
	assert_eq(_cues(), [&"ui_arrived", &"ui_confirm"] as Array[StringName], "the confirm cue alone for the press")


# One frame of `step` seconds.
func _frame_at(step: float) -> void:
	_loop.run_frames(1, step)


# `_check_mark_ticks` for a mark whose screen showed at `start`, a frame already run.
func _check_mark_ticks_from(start: float) -> void:
	var ticks: Array[float] = []
	var last: int = _mark.position()
	for i: int in MARK_FRAMES:
		_frame_at(MARK_FRAME)
		if _mark.position() != last:
			assert_eq(_mark.position(), (last + 1) % MARK_POSITIONS, "a quarter: one tick at a time")
			ticks.append(_view.interface_time() - start)
			last = _mark.position()
	assert_true(ticks.size() >= MARK_FRAMES / 5 - 1, "a quarter: ticks keep coming")
	for k: int in ticks.size():
		assert_almost_eq(ticks[k], WORKING_STEP * float(k + 1), EPS, "a quarter: tick %d on the interface clock" % (k + 1))

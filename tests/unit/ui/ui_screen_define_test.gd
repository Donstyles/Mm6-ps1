## Interface kit story 009 (TR-ui-008, TR-ui-005; Interface foundation rules 9 and 19, AC-11;
## ADR-0011 Decision 6): `Screens.define` checks a screen's definition when it is defined at Boot
## stage 10. A key under `min_target` (16 units), no piece that takes focus, or a mode Game flow
## does not know is refused with one fault naming the screen and the reason; `define` returns a
## null handle and nothing can open the screen. A good definition returns a handle.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const CANVAS: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const KNOWN_MODES: Array[StringName] = [&"exploring", &"notice", &"test_sheet"]
const TEST_MODE: StringName = &"test_sheet"
const UNKNOWN_MODE: StringName = &"no_such_mode"
const GOOD_KEY: Rect2 = Rect2(20.0, 20.0, 100.0, 17.0)
# Rule 9's boundary: 15 units wide is one short of `min_target`.
const NARROW_KEY: Rect2 = Rect2(20.0, 60.0, 15.0, 17.0)
const EDGE_KEY: Rect2 = Rect2(20.0, 60.0, 16.0, 16.0)

var _harness: DataHarness = null
var _parts: KitParts = null
var _knobs: KitKnobs = null
var _sink: RecordingLogSink = null
var _modes: RecordingModeRequests = null
var _screens: Screens = null
var _asker: ModeAsker = null
var _made: Array[Node] = []


func before_each() -> void:
	_harness = KitLookRows.load_files(KitLookRows.files())
	_knobs = _harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var units: UiUnits = UiUnits.new(_knobs)
	units.refill(WINDOW, UiUnits.TextSize.STANDARD, false, false, true)
	_parts = KitParts.new()
	_parts.units = units
	_sink = RecordingLogSink.new()
	_parts.logger = Log.new(_sink)
	_modes = RecordingModeRequests.new()
	_modes.next_answer.answer = RequestAnswer.Answer.YES
	_asker = ModeAsker.new(&"test_owner")
	_screens = Screens.new(_modes, KNOWN_MODES, _knobs.min_target, _parts.logger)


func after_each() -> void:
	_screens = null
	for node: Node in _made:
		if is_instance_valid(node):
			node.free()
	_made.clear()


# ---- builders ----

func _def(screen_id: StringName, mode_id: StringName) -> ScreenDef:
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = screen_id
	def.mode_id = mode_id
	def.form = ScreenDef.Form.SHEET
	def.back_at_last = ScreenDef.BACK_CLOSES
	return def


func _root(with_key: bool, key_place: Rect2 = GOOD_KEY) -> KitScreen:
	var root: KitScreen = KitScreen.new()
	root.piece_id = &"root"
	root.place_u = CANVAS
	_made.append(root)
	var label: KitLabel = KitLabel.new()
	label.piece_id = &"words"
	label.place_u = Rect2(20.0, 120.0, 4.0, 4.0)  # takes no focus: its size is not checked
	root.add_child(label)
	if with_key:
		var key: KitChoice = KitChoice.new()
		key.piece_id = &"key"
		key.place_u = key_place
		root.add_child(key)
	root.setup_pieces(_parts)
	return root


func _fault_text() -> String:
	for entry: Array in _sink.entries:
		if entry[0] == Log.Level.FAULT:
			return entry[2]
	return ""


func _assert_refused(handle: ScreenHandle, screen_id: StringName, reason: String) -> void:
	assert_null(handle, "define returns a null handle")
	assert_eq(_sink.fault_count(), 1, "one fault")
	var text: String = _fault_text()
	assert_true(text.contains(String(screen_id)), "the fault names the screen: %s" % text)
	assert_true(text.contains(reason), "the fault names the reason '%s': %s" % [reason, text])
	assert_null(_screens.handle_of(screen_id), "no handle can open it")
	assert_eq(_screens.count(), 0, "nothing defined")
	assert_eq(_modes.calls.size(), 0, "nothing asked of Game flow")


# ---- tests ----

func test_screen_define_a_key_15_units_wide_is_refused_with_one_fault() -> void:
	var handle: ScreenHandle = _screens.define(_def(&"narrow", TEST_MODE), _root(true, NARROW_KEY), _asker)

	_assert_refused(handle, &"narrow", Screens.WHY_KEY_TOO_SMALL)


func test_screen_define_no_piece_that_takes_focus_is_refused_with_one_fault() -> void:
	var handle: ScreenHandle = _screens.define(_def(&"empty", TEST_MODE), _root(false), _asker)

	_assert_refused(handle, &"empty", Screens.WHY_NO_FOCUS)


func test_screen_define_an_unknown_mode_is_refused_with_one_fault() -> void:
	var handle: ScreenHandle = _screens.define(_def(&"lost", UNKNOWN_MODE), _root(true), _asker)

	_assert_refused(handle, &"lost", Screens.WHY_UNKNOWN_MODE)


func test_screen_define_a_first_piece_that_is_not_a_key_is_refused_with_one_fault() -> void:
	var def: ScreenDef = _def(&"wrong_first", TEST_MODE)
	def.first_piece = &"words"

	var handle: ScreenHandle = _screens.define(def, _root(true), _asker)

	_assert_refused(handle, &"wrong_first", Screens.WHY_NO_FIRST)


func test_screen_define_a_second_screen_on_one_mode_is_refused_with_one_fault() -> void:
	var first: ScreenHandle = _screens.define(_def(&"one", TEST_MODE), _root(true), _asker)

	var second: ScreenHandle = _screens.define(_def(&"two", TEST_MODE), _root(true), _asker)

	assert_not_null(first)
	assert_null(second)
	assert_eq(_sink.fault_count(), 1)
	assert_true(_fault_text().contains("two") and _fault_text().contains(Screens.WHY_MODE_TAKEN))
	assert_null(_screens.handle_of(&"two"))
	assert_eq(_screens.count(), 1)


func test_screen_define_a_key_16_units_each_way_is_accepted() -> void:
	var handle: ScreenHandle = _screens.define(_def(&"edge", TEST_MODE), _root(true, EDGE_KEY), _asker)

	assert_not_null(handle)
	assert_eq(_sink.fault_count(), 0)


func test_screen_define_a_good_definition_returns_a_closed_handle_that_opens() -> void:
	var root: KitScreen = _root(true)

	var handle: ScreenHandle = _screens.define(_def(&"good", TEST_MODE), root, _asker)

	assert_not_null(handle)
	assert_eq(_sink.fault_count(), 0)
	assert_eq(_screens.handle_of(&"good"), handle)
	assert_eq(_screens.count(), 1)
	if handle == null:
		return
	assert_eq(handle.shown(), ScreenHandle.Shown.CLOSED)
	assert_eq(handle.root(), root)
	assert_eq(handle.last_event(), &"")
	var answer: RequestAnswer = handle.open()
	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(handle.shown(), ScreenHandle.Shown.ASKED)
	assert_eq(_modes.calls.size(), 1)
	if _modes.calls.size() == 1:
		assert_eq(_modes.calls[0][0], "request")
		assert_eq(_modes.calls[0][1], TEST_MODE)
		assert_true(is_same(_modes.calls[0][2], _asker), "asked with the owner's asker")


func test_screen_define_the_definition_is_sealed_once_defined() -> void:
	var def: ScreenDef = _def(&"sealed", TEST_MODE)
	var handle: ScreenHandle = _screens.define(def, _root(true), _asker)

	assert_not_null(handle)
	assert_true(def.is_sealed(), "sealed by define")
	assert_eq(handle.def(), def)


func test_screen_define_a_null_root_or_asker_is_refused_with_one_fault() -> void:
	var no_root: ScreenHandle = _screens.define(_def(&"no_root", TEST_MODE), null, _asker)
	var no_asker: ScreenHandle = _screens.define(_def(&"no_asker", TEST_MODE), _root(true), null)

	assert_null(no_root)
	assert_null(no_asker)
	assert_eq(_sink.fault_count(), 2)
	assert_eq(_screens.count(), 0)

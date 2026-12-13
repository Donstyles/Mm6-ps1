## Interface kit story 008 (TR-ui-006; Interface foundation rules 11 and 12, formula 4, AC-14 to
## AC-17; ADR-0011 Decision 4 and Validation 3): `Focus` owns the one focus over a stack of layers,
## and only the top takes input. `navigate` goes to a named neighbour, else formula 4's lowest
## score, else a list or grid wraps, only on a fire with `repeat` false. Steppers and sliders take
## left and right. The focus spike's 27-step session ends where the spike's did.
## Pieces are laid out against `PARENT` from the canvas origin, so their unit rects are absolute.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const CANVAS: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const ROW_SIZE: Vector2 = Vector2(100.0, 17.0)
const WEIGHT_SHIPPED: float = 2.0
const WEIGHT_LOW: float = 1.0
# Formula 4's worked example: the focus's right edge at 160, rows 100 to 117.
const EXAMPLE_FOCUS: Rect2 = Rect2(60.0, 100.0, 100.0, 17.0)
const EXAMPLE_A: Rect2 = Rect2(180.0, 100.0, 100.0, 17.0)
const EXAMPLE_B: Rect2 = Rect2(162.0, 130.0, 100.0, 17.0)

var _harness: DataHarness = null
var _parts: KitParts = null
var _knobs: KitKnobs = null
var _made: Array[Node] = []
var _focus: Focus = null


func before_each() -> void:
	_harness = KitLookRows.load_files(KitLookRows.files())
	_knobs = _harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var units: UiUnits = UiUnits.new(_knobs)
	units.refill(WINDOW, UiUnits.TextSize.STANDARD, false, false, true)
	var entries: Array[KitLookEntry] = []
	entries.assign(_harness.catalog.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(_harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(_harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(_harness.catalog.records(&"ui_grounds"))
	_parts = KitParts.new()
	_parts.units = units
	_parts.look = KitLook.new(entries, faces, inks, grounds, _knobs.pointer_size, _harness.logger)
	_parts.logger = _harness.logger
	_focus = Focus.new(_knobs.nav_side_weight, _parts)


func after_each() -> void:
	if _focus != null:
		_focus.teardown()
	_focus = null
	for node: Node in _made:
		if is_instance_valid(node):
			node.free()
	_made.clear()


# ---- builders ----

func _root(id: StringName) -> KitPiece:
	var root: KitPiece = KitPiece.new()
	root.piece_id = id
	root.place_u = CANVAS
	root.setup_piece(_parts)
	_made.append(root)
	return root


func _add(parent: KitPiece, piece: KitPiece, id: StringName, place: Rect2) -> KitPiece:
	piece.piece_id = id
	piece.name = String(id)
	piece.place_u = place
	piece.anchor_to = KitPiece.AnchorTo.PARENT
	piece.setup_piece(_parts)
	parent.add_child(piece)
	return piece


func _choice(parent: KitPiece, id: StringName, place: Rect2) -> KitChoice:
	return _add(parent, KitChoice.new(), id, place) as KitChoice


func _box(parent: KitPiece, id: StringName, place: Rect2) -> KitPiece:
	return _add(parent, KitPiece.new(), id, place)


func _open_layer(root: KitPiece, first: KitPiece) -> void:
	root.lay_out(Vector2.ZERO)
	_focus.push_layer(root, first)


func _id() -> StringName:
	var piece: KitPiece = _focus.focused()
	return piece.piece_id if piece != null else &"<none>"


# A list of five rows at (100, 40), 20 units apart, plus an optional button below it.
func _five_row_list(root: KitPiece) -> KitList:
	var list: KitList = _add(root, KitList.new(), &"list", Rect2(100.0, 40.0, 100.0, 100.0)) as KitList
	for index: int in 5:
		_choice(list, StringName("row_%d" % (index + 1)), Rect2(Vector2(0.0, index * 20.0), ROW_SIZE))
	return list


# ---- AC-14: formula 4's example ----

func test_formula_4_example_scores_a_20_and_b_28_and_right_takes_a() -> void:
	var right: ActionEvent.Dir = ActionEvent.Dir.RIGHT
	assert_almost_eq(UiFormulas.nav_score(EXAMPLE_FOCUS, EXAMPLE_A, right, WEIGHT_SHIPPED), 20.0, 0.0001, "A")
	assert_almost_eq(UiFormulas.nav_score(EXAMPLE_FOCUS, EXAMPLE_B, right, WEIGHT_SHIPPED), 28.0, 0.0001, "B")
	var root: KitPiece = _root(&"screen")
	var start: KitChoice = _choice(root, &"start", EXAMPLE_FOCUS)
	_choice(root, &"a", EXAMPLE_A)
	_choice(root, &"b", EXAMPLE_B)
	_open_layer(root, start)
	_focus.navigate(right, false)
	assert_eq(_id(), &"a", "right goes to A at the shipped weight 2.0")


func test_formula_4_at_weight_1_scores_b_15_and_right_takes_b() -> void:
	assert_almost_eq(UiFormulas.nav_score(EXAMPLE_FOCUS, EXAMPLE_B, ActionEvent.Dir.RIGHT, WEIGHT_LOW), 15.0, 0.0001, "B")
	_focus.teardown()
	_focus = Focus.new(WEIGHT_LOW, _parts)
	var root: KitPiece = _root(&"screen")
	var start: KitChoice = _choice(root, &"start", EXAMPLE_FOCUS)
	_choice(root, &"a", EXAMPLE_A)
	_choice(root, &"b", EXAMPLE_B)
	_open_layer(root, start)
	_focus.navigate(ActionEvent.Dir.RIGHT, false)
	assert_eq(_id(), &"b", "a press of right jumps down a row at weight 1.0")


func test_formula_4_turns_its_axes_for_the_other_three_directions() -> void:
	var from: Rect2 = Rect2(100.0, 100.0, 20.0, 10.0)
	assert_almost_eq(UiFormulas.nav_score(from, Rect2(60.0, 100.0, 20.0, 10.0), ActionEvent.Dir.LEFT, WEIGHT_SHIPPED), 20.0, 0.0001, "left")
	assert_almost_eq(UiFormulas.nav_score(from, Rect2(100.0, 130.0, 20.0, 10.0), ActionEvent.Dir.DOWN, WEIGHT_SHIPPED), 20.0, 0.0001, "down")
	assert_almost_eq(UiFormulas.nav_score(from, Rect2(130.0, 70.0, 20.0, 10.0), ActionEvent.Dir.UP, WEIGHT_SHIPPED), 40.0, 0.0001, "up: ahead 20, side 10")
	assert_almost_eq(UiFormulas.nav_score(from, Rect2(110.0, 100.0, 20.0, 10.0), ActionEvent.Dir.RIGHT, WEIGHT_SHIPPED), 0.0, 0.0001, "overlap gives ahead 0, never negative")


# ---- AC-15: ties ----

func test_equal_scores_go_to_the_upper_then_the_left() -> void:
	var root: KitPiece = _root(&"screen")
	var start: KitChoice = _choice(root, &"start", Rect2(0.0, 50.0, 10.0, 10.0))
	_choice(root, &"lower", Rect2(20.0, 70.0, 10.0, 10.0))
	_choice(root, &"upper", Rect2(20.0, 30.0, 10.0, 10.0))
	_open_layer(root, start)
	_focus.navigate(ActionEvent.Dir.RIGHT, false)
	assert_eq(_id(), &"upper", "same score and side, one above the other: the upper")
	var root2: KitPiece = _root(&"screen_2")
	var start2: KitChoice = _choice(root2, &"start", Rect2(50.0, 0.0, 10.0, 10.0))
	_choice(root2, &"right_one", Rect2(70.0, 20.0, 10.0, 10.0))
	_choice(root2, &"left_one", Rect2(30.0, 20.0, 10.0, 10.0))
	_focus.pop_layer(root)
	_open_layer(root2, start2)
	_focus.navigate(ActionEvent.Dir.DOWN, false)
	assert_eq(_id(), &"left_one", "same score and side, side by side: the left")


# ---- AC-16: lists and grids wrap only on a fresh press, and only when nothing lies beyond ----

func test_repeat_down_on_a_list_end_stays_and_a_fresh_press_wraps_to_the_first() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _five_row_list(root)
	_open_layer(root, list.get_child(4) as KitPiece)
	_focus.navigate(ActionEvent.Dir.DOWN, true)
	assert_eq(_id(), &"row_5", "a repeat never wraps")
	_focus.navigate(ActionEvent.Dir.DOWN, false)
	assert_eq(_id(), &"row_1", "a fresh press wraps to the first row")
	_focus.navigate(ActionEvent.Dir.UP, false)
	assert_eq(_id(), &"row_5", "a fresh press up on the first row wraps to the last")


func test_down_from_a_list_end_takes_the_button_below_on_press_and_repeat() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _five_row_list(root)
	var last: KitPiece = list.get_child(4) as KitPiece
	_choice(root, &"button", Rect2(100.0, 160.0, 100.0, 17.0))
	_open_layer(root, last)
	_focus.navigate(ActionEvent.Dir.DOWN, false)
	assert_eq(_id(), &"button", "a fresh press goes to the piece below the list")
	_focus.move_to(last, false)
	_focus.navigate(ActionEvent.Dir.DOWN, true)
	assert_eq(_id(), &"button", "a repeat stops only where nothing lies beyond")


func test_fresh_down_from_a_grid_bottom_middle_wraps_to_the_top_middle() -> void:
	var root: KitPiece = _root(&"screen")
	var grid: KitGrid = _add(root, KitGrid.new(), &"grid", Rect2(200.0, 100.0, 90.0, 90.0)) as KitGrid
	grid.columns = 3
	for row: int in 3:
		for column: int in 3:
			_choice(grid, StringName("cell_%d_%d" % [row, column]), Rect2(column * 30.0, row * 30.0, 20.0, 20.0))
	_open_layer(root, grid.get_child(7) as KitPiece)
	_focus.navigate(ActionEvent.Dir.DOWN, true)
	assert_eq(_id(), &"cell_2_1", "a repeat stays on the bottom cell")
	_focus.navigate(ActionEvent.Dir.DOWN, false)
	assert_eq(_id(), &"cell_0_1", "R63: the top cell of the same column")
	_focus.move_to(grid.get_child(5) as KitPiece, false)
	_focus.navigate(ActionEvent.Dir.RIGHT, false)
	assert_eq(_id(), &"cell_1_0", "right from a row's end wraps to that row's first cell")


func test_outside_a_list_nothing_that_way_keeps_focus() -> void:
	var root: KitPiece = _root(&"screen")
	var start: KitChoice = _choice(root, &"start", Rect2(10.0, 10.0, 100.0, 17.0))
	_choice(root, &"below", Rect2(10.0, 40.0, 100.0, 17.0))
	_open_layer(root, start)
	_focus.navigate(ActionEvent.Dir.UP, false)
	assert_eq(_id(), &"start", "nothing above and no list: focus stays")


func test_a_named_neighbour_wins_over_formula_4() -> void:
	var root: KitPiece = _root(&"screen")
	var start: KitChoice = _choice(root, &"start", EXAMPLE_FOCUS)
	_choice(root, &"a", EXAMPLE_A)
	_choice(root, &"far", Rect2(400.0, 300.0, 50.0, 17.0))
	start.neighbour_right = &"far"
	_open_layer(root, start)
	_focus.navigate(ActionEvent.Dir.RIGHT, false)
	assert_eq(_id(), &"far", "the screen's named neighbour wins")


# ---- AC-17: steppers and sliders take left and right ----

func test_right_on_a_stepper_last_value_shows_the_first_and_keeps_focus() -> void:
	var root: KitPiece = _root(&"screen")
	var stepper: KitStepper = _add(root, KitStepper.new(), &"stepper", Rect2(100.0, 100.0, 100.0, 17.0)) as KitStepper
	stepper.value_keys = [&"ui.test.one", &"ui.test.two", &"ui.test.three"]
	_choice(root, &"beside", Rect2(220.0, 100.0, 100.0, 17.0))
	stepper.set_value_index(2)
	_open_layer(root, stepper)
	_focus.navigate(ActionEvent.Dir.RIGHT, false)
	assert_eq(stepper.value_index(), 0, "a stepper wraps round its values")
	assert_eq(_id(), &"stepper", "focus has not moved")
	_focus.navigate(ActionEvent.Dir.LEFT, false)
	assert_eq(stepper.value_index(), 2, "left from the first goes to the last")


func test_right_on_a_slider_top_step_keeps_its_value() -> void:
	var root: KitPiece = _root(&"screen")
	var slider: KitSlider = _add(root, KitSlider.new(), &"slider", Rect2(100.0, 100.0, 100.0, 17.0)) as KitSlider
	slider.top_step = 10
	slider.set_step(10)
	_choice(root, &"beside", Rect2(220.0, 100.0, 100.0, 17.0))
	_open_layer(root, slider)
	_focus.navigate(ActionEvent.Dir.RIGHT, false)
	assert_eq(slider.step(), 10, "a slider stops at its ends")
	assert_eq(_id(), &"slider", "focus has not moved")
	_focus.navigate(ActionEvent.Dir.LEFT, false)
	assert_eq(slider.step(), 9, "left steps it down")


# ---- Decision 4: layers, looks and the one hand ----

func test_only_the_top_layer_takes_focus_and_a_closed_layer_returns_it() -> void:
	var base: KitPiece = _root(&"base")
	var under: KitChoice = _choice(base, &"under", Rect2(10.0, 10.0, 100.0, 17.0))
	var other: KitChoice = _choice(base, &"other", Rect2(10.0, 40.0, 100.0, 17.0))
	_open_layer(base, under)
	var notice: KitPiece = _root(&"notice")
	var keep: KitChoice = _choice(notice, &"keep", Rect2(200.0, 200.0, 60.0, 17.0))
	_open_layer(notice, keep)
	assert_eq(under.look(), KitPiece.Look.REST, "a covered layer keeps its focus drawn at Rest")
	_focus.navigate(ActionEvent.Dir.UP, false)
	assert_eq(_id(), &"keep", "lower layers are not candidates")
	_focus.move_to(other, true)
	assert_eq(_id(), &"keep", "a piece of a covered layer cannot take focus")
	_focus.pop_layer(notice)
	assert_eq(_id(), &"under", "focus returns to the piece that had it")
	assert_eq(under.look(), KitPiece.Look.FOCUSED, "and draws it Focused again")


func test_moving_focus_draws_focused_on_the_new_piece_and_rest_on_the_old() -> void:
	var root: KitPiece = _root(&"screen")
	var first: KitChoice = _choice(root, &"first", Rect2(10.0, 10.0, 100.0, 17.0))
	var second: KitChoice = _choice(root, &"second", Rect2(10.0, 40.0, 100.0, 17.0))
	_open_layer(root, first)
	assert_eq(first.look(), KitPiece.Look.FOCUSED, "the first piece")
	_focus.navigate(ActionEvent.Dir.DOWN, false)
	assert_eq(second.look(), KitPiece.Look.FOCUSED, "the new piece")
	assert_eq(first.look(), KitPiece.Look.REST, "the old piece")


func test_focus_places_its_one_hand_beside_the_focused_choice() -> void:
	var root: KitPiece = _root(&"screen")
	var first: KitChoice = _choice(root, &"first", Rect2(40.0, 10.0, 100.0, 17.0))
	var second: KitChoice = _choice(root, &"second", Rect2(40.0, 40.0, 100.0, 17.0))
	_open_layer(root, first)
	_focus.place_hand()
	var hand: KitHand = _focus.hand()
	assert_true(hand.visible, "the hand shows beside the focus")
	assert_eq(hand.place_u, first.hand_rect_u(), "beside the first")
	_focus.navigate(ActionEvent.Dir.DOWN, false)
	_focus.place_hand()
	assert_eq(hand.place_u, second.hand_rect_u(), "the same hand moves with the focus")
	second.visible = false
	_focus.place_hand()
	assert_false(hand.visible, "no hand while the focused piece is not shown")
	_focus.pop_layer(root)
	_focus.place_hand()
	assert_null(_focus.focused(), "no layer: no focus, as while exploring")
	assert_false(hand.visible, "and no hand")


# ---- Validation 3: the focus spike's 27-step session, through ScriptedInputActions ----

func test_the_spike_session_of_27_steps_ends_where_the_spike_did() -> void:
	var input: ScriptedInputActions = ScriptedInputActions.new()
	# The spike's screen at half its pixel sizes, in units: two plates, a list and a field.
	var screen: KitPiece = _root(&"screen")
	var plate_a: KitPiece = _box(screen, &"plate_a", Rect2(20.0, 20.0, 130.0, 130.0))
	var words_a: Array[StringName] = [&"new_journey", &"load", &"sound", &"quit"]
	for index: int in 4:
		_choice(plate_a, words_a[index], Rect2(5.0, 5.0 + index * 30.0, 120.0, 24.0))
	var quit: KitPiece = plate_a.get_child(3) as KitPiece
	quit.set_unavailable(true)
	var plate_b: KitPiece = _box(screen, &"plate_b", Rect2(170.0, 20.0, 280.0, 40.0))
	for index: int in 4:
		_choice(plate_b, StringName("key_%d" % (index + 1)), Rect2(5.0 + index * 68.0, 5.0, 64.0, 30.0))
	var list: KitList = _add(screen, KitList.new(), &"list", Rect2(170.0, 80.0, 150.0, 160.0)) as KitList
	for index: int in 5:
		_choice(list, StringName("row_%d" % (index + 1)), Rect2(5.0, 5.0 + index * 30.0, 140.0, 24.0))
	var field_plate: KitPiece = _box(screen, &"field_plate", Rect2(340.0, 80.0, 150.0, 40.0))
	var field: KitChoice = _choice(field_plate, &"field", Rect2(5.0, 5.0, 140.0, 24.0))
	var modal: KitPiece = _root(&"modal")
	var keep: KitChoice = _choice(modal, &"keep", Rect2(110.0, 160.0, 85.0, 24.0))
	_choice(modal, &"discard", Rect2(205.0, 160.0, 85.0, 24.0))
	var key_1: KitPiece = plate_b.get_child(0) as KitPiece
	var key_2: KitPiece = plate_b.get_child(1) as KitPiece
	var key_3: KitPiece = plate_b.get_child(2) as KitPiece
	var frame: Array[int] = [0]
	var nav: Callable = func(dir: ActionEvent.Dir) -> void:
		frame[0] += 1
		input.fire_navigate(dir, false, float(frame[0]) / 60.0)
		input.read_input(null)
		_focus.repair()
		_focus.read_input(input)
	var still: Callable = func() -> void:
		input.read_input(null)
		_focus.repair()
		_focus.read_input(input)

	_open_layer(screen, plate_a.get_child(0) as KitPiece)
	still.call()
	assert_eq(_id(), &"new_journey", "01 start")
	nav.call(ActionEvent.Dir.DOWN)
	assert_eq(_id(), &"load", "02 key down")
	nav.call(ActionEvent.Dir.DOWN)
	assert_eq(_id(), &"sound", "03 pad down")
	nav.call(ActionEvent.Dir.DOWN)
	assert_eq(_id(), &"quit", "04 stick down onto the unavailable piece")
	still.call()
	assert_eq(_id(), &"quit", "05 confirm on it is refused; focus stays")
	assert_eq(quit.drawn_look(), KitPiece.Look.UNAVAILABLE_FOCUSED, "05 drawn Unavailable with focus")
	nav.call(ActionEvent.Dir.RIGHT)
	assert_eq(_id(), &"row_2", "06 key right: straight ahead, side 0")
	_focus.move_to(key_3, true)
	assert_eq(_id(), &"key_3", "07 the pointer moves onto key 3")
	_focus.move_to(key_1, true)
	assert_eq(_id(), &"key_1", "08 click key 1")
	still.call()
	assert_eq(_id(), &"key_1", "09 the pointer moves to nothing")
	still.call()
	assert_eq(_id(), &"key_1", "10 Tab reaches nothing (silenced)")
	nav.call(ActionEvent.Dir.DOWN)
	assert_eq(_id(), &"row_1", "11 key down from key 1, one step only")
	modal.lay_out(Vector2.ZERO)
	_focus.push_layer(modal, keep)
	assert_eq(_id(), &"keep", "12 the modal opens on its first piece")
	for dir: ActionEvent.Dir in [ActionEvent.Dir.UP, ActionEvent.Dir.LEFT, ActionEvent.Dir.DOWN, ActionEvent.Dir.RIGHT]:
		nav.call(dir)
	assert_eq(_id(), &"discard", "13 keys inside the modal")
	_focus.move_to(list.get_child(1) as KitPiece, true)
	assert_eq(_id(), &"discard", "14 the pointer over a base piece under the modal")
	_focus.move_to(plate_b.get_child(3) as KitPiece, true)
	assert_eq(_id(), &"discard", "15 a click on a base piece outside the modal")
	_focus.pop_layer(modal)
	still.call()
	assert_eq(_id(), &"row_1", "16 back closes the modal; focus returns")
	_focus.move_to(key_1, true)
	assert_eq(_id(), &"key_1", "16b click key 1 again")
	key_1.visible = false
	still.call()
	assert_eq(_id(), &"key_2", "17 the focused piece hidden")
	key_2.free()
	still.call()
	assert_eq(_id(), &"key_3", "18 the focused piece freed")
	key_3.set_unavailable(true)
	still.call()
	assert_eq(_id(), &"key_3", "19 the focused piece made unavailable")
	still.call()
	assert_eq(_id(), &"key_3", "20 window focus out")
	still.call()
	assert_eq(_id(), &"key_3", "21 window focus in")
	_focus.move_to(field, true)
	assert_eq(_id(), &"field", "22 the pointer onto the text field")
	still.call()
	assert_eq(_id(), &"field", "23 confirm on the text field")
	nav.call(ActionEvent.Dir.DOWN)
	assert_eq(_id(), &"row_2", "24 a down arrow")
	still.call()
	assert_eq(_id(), &"row_2", "25 confirm")
	_focus.move_to(plate_a.get_child(1) as KitPiece, true)
	assert_eq(_id(), &"load", "26 click elsewhere: the session ends on Load, as the spike's did")


func test_one_navigate_step_a_frame_from_the_input_events() -> void:
	var input: ScriptedInputActions = ScriptedInputActions.new()
	var root: KitPiece = _root(&"screen")
	var list: KitList = _five_row_list(root)
	_open_layer(root, list.get_child(0) as KitPiece)
	input.fire_navigate(ActionEvent.Dir.DOWN, false, 0.1)
	input.fire_navigate(ActionEvent.Dir.DOWN, true, 0.1)
	input.read_input(null)
	_focus.read_input(input)
	assert_eq(_id(), &"row_2", "one step in a frame")
	input.read_input(null)
	_focus.read_input(input)
	assert_eq(_id(), &"row_2", "a frame with no fire moves nothing")

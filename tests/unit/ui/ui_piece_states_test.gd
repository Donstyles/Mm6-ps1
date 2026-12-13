## Interface kit story 007 (TR-ui-005; Interface foundation rules 6 and 7, AC-08's logic): plates,
## labels and choices draw from their look rows, and each of rule 7's five states carries its own
## shape signs and no other's: Rest no hand and no stroke; Focused the hand at the left and one
## stroke under; Pressed the hand driven against the words and a heavy stroke; Unavailable one
## stroke through and no hand; Unavailable with focus that stroke and the hand (ADR-0011 Decision 3).
## The rows are the test factory's; the shipped rows are checked in
## `tests/integration/ui/ui_shipped_look_test.gd`.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const CHOICE_PLACE: Rect2 = Rect2(40.0, 40.0, 160.0, 20.0)
const PRESSED_GAP_U: float = 0.5
const NO_STROKE: StringName = &"none"
const NO_HAND: StringName = &"none"

var _harness: DataHarness = null
var _look: KitLook = null
var _parts: KitParts = null
var _made: Array[Node] = []


func before_each() -> void:
	_harness = KitLookRows.load_files(KitLookRows.files())
	var knobs: KitKnobs = _harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var units: UiUnits = UiUnits.new(knobs)
	units.refill(WINDOW, UiUnits.TextSize.STANDARD, false, false, true)
	var entries: Array[KitLookEntry] = []
	entries.assign(_harness.catalog.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(_harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(_harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(_harness.catalog.records(&"ui_grounds"))
	_look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, _harness.logger)
	_parts = KitParts.new()
	_parts.units = units
	_parts.look = _look
	_parts.logger = _harness.logger


func after_each() -> void:
	for node: Node in _made:
		node.free()
	_made.clear()


func _keep(piece: KitPiece) -> KitPiece:
	piece.setup_piece(_parts)
	_made.append(piece)
	return piece


func _choice() -> KitChoice:
	var choice: KitChoice = _keep(KitChoice.new()) as KitChoice
	choice.piece_id = &"choice"
	choice.place_u = CHOICE_PLACE
	choice.anchor_to = KitPiece.AnchorTo.PARENT
	choice.lay_out(Vector2.ZERO)
	return choice


func test_each_of_the_five_states_draws_only_its_own_shape_signs() -> void:
	var choice: KitChoice = _choice()
	var expected: Dictionary = {
		KitPiece.Look.REST: [NO_STROKE, NO_HAND],
		KitPiece.Look.FOCUSED: [&"under", &"left"],
		KitPiece.Look.PRESSED: [&"under", &"left"],
		KitPiece.Look.UNAVAILABLE: [&"through", NO_HAND],
		KitPiece.Look.UNAVAILABLE_FOCUSED: [&"through", &"left"],
	}
	for state: int in expected:
		choice.set_look(state as KitPiece.Look)
		var signs: Array = expected[state]
		assert_eq(choice.stroke_kind(), signs[0], "the stroke at state %d" % state)
		assert_eq(choice.hand_side(), signs[1], "the hand at state %d" % state)
		if signs[0] == NO_STROKE:
			assert_eq(choice.stroke_px(), 0, "no stroke drawn at state %d" % state)
		else:
			assert_ge(choice.stroke_px(), 1, "a stroke drawn at state %d" % state)
		assert_eq(choice.hand_rect_u().has_area(), signs[1] != NO_HAND, "a hand place at state %d" % state)


func test_pressed_drives_the_hand_against_the_words_and_the_stroke_heavy() -> void:
	var choice: KitChoice = _choice()
	choice.set_look(KitPiece.Look.FOCUSED)
	var focused_stroke: int = choice.stroke_px()
	var focused_hand: Rect2 = choice.hand_rect_u()
	choice.set_look(KitPiece.Look.PRESSED)

	assert_true(choice.stroke_px() > focused_stroke, "heavy: %d over %d" % [choice.stroke_px(), focused_stroke])
	assert_true(choice.hand_rect_u().end.x > focused_hand.end.x, "the hand moves up to the words")
	assert_almost_eq(choice.words_left_u() - choice.hand_rect_u().end.x, PRESSED_GAP_U, 0.001)
	assert_eq(choice.hand_rect_u().size, focused_hand.size, "the same hand")


func test_the_unavailable_flag_draws_the_two_unavailable_looks() -> void:
	var choice: KitChoice = _choice()
	choice.set_unavailable(true, &"ui.kit_sheet.reason")
	choice.set_look(KitPiece.Look.REST)
	assert_eq(choice.drawn_look(), KitPiece.Look.UNAVAILABLE)
	choice.set_look(KitPiece.Look.FOCUSED)
	assert_eq(choice.drawn_look(), KitPiece.Look.UNAVAILABLE_FOCUSED)
	choice.set_look(KitPiece.Look.PRESSED)
	assert_eq(choice.drawn_look(), KitPiece.Look.UNAVAILABLE_FOCUSED, "an unavailable piece is never drawn pressed")
	assert_eq(choice.look(), KitPiece.Look.PRESSED, "the look set is kept")
	choice.set_unavailable(false)
	assert_eq(choice.drawn_look(), KitPiece.Look.PRESSED)


func test_lettering_takes_the_ink_of_its_state() -> void:
	var choice: KitChoice = _choice()
	assert_eq(choice.ink_color(), _look.ink(&"ink"))
	choice.set_look(KitPiece.Look.FOCUSED)
	assert_eq(choice.ink_color(), _look.ink(&"madder"))
	choice.set_look(KitPiece.Look.UNAVAILABLE)
	assert_eq(choice.ink_color(), _look.ink(&"faded_ink"))
	var label: KitLabel = _keep(KitLabel.new()) as KitLabel
	assert_eq(label.ink_color(), _look.ink(&"ink"), "a label letters in its rest row's ink")


func test_plates_and_labels_take_no_focus_and_choices_do() -> void:
	var plate: KitPlate = _keep(KitPlate.new()) as KitPlate
	var label: KitLabel = _keep(KitLabel.new()) as KitLabel
	var choice: KitChoice = _keep(KitChoice.new()) as KitChoice
	var hand: KitHand = _keep(KitHand.new()) as KitHand

	assert_eq([plate.piece_kind(), label.piece_kind(), choice.piece_kind(), hand.piece_kind()],
			[&"plate", &"label", &"choice", &"brass_hand"])
	assert_eq([plate.takes_focus(), label.takes_focus(), choice.takes_focus(), hand.takes_focus()],
			[false, false, true, false])
	assert_eq(choice.focus_mode, Control.FOCUS_ACCESSIBILITY)
	assert_eq(label.focus_mode, Control.FOCUS_NONE)


func test_the_hand_takes_its_size_from_its_row_and_points_at_the_words() -> void:
	var choice: KitChoice = _choice()
	choice.set_look(KitPiece.Look.FOCUSED)
	var row: KitLookEntry = _look.entry(&"brass_hand", KitPiece.Look.REST)
	var hand: KitHand = _keep(KitHand.new()) as KitHand
	hand.point_from(choice.hand_side())

	assert_eq(choice.hand_rect_u().size, row.size_u)
	assert_eq(hand.pointing(), &"right", "a hand at the left points right")
	assert_almost_eq(choice.hand_rect_u().get_center().y, choice.rect_u().get_center().y, 0.001,
			"the hand lies level with the words")

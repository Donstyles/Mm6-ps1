## Interface kit story 005 (TR-ui-002, TR-ui-005): a `KitPiece` places itself from its unit rect
## against its anchor (ADR-0011 Decision 2 rules 2 and 3, Decision 3), so neighbours share pixel
## edges and every 1-unit line has one width at every scale. The window sizes are the story's own.
extends "res://tests/support/test_case.gd"

const BORDER_U: float = 1.0
# Fractional unit places on purpose: they make the edges round differently from the sizes.
const ROW_PLACE: Rect2 = Rect2(13.3, 7.7, 300.0, 40.0)
const CELL_W: float = 37.3
const CELL_Y: float = 2.6
const CELL_H: float = 20.1
const CELLS: int = 5
const CORNER_PLACE: Rect2 = Rect2(-1.4, -2.2, 61.7, 15.3)
const WINDOWS: Array[Vector2i] = [Vector2i(1366, 768), Vector2i(2560, 1080)]


## A piece with a 1-unit border: it records the border's width each time it is laid out.
class TestBorderedPiece:
	extends KitPiece

	var border_px: int = -1

	func lay_out(parent_origin_u: Vector2) -> void:
		super(parent_origin_u)
		border_px = _parts.units.line_px(BORDER_U)


## A piece that takes focus (rule 6).
class TestFocusPiece:
	extends KitPiece

	func takes_focus() -> bool:
		return true


var _knobs: KitKnobs = null
var _units: UiUnits = null
var _parts: KitParts = null
var _window: FixedWindowSize = null


func before_each() -> void:
	_knobs = KitKnobs.from_row(KitLookRows.knobs())
	_units = UiUnits.new(_knobs)
	_parts = KitParts.new()
	_parts.units = _units
	_window = FixedWindowSize.new(WINDOWS[0])


func _refill() -> void:
	_units.refill(_window.pixels(), UiUnits.TextSize.STANDARD, false, false, true)


func _piece(script_piece: KitPiece, id: StringName, place: Rect2, anchor: KitPiece.AnchorTo) -> KitPiece:
	script_piece.piece_id = id
	script_piece.place_u = place
	script_piece.anchor_to = anchor
	script_piece.setup_piece(_parts)
	return script_piece


## The row: one bordered parent on the sheet, five adjacent cells (the last hidden) and a piece in
## the edge frame's bottom right corner.
func _build() -> Array[KitPiece]:
	var row: KitPiece = _piece(TestBorderedPiece.new(), &"row", ROW_PLACE, KitPiece.AnchorTo.SHEET)
	var made: Array[KitPiece] = [row]
	for i: int in CELLS:
		var cell: KitPiece = _piece(TestBorderedPiece.new(), StringName("cell_%d" % i),
				Rect2(float(i) * CELL_W, CELL_Y, CELL_W, CELL_H), KitPiece.AnchorTo.PARENT)
		row.add_child(cell)
		made.append(cell)
	made[CELLS].visible = false
	var corner: KitPiece = _piece(TestFocusPiece.new(), &"corner", CORNER_PLACE, KitPiece.AnchorTo.EDGE_BOTTOM_RIGHT)
	made.append(corner)
	scene_root.add_child(row)
	scene_root.add_child(corner)
	return made


func _lay_out_all(made: Array[KitPiece]) -> void:
	made[0].lay_out(Vector2.ZERO)
	made[made.size() - 1].lay_out(Vector2.ZERO)


func _expected_abs(place: Rect2, anchor: int, parent_origin_u: Vector2) -> Rect2:
	var canvas_u: Vector2 = UiFormulas.canvas(_window.pixels())
	return UiFormulas.anchor_rect(place, anchor, canvas_u, parent_origin_u, _knobs.edge_margin)


func _expected_px(abs_u: Rect2, parent_origin_u: Vector2) -> Rect2i:
	var s: float = UiFormulas.ui_scale(_window.pixels())
	var x0: int = UiFormulas.edge_px(abs_u.position.x, s)
	var y0: int = UiFormulas.edge_px(abs_u.position.y, s)
	var x1: int = UiFormulas.edge_px(abs_u.end.x, s)
	var y1: int = UiFormulas.edge_px(abs_u.end.y, s)
	var origin: Vector2i = Vector2i(UiFormulas.edge_px(parent_origin_u.x, s), UiFormulas.edge_px(parent_origin_u.y, s))
	return Rect2i(Vector2i(x0, y0) - origin, Vector2i(x1 - x0, y1 - y0))


func test_edge_and_line_rounding_follow_decision_2() -> void:
	assert_eq(UiFormulas.edge_px(37.3, 2.1333333), 80)
	assert_eq(UiFormulas.edge_px(74.6, 2.1333333), 159)
	assert_eq(UiFormulas.line_px(1.0, 2.1333333), 2)
	assert_eq(UiFormulas.line_px(0.25, 2.1333333), 1, "a line is never under one pixel")
	assert_eq(UiFormulas.line_px(1.0, 3.0), 3)


func test_units_refill_raises_the_revision_and_reads_the_window() -> void:
	var before: int = _units.revision()
	_refill()
	assert_eq(_units.revision(), before + 1, "one refill, one rise")
	assert_almost_eq(_units.ui_scale(), 2.1333, 0.0005)
	assert_eq(_units.rect_px(Rect2(37.3, 0.0, 37.3, 1.0)), Rect2i(80, 0, 79, 2))
	assert_eq(_units.line_px(BORDER_U), 2)
	assert_false(_units.below_comfort(), "1366x768 is above 1280x720")
	_window.set_pixels(Vector2i(1000, 600))
	_refill()
	assert_eq(_units.revision(), before + 2)
	assert_true(_units.below_comfort(), "1000x600 is under min_window")


func test_neighbours_share_pixel_edges_and_lines_have_one_width_at_each_window() -> void:
	var made: Array[KitPiece] = _build()
	for window: Vector2i in WINDOWS:
		_window.set_pixels(window)
		_refill()
		_lay_out_all(made)
		var at: String = " at " + str(window)
		var width: int = _units.line_px(BORDER_U)
		for i: int in range(1, CELLS):
			var left: KitPiece = made[i]
			var right: KitPiece = made[i + 1]
			assert_eq(left.position.x + left.size.x, right.position.x, "cells %d and %d share an edge%s" % [i - 1, i, at])
			assert_eq(left.position.y, right.position.y, "cells share a top" + at)
			assert_eq(left.size.y, right.size.y, "cells share a bottom" + at)
		for i: int in CELLS + 1:
			assert_eq((made[i] as TestBorderedPiece).border_px, width, "piece %d's 1-unit line%s" % [i, at])
		assert_eq(width, maxi(1, roundi(UiFormulas.ui_scale(window))), "one width" + at)


func test_each_piece_sits_at_its_anchored_rect_minus_its_parents_origin() -> void:
	var made: Array[KitPiece] = _build()
	for window: Vector2i in WINDOWS:
		_window.set_pixels(window)
		_refill()
		_lay_out_all(made)
		var at: String = " at " + str(window)
		var row_abs: Rect2 = _expected_abs(ROW_PLACE, KitPiece.AnchorTo.SHEET, Vector2.ZERO)
		_assert_rect(made[0], _expected_px(row_abs, Vector2.ZERO), "row" + at)
		for i: int in CELLS:
			var place: Rect2 = Rect2(float(i) * CELL_W, CELL_Y, CELL_W, CELL_H)
			var cell_abs: Rect2 = _expected_abs(place, KitPiece.AnchorTo.PARENT, row_abs.position)
			_assert_rect(made[i + 1], _expected_px(cell_abs, row_abs.position), "cell %d%s" % [i, at])
			assert_eq(_units.rect_px(cell_abs).position, Vector2i(made[i + 1].global_position), "cell %d window pixel%s" % [i, at])
		var corner_abs: Rect2 = _expected_abs(CORNER_PLACE, KitPiece.AnchorTo.EDGE_BOTTOM_RIGHT, Vector2.ZERO)
		_assert_rect(made[CELLS + 1], _expected_px(corner_abs, Vector2.ZERO), "corner" + at)


func _assert_rect(piece: KitPiece, expected: Rect2i, label: String) -> void:
	assert_eq(Vector2i(piece.position), expected.position, label + " position")
	assert_eq(Vector2i(piece.size), expected.size, label + " size")
	assert_eq(piece.position, Vector2(expected.position), label + " position is whole")
	assert_eq(piece.size, Vector2(expected.size), label + " size is whole")


func test_every_piece_takes_no_engine_input_and_asks_no_size() -> void:
	var made: Array[KitPiece] = _build()
	for piece: KitPiece in made:
		var label: String = str(piece.piece_id)
		assert_eq(piece.get_combined_minimum_size(), Vector2.ZERO, label + " minimum size")
		assert_eq(piece.mouse_filter, Control.MOUSE_FILTER_IGNORE, label + " mouse filter")
		assert_eq(piece.auto_translate_mode, Node.AUTO_TRANSLATE_MODE_DISABLED, label + " auto translate")
		var expected_focus: Control.FocusMode = Control.FOCUS_ACCESSIBILITY if piece.takes_focus() else Control.FOCUS_NONE
		assert_eq(piece.focus_mode, expected_focus, label + " focus mode")
	assert_true(made[CELLS + 1].takes_focus(), "the corner piece takes focus")


func test_describe_lists_itself_then_its_shown_children_in_order() -> void:
	var made: Array[KitPiece] = _build()
	_refill()
	_lay_out_all(made)
	var out: Array[PieceState] = []
	made[0].describe(out)
	made[CELLS + 1].describe(out)
	var ids: Array[StringName] = []
	for state: PieceState in out:
		ids.append(state.piece_id)
	assert_eq(ids, [&"row", &"cell_0", &"cell_1", &"cell_2", &"cell_3", &"corner"] as Array[StringName], "the hidden cell is left out")
	assert_eq(out[1].rect_u, _expected_abs(Rect2(0.0, CELL_Y, CELL_W, CELL_H), KitPiece.AnchorTo.PARENT, made[0].place_u.position
			+ UiFormulas.sheet_frame(_units.canvas()).position))
	assert_true(out[5].focusable)
	assert_false(out[0].focusable)
	assert_eq(out[0].look, KitPiece.Look.REST)

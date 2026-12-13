## Interface kit story 001 (TR-ui-002, TR-ui-003): formulas 1 to 3 and rule 4's anchoring, worked
## at the GDD's examples (AC-01, AC-02, AC-03, AC-05, AC-69). The screen sizes and figures are
## the GDD's own: here the exact number is the point.
extends "res://tests/support/test_case.gd"

# The starting edge_margin (GDD Tuning Knobs); the kit's knobs record carries it in the game.
const EDGE_MARGIN: float = 8.0
const PIECE: Rect2 = Rect2(0.0, 0.0, 100.0, 20.0)


func _scale(w: int, h: int) -> float:
	return UiFormulas.ui_scale(Vector2i(w, h))


func test_ui_scale_is_whole_at_the_sixteen_by_nine_sizes() -> void:
	assert_almost_eq(_scale(1280, 720), 2.0, 0.0005)
	assert_almost_eq(_scale(1920, 1080), 3.0, 0.0005)
	assert_almost_eq(_scale(2560, 1440), 4.0, 0.0005)
	assert_almost_eq(_scale(3840, 2160), 6.0, 0.0005)


func test_ui_scale_is_the_smaller_ratio_at_other_shapes() -> void:
	assert_almost_eq(_scale(1680, 1050), 2.625, 0.0005)
	assert_almost_eq(_scale(1366, 768), 2.133, 0.0005)
	assert_almost_eq(_scale(3440, 1440), 4.0, 0.0005)
	assert_almost_eq(_scale(2560, 1080), 3.0, 0.0005)
	assert_almost_eq(_scale(1279, 719), 1.997, 0.0005)


func test_canvas_is_the_window_in_units() -> void:
	var wide: Vector2 = UiFormulas.canvas(Vector2i(2560, 1080))
	var laptop: Vector2 = UiFormulas.canvas(Vector2i(1366, 768))
	var tall: Vector2 = UiFormulas.canvas(Vector2i(1680, 1050))

	assert_almost_eq(wide.x, 853.3, 0.05)
	assert_almost_eq(wide.y, 360.0, 0.0005)
	assert_almost_eq(laptop.x, 640.3, 0.05)
	assert_almost_eq(laptop.y, 360.0, 0.0005)
	assert_almost_eq(tall.x, 640.0, 0.0005)
	assert_almost_eq(tall.y, 400.0, 0.0005)


func _assert_frames(window: Vector2i, edge_w: float, edge_x: float, sheet_x: float, sheet_y: float) -> void:
	var canvas_u: Vector2 = UiFormulas.canvas(window)
	var edge: Rect2 = UiFormulas.edge_frame(canvas_u)
	var sheet: Rect2 = UiFormulas.sheet_frame(canvas_u)
	var at: String = str(window)
	assert_almost_eq(edge.size.x, edge_w, 0.0005, "edge_w at " + at)
	assert_almost_eq(edge.position.x, edge_x, 0.0005, "edge_x at " + at)
	assert_almost_eq(edge.position.y, 0.0, 0.0005, "edge top at " + at)
	assert_almost_eq(edge.size.y, canvas_u.y, 0.0005, "edge height at " + at)
	assert_almost_eq(sheet.position.x, sheet_x, 0.0005, "sheet_x at " + at)
	assert_almost_eq(sheet.position.y, sheet_y, 0.0005, "sheet_y at " + at)
	assert_eq(sheet.size, Vector2(640.0, 360.0), "sheet size at " + at)


func test_frames_match_ac_03() -> void:
	_assert_frames(Vector2i(3440, 1440), 640.0, 110.0, 110.0, 0.0)
	_assert_frames(Vector2i(1280, 800), 640.0, 0.0, 0.0, 20.0)
	_assert_frames(Vector2i(1680, 1050), 640.0, 0.0, 0.0, 20.0)


func test_frames_at_the_ends_of_the_supported_shapes_match_ac_69() -> void:
	assert_almost_eq(_scale(1920, 1440), 3.0, 0.0005)
	assert_eq(UiFormulas.canvas(Vector2i(1920, 1440)), Vector2(640.0, 480.0))
	_assert_frames(Vector2i(1920, 1440), 640.0, 0.0, 0.0, 60.0)
	assert_almost_eq(_scale(5120, 1440), 4.0, 0.0005)
	assert_eq(UiFormulas.canvas(Vector2i(5120, 1440)), Vector2(1280.0, 360.0))
	_assert_frames(Vector2i(5120, 1440), 640.0, 320.0, 320.0, 0.0)


func _anchored(window: Vector2i, anchor: int) -> Rect2:
	return UiFormulas.anchor_rect(PIECE, anchor, UiFormulas.canvas(window), Vector2.ZERO, EDGE_MARGIN)


func test_a_piece_at_the_edge_frames_top_right_lands_as_ac_05_says() -> void:
	var r: Rect2 = _anchored(Vector2i(3440, 1440), UiFormulas.ANCHOR_EDGE_TOP_RIGHT)

	assert_almost_eq(r.end.x, 742.0, 0.0005)
	assert_almost_eq(r.position.y, 8.0, 0.0005)


func test_a_piece_at_the_edge_frames_bottom_centre_lands_as_ac_05_says() -> void:
	var r: Rect2 = _anchored(Vector2i(3440, 1440), UiFormulas.ANCHOR_EDGE_BOTTOM)

	assert_almost_eq(r.get_center().x, 430.0, 0.0005)
	assert_almost_eq(r.end.y, 352.0, 0.0005)


func test_the_same_piece_at_four_by_three_lands_as_ac_69_says() -> void:
	var corner: Rect2 = _anchored(Vector2i(1920, 1440), UiFormulas.ANCHOR_EDGE_TOP_RIGHT)
	var bottom: Rect2 = _anchored(Vector2i(1920, 1440), UiFormulas.ANCHOR_EDGE_BOTTOM)

	assert_almost_eq(corner.end.x, 632.0, 0.0005)
	assert_almost_eq(corner.position.y, 8.0, 0.0005)
	assert_almost_eq(bottom.end.y, 472.0, 0.0005)
	assert_almost_eq(bottom.get_center().x, 320.0, 0.0005)


func test_the_same_piece_at_thirty_two_by_nine_lands_as_ac_69_says() -> void:
	var corner: Rect2 = _anchored(Vector2i(5120, 1440), UiFormulas.ANCHOR_EDGE_TOP_RIGHT)
	var bottom: Rect2 = _anchored(Vector2i(5120, 1440), UiFormulas.ANCHOR_EDGE_BOTTOM)

	assert_almost_eq(corner.end.x, 952.0, 0.0005)
	assert_almost_eq(corner.position.y, 8.0, 0.0005)
	assert_almost_eq(bottom.get_center().x, 640.0, 0.0005)


func test_a_piece_on_the_sheet_or_its_parent_is_offset_by_that_origin() -> void:
	var canvas_u: Vector2 = UiFormulas.canvas(Vector2i(1280, 800))
	var place: Rect2 = Rect2(10.0, 5.0, 100.0, 20.0)

	var on_sheet: Rect2 = UiFormulas.anchor_rect(place, UiFormulas.ANCHOR_SHEET, canvas_u, Vector2(99.0, 99.0), EDGE_MARGIN)
	var in_parent: Rect2 = UiFormulas.anchor_rect(place, UiFormulas.ANCHOR_PARENT, canvas_u, Vector2(30.0, 40.0), EDGE_MARGIN)

	assert_eq(on_sheet, Rect2(10.0, 25.0, 100.0, 20.0))
	assert_eq(in_parent, Rect2(40.0, 45.0, 100.0, 20.0))

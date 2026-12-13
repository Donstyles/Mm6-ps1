## Interface kit story 006 (TR-ui-008): the window's floor, ADR-0011 Decision 2 rule 6 as amended
## 2026-12-13 (amendment C). The four cases and their sizes are the amendment's own: here the exact
## number is the point.
extends "res://tests/support/test_case.gd"

const MIN_WINDOW: Vector2i = Vector2i(1280, 720)


func test_window_floor_an_empty_usable_rect_is_no_limit() -> void:
	assert_eq(UiFormulas.window_floor(MIN_WINDOW, Rect2i(0, 0, 0, 0)), MIN_WINDOW)


func test_window_floor_a_larger_usable_rect_gives_min_window() -> void:
	assert_eq(UiFormulas.window_floor(MIN_WINDOW, Rect2i(0, 0, 1366, 728)), MIN_WINDOW)


func test_window_floor_a_narrow_usable_rect_takes_the_smaller_each_way() -> void:
	assert_eq(UiFormulas.window_floor(MIN_WINDOW, Rect2i(0, 0, 1024, 728)), Vector2i(1024, 720))


func test_window_floor_a_rect_with_no_height_is_no_limit() -> void:
	assert_eq(UiFormulas.window_floor(MIN_WINDOW, Rect2i(0, 0, 1920, 0)), MIN_WINDOW)


func test_window_floor_ignores_the_rect_position() -> void:
	assert_eq(UiFormulas.window_floor(MIN_WINDOW, Rect2i(1920, 40, 1024, 728)), Vector2i(1024, 720))

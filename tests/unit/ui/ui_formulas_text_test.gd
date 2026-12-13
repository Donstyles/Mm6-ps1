## Interface kit story 002 (TR-ui-012): formula 5 picks the first text size whose reading body meets
## the floor (AC-46), and formula 8 gives characters to a line (AC-49). The figures are the GDD's
## starting values; here the exact number is the point.
extends "res://tests/support/test_case.gd"

# Starting knobs (GDD Tuning Knobs and formula 8); the kit's knobs record carries them in the game.
const BODY_FLOOR_DIV: float = 45.0
const BODY_PX_MIN: float = 18.0
const AVG_ADVANCE: float = 3.85


func _first_size(w: int, h: int) -> int:
	return UiFormulas.default_text_size(Vector2i(w, h), BODY_FLOOR_DIV, BODY_PX_MIN)


func test_standard_is_the_first_size_on_wide_screens() -> void:
	assert_eq(_first_size(1920, 1080), UiFormulas.TEXT_STANDARD)
	assert_eq(_first_size(1680, 1050), UiFormulas.TEXT_STANDARD)
	assert_eq(_first_size(1280, 720), UiFormulas.TEXT_STANDARD)


func test_large_is_the_first_size_on_squarer_and_small_screens() -> void:
	assert_eq(_first_size(1280, 1024), UiFormulas.TEXT_LARGE)
	assert_eq(_first_size(1600, 1200), UiFormulas.TEXT_LARGE)
	assert_eq(_first_size(1024, 600), UiFormulas.TEXT_LARGE)
	assert_eq(_first_size(800, 450), UiFormulas.TEXT_LARGE)


func test_largest_is_the_first_size_at_six_forty_by_three_sixty() -> void:
	assert_eq(_first_size(640, 360), UiFormulas.TEXT_LARGEST)


func test_floor_met_compares_the_body_in_pixels_with_the_larger_floor() -> void:
	# 1280x1024 at Standard: 20 px against max(22.8, 18), not met; Large 30 px, met.
	assert_false(UiFormulas.floor_met(Vector2i(1280, 1024), 10.0, BODY_FLOOR_DIV, BODY_PX_MIN))
	assert_true(UiFormulas.floor_met(Vector2i(1280, 1024), 15.0, BODY_FLOOR_DIV, BODY_PX_MIN))
	# 640x360 at Large: 15 px against max(8, 18): the pixel floor governs.
	assert_false(UiFormulas.floor_met(Vector2i(640, 360), 15.0, BODY_FLOOR_DIV, BODY_PX_MIN))


func test_reading_body_is_ten_fifteen_and_twenty_units() -> void:
	assert_eq(UiFormulas.reading_body(UiFormulas.TEXT_STANDARD), 10.0)
	assert_eq(UiFormulas.reading_body(UiFormulas.TEXT_LARGE), 15.0)
	assert_eq(UiFormulas.reading_body(UiFormulas.TEXT_LARGEST), 20.0)


func test_a_block_210_wide_holds_54_36_and_27_characters() -> void:
	assert_eq(UiFormulas.line_chars(210.0, UiFormulas.TEXT_STANDARD, AVG_ADVANCE), 54)
	assert_eq(UiFormulas.line_chars(210.0, UiFormulas.TEXT_LARGE, AVG_ADVANCE), 36)
	assert_eq(UiFormulas.line_chars(210.0, UiFormulas.TEXT_LARGEST, AVG_ADVANCE), 27)


func test_the_widest_and_narrowest_blocks_hold_74_49_and_24() -> void:
	assert_eq(UiFormulas.line_chars(288.0, UiFormulas.TEXT_STANDARD, AVG_ADVANCE), 74)
	assert_eq(UiFormulas.line_chars(190.0, UiFormulas.TEXT_STANDARD, AVG_ADVANCE), 49)
	assert_eq(UiFormulas.line_chars(190.0, UiFormulas.TEXT_LARGEST, AVG_ADVANCE), 24)

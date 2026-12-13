## Period rendering story 013 (ADR-0002 Validation 1): the picture test's comparer, `PictureMeasure`,
## on pictures made in memory, so it runs headless with no file and no renderer. A view passes at a
## mean difference under 2 in 255 with under 0.1% of pixels off by more than 12; a view it could
## not compare (no kept picture, no picture drawn, a blank picture, the wrong renderer or driver)
## is NOT RUN, never passed; a picture of the wrong size fails. Boundary values are the record's
## own figures, where the exact number is the point.
extends "res://tests/support/test_case.gd"

const VIEW: String = "stand_in_test"
const METHOD: String = "gl_compatibility"
const ADAPTER: String = "llvmpipe (LLVM 15.0.7, 256 bits)"
const W: int = 100
const H: int = 50


# A kept picture with structure: a gradient in red and green, blue fixed.
func _kept() -> Image:
	var image: Image = Image.create(W, H, false, Image.FORMAT_RGBA8)
	for y: int in H:
		for x: int in W:
			image.set_pixel(x, y, Color8(60 + x, 40 + y * 2, 120))
	return image


# `source` with `step` added to every channel of every pixel inside `area` (whole picture when empty).
func _moved(source: Image, step: int, area: Rect2i = Rect2i()) -> Image:
	var image: Image = source.duplicate() as Image
	var rect: Rect2i = area if area.has_area() else Rect2i(0, 0, source.get_width(), source.get_height())
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var c: Color = source.get_pixel(x, y)
			image.set_pixel(x, y, Color8(c.r8 + step, c.g8 + step, c.b8 + step))
	return image


func _judge(kept: Image, drawn: Image, method: String = METHOD, adapter: String = ADAPTER) -> Dictionary:
	return PictureMeasure.judge(VIEW, kept, drawn, method, adapter)


func test_view_off_by_1_and_2_passes() -> void:
	var kept: Image = _kept()
	var drawn: Image = _moved(_moved(kept, 1), 1, Rect2i(0, 0, W / 2, H))
	var verdict: Dictionary = _judge(kept, drawn)
	assert_eq(verdict["status"], PictureMeasure.PASS, verdict["line"])
	assert_almost_eq(verdict["mean"], 1.5, 0.001)
	assert_true(String(verdict["line"]).contains(VIEW), verdict["line"])


func test_identical_view_passes_with_mean_0() -> void:
	var verdict: Dictionary = _judge(_kept(), _kept())
	assert_eq(verdict["status"], PictureMeasure.PASS, verdict["line"])
	assert_almost_eq(verdict["mean"], 0.0, 0.0001)
	assert_eq(verdict["worst_diff"], 0)


func test_view_off_by_3_fails_naming_view_and_worst_pixel() -> void:
	var kept: Image = _kept()
	var drawn: Image = _moved(_moved(kept, 3), 6, Rect2i(17, 23, 1, 1))
	var verdict: Dictionary = _judge(kept, drawn)
	assert_eq(verdict["status"], PictureMeasure.FAIL, verdict["line"])
	var line: String = verdict["line"]
	assert_true(line.begins_with("PICTURE FAIL view %s" % VIEW), line)
	assert_true(line.contains("worst pixel (17, 23)"), line)
	assert_true(line.contains("off by 9"), line)
	assert_eq(verdict["worst_at"], Vector2i(17, 23))


func test_mean_exactly_2_fails_as_the_record_says_under_2() -> void:
	var kept: Image = _kept()
	var verdict: Dictionary = _judge(kept, _moved(kept, 2))
	assert_eq(verdict["status"], PictureMeasure.FAIL, verdict["line"])


func test_one_percent_moved_by_20_fails_on_the_share_over_12() -> void:
	var kept: Image = _kept()
	var drawn: Image = _moved(kept, 20, Rect2i(0, 0, 10, 5))  # 50 of 5000 pixels: 1%
	var verdict: Dictionary = _judge(kept, drawn)
	assert_eq(verdict["status"], PictureMeasure.FAIL, verdict["line"])
	assert_almost_eq(verdict["share_over"], 0.01, 0.0001)
	assert_le(verdict["mean"], 2.0, "the mean alone would pass; the share catches it")


func test_share_over_12_under_a_tenth_of_a_percent_passes() -> void:
	var kept: Image = _kept()
	var drawn: Image = _moved(kept, 13, Rect2i(0, 0, 4, 1))  # 4 of 5000 pixels: 0.08%
	var verdict: Dictionary = _judge(kept, drawn)
	assert_eq(verdict["status"], PictureMeasure.PASS, verdict["line"])


func test_share_over_12_at_a_tenth_of_a_percent_fails() -> void:
	var kept: Image = _kept()
	var drawn: Image = _moved(kept, 13, Rect2i(0, 0, 5, 1))  # 5 of 5000 pixels: 0.1%
	var verdict: Dictionary = _judge(kept, drawn)
	assert_eq(verdict["status"], PictureMeasure.FAIL, verdict["line"])


func test_missing_kept_picture_is_not_run_never_passed() -> void:
	var verdict: Dictionary = _judge(null, _kept())
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])
	assert_false(verdict["passed"])
	assert_true(String(verdict["line"]).begins_with("PICTURE NOT RUN view %s: no kept picture" % VIEW), verdict["line"])


func test_empty_kept_picture_is_not_run() -> void:
	var verdict: Dictionary = _judge(Image.new(), _kept())
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])
	assert_false(verdict["passed"])


func test_wrong_size_picture_fails_naming_both_sizes() -> void:
	var drawn: Image = Image.create(W, H + 1, false, Image.FORMAT_RGBA8)
	drawn.blit_rect(_kept(), Rect2i(0, 0, W, H), Vector2i.ZERO)
	var verdict: Dictionary = _judge(_kept(), drawn)
	assert_eq(verdict["status"], PictureMeasure.FAIL, verdict["line"])
	assert_false(verdict["passed"])
	assert_true(String(verdict["line"]).contains("drawn 100x51, kept 100x50"), verdict["line"])


func test_no_drawn_picture_is_not_run() -> void:
	var verdict: Dictionary = _judge(_kept(), null)
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])
	assert_false(verdict["passed"])


func test_blank_drawn_picture_is_not_run_even_against_a_blank_kept_one() -> void:
	var blank: Image = Image.create(W, H, false, Image.FORMAT_RGBA8)
	blank.fill(Color8(77, 77, 77))
	var verdict: Dictionary = _judge(blank.duplicate() as Image, blank)
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])
	assert_false(verdict["passed"])
	assert_true(String(verdict["line"]).contains("blank"), verdict["line"])


func test_no_renderer_is_not_run() -> void:
	var verdict: Dictionary = _judge(_kept(), _kept(), "dummy", "")
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])
	assert_false(verdict["passed"])
	assert_true(String(verdict["line"]).contains("dummy"), verdict["line"])


func test_mobile_renderer_is_not_run() -> void:
	var verdict: Dictionary = _judge(_kept(), _kept(), "mobile", ADAPTER)
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])


func test_driver_not_llvmpipe_is_not_run() -> void:
	var verdict: Dictionary = _judge(_kept(), _kept(), METHOD, "NVIDIA GeForce RTX 3060")
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])
	assert_true(String(verdict["line"]).contains("llvmpipe"), verdict["line"])


func test_compare_reports_mean_share_and_worst() -> void:
	var kept: Image = _kept()
	var result: Dictionary = PictureMeasure.compare(kept, _moved(kept, 4, Rect2i(0, 0, 50, 50)))
	assert_almost_eq(result["mean"], 2.0, 0.001)
	assert_almost_eq(result["share_over"], 0.0, 0.0001)
	assert_eq(result["worst_diff"], 4)


func test_region_ratio_divides_one_region_mean_by_another() -> void:
	var image: Image = Image.create(4, 2, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(0, 0, 2, 2), Color8(100, 100, 100))
	image.fill_rect(Rect2i(2, 0, 2, 2), Color8(50, 50, 50))
	assert_almost_eq(PictureMeasure.region_mean(image, Rect2i(0, 0, 2, 2)), 100.0, 0.001)
	assert_almost_eq(PictureMeasure.region_ratio(image, Rect2i(0, 0, 2, 2), Rect2i(2, 0, 2, 2)), 2.0, 0.001)


# --- Period rendering story 027 (ADR-0002 Validation 2): the other renderer against Compatibility ---

func _other(kept: Image, drawn: Image, marks: PackedStringArray = PackedStringArray(), method: String = "mobile") -> Dictionary:
	return PictureMeasure.judge_other(VIEW, kept, drawn, method, marks)


func test_other_renderer_view_within_3_passes_as_advisory() -> void:
	var kept: Image = _kept()
	var verdict: Dictionary = _other(kept, _moved(kept, 2))
	assert_eq(verdict["status"], PictureMeasure.PASS, verdict["line"])
	assert_true(String(verdict["line"]).contains("ADVISORY"), verdict["line"])
	assert_almost_eq(verdict["mean"], 2.0, 0.001)


func test_other_renderer_mean_exactly_3_fails_as_the_record_says_within_under_3() -> void:
	var kept: Image = _kept()
	var verdict: Dictionary = _other(kept, _moved(kept, 3))
	assert_eq(verdict["status"], PictureMeasure.FAIL, verdict["line"])
	assert_true(String(verdict["line"]).contains(VIEW), verdict["line"])


func test_other_renderer_share_over_12_alone_does_not_fail() -> void:
	# Validation 2 names a mean only: 2% of pixels off by 20 is a mean of 0.4.
	var kept: Image = _kept()
	var verdict: Dictionary = _other(kept, _moved(kept, 20, Rect2i(0, 0, 10, 10)))
	assert_eq(verdict["status"], PictureMeasure.PASS, verdict["line"])


func test_other_renderer_view_with_a_dynamic_light_is_not_compared_by_name() -> void:
	var kept: Image = _kept()
	var verdict: Dictionary = _other(kept, _moved(kept, 40), PackedStringArray(["has a dynamic light"]))
	assert_eq(verdict["status"], PictureMeasure.NOT_COMPARED, verdict["line"])
	assert_true(String(verdict["line"]).contains("has a dynamic light"), verdict["line"])
	assert_false(verdict.has("mean"), "a view not compared carries no figures")


func test_other_renderer_blank_drawing_is_not_run() -> void:
	var blank: Image = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var verdict: Dictionary = _other(_kept(), blank)
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])


func test_other_renderer_marked_view_drawn_blank_is_not_run_not_skipped() -> void:
	var blank: Image = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var verdict: Dictionary = _other(_kept(), blank, PackedStringArray(["has a dynamic light"]))
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])


func test_other_renderer_judge_under_compatibility_is_not_run() -> void:
	var verdict: Dictionary = _other(_kept(), _kept(), PackedStringArray(), METHOD)
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])


func test_other_renderer_missing_kept_picture_is_not_run() -> void:
	var verdict: Dictionary = _other(null, _kept())
	assert_eq(verdict["status"], PictureMeasure.NOT_RUN, verdict["line"])


func test_view_marks_read_from_the_view_script_constants() -> void:
	var marks: PackedStringArray = PictureMeasure.view_marks({"HAS_DYNAMIC_LIGHT": true, "HAS_ADDITIVE_EFFECT": true, "EYE": Vector3.ONE})
	assert_eq(marks, PackedStringArray(["has a dynamic light", "has an additive effect"]))
	assert_eq(PictureMeasure.view_marks({"HAS_DYNAMIC_LIGHT": false}), PackedStringArray())
	assert_eq(PictureMeasure.view_marks({}), PackedStringArray())

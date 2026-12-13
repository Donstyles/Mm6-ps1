## Period rendering story 019 (ADR-0002 Validation 25, Decision 7 "Never darker than the shadow
## tone"): the measuring half of the shadow-tone bound, on pictures made in memory, so it runs
## headless. `PictureMeasure.to_light()` and `to_display()` are each other's inverse (the sRGB curve);
## `pass_sum_shortfall()` is Decision 7's worked figure (about 5.5 in 255 at `shadow_keep` 0.30 and
## 8.2 at 0.12); `keep_line()` finds the worst pixel under `to_display(keep x to_light(reference))`,
## takes a pass as the difference of two pictures, and reports a clipped pixel instead of judging it.
## Boundary values are the record's own figures, where the exact number is the point.
extends "res://tests/support/test_case.gd"

const W: int = 12
const H: int = 8
## A grey well clear of the dark end and of 255.
const GREY: int = 180
const KEEP: Vector3 = Vector3(0.30, 0.32, 0.36)


# A picture of one colour, in 8-bit steps.
func _flat(r: int, g: int, b: int) -> Image:
	var image: Image = Image.create(W, H, false, Image.FORMAT_RGBA8)
	image.fill(Color8(r, g, b))
	return image


# The picture that sits exactly on the line over `reference` (each channel rounded to 8 bits).
func _on_line(reference: Image, keep: Vector3) -> Image:
	var image: Image = Image.create(W, H, false, Image.FORMAT_RGBA8)
	for y: int in H:
		for x: int in W:
			var c: Color = reference.get_pixel(x, y)
			var r: int = roundi(PictureMeasure.to_display(keep.x * PictureMeasure.to_light(c.r)) * 255.0)
			var g: int = roundi(PictureMeasure.to_display(keep.y * PictureMeasure.to_light(c.g)) * 255.0)
			var b: int = roundi(PictureMeasure.to_display(keep.z * PictureMeasure.to_light(c.b)) * 255.0)
			image.set_pixel(x, y, Color8(r, g, b))
	return image


func _darken(image: Image, at: Vector2i, channel: int, steps: int) -> void:
	var c: Color = image.get_pixelv(at)
	var rgb: Array[int] = [c.r8, c.g8, c.b8]
	rgb[channel] = maxi(rgb[channel] - steps, 0)
	image.set_pixelv(at, Color8(rgb[0], rgb[1], rgb[2]))


func test_to_display_undoes_to_light_across_the_range() -> void:
	for step: int in [0, 3, 10, 11, 64, 128, 200, 255]:
		var c: float = float(step) / 255.0
		assert_almost_eq(PictureMeasure.to_display(PictureMeasure.to_light(c)), c, 0.0001, "step %d" % step)


func test_to_light_is_the_srgb_curve_at_mid_grey() -> void:
	assert_almost_eq(PictureMeasure.to_light(0.5), 0.21404, 0.0001)
	assert_almost_eq(PictureMeasure.to_light(0.02), 0.02 / 12.92, 0.000001)


func test_to_display_of_negative_light_is_black() -> void:
	assert_eq(PictureMeasure.to_display(-0.1), 0.0)


func test_pass_sum_shortfall_at_keep_030_is_about_5_5_in_255() -> void:
	assert_almost_eq(PictureMeasure.pass_sum_shortfall(0.30), 5.54, 0.05)


func test_pass_sum_shortfall_at_keep_012_is_about_8_2_in_255() -> void:
	assert_almost_eq(PictureMeasure.pass_sum_shortfall(0.12), 8.23, 0.05)


func test_pass_sum_shortfall_at_keep_1_is_0() -> void:
	assert_almost_eq(PictureMeasure.pass_sum_shortfall(1.0), 0.0, 0.0001)


func test_keep_line_on_the_line_is_within_half_a_step() -> void:
	var reference: Image = _flat(GREY, GREY - 20, GREY - 40)
	var found: Dictionary = PictureMeasure.keep_line(_on_line(reference, KEEP), null, reference, null, KEEP, null)
	assert_le(found["worst"], 0.5, "worst %.2f" % found["worst"])
	assert_eq(found["judged"], W * H)
	assert_eq(found["clipped"], 0)


func test_keep_line_names_a_planted_dark_pixel_and_its_channel() -> void:
	var reference: Image = _flat(GREY, GREY, GREY)
	var drawn: Image = _on_line(reference, KEEP)
	_darken(drawn, Vector2i(7, 3), 1, 6)
	var found: Dictionary = PictureMeasure.keep_line(drawn, null, reference, null, KEEP, null)
	assert_almost_eq(found["worst"], 6.0, 0.5)
	assert_eq(found["worst_at"], Vector2i(7, 3))
	assert_eq(found["worst_channel"], 1)
	assert_eq(found["worst_drawn"], _on_line(reference, KEEP).get_pixel(7, 3).g8 - 6)
	var by: Vector3 = found["worst_by_channel"]
	assert_almost_eq(by.y, 6.0, 0.5)
	assert_le(by.x, 0.5, "red was not darkened: worst %.2f" % by.x)


func test_keep_line_reports_a_clipped_pixel_and_does_not_judge_it() -> void:
	var reference: Image = _flat(GREY, GREY, GREY)
	var drawn: Image = _on_line(reference, KEEP)
	reference.set_pixel(2, 2, Color8(255, GREY, GREY))
	_darken(drawn, Vector2i(2, 2), 2, 40)
	var found: Dictionary = PictureMeasure.keep_line(drawn, null, reference, null, KEEP, reference)
	assert_eq(found["clipped"], 1)
	assert_eq(found["judged"], W * H - 1)
	assert_le(found["worst"], 1.0, "the clipped pixel was judged: worst %.2f" % found["worst"])


func test_keep_line_takes_a_pass_as_the_difference_of_two_pictures() -> void:
	# The pass under judgement adds 100 steps over a base of 60; drawn adds 50 steps over the same base.
	var base: Image = _flat(60, 60, 60)
	var whole: Image = _flat(160, 160, 160)
	var pass_line: float = PictureMeasure.to_display(KEEP.x * PictureMeasure.to_light(100.0 / 255.0)) * 255.0
	var drawn_whole: Image = _flat(60 + roundi(pass_line) - 4, 60 + 60, 60 + 60)
	var found: Dictionary = PictureMeasure.keep_line(drawn_whole, base, whole, base, KEEP, whole)
	assert_almost_eq(found["worst"], 4.0, 0.5)
	assert_eq(found["worst_channel"], 0)
	assert_eq(found["worst_drawn"], roundi(pass_line) - 4)

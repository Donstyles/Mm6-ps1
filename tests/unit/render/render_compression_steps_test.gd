## Period rendering story 036 (ADR-0020 Decision 10; ADR-0002 amendment 2026-12-14, third, Textures):
## the compression steps as pure rules. Past a place's budget the steps are taken in the art director's
## order, least seen texel first, and only past it; each step takes only its own kinds; figure sheets,
## the sky, interface pictures and prop sheets are taken by none; DXT1 reaches only far-mass tiles with
## no cut-out. A step whose texture's mean moves more than 1 percent of a channel's range is refused
## naming the texture, and a refused step stops the plan (the place goes back to fewer textures).
## Sizes are the engine's, block by block (ADR-0020 V5's figures). The pictures are
## `tests/picture/render_compression_steps_picture.gd`'s.
extends "res://tests/support/test_case.gd"

const MIB: int = 1024 * 1024
## ADR-0020 V5: a 512 px RGBA texture with mipmaps, as the engine held it in 4.7.2.
const V5_LOSSLESS: int = 1398100
const V5_BPTC: int = 349552
const V5_DXT1: int = 174776
const SIDE: int = 512
const GREY: Color = Color8(100, 100, 100, 255)


## A texture row as the plan reads it: name, kind, cut-out, side (square, RGBA8 with mipmaps).
func _row(name: String, kind: StringName, cutout: bool = false) -> Dictionary:
	return {"name": name, "kind": kind, "cutout": cutout, "width": SIDE, "height": SIDE,
			"bytes": CompressionSteps.lossless_bytes(SIDE, SIDE)}


## One of each kind a place holds (the far-mass pair: one plain, one with a cut-out).
func _place() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	rows.append(_row("far_plain", &"far_mass"))
	rows.append(_row("far_cut", &"far_mass", true))
	for kind: StringName in [&"ground", &"rock", &"masonry", &"bark", &"dressed_feature"]:
		rows.append(_row(String(kind), kind))
	rows.append(_row("leaves", &"foliage_atlas", true))
	for kind: StringName in [&"prop_sheet", &"figure_sheet", &"sky", &"interface"]:
		rows.append(_row(String(kind), kind))
	return rows


func _total(rows: Array[Dictionary]) -> int:
	var sum: int = 0
	for row: Dictionary in rows:
		sum += int(row["bytes"])
	return sum


func _flat(colour: Color) -> Image:
	var image: Image = Image.create_empty(16, 16, true, Image.FORMAT_RGBA8)
	image.fill(colour)
	return image


func test_sizes_are_the_engines_block_by_block() -> void:
	assert_eq(CompressionSteps.lossless_bytes(SIDE, SIDE), V5_LOSSLESS, "512 px RGBA8 with mipmaps (V5)")
	assert_eq(CompressionSteps.bytes_at(1, SIDE, SIDE), V5_BPTC, "BPTC, one quarter (V5)")
	assert_eq(CompressionSteps.bytes_at(4, SIDE, SIDE), V5_DXT1, "DXT1, one eighth (V5)")


func test_each_step_has_its_format_and_import_settings() -> void:
	for step: int in [1, 2, 3]:
		assert_eq(CompressionSteps.format_of(step), Image.FORMAT_BPTC_RGBA, "step %d is BPTC" % step)
		assert_eq(CompressionSteps.import_params(step), {"compress/mode": 2, "compress/high_quality": true}, "step %d imports VRAM compressed, high quality" % step)
	assert_eq(CompressionSteps.format_of(4), Image.FORMAT_DXT1, "step 4 is DXT1")
	assert_eq(CompressionSteps.import_params(4), {"compress/mode": 2, "compress/high_quality": false}, "step 4 imports VRAM compressed, not high quality")


func test_each_step_takes_only_its_own_kinds() -> void:
	assert_true(CompressionSteps.takes(1, &"far_mass", false), "step 1: far mass")
	assert_true(CompressionSteps.takes(1, &"far_mass", true), "step 1: far mass with a cut-out too")
	assert_false(CompressionSteps.takes(1, &"ground", false), "step 1 leaves ground")
	for kind: StringName in [&"ground", &"rock", &"masonry", &"bark", &"dressed_feature"]:
		assert_true(CompressionSteps.takes(2, kind, false), "step 2: %s" % kind)
	assert_false(CompressionSteps.takes(2, &"foliage_atlas", true), "step 2 leaves foliage")
	assert_false(CompressionSteps.takes(3, &"foliage_atlas", true), "step 3 is refused for cut-out foliage atlases (story 036b lead ruling 1)")
	assert_true(CompressionSteps.takes(4, &"far_mass", false), "step 4: far mass with no cut-out")
	assert_false(CompressionSteps.takes(4, &"far_mass", true), "step 4 never takes a cut-out")


func test_no_step_takes_figures_sky_interface_or_prop_sheets() -> void:
	for kind: StringName in [&"figure_sheet", &"sky", &"interface", &"prop_sheet"]:
		for step: int in range(1, CompressionSteps.STEPS + 1):
			for cutout: bool in [false, true]:
				assert_false(CompressionSteps.takes(step, kind, cutout), "step %d leaves %s" % [step, kind])


func test_dxt1_never_reaches_a_near_tile_a_cutout_or_a_figure() -> void:
	for kind: StringName in [&"ground", &"rock", &"masonry", &"bark", &"dressed_feature", &"foliage_atlas", &"figure_sheet"]:
		for cutout: bool in [false, true]:
			for step: int in range(1, CompressionSteps.STEPS + 1):
				if CompressionSteps.format_of(step) == Image.FORMAT_DXT1:
					assert_false(CompressionSteps.takes(step, kind, cutout), "DXT1 leaves %s" % kind)


func test_under_the_budget_nothing_is_compressed() -> void:
	# Arrange
	var rows: Array[Dictionary] = _place()
	# Act
	var plan: Dictionary = CompressionSteps.plan(rows, _total(rows))
	# Assert
	assert_eq(plan["steps"], 0, "no step at the budget")
	assert_true(plan["fits"], "fits")
	assert_true((plan["compressed"] as Dictionary).is_empty(), "nothing compressed")


func test_just_past_the_budget_only_step_one_is_taken() -> void:
	var rows: Array[Dictionary] = _place()
	var plan: Dictionary = CompressionSteps.plan(rows, _total(rows) - 1)
	assert_eq(plan["steps"], 1, "step 1 alone")
	assert_eq(plan["compressed"], {"far_plain": 1, "far_cut": 1}, "the far-mass tiles, BPTC")
	assert_true(plan["fits"], "fits")
	assert_le(int(plan["total"]), _total(rows) - 1, "the total is within the budget")


func test_steps_are_taken_in_order_until_the_place_fits() -> void:
	# Arrange: a budget step 1 cannot reach but step 2 can.
	var rows: Array[Dictionary] = _place()
	var budget: int = _total(rows) - 3 * MIB
	# Act
	var plan: Dictionary = CompressionSteps.plan(rows, budget)
	# Assert
	assert_eq(plan["steps"], 2, "steps 1 and 2")
	var compressed: Dictionary = plan["compressed"]
	assert_eq(compressed.get("ground", 0), 2, "ground at step 2")
	assert_false(compressed.has("leaves"), "foliage not yet")
	assert_le(int(plan["total"]), budget, "within the budget")


func test_step_four_turns_only_plain_far_mass_to_dxt1() -> void:
	var rows: Array[Dictionary] = _place()
	var budget: int = _total(rows) - 8 * MIB
	var plan: Dictionary = CompressionSteps.plan(rows, budget)
	assert_eq(plan["steps"], 4, "all four steps")
	var compressed: Dictionary = plan["compressed"]
	assert_eq(compressed["far_plain"], 4, "plain far mass ends DXT1")
	assert_eq(compressed["far_cut"], 1, "far mass with a cut-out stays BPTC")
	assert_false(compressed.has("leaves"), "a cut-out foliage atlas stays lossless at every step (story 036b lead ruling 1)")
	for kind: String in ["prop_sheet", "figure_sheet", "sky", "interface"]:
		assert_false(compressed.has(kind), "%s stays lossless" % kind)


func test_past_every_step_the_place_does_not_fit() -> void:
	var rows: Array[Dictionary] = _place()
	var plan: Dictionary = CompressionSteps.plan(rows, 1)
	assert_eq(plan["steps"], 4, "every step taken")
	assert_false(plan["fits"], "still over: the place goes back to fewer textures")


func test_a_refused_step_stops_the_plan() -> void:
	var rows: Array[Dictionary] = _place()
	var plan: Dictionary = CompressionSteps.plan(rows, _total(rows) - 3 * MIB, PackedInt32Array([2]))
	assert_eq(plan["steps"], 1, "stops before the refused step")
	assert_eq(plan["refused"], 2, "names the refused step")
	assert_false(plan["fits"], "the place goes back to fewer textures")


func test_a_mean_within_one_percent_a_channel_passes() -> void:
	# Arrange: 2 in 255 is under 1 percent (2.55).
	var lossless: Image = _flat(GREY)
	var compressed: Image = _flat(Color8(102, 98, 100, 255))
	# Act
	var verdict: Dictionary = CompressionSteps.judge_means("res://t/ground.png", 2, lossless, compressed)
	# Assert
	assert_true(verdict["passed"], verdict["line"])
	assert_almost_eq((verdict["shifts"] as PackedFloat64Array)[0], 2.0, 0.001, "red moved 2")


func test_a_mean_past_one_percent_refuses_the_step_naming_the_texture() -> void:
	var verdict: Dictionary = CompressionSteps.judge_means("res://t/ground.png", 2, _flat(GREY), _flat(Color8(100, 100, 103, 255)))
	assert_false(verdict["passed"], "3 in 255 is past 1 percent")
	assert_true(String(verdict["line"]).contains("res://t/ground.png"), "names the texture: %s" % verdict["line"])
	assert_true(String(verdict["line"]).contains("step 2"), "names the step: %s" % verdict["line"])
	assert_true(String(verdict["line"]).contains("B"), "names the channel: %s" % verdict["line"])


func test_alpha_is_a_channel_too() -> void:
	var verdict: Dictionary = CompressionSteps.judge_means("leaves.png", 3, _flat(GREY), _flat(Color8(100, 100, 100, 240)))
	assert_false(verdict["passed"], "alpha moved 15")


func test_the_mean_reads_a_block_compressed_image_as_its_texels() -> void:
	# Arrange: a flat colour survives BPTC within a step.
	var compressed: Image = _flat(GREY)
	compressed.compress(Image.COMPRESS_BPTC)
	# Act
	var means: PackedFloat64Array = CompressionSteps.channel_means(compressed)
	# Assert
	assert_eq(compressed.get_format(), Image.FORMAT_BPTC_RGBA, "compressed")
	for k: int in 3:
		assert_almost_eq(means[k], 100.0, 1.0, "channel %d" % k)


func test_a_place_that_takes_a_step_needs_the_bptc_import_setting() -> void:
	assert_eq(CompressionSteps.setting_problem(0, false), "", "no step, no need")
	assert_eq(CompressionSteps.setting_problem(2, true), "", "set")
	assert_true(CompressionSteps.setting_problem(1, false).contains(CompressionSteps.SETTING), "names the setting")


# --- Story 036b: views judged over the surface's own pixels; far masses at 30 percent haze; transparent
# texels out of the block-edge contrast ---------------------------------------------------------------

## A 10 by 10 picture: the left `covered_columns` columns opaque `surface`, the rest transparent black.
func _picture(covered_columns: int, surface: Color) -> Image:
	var image: Image = Image.create_empty(10, 10, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.fill_rect(Rect2i(0, 0, covered_columns, 10), surface)
	return image


func test_a_view_is_measured_only_over_the_pixels_the_surface_covers() -> void:
	# Arrange: half the frame covered; the covered half 4 steps off in each colour channel.
	var lossless: Image = _picture(5, Color8(100, 100, 100, 255))
	var compressed: Image = _picture(5, Color8(104, 104, 104, 255))
	# Act
	var figures: Dictionary = CompressionSteps.compare_covered(lossless, compressed, 12)
	# Assert: over the frame the mean would be 2.0; over the surface it is 4.0.
	assert_eq(figures["covered"], 50, "the covered pixel count")
	assert_almost_eq(figures["mean"], 4.0, 0.0001, "the mean over the covered pixels")
	assert_almost_eq(figures["share_over"], 0.0, 0.0001, "none off by more than 12")


func test_a_pixel_covered_in_either_picture_is_measured() -> void:
	# Arrange: the compressed picture covers one column more (a cut-out edge that moved).
	var lossless: Image = _picture(5, Color8(100, 100, 100, 255))
	var compressed: Image = _picture(6, Color8(100, 100, 100, 255))
	# Act
	var figures: Dictionary = CompressionSteps.compare_covered(lossless, compressed, 12)
	# Assert: 60 covered; the 10 flipped pixels are 100 off.
	assert_eq(figures["covered"], 60, "covered in either picture")
	assert_almost_eq(figures["share_over"], 10.0 / 60.0, 0.0001, "the flipped pixels are off by more than 12")
	assert_almost_eq(figures["mean"], 10.0 * 100.0 / 60.0, 0.0001, "their difference counts in the mean")


func test_the_share_off_counts_covered_pixels_over_the_step_limit() -> void:
	# Arrange: one covered pixel 20 off in red.
	var lossless: Image = _picture(5, Color8(100, 100, 100, 255))
	var compressed: Image = _picture(5, Color8(100, 100, 100, 255))
	compressed.set_pixel(0, 0, Color8(120, 100, 100, 255))
	# Act
	var figures: Dictionary = CompressionSteps.compare_covered(lossless, compressed, 12)
	# Assert
	assert_almost_eq(figures["share_over"], 1.0 / 50.0, 0.0001, "one of 50")
	assert_eq(figures["worst_diff"], 20, "the worst pixel")


func test_a_picture_with_nothing_covered_measures_nothing() -> void:
	var figures: Dictionary = CompressionSteps.compare_covered(_picture(0, Color.WHITE), _picture(0, Color.WHITE), 12)
	assert_eq(figures["covered"], 0, "nothing covered")
	assert_almost_eq(figures["mean"], 0.0, 0.0001, "no mean")
	assert_almost_eq(figures["share_over"], 0.0, 0.0001, "no share")


## A 16 by 16 texture: the top half opaque and smooth (a ramp of 1 a texel), the bottom half alpha 0
## with hard steps at every 4-texel block seam.
func _half_transparent() -> Image:
	var image: Image = Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in 16:
		for x: int in 16:
			if y < 8:
				image.set_pixel(x, y, Color8(100 + x, 100 + x, 100 + x, 255))
			else:
				var block: int = (x / 4) * 60
				image.set_pixel(x, y, Color8(block, block, block, 0))
	return image


func test_transparent_texels_are_left_out_of_the_block_edge_contrast() -> void:
	# Arrange
	var texture: Image = _half_transparent()
	# Act
	var drawn_only: float = CompressionSteps.block_edge_contrast(texture, texture, 0.42)
	var every_texel: float = CompressionSteps.block_edge_contrast(texture, texture, 0.0)
	# Assert: the opaque ramp alone has seams like any other step (1); the hidden blocks raise it.
	assert_almost_eq(drawn_only, 1.0, 0.0001, "only the drawn texels")
	assert_ge(every_texel, 2.0, "with the transparent blocks counted the contrast is %.3f" % every_texel)


func test_the_transparent_texels_are_read_from_the_lossless_alpha() -> void:
	# Arrange: the compressed texture's alpha says opaque everywhere; the lossless one's does not.
	var lossless: Image = _half_transparent()
	var compressed: Image = lossless.duplicate() as Image
	for y: int in range(8, 16):
		for x: int in 16:
			var c: Color = compressed.get_pixel(x, y)
			compressed.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
	# Act
	var contrast: float = CompressionSteps.block_edge_contrast(compressed, lossless, 0.42)
	# Assert
	assert_almost_eq(contrast, 1.0, 0.0001, "the same texels are left out of both pictures")


func test_the_far_mass_haze_reach_gives_30_percent_at_100_metres() -> void:
	# Arrange
	for curve: float in [1.0, 1.15, 0.8]:
		# Act
		var reach: float = CompressionSteps.far_mass_haze_reach(curve)
		# Assert
		assert_almost_eq(HazeFormulas.haze_amount(CompressionSteps.FAR_MASS_NEAREST, reach, curve, 0.92, 0.0), CompressionSteps.FAR_MASS_HAZE_LEAST, 0.0001, "curve %.2f" % curve)
	assert_almost_eq(CompressionSteps.FAR_MASS_NEAREST, 100.0, 0.0001, "ADR-0020: more than 100 m from any path")
	assert_almost_eq(CompressionSteps.FAR_MASS_HAZE_LEAST, 0.30, 0.0001, "ADR-0020: under at least 30 percent haze")


func test_step_three_is_refused_for_cut_out_foliage_atlases_and_says_why() -> void:
	# Arrange and act
	var why: String = CompressionSteps.refusal(3, &"foliage_atlas", true)
	# Assert: a named refusal, with its reason; no other step or kind is refused by it.
	assert_ne(why, "", "step 3 is refused for a cut-out foliage atlas")
	assert_true(why.contains("036b"), "the refusal names its ruling: %s" % why)
	assert_eq(CompressionSteps.refusal(2, &"ground", false), "", "step 2 on ground is not refused")
	assert_eq(CompressionSteps.refusal(1, &"far_mass", true), "", "step 1 on a far mass is not refused")
	for step: int in range(1, CompressionSteps.STEPS + 1):
		assert_false(CompressionSteps.takes(step, &"foliage_atlas", true), "step %d leaves a cut-out foliage atlas lossless" % step)


# Story 036c (036b lead ruling 5): a place whose haze at 100 m is under FAR_MASS_HAZE_LEAST takes no
# step 4. A manifest with `most` as its haze's top and a 1 m reach: by 100 m the near curve is at
# `most`, so the haze at 100 m is `most` exactly (under the knee, no climb).
func _manifest_hazed(most: float) -> PlaceManifest:
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.haze = HazeFigures.new()
	manifest.haze.reach = 1.0
	manifest.haze.curve = 1.0
	manifest.haze.most = most
	return manifest


func test_haze_at_100_metres_is_the_manifests_curve_there() -> void:
	# Arrange
	var manifest: PlaceManifest = _manifest_hazed(0.92)
	manifest.haze.reach = 250.0
	manifest.haze.curve = 0.8
	manifest.far_far = 5500.0
	# Act
	var haze: float = CompressionSteps.haze_at_nearest(manifest, 1000.0)
	# Assert
	assert_almost_eq(haze, HazeFormulas.haze_amount(100.0, 250.0, 0.8, 0.92, 5500.0), 0.000001)
	assert_eq(CompressionSteps.haze_at_nearest(null, 1000.0), 0.0, "no manifest: no haze")
	assert_eq(CompressionSteps.haze_at_nearest(PlaceManifest.new(), 1000.0), 0.0, "no haze figures: no haze")


func test_clear_air_place_refuses_step_four_naming_the_haze_at_100_metres() -> void:
	# Arrange
	var haze: float = CompressionSteps.haze_at_nearest(_manifest_hazed(0.12), 1000.0)
	# Act
	var why: String = CompressionSteps.step_4_refusal(&"clear_overlook", haze)
	var refused: PackedInt32Array = CompressionSteps.place_refused_steps(&"clear_overlook", haze)
	# Assert
	assert_ne(why, "", "step 4 is refused under 30 percent haze")
	assert_true(why.contains("clear_overlook"), "names the place: %s" % why)
	assert_true(why.contains("0.1200"), "names the haze at 100 m: %s" % why)
	assert_true(why.contains("100 m"), "says where the haze is read: %s" % why)
	assert_eq(refused, PackedInt32Array([4]), "step 4, and only it, is refused")


func test_clear_air_place_plan_leaves_far_mass_out_of_dxt1() -> void:
	# Arrange: a budget only step 4 could meet.
	var rows: Array[Dictionary] = _place()
	var refused: PackedInt32Array = CompressionSteps.place_refused_steps(&"clear_overlook",
			CompressionSteps.haze_at_nearest(_manifest_hazed(0.0), 1000.0))
	var after_three: int = CompressionSteps.plan(rows, 0, PackedInt32Array([4]))["total"]
	# Act
	var plan: Dictionary = CompressionSteps.plan(rows, after_three - 1, refused)
	# Assert
	assert_eq(plan["refused"], 4, "the plan stops at step 4")
	assert_eq(plan["steps"], 3, "steps 1 to 3 stand")
	assert_ne(plan["compressed"].get("far_plain", 0), 4, "the plain far mass is not DXT1")
	assert_false(plan["fits"], "the place goes back to fewer textures")


func test_haze_of_exactly_30_percent_still_takes_step_four() -> void:
	# Arrange
	var haze: float = CompressionSteps.haze_at_nearest(_manifest_hazed(0.30), 1000.0)
	var rows: Array[Dictionary] = _place()
	# Act
	var refused: PackedInt32Array = CompressionSteps.place_refused_steps(&"misty_gorge", haze)
	var plan: Dictionary = CompressionSteps.plan(rows, 0, refused)
	# Assert
	assert_eq(haze, 0.30, "the manifest gives 0.30 at 100 m exactly")
	assert_eq(CompressionSteps.step_4_refusal(&"misty_gorge", haze), "", "0.30 is not under 0.30")
	assert_eq(CompressionSteps.step_4_refusal(&"misty_gorge", 0.65), "", "more haze takes step 4")
	assert_eq(refused.size(), 0, "nothing refused")
	assert_eq(plan["steps"], 4, "step 4 is taken")
	assert_eq(plan["compressed"]["far_plain"], 4, "the plain far mass is DXT1")

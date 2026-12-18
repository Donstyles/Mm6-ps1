## Place pipeline story 039 (lead rulings 1, 3, 4, 5 and 7): `PlaceBudgets` judges a place's worst
## view against the draw call and primitive ceilings naming the place, the eye and the count, and
## its estimated held memory against the held and texture ceilings naming the largest files. Every
## case here is over lists made in the test: no file is read.
extends "res://tests/support/test_case.gd"

## The story's own ceilings (ADR-0013 Decisions 5, 6 and 12), as the knobs' object holds them.
const KNOBS: Dictionary = {"draw_calls_max": 1000, "primitives_max": 300000, "held_mb_max": 512,
		"texture_mb_max": 256, "load_seconds_max": 5.0, "largest_files_named": 3}
const MB: int = 1048576
const PLACE: String = "a_place"
const EYE: String = "7 (seeded, at (1.00, 2.00, 3.00))"
const OTHER_EYE: String = "9 (seeded, at (4.00, 5.00, 6.00))"


func _budgets() -> PlaceBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceBudgets = PlaceBudgets.from_dict(KNOBS, problems)
	assert_eq(problems, PackedStringArray(), "the knobs read")
	return budgets


func test_the_knobs_read_into_the_five_ceilings() -> void:
	# Act
	var budgets: PlaceBudgets = _budgets()
	# Assert
	assert_eq(budgets.draw_calls_max, 1000)
	assert_eq(budgets.primitives_max, 300000)
	assert_eq(budgets.held_mb_max, 512.0)
	assert_eq(budgets.texture_mb_max, 256.0)
	assert_eq(budgets.load_seconds_max, 5.0)
	assert_eq(budgets.largest_files_named, 3)


func test_a_missing_knob_and_a_knob_not_above_zero_are_each_named_and_no_budgets_made() -> void:
	# Arrange
	var knobs: Dictionary = KNOBS.duplicate()
	knobs.erase("primitives_max")
	knobs["held_mb_max"] = 0
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var budgets: PlaceBudgets = PlaceBudgets.from_dict(knobs, problems)
	# Assert
	assert_null(budgets)
	assert_eq(problems, PackedStringArray(["place_budgets: 'primitives_max' is missing or not a number",
			"place_budgets: 'held_mb_max' must be above 0 (it is 0)"]))


func test_a_view_at_both_ceilings_passes() -> void:
	assert_eq(_budgets().judge_counts(PLACE, EYE, 1000, OTHER_EYE, 300000), PackedStringArray())


func test_a_view_one_draw_call_over_fails_naming_the_place_the_eye_and_the_count() -> void:
	assert_eq(_budgets().judge_counts(PLACE, EYE, 1001, OTHER_EYE, 300000), PackedStringArray([
			"a_place: eye 7 (seeded, at (1.00, 2.00, 3.00)) draws 1001 draw calls, over 1000"]))


func test_a_view_one_primitive_over_fails_naming_the_place_its_own_eye_and_the_count() -> void:
	assert_eq(_budgets().judge_counts(PLACE, EYE, 1000, OTHER_EYE, 300001), PackedStringArray([
			"a_place: eye 9 (seeded, at (4.00, 5.00, 6.00)) draws 300001 primitives, over 300000"]))


func test_a_view_over_both_fails_twice() -> void:
	assert_eq(_budgets().judge_counts(PLACE, EYE, 2000, OTHER_EYE, 400000).size(), 2)


func test_a_texture_is_four_bytes_a_texel_and_a_third_more_rounded_up() -> void:
	assert_eq(PlaceBudgets.texture_bytes(128, 128), 87382, "65,536 bytes and 21,845.33 of mipmaps")
	assert_eq(PlaceBudgets.texture_bytes(3, 1), 16)
	assert_eq(PlaceBudgets.texture_bytes(0, 64), 0)


func test_the_estimate_sums_all_entries_the_textures_apart_and_keeps_the_three_largest_first() -> void:
	# Arrange
	var entries: Array[Dictionary] = [PlaceBudgets.entry("a.scn", 10), PlaceBudgets.entry("b.png", 40, true),
			PlaceBudgets.entry("c.res", 30), PlaceBudgets.entry("d.png", 5, true), PlaceBudgets.entry("e.res", 30)]
	# Act
	var sums: Dictionary = _budgets().estimate(entries)
	# Assert
	assert_eq(sums["held_bytes"], 115)
	assert_eq(sums["texture_bytes"], 45)
	var names: PackedStringArray = PackedStringArray()
	for item: Dictionary in sums["largest"]:
		names.append(item["path"])
	assert_eq(names, PackedStringArray(["b.png", "c.res", "e.res"]), "largest first, a tie in the order given")


func test_a_place_at_both_memory_ceilings_passes() -> void:
	# Arrange
	var entries: Array[Dictionary] = [PlaceBudgets.entry("cells.scn", 256 * MB), PlaceBudgets.entry("t.png", 256 * MB, true)]
	# Act and assert
	assert_eq(_budgets().judge_memory(PLACE, entries), PackedStringArray())


func test_a_place_one_byte_over_held_fails_naming_the_three_largest_files() -> void:
	# Arrange
	var entries: Array[Dictionary] = [PlaceBudgets.entry("small.res", MB), PlaceBudgets.entry("cell_0_0.scn", 300 * MB + 1),
			PlaceBudgets.entry("far.scn", 111 * MB), PlaceBudgets.entry("nav.res", 100 * MB)]
	# Act
	var lines: PackedStringArray = _budgets().judge_memory(PLACE, entries)
	# Assert
	assert_eq(lines, PackedStringArray([
			"a_place: holds an estimated 512.0 MB, over 512 MB; the largest files: cell_0_0.scn (300.0 MB), far.scn (111.0 MB), nav.res (100.0 MB)"]))


func test_a_place_over_the_texture_ceiling_alone_fails_on_textures_naming_the_largest() -> void:
	# Arrange
	var entries: Array[Dictionary] = [PlaceBudgets.entry("wall.png", 200 * MB, true), PlaceBudgets.entry("roof.png", 57 * MB, true),
			PlaceBudgets.entry("cell.scn", MB)]
	# Act
	var lines: PackedStringArray = _budgets().judge_memory(PLACE, entries)
	# Assert
	assert_eq(lines, PackedStringArray([
			"a_place: holds an estimated 257.0 MB of textures, over 256 MB; the largest files: wall.png (200.0 MB), roof.png (57.0 MB), cell.scn (1.0 MB)"]))


func test_the_manifest_names_its_own_file_each_cells_files_the_sky_and_the_far_scene_once_each() -> void:
	# Arrange
	var manifest: PlaceManifest = PlaceManifest.new()
	var cell: PlaceCell = PlaceCell.new()
	cell.scene_path = "p/cell_0_0.scn"
	var chunk: CellChunk = CellChunk.new()
	chunk.path = "p/cell_0_0_c0.res"
	cell.chunks = [chunk] as Array[CellChunk]
	cell.nav_paths = PackedStringArray(["p/nav_small.res", "", "p/nav_small.res"])
	manifest.cells = [cell] as Array[PlaceCell]
	manifest.sky_path = "p/sky.scn"
	manifest.far_path = "p/far.scn"
	# Act
	var paths: PackedStringArray = PlaceBudgets.manifest_paths(manifest, "p/manifest.res")
	# Assert
	assert_eq(paths, PackedStringArray(["p/manifest.res", "p/cell_0_0.scn", "p/cell_0_0_c0.res", "p/nav_small.res",
			"p/sky.scn", "p/far.scn"]))


func test_a_texture_on_a_mesh_material_is_one_entry_however_many_meshes_use_it() -> void:
	# Arrange
	var texture: ImageTexture = ImageTexture.create_from_image(Image.create(128, 64, false, Image.FORMAT_RGBA8))
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = texture
	var holder: Node3D = BudgetFixtures.many_meshes(2)
	for child: Node in holder.get_children():
		(child as MeshInstance3D).material_override = material
	# Act
	var entries: Array[Dictionary] = PlaceBudgets.texture_entries(holder)
	holder.free()
	# Assert
	assert_eq(entries.size(), 1)
	assert_eq(entries[0]["bytes"], 43691, "128 by 64 texels, 4 bytes each, a third more")
	assert_true(entries[0]["texture"], "it counts as a texture")


func test_the_load_line_is_advisory_and_says_within_or_over() -> void:
	assert_eq(_budgets().load_line(1.26), "advisory: 1.26 s against 5 s (within)")
	assert_eq(_budgets().load_line(6.0), "advisory: 6.00 s against 5 s (over; a time never blocks)")


func test_the_report_line_gives_the_worst_counts_their_eyes_the_far_figures_the_memory_and_the_load() -> void:
	# Arrange
	var worst: Dictionary = {"calls": 412, "calls_eye": EYE, "primitives": 51234, "primitives_eye": OTHER_EYE,
			"far_calls": 7, "far_primitives": 2048}
	var entries: Array[Dictionary] = [PlaceBudgets.entry("cell.scn", 3 * MB), PlaceBudgets.entry("t.png", MB, true)]
	# Act
	var line: String = _budgets().report_line(PLACE, worst, entries, 1.5)
	# Assert
	assert_eq(line, "a_place | worst draw calls 412 of 1000 at eye %s | worst primitives 51234 of 300000 at eye %s | far scene 7 draw calls, 2048 primitives | held 4.0 of 512 MB | textures 1.0 of 256 MB | load advisory: 1.50 s against 5 s (within)" % [EYE, OTHER_EYE])

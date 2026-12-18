## Place pipeline story 038, the far layer (lead rulings 2 and 3; acceptance criterion 1): four
## layers each step paler than the nearer by `layer_step` and stay within 600 triangles; layers too
## close to step are refused naming both; a layer over the budget is named; every triangle faces
## the eye and stands at the layer's distance; the top line is the seed's and the profile's own.
## The landmark criteria (2 to 4) are not built yet and have no test here.
extends "res://tests/support/test_case.gd"

## The story's own figures: the exact numbers are the point.
const LAYER_STEP: float = 6.0
const TRIANGLES_MAX: int = 600
const COLUMNS: int = 96
## The fixture: an eye, and four layers as the proving ground declares them.
const EYE: Vector3 = Vector3(14.0, 2.0, 32.0)
const LAYERS: Array[Array] = [[&"one", &"ridge", 150.0, 44.0], [&"two", &"mesa", 260.0, 84.0],
		[&"three", &"broken", 440.0, 150.0], [&"four", &"peaks", 620.0, 225.0]]
const PRESETS: PackedStringArray = ["brown_fog", "lilac_valley"]
const SEED: int = 38
const EPS: float = 0.001


func test_four_layers_each_step_paler_than_the_nearer_by_layer_step_within_600_triangles() -> void:
	var knobs: Dictionary = _knobs()
	assert_eq(float(knobs["layer_step"]), LAYER_STEP, "layer_step is 6 in 255")
	assert_eq(int(knobs["far_layer_triangles_max"]), TRIANGLES_MAX)
	var layers: Array[PlaceKitFarLayer] = _layers(knobs, LAYERS)
	assert_eq(layers.size(), 4)
	for preset: String in PRESETS:
		var haze: HazeFigures = _haze(preset)
		assert_eq(PlaceKitFarLayer.step_lines(layers, haze, knobs), PackedStringArray(), "under %s" % preset)
		var before: float = -INF
		for layer: PlaceKitFarLayer in layers:
			assert_eq(layer.triangle_count(), 2 * COLUMNS, "one strip of two triangles a column")
			assert_true(layer.triangle_count() <= TRIANGLES_MAX)
			var now: float = layer.mean_luminance(PlaceKitFarLayer.tone_of(knobs), haze, float(knobs["haze_end"]))
			assert_true(now - before >= LAYER_STEP, "%s under %s: %.2f after %.2f" % [layer.layer_name, preset, now, before])
			before = now


func test_layers_too_close_to_step_are_refused_naming_both() -> void:
	var knobs: Dictionary = _knobs()
	var layers: Array[PlaceKitFarLayer] = _layers(knobs, [[&"far_one", &"ridge", 460.0, 150.0], [&"near_one", &"peaks", 440.0, 150.0]])
	var lines: PackedStringArray = PlaceKitFarLayer.step_lines(layers, _haze("brown_fog"), knobs)
	assert_eq(lines.size(), 1)
	if lines.size() == 1:
		assert_true(lines[0].begins_with("far layer 'far_one' (460 m) is ") and lines[0].contains("the nearer layer 'near_one' (440 m)")
				and lines[0].contains("layer_step"), lines[0])


func test_a_layer_over_the_triangle_budget_is_named_with_its_count() -> void:
	var knobs: Dictionary = _knobs()
	knobs["far_layer_columns"] = 301.0
	var lines: PackedStringArray = PlaceKitFarLayer.step_lines(_layers(knobs, [LAYERS[0]]), _haze("brown_fog"), knobs)
	assert_eq(lines, PackedStringArray(["far layer 'one': 602 triangles is over far_layer_triangles_max 600"]))


func test_every_triangle_faces_the_eye_and_stands_at_the_layers_distance_on_its_arc() -> void:
	var knobs: Dictionary = _knobs()
	for layer: PlaceKitFarLayer in _layers(knobs, LAYERS):
		var highest: float = -INF
		for i: int in range(0, layer.corners.size(), 3):
			var a: Vector3 = layer.corners[i]
			var facing: Vector3 = (layer.corners[i + 2] - a).cross(layer.corners[i + 1] - a)
			assert_true(facing.dot(EYE - a) > 0.0, "%s triangle %d faces the eye" % [layer.layer_name, i / 3])
			for k: int in 3:
				var corner: Vector3 = layer.corners[i + k]
				assert_almost_eq(Vector2(corner.x - EYE.x, corner.z - EYE.z).length(), layer.distance, EPS)
				var bearing: float = absf(atan2(corner.z - EYE.z, corner.x - EYE.x))
				assert_true(bearing <= deg_to_rad(0.5 * float(knobs["far_layer_arc_degrees"])) + EPS, "within the arc about east")
				highest = maxf(highest, corner.y - EYE.y)
		assert_true(highest <= layer.height + EPS and highest > 0.5 * layer.height, "%s tops out at %.1f of %.1f m"
				% [layer.layer_name, highest, layer.height])


func test_the_top_line_is_the_seeds_and_each_profile_draws_its_own() -> void:
	var knobs: Dictionary = _knobs()
	var rows: Dictionary = knobs["profiles"]
	assert_eq(rows.keys(), ["ridge", "peaks", "mesa", "broken"])
	var lines: Dictionary = {}
	for row_name: String in rows:
		var line: PackedFloat64Array = PlaceKitFarLayer.top_line(rows[row_name], COLUMNS, SEED)
		assert_eq(line, PlaceKitFarLayer.top_line(rows[row_name], COLUMNS, SEED), "%s: the same seed, the same line" % row_name)
		assert_ne(line, PlaceKitFarLayer.top_line(rows[row_name], COLUMNS, SEED + 1), "%s: another seed, another line" % row_name)
		assert_eq(line.size(), COLUMNS + 1)
		for share: float in line:
			assert_true(share >= float(rows[row_name]["floor"]) - EPS and share <= 1.0 + EPS)
		for other: String in lines:
			assert_ne(line, lines[other], "%s and %s differ" % [row_name, other])
		lines[row_name] = line
	var flat: int = 0
	for share: float in lines["mesa"]:
		flat += 1 if share >= 1.0 - EPS else 0
	assert_true(flat >= 4, "a mesa has a flat top (%d columns at full height)" % flat)


func test_an_unknown_profile_is_refused_naming_the_layer_and_the_profile() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var layer: PlaceKitFarLayer = PlaceKitFarLayer.build(&"odd", &"dunes", 200.0, 50.0, EYE, Vector3.RIGHT, SEED, _knobs(), problems)
	assert_null(layer)
	assert_eq(problems.size(), 1)
	if problems.size() == 1:
		assert_true(problems[0].begins_with("far layer 'odd': profile 'dunes' is not one of"), problems[0])


func _layers(knobs: Dictionary, rows: Array) -> Array[PlaceKitFarLayer]:
	var out: Array[PlaceKitFarLayer] = []
	var problems: PackedStringArray = PackedStringArray()
	for row: Array in rows:
		out.append(PlaceKitFarLayer.build(row[0], row[1], row[2], row[3], EYE, Vector3.RIGHT, SEED + out.size(), knobs, problems))
	assert_eq(problems, PackedStringArray())
	return out


func _knobs() -> Dictionary:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: Dictionary = PlaceKitFarLayer.read_knobs(PlaceKitFarLayer.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped far forms knobs read")
	return knobs


func _haze(preset_name: String) -> HazeFigures:
	var problems: PackedStringArray = PackedStringArray()
	var presets: PlaceHazePresets = PlaceHazePresets.read_file(PlaceHazePresets.FILE, problems)
	var preset: PlaceHazePresets.Preset = presets.preset(preset_name, problems) if presets != null else null
	if preset == null:
		fail("the shipped presets do not read: %s" % ", ".join(problems))
		return HazeFigures.new()
	return preset.figures

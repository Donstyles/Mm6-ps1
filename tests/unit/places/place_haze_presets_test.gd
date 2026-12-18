## Place pipeline story 037 (lead rulings 1, 2, 5 and 7): the haze preset reader. A whole preset
## reads into `HazeFigures` and the sky's figures; a missing, unknown, mistyped or out-of-range field
## is refused by name; an unknown preset is refused naming it and listing the known ones; and the
## sky-meets-haze warning stands at more than the gap, not at it.
extends "res://tests/support/test_case.gd"

const GAP_MAX: int = 12
const STEP: float = 1.0 / 255.0
const EXACT: float = 0.000001


func test_a_whole_preset_reads_every_figure() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var presets: PlaceHazePresets = PlaceHazePresets.from_dict(_file({"fog": _row(), "night": _row()}), problems)
	# Assert
	assert_eq(problems.size(), 0, "no problem: %s" % ", ".join(problems))
	assert_not_null(presets)
	if presets == null:
		return
	assert_eq(presets.names(), PackedStringArray(["fog", "night"]), "the names, sorted")
	var fog: PlaceHazePresets.Preset = presets.preset("fog", problems)
	assert_not_null(fog)
	if fog == null:
		return
	assert_eq(fog.name, "fog")
	assert_almost_eq(fog.figures.reach, 70.0, EXACT)
	assert_almost_eq(fog.figures.curve, 1.35, EXACT)
	assert_almost_eq(fog.figures.most, 0.96, EXACT)
	assert_eq(fog.figures.tone_span, Vector2(20.0, 260.0))
	assert_eq(fog.figures.near_colour, Color(0.42, 0.33, 0.24, 1.0))
	assert_eq(fog.figures.far_colour, Color(0.56, 0.46, 0.35, 1.0))
	assert_eq(fog.sky_horizon, Color(0.56, 0.46, 0.35, 1.0))
	assert_eq(fog.sky_zenith, Color(0.36, 0.3, 0.25, 1.0))
	assert_eq(fog.sky_texture, "sky_brown_fog")
	assert_eq(fog.sky_texture_path(), "res://assets/art/world/sky/sky_brown_fog.png")
	assert_almost_eq(fog.horizon_soft, 0.3, EXACT)


func test_an_unknown_preset_is_refused_by_name_with_the_known_ones() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var presets: PlaceHazePresets = PlaceHazePresets.from_dict(_file({"fog": _row(), "night": _row()}), problems)
	# Act
	var none: PlaceHazePresets.Preset = presets.preset("pea_soup", problems)
	# Assert
	assert_null(none, "an unknown preset answers null")
	assert_eq(problems.size(), 1, "one line: %s" % ", ".join(problems))
	if problems.size() == 1:
		assert_true(problems[0].contains("'pea_soup'"), "the line names the preset: %s" % problems[0])
		assert_true(problems[0].contains("fog, night"), "the line lists the known presets: %s" % problems[0])


func test_each_missing_field_is_refused_by_name() -> void:
	for field: String in PlaceHazePresets.FIELDS:
		# Arrange
		var row: Dictionary = _row()
		row.erase(field)
		var problems: PackedStringArray = PackedStringArray()
		# Act
		var presets: PlaceHazePresets = PlaceHazePresets.from_dict(_file({"fog": row}), problems)
		# Assert
		assert_null(presets, "a preset with no '%s' is refused" % field)
		assert_eq(problems.size(), 1, "one line for no '%s': %s" % [field, ", ".join(problems)])
		if problems.size() == 1:
			assert_true(problems[0].contains("'%s' is missing" % field) and problems[0].contains("'fog'"),
					"the line names the preset and the field: %s" % problems[0])


func test_a_wrong_value_is_refused_by_name() -> void:
	# Arrange: each a field, a wrong value and what it is.
	var cases: Array[Array] = [
		["reach", 0.0, "a reach of 0"], ["reach", "far", "a reach in words"],
		["curve", -1.0, "a curve under 0"], ["most", 1.5, "a most over 1"], ["most", -0.1, "a most under 0"],
		["tone_span", [260.0, 20.0], "a tone span the wrong way round"], ["tone_span", [20.0], "a tone span of one number"],
		["near_colour", [0.4, 0.3], "a colour of two numbers"], ["far_colour", [0.4, 0.3, 1.2], "a colour channel over 1"],
		["sky_horizon", "brown", "a colour in words"], ["sky_zenith", [0.4, -0.1, 0.2], "a colour channel under 0"],
		["sky_texture", "", "an empty sky picture name"], ["sky_texture", 3, "a sky picture that is a number"],
		["horizon_soft", 0.7, "a horizon_soft over the shader's range"],
		["horizon_soft", 0.0, "a horizon_soft under the shader's range"],
	]
	for case: Array in cases:
		var row: Dictionary = _row()
		row[case[0]] = case[1]
		var problems: PackedStringArray = PackedStringArray()
		# Act
		var presets: PlaceHazePresets = PlaceHazePresets.from_dict(_file({"fog": row}), problems)
		# Assert
		assert_null(presets, "%s is refused" % case[2])
		assert_eq(problems.size(), 1, "one line for %s: %s" % [case[2], ", ".join(problems)])
		if problems.size() == 1:
			assert_true(problems[0].contains("'%s'" % case[0]), "the line for %s names the field: %s" % [case[2], problems[0]])


func test_an_unknown_field_a_wrong_schema_and_no_presets_are_refused() -> void:
	# Arrange
	var extra: Dictionary = _row()
	extra["weather"] = "rain"
	var wrong_schema: Dictionary = _file({"fog": _row()})
	wrong_schema["schema"] = 2
	var cases: Array[Array] = [[_file({"fog": extra}), "'weather' is not a field"], [wrong_schema, "'schema'"],
			[{"schema": 1}, "'presets'"], [_file({}), "'presets'"], [_file({"fog": 3}), "'fog' is not an object"]]
	for case: Array in cases:
		var problems: PackedStringArray = PackedStringArray()
		# Act
		var presets: PlaceHazePresets = PlaceHazePresets.from_dict(case[0], problems)
		# Assert
		assert_null(presets, "refused: %s" % case[1])
		assert_eq(problems.size(), 1, "one line (%s): %s" % [case[1], ", ".join(problems)])
		if problems.size() == 1:
			assert_true(problems[0].contains(case[1]), "the line says %s: %s" % [case[1], problems[0]])


func test_the_sky_must_meet_the_haze_within_the_gap() -> void:
	# Arrange: the sky's horizon the gap and one step more from the far colour, in one channel.
	var at_gap: Dictionary = _row()
	at_gap["sky_horizon"] = [0.56, 0.46 + GAP_MAX * STEP, 0.35]
	var over_gap: Dictionary = _row()
	over_gap["sky_horizon"] = [0.56, 0.46, 0.35 - (GAP_MAX + 1) * STEP]
	var problems: PackedStringArray = PackedStringArray()
	var presets: PlaceHazePresets = PlaceHazePresets.from_dict(_file({"met": _row(), "at": at_gap, "over": over_gap}), problems)
	# Act
	var met: String = presets.preset("met", problems).sky_haze_warning(GAP_MAX)
	var at: String = presets.preset("at", problems).sky_haze_warning(GAP_MAX)
	var over: String = presets.preset("over", problems).sky_haze_warning(GAP_MAX)
	# Assert
	assert_eq(met, "", "a sky whose horizon is the far colour does not warn")
	assert_eq(at, "", "a gap of exactly the most does not warn")
	assert_almost_eq(presets.preset("over", problems).sky_haze_gap(), float(GAP_MAX + 1), 0.01, "the gap, in steps of 255")
	assert_true(over.contains("'over'") and over.contains("sky_haze_gap_max %d" % GAP_MAX),
			"a gap one step over warns, naming the preset and the knob: %s" % over)


func _file(presets: Dictionary) -> Dictionary:
	return {"schema": 1, "presets": presets}


func _row() -> Dictionary:
	return {"reach": 70.0, "curve": 1.35, "most": 0.96, "tone_span": [20.0, 260.0],
			"near_colour": [0.42, 0.33, 0.24], "far_colour": [0.56, 0.46, 0.35],
			"sky_horizon": [0.56, 0.46, 0.35], "sky_zenith": [0.36, 0.3, 0.25],
			"sky_texture": "sky_brown_fog", "horizon_soft": 0.3}

## Place pipeline story 025, lead ruling 4: a road may climb no steeper than the party can walk, so
## the shipped terrain knob `road_grade_max` (`place_terrain_knobs.json`) is at most Movement's
## shipped `max_slope` (`movement_tuning.json`), and the two cannot drift apart. Here because this
## folder is the one allowed to read `res://assets/`.
extends "res://tests/support/test_case.gd"

## Movement's tuning, which holds `max_slope`.
const MOVEMENT_FILE: String = "res://assets/data/movement/movement_tuning.json"


func test_the_shipped_road_grade_max_is_at_most_the_shipped_max_slope() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var terrain: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var movement: Variant = JSON.parse_string(FileAccess.get_file_as_string(MOVEMENT_FILE))
	# Act
	var knobs: Variant = (movement as Dictionary).get("knobs") if movement is Dictionary else null
	var max_slope: Variant = (knobs as Dictionary).get("max_slope") if knobs is Dictionary else null
	# Assert
	assert_eq(problems, PackedStringArray(), "the terrain knobs read")
	if not assert_not_null(terrain, "the terrain knobs load") or not assert_true(max_slope is float or max_slope is int,
			"movement_tuning.json has a number max_slope"):
		return
	assert_true(terrain.road_grade_max <= float(max_slope) + 1e-6, "road_grade_max %s is at most max_slope %s"
			% [terrain.road_grade_max, max_slope])
	assert_almost_eq(terrain.road_grade_max, 25.0, 1e-6, "road_grade_max starts at 25 degrees (the story)")

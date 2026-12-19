## Place pipeline story 058 (lead decision 3 of pass A): `bake_limit_seconds` is the default bake
## limit, and `place_run_knobs.json` may hold a `limits` table giving a named place its own. The
## reader (`PlaceBakeRun.knobs_from`, `limit_for`) is tested on dictionaries; no clock is read.
extends "res://tests/support/test_case.gd"

const DEFAULT_SECONDS: float = 180.0
const TOWN_SECONDS: float = 900.0
const TOWN: String = "hill_town"
const OTHER: String = "gate_court"


func test_a_place_in_the_limits_table_takes_its_own_limit_and_any_other_the_default() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: Dictionary = PlaceBakeRun.knobs_from(_top({TOWN: TOWN_SECONDS}), problems)
	assert_eq(problems, PackedStringArray())
	assert_eq(PlaceBakeRun.limit_for(knobs, TOWN), TOWN_SECONDS, "the named place's own limit")
	assert_eq(PlaceBakeRun.limit_for(knobs, OTHER), DEFAULT_SECONDS, "any other place takes the default")


func test_a_file_with_no_limits_table_gives_every_place_the_default() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var top: Dictionary = _top({})
	top.erase("limits")
	var knobs: Dictionary = PlaceBakeRun.knobs_from(top, problems)
	assert_eq(problems, PackedStringArray())
	assert_eq(PlaceBakeRun.limit_for(knobs, TOWN), DEFAULT_SECONDS)


func test_a_limit_of_0_or_a_table_that_is_no_object_is_refused_by_name() -> void:
	var zero: PackedStringArray = PackedStringArray()
	var not_table: PackedStringArray = PackedStringArray()
	assert_eq(PlaceBakeRun.knobs_from(_top({TOWN: 0.0}), zero), {})
	var top: Dictionary = _top({})
	top["limits"] = TOWN_SECONDS
	assert_eq(PlaceBakeRun.knobs_from(top, not_table), {})
	assert_true(zero.size() == 1 and zero[0].contains(TOWN), str(zero))
	assert_true(not_table.size() == 1 and not_table[0].contains("limits"), str(not_table))


func test_the_shipped_file_gives_the_hill_town_more_than_the_default() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: Dictionary = PlaceBakeRun.read_knobs(PlaceBakeRun.KNOBS_FILE, problems)
	assert_eq(problems, PackedStringArray())
	assert_true(PlaceBakeRun.limit_for(knobs, TOWN) > PlaceBakeRun.limit_for(knobs, OTHER),
			"hill_town's limit is over the default: %s" % [knobs])


func _top(limits: Dictionary) -> Dictionary:
	return {"schema": 1, "knobs": {"bake_limit_seconds": DEFAULT_SECONDS, "poll_msec": 100}, "limits": limits}

## Party movement story 015, narrowed by heroes-and-party story 021: `MovementStatValues`, the
## source of Movement's `walk_speed_base` at Boot stage 9, `party_walk_speed`'s `base_value` (story
## 012b lead ruling 1). Movement's `stats` is Heroes and party itself since story 021.
## The rows are Heroes and party's sealed `StatDef`s (H&P story 004).
extends "res://tests/support/test_case.gd"

## A row as `movement_stats.json` ships it, with the base the test sets.
const ROW: Dictionary = {"name": "party_walk_speed", "bearer": "party", "base": "constant",
		"base_value": 5.0, "lowest": 1.5, "highest": 9.0, "step": "hundredths", "tier": 3,
		"owner": "movement"}
## A name no row has.
const UNKNOWN: StringName = &"party_swim_speed"


func _rows(base_value: float) -> Array:
	var row: Dictionary = ROW.duplicate()
	row["base_value"] = base_value
	return [StatDef.from_row(row)]


func test_the_walk_speed_base_is_its_rows_base_value() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var values: MovementStatValues = MovementStatValues.new(_rows(ROW["base_value"]), Log.new(sink))

	assert_almost_eq(values.base_of(MovementSchema.WALK_SPEED), ROW["base_value"], 0.000001)
	assert_eq(sink.fault_count(), 0)


func test_a_base_above_the_highest_is_kept_as_written() -> void:
	var over: float = ROW["highest"] + 1.0
	var values: MovementStatValues = MovementStatValues.new(_rows(over), Log.new(RecordingLogSink.new()))

	assert_almost_eq(values.base_of(MovementSchema.WALK_SPEED), over, 0.000001,
			"the base is the row's base_value as written")


func test_an_unknown_stat_answers_0_with_one_fault_however_often_asked() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var values: MovementStatValues = MovementStatValues.new(_rows(ROW["base_value"]), Log.new(sink))

	assert_eq(values.base_of(UNKNOWN), 0.0)
	assert_eq(values.base_of(UNKNOWN), 0.0)
	assert_eq(sink.fault_count(), 1, "one fault names the unknown stat")


func test_it_is_no_longer_a_party_stats_stand_in() -> void:
	# Heroes-and-party story 021: App hands Movement Heroes and party, so this answers no final value.
	var values: Object = MovementStatValues.new(_rows(ROW["base_value"]), Log.new(RecordingLogSink.new()))

	assert_false(values is PartyStats)
	assert_false(values.has_method(&"stat_value"))

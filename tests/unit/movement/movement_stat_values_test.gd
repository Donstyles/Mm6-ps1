## Party movement story 015: `MovementStatValues`, the source App hands Movement for `stats` and
## `walk_speed_base` at Boot stage 9 until Heroes and party's `PartyStats` exists. Each stat's value
## is its row's constant base held to the row's limits (ADR-0018 Decision 3, H&P rule 12, no
## modifiers yet); `walk_speed_base` is `party_walk_speed`'s `base_value` (story 012b lead ruling 1).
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


func test_the_walk_speed_is_its_rows_base_for_the_party() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var values: MovementStatValues = MovementStatValues.new(_rows(ROW["base_value"]), Log.new(sink))

	assert_almost_eq(values.stat_value(BearerId.party(), MovementSchema.WALK_SPEED),
			ROW["base_value"], 0.000001)
	assert_almost_eq(values.base_of(MovementSchema.WALK_SPEED), ROW["base_value"], 0.000001)
	assert_eq(sink.fault_count(), 0)


func test_a_base_above_the_highest_is_held_to_it_and_the_base_is_not() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var over: float = ROW["highest"] + 1.0
	var values: MovementStatValues = MovementStatValues.new(_rows(over), Log.new(sink))

	assert_almost_eq(values.stat_value(BearerId.party(), MovementSchema.WALK_SPEED),
			ROW["highest"], 0.000001, "the final value is held to the row's highest")
	assert_almost_eq(values.base_of(MovementSchema.WALK_SPEED), over, 0.000001,
			"the base is the row's base_value as written")


func test_a_base_below_the_lowest_is_held_to_it() -> void:
	var under: float = ROW["lowest"] - 1.0
	var values: MovementStatValues = MovementStatValues.new(_rows(under), Log.new(RecordingLogSink.new()))

	assert_almost_eq(values.stat_value(BearerId.party(), MovementSchema.WALK_SPEED),
			ROW["lowest"], 0.000001)


func test_an_unknown_stat_answers_0_with_one_fault_however_often_asked() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var values: MovementStatValues = MovementStatValues.new(_rows(ROW["base_value"]), Log.new(sink))

	assert_eq(values.stat_value(BearerId.party(), UNKNOWN), 0.0)
	assert_eq(values.base_of(UNKNOWN), 0.0)
	assert_eq(values.stat_value(BearerId.party(), UNKNOWN), 0.0)
	assert_eq(sink.fault_count(), 1, "one fault names the unknown stat")

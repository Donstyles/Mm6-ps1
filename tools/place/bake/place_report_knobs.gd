## The figures of the bake's report lines of place pipeline story 081: route reach and job frames
## (ADR-0020 amendment 2026-12-14 (b)) and the floor under cover (ADR-0001 amendment 2026-12-14 (d)).
##
## Two files. `route_reach_max` and `activity_settle_max` are game knobs, read from the game's own
## `assets/data/creatures/creatures_activity_knobs.json`, never a copy. `activity_job_frames_warn`
## and `never_black_floor` are read only by the bake, so they live in
## `tools/place/data/place_report_knobs.json` (EPIC lead ruling 21; story 081 lead ruling 1), as
## `{"schema": 1, "knobs": {"activity_job_frames_warn": <whole number of at least 1>,
## "never_black_floor": <0 to 255>}}`.
##
## Example: `var knobs := PlaceReportKnobs.read_files(PlaceReportKnobs.FILE, PlaceReportKnobs.ACTIVITY_FILE, problems)`.
class_name PlaceReportKnobs
extends RefCounted

## The bake's own file.
const FILE: String = "res://tools/place/data/place_report_knobs.json"
## The game's activity knobs (creature behaviour, ADR-0020 Decision 11).
const ACTIVITY_FILE: String = "res://assets/data/creatures/creatures_activity_knobs.json"
## The schema number the bake's file must carry.
const SCHEMA: int = 1
## The bake's own fields, in file order.
const OWN_FIELDS: Array[String] = ["activity_job_frames_warn", "never_black_floor"]
## The most a display value counts, in 1/255 steps.
const STEPS: float = 255.0

## Most metres of path a route candidate may be from the party's piece (the game's knob, 150 m).
var route_reach_max: float = 0.0
## Most pieces the activity job settles in one frame (the game's knob; creature-behaviour story 107).
var activity_settle_max: int = 0
## A class whose job takes more frames than this is warned (6: 0.1 s at 60).
var activity_job_frames_warn: int = 0
## The art bible's never-black floor (Section 4), in 1/255 steps: a full shade patch under cover
## drawing below it is warned (20).
var never_black_floor: float = 0.0


## Builds the knobs from the bake's `knobs` object `own` and the game's activity `knobs` object
## `activity`, appending one line to `problems` for each missing, non-number or out-of-range field
## and each unknown field of `own`. Returns null when any line was added.
static func from_rows(own: Dictionary, activity: Dictionary, problems: PackedStringArray) -> PlaceReportKnobs:
	var before: int = problems.size()
	var knobs: PlaceReportKnobs = new()
	var reach: Variant = activity.get("route_reach_max")
	if not _number(reach) or float(reach) <= 0.0:
		problems.append("place_report_knobs: the game's 'route_reach_max' is missing or not above 0")
	else:
		knobs.route_reach_max = float(reach)
	var settle: Variant = activity.get("activity_settle_max")
	if not _whole(settle):
		problems.append("place_report_knobs: the game's 'activity_settle_max' is missing or not a whole number of at least 1")
	else:
		knobs.activity_settle_max = int(settle)
	var warn: Variant = own.get("activity_job_frames_warn")
	if not _whole(warn):
		problems.append("place_report_knobs: 'activity_job_frames_warn' is missing or not a whole number of at least 1")
	else:
		knobs.activity_job_frames_warn = int(warn)
	var floor_value: Variant = own.get("never_black_floor")
	if not _number(floor_value) or float(floor_value) < 0.0 or float(floor_value) > STEPS:
		problems.append("place_report_knobs: 'never_black_floor' is missing or not 0 to 255")
	else:
		knobs.never_black_floor = float(floor_value)
	for key: Variant in own:
		if not OWN_FIELDS.has(str(key)):
			problems.append("place_report_knobs: '%s' is not a knob" % key)
	return knobs if problems.size() == before else null


## Reads the bake's file at `path` and the game's activity file at `activity_path`, appending a line
## to `problems` for each fault. Returns null when there was any.
static func read_files(path: String, activity_path: String, problems: PackedStringArray) -> PlaceReportKnobs:
	var before: int = problems.size()
	var own: Dictionary = _knobs_of(path, true, problems)
	var activity: Dictionary = _knobs_of(activity_path, false, problems)
	if problems.size() != before:
		return null
	return from_rows(own, activity, problems)


# The `knobs` object of the JSON file at `path`; with `own`, the schema must be `SCHEMA`.
static func _knobs_of(path: String, own: bool, problems: PackedStringArray) -> Dictionary:
	if not FileAccess.file_exists(path):
		problems.append("place_report_knobs: no file at %s" % path)
		return {}
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_report_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("knobs")) != TYPE_DICTIONARY:
		problems.append("place_report_knobs: %s has no 'knobs' object" % path)
		return {}
	if own and (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_report_knobs: %s is not schema %d" % [path, SCHEMA])
		return {}
	return (top as Dictionary)["knobs"]


static func _number(value: Variant) -> bool:
	return typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT


static func _whole(value: Variant) -> bool:
	return _number(value) and float(value) >= 1.0 and float(value) == floorf(float(value))

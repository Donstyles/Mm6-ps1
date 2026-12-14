## The visibility bake's own figures (ADR-0020 Decisions 2 and 11; place pipeline story 021, lead
## ruling 21), read from `tools/place/data/visibility_knobs.json` by `read_file`. Bake-only: the
## game never reads them, so no `Schema` registers them at Boot (place pipeline ruling 15).
##
## The file is `{"schema": 1, "knobs": {<every field below>: <value>}}`; every field is required and
## a number. `pvs_jump_rise` is 0 while the party cannot jump (Party movement rule 8), and the bake
## then casts from one eye height only. `view_far_max` is ADR-0017's top of `view_far` (4,000 m),
## the length of every step-3 ray.
##
## Example: `var knobs := PlaceVisibilityKnobs.read_file(PlaceVisibilityKnobs.FILE, problems)`.
class_name PlaceVisibilityKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/visibility_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1

## The eye samples' grid over the rule-25 mesh, and the drop columns' step, in metres (above 0).
var pvs_eye_step: float = 0.0
## Rays a sample on the fixed spiral (a whole number, at least 1).
var pvs_rays_per_sample: int = 0
## The grid of points on an opening's rectangle that rays are cast through, in metres (above 0).
var pvs_opening_step: float = 0.0
## Pieces whose boxes lie within this of a piece's box are seen from it, in metres (0 or more).
var pvs_guard: float = 0.0
## A piece seeing more than this share of the place's pieces is named in the report (0 to 1).
var pvs_wide_warn: float = 0.0
## The eye above the walkable floor, in metres (above 0): Movement's `eye_height`.
var pvs_eye_height: float = 0.0
## Movement's largest jump rise, in metres (0 or more); 0 casts from `pvs_eye_height` only.
var pvs_jump_rise: float = 0.0
## Every spiral and opening ray's length, in metres (above 0): ADR-0017's top of `view_far`.
var view_far_max: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"pvs_eye_step", &"pvs_rays_per_sample", &"pvs_opening_step", &"pvs_guard", &"pvs_wide_warn",
			&"pvs_eye_height", &"pvs_jump_rise", &"view_far_max"] as Array[StringName]


## Builds knobs from the file's `knobs` object, appending one line to `problems` for each missing,
## non-number, out-of-range or unknown field. Returns null when any line was added.
static func from_dict(row: Dictionary, problems: PackedStringArray) -> PlaceVisibilityKnobs:
	var before: int = problems.size()
	var knobs: PlaceVisibilityKnobs = new()
	for field: StringName in fields():
		var value: Variant = row.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("visibility_knobs: '%s' is missing or not a number" % field)
			continue
		var number: float = float(value)
		var fault: String = ""
		match field:
			&"pvs_rays_per_sample":
				if number < 1.0 or number != floorf(number):
					fault = "not a whole number of at least 1"
			&"pvs_guard", &"pvs_jump_rise":
				if number < 0.0:
					fault = "below 0"
			&"pvs_wide_warn":
				if number <= 0.0 or number > 1.0:
					fault = "not above 0 and at most 1"
			_:
				if number <= 0.0:
					fault = "not above 0"
		if not fault.is_empty():
			problems.append("visibility_knobs: '%s' is %s, %s" % [field, value, fault])
			continue
		knobs.set(field, int(number) if field == &"pvs_rays_per_sample" else number)
	for key: Variant in row:
		if not fields().has(StringName(str(key))):
			problems.append("visibility_knobs: '%s' is not a knob" % key)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when
## there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceVisibilityKnobs:
	if not FileAccess.file_exists(path):
		problems.append("visibility_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("visibility_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("knobs")) != TYPE_DICTIONARY:
		problems.append("visibility_knobs: %s has no 'knobs' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("visibility_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["knobs"], problems)

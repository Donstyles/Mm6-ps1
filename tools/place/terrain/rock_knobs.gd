## The figures rock masses and cliff faces are laid by (place pipeline story 028), read from
## `tools/place/data/place_rock_knobs.json` by `read_file`. A bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "figures": {<field>: <number>}}`. Every field in `fields()` is required
## and no other; each is a number above 0; those in `whole_fields()` are whole. Rule 25 holds the rest:
## `side_rise_most` is under 0.5 (a side is never walkable ground), `top_tilt_most_deg` and
## `cliff_top_tilt_most_deg` are under 40 (a top is never a slope too steep to stand on),
## `riser_most` is under 0.4 (a ledge's riser is a step) and `ledge_depth` is at least 1.0 (a ledge
## is a passage). A bad file adds one line a fault, naming the field.
##
## Example: `var knobs := PlaceRockKnobs.read_file(PlaceRockKnobs.FILE, problems)`.
class_name PlaceRockKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_rock_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## Rule 25's figures the file is held to: a walkable face's least normal y, the steepest slope,
## the highest step and the narrowest passage.
const WALKABLE_Y: float = 0.5
const SLOPE_MOST_DEG: float = 40.0
const STEP_MOST: float = 0.4
const PASSAGE_LEAST: float = 1.0

## The fewest facets a rock mass may ask for.
var facets_least: int = 0
## The least angle, degrees, between any two facets' planes of one piece: every edge turns at least
## this much.
var facet_turn_least_deg: float = 0.0
## A side facet's normal y lies from `-side_fall_most` to `side_rise_most`.
var side_rise_most: float = 0.0
var side_fall_most: float = 0.0
## A side facet's plane stands from this share of the piece's radius to its whole radius out.
var side_reach_least: float = 0.0
## How far, in shares of the even spacing, a side facet's bearing is moved off it.
var side_yaw_jitter: float = 0.0
## A top facet tilts at most this far from level, degrees.
var top_tilt_most_deg: float = 0.0
## A top facet's plane stands from this share of the piece's height to its whole height up.
var top_reach_least: float = 0.0
## The most top facets a piece has.
var tops_most: int = 0
## The most draws for one facet's normal before it is left out.
var draws_most: int = 0
## How far below its mark a rock's foot is sunk, metres.
var mass_sink: float = 0.0
## A mass takes one piece more for each `piece_span` metres of its widest side, up to `pieces_most`.
var piece_span: float = 0.0
var pieces_most: int = 0
## A further piece's size, as a share of the mass's: from least to most in plan, and at least
## `piece_height_least` of its height.
var piece_scale_least: float = 0.0
var piece_scale_most: float = 0.0
var piece_height_least: float = 0.0
## How far out a further piece's middle stands, as a share of the mass's radius that way.
var piece_offset: float = 0.0
## A cliff's blocks are at most `cliff_segment` metres along its line, and at least
## `cliff_segment_least` where a trail climbs steeply; each runs `cliff_overlap` metres into the next.
var cliff_segment: float = 0.0
var cliff_segment_least: float = 0.0
var cliff_overlap: float = 0.0
## A cliff's depth behind its line and how far its foot is sunk below it, metres.
var cliff_depth: float = 0.0
var cliff_sink: float = 0.0
## A cliff's face leans back from plumb up to this, and turns off its line up to this, degrees.
var cliff_lean_most_deg: float = 0.0
var cliff_yaw_most_deg: float = 0.0
## A block's end tilts off square up to this, degrees.
var cliff_end_tilt_deg: float = 0.0
## A cliff's top stands from this share of its height to its whole height, tilted up to
## `cliff_top_tilt_most_deg` degrees.
var cliff_top_least: float = 0.0
var cliff_top_tilt_most_deg: float = 0.0
## A face rising more than this, metres, is broken in two facets.
var cliff_break_rise_least: float = 0.0
## A ledge's depth from its front edge to the face behind it, metres, and how far its block runs
## on into the cliff behind.
var ledge_depth: float = 0.0
var ledge_bury: float = 0.0
## How far a ledge block's lower piece runs past the upper piece's ends, metres, on the same end
## planes: the upper piece's faces under the tread then lie inside its own lower piece, never in a
## neighbouring block's alone.
var ledge_end_inset: float = 0.0
## The most a ledge's tread rises or falls from one block to the next, metres.
var riser_most: float = 0.0


## Returns every field the file must carry, in file order.
static func fields() -> Array[StringName]:
	return [&"facets_least", &"facet_turn_least_deg", &"side_rise_most", &"side_fall_most",
			&"side_reach_least", &"side_yaw_jitter", &"top_tilt_most_deg", &"top_reach_least", &"tops_most",
			&"draws_most", &"mass_sink", &"piece_span", &"pieces_most", &"piece_scale_least",
			&"piece_scale_most", &"piece_height_least", &"piece_offset", &"cliff_segment",
			&"cliff_segment_least", &"cliff_overlap", &"cliff_depth", &"cliff_sink", &"cliff_lean_most_deg",
			&"cliff_yaw_most_deg", &"cliff_end_tilt_deg", &"cliff_top_least", &"cliff_top_tilt_most_deg",
			&"cliff_break_rise_least", &"ledge_depth", &"ledge_bury", &"ledge_end_inset", &"riser_most"]


## Returns the fields that must be whole numbers.
static func whole_fields() -> Array[StringName]:
	return [&"facets_least", &"tops_most", &"draws_most", &"pieces_most"]


## Builds the figures from the file's `figures` object, appending one line to `problems` for each
## missing, bad or unknown field. Returns null when any line was added.
static func from_dict(figures: Dictionary, problems: PackedStringArray) -> PlaceRockKnobs:
	var before: int = problems.size()
	var knobs: PlaceRockKnobs = new()
	for field: StringName in fields():
		var value: Variant = figures.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_rock_knobs: '%s' is missing or not a number" % field)
		elif float(value) <= 0.0:
			problems.append("place_rock_knobs: '%s' is %s, out of range" % [field, value])
		elif whole_fields().has(field):
			if float(value) != floorf(float(value)):
				problems.append("place_rock_knobs: '%s' is %s, not whole" % [field, value])
			else:
				knobs.set(field, int(value))
		else:
			knobs.set(field, float(value))
	for key: Variant in figures:
		if not fields().has(StringName(str(key))):
			problems.append("place_rock_knobs: '%s' is not a field" % key)
	if problems.size() == before:
		if knobs.side_rise_most >= WALKABLE_Y:
			problems.append("place_rock_knobs: 'side_rise_most' %.3f makes a walkable side" % knobs.side_rise_most)
		for field: StringName in [&"top_tilt_most_deg", &"cliff_top_tilt_most_deg"]:
			if float(knobs.get(field)) >= SLOPE_MOST_DEG:
				problems.append("place_rock_knobs: '%s' %.1f is not under %.0f" % [field, knobs.get(field),
						SLOPE_MOST_DEG])
		if knobs.riser_most >= STEP_MOST:
			problems.append("place_rock_knobs: 'riser_most' %.3f m is not under %.1f m" % [knobs.riser_most, STEP_MOST])
		if knobs.ledge_depth < PASSAGE_LEAST:
			problems.append("place_rock_knobs: 'ledge_depth' %.2f m is under %.1f m" % [knobs.ledge_depth,
					PASSAGE_LEAST])
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceRockKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_rock_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_rock_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("figures")) != TYPE_DICTIONARY:
		problems.append("place_rock_knobs: %s has no 'figures' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_rock_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["figures"], problems)

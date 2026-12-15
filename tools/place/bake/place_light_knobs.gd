## The light bake's figures and the room check's (place pipeline stories 008 and 009), read from
## `tools/place/data/place_light_knobs.json` by `read_file`. Bake figures, never read at Boot
## (place pipeline ruling 15). Light is linear light (story 008, ruling 2).
##
## The file is `{"schema": 1, "knobs": {<every field below>: <number>}}`; every field is required but
## the cavity term's (story 049, `OPTIONAL`), which a row may leave out for its default: the term off.
## `sun_rays`, `sky_rays` and `cavity_rays` are whole numbers of at least 1; every other figure is 0 or
## more; `light_ray_length`, `sun_share_edge`, `sun_share_least` and `cavity_reach` are above 0; and
## `cavity_strength` and `cavity_min` are at most 1.
##
## Example: `var knobs := PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)`.
class_name PlaceLightKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_light_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The fields that count rays, whole numbers of at least 1.
const WHOLE: Array[StringName] = [&"sun_rays", &"sky_rays", &"cavity_rays"]
## The fields that must be above 0.
const ABOVE_ZERO: Array[StringName] = [&"light_ray_length", &"sun_share_edge", &"sun_share_least", &"cavity_reach"]
## The fields that must be at most 1.
const AT_MOST_ONE: Array[StringName] = [&"cavity_strength", &"cavity_min"]
## The fields a row may leave out, each with the figure it then takes (story 049: the cavity term off).
## The shipped file gives them all.
const OPTIONAL: Dictionary = {&"cavity_reach": 1.5, &"cavity_rays": 32.0,
		&"cavity_strength": 0.0, &"cavity_min": 0.0}

## The longest ray, in metres (ADR-0001 Decision 6: 90 m in the prototype), across cells.
var light_ray_length: float = 0.0
## How far a ray starts above its vertex along the normal, in metres.
var ray_lift: float = 0.0
## Rays toward the sun at each light sample.
var sun_rays: int = 0
## The half-angle of the cone the sun rays fill, in degrees: the sun's soft edge.
var sun_spread_degrees: float = 0.0
## Rays over the sky's half of the world at each light sample.
var sky_rays: int = 0
## Faces meeting at a vertex within this angle, in degrees, share one smoothed normal there.
var smooth_degrees: float = 0.0
## The sky's light, linear, red.
var sky_red: float = 0.0
## The sky's light, linear, green.
var sky_green: float = 0.0
## The sky's light, linear, blue.
var sky_blue: float = 0.0
## The share of open ground's light in full sun that a sky ray below the horizon brings back when
## it hits something (story 018): the ground's bounce. 0: no bounce, story 008's bake.
var bounce_albedo: float = 0.0
## The sun's light on a face square to it, linear, red.
var sun_red: float = 0.0
## The sun's light, linear, green.
var sun_green: float = 0.0
## The sun's light, linear, blue.
var sun_blue: float = 0.0
## The longest edge across which `s` changes, in metres (ADR-0001 Decision 6: 0.5 m to start).
var sun_share_edge: float = 0.0
## The most `s` may change across one edge before the split cuts it finer (story 018, second rework):
## a narrow soft edge (a near caster) is drawn over several edges, never in the lattice's steps.
var sun_share_step: float = 0.0
## The shortest edge the finer split cuts to, in metres.
var sun_share_least: float = 0.0
## `shadow_keep` of a place with no open ground in full sun (story 008, ruling 1).
var shadow_keep_default: float = 0.0
## `shade_light` of a place with no open ground in shade (story 008, ruling 1).
var shade_light_default: float = 0.0
## How far past its room's boxes a lit vertex may lie, in metres (ADR-0001 Decision 12).
var room_box_slack: float = 0.0
## How far a triangle's middle and vertices are moved in before the room check, in metres.
var room_nudge: float = 0.0
## The cavity term (story 049, `PlaceCavity`): the longest of its short rays from each light sample, in
## metres (1.5 m: a recess or a wall's foot, never the far side of a court).
var cavity_reach: float = 1.5
## The cavity term's rays over the whole sphere; a sample casts those on its normal's side.
var cavity_rays: int = 32
## How much of a fully closed-in sample's light the cavity term takes away, 0 to 1. 0 is off: the bake
## is the one before story 049 exactly. A place script may set its own (`PlaceBuilder.set_cavity_strength`).
var cavity_strength: float = 0.0
## The least share by which an inner corner's light falls below mid-wall's with the term at full
## strength (`cavity_strength` 1); the term's tests hold it to this.
var cavity_min: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"light_ray_length", &"ray_lift", &"sun_rays", &"sun_spread_degrees", &"sky_rays",
			&"smooth_degrees", &"sky_red", &"sky_green", &"sky_blue", &"bounce_albedo", &"sun_red", &"sun_green",
			&"sun_blue", &"sun_share_edge", &"sun_share_step", &"sun_share_least", &"shadow_keep_default",
			&"shade_light_default", &"room_box_slack", &"room_nudge", &"cavity_reach", &"cavity_rays",
			&"cavity_strength", &"cavity_min"] as Array[StringName]


## Returns the sky's light as a colour (alpha 1).
func sky_colour() -> Color:
	return Color(sky_red, sky_green, sky_blue, 1.0)


## Returns the sun's light as a colour (alpha 1).
func sun_colour() -> Color:
	return Color(sun_red, sun_green, sun_blue, 1.0)


## Builds knobs from the file's `knobs` object, appending one line to `problems` for each missing,
## non-number, out-of-range or unknown field. Returns null when any line was added.
static func from_dict(row: Dictionary, problems: PackedStringArray) -> PlaceLightKnobs:
	var before: int = problems.size()
	var knobs: PlaceLightKnobs = new()
	for field: StringName in fields():
		if not row.has(String(field)) and OPTIONAL.has(field):
			knobs.set(field, int(OPTIONAL[field]) if WHOLE.has(field) else OPTIONAL[field])
			continue
		if not row.has(String(field)):
			problems.append("place_light_knobs: '%s' is missing" % field)
			continue
		var value: Variant = row[String(field)]
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_light_knobs: '%s' is not a number" % field)
			continue
		var number: float = float(value)
		if WHOLE.has(field):
			if number != floorf(number) or number < 1.0:
				problems.append("place_light_knobs: '%s' is %s, not a whole number of at least 1" % [field, number])
				continue
			knobs.set(field, int(number))
			continue
		if number < 0.0 or (ABOVE_ZERO.has(field) and number <= 0.0) or (AT_MOST_ONE.has(field) and number > 1.0):
			problems.append("place_light_knobs: '%s' is %s, out of range" % [field, number])
			continue
		knobs.set(field, number)
	for key: Variant in row:
		if not fields().has(StringName(str(key))):
			problems.append("place_light_knobs: '%s' is not a knob" % key)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when
## there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceLightKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_light_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_light_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("knobs")) != TYPE_DICTIONARY:
		problems.append("place_light_knobs: %s has no 'knobs' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_light_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["knobs"], problems)

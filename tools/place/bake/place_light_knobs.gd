## The light bake's figures and the room check's (place pipeline stories 008 and 009), read from
## `tools/place/data/place_light_knobs.json` by `read_file`. Bake figures, never read at Boot
## (place pipeline ruling 15). Light is linear light (story 008, ruling 2).
##
## The file is `{"schema": 1, "knobs": {<every field below>: <number>}}`; every field is required.
## `sun_rays` and `sky_rays` are whole numbers of at least 1; every other figure is 0 or more, and
## `light_ray_length` and `sun_share_edge` are above 0.
##
## Example: `var knobs := PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)`.
class_name PlaceLightKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_light_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The fields that count rays, whole numbers of at least 1.
const WHOLE: Array[StringName] = [&"sun_rays", &"sky_rays"]
## The fields that must be above 0.
const ABOVE_ZERO: Array[StringName] = [&"light_ray_length", &"sun_share_edge"]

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
## A spread of the shadow ratio over open ground above this is a warning (Decision 6).
var shadow_spread_warn: float = 0.0
## `shadow_keep` of a place with no open ground in full sun (story 008, ruling 1).
var shadow_keep_default: float = 0.0
## `shade_light` of a place with no open ground in shade (story 008, ruling 1).
var shade_light_default: float = 0.0
## How far past its room's boxes a lit vertex may lie, in metres (ADR-0001 Decision 12).
var room_box_slack: float = 0.0
## How far a triangle's middle and vertices are moved in before the room check, in metres.
var room_nudge: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"light_ray_length", &"ray_lift", &"sun_rays", &"sun_spread_degrees", &"sky_rays",
			&"smooth_degrees", &"sky_red", &"sky_green", &"sky_blue", &"bounce_albedo", &"sun_red", &"sun_green",
			&"sun_blue", &"sun_share_edge", &"shadow_spread_warn", &"shadow_keep_default",
			&"shade_light_default", &"room_box_slack", &"room_nudge"] as Array[StringName]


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
	var knobs: PlaceLightKnobs = PlaceLightKnobs.new()
	for field: StringName in fields():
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
		if number < 0.0 or (ABOVE_ZERO.has(field) and number <= 0.0):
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

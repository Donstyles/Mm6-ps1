## The haze and sky presets a place picks one of with the layout root's metadata `haze_preset`
## (place pipeline story 037, lead rulings 1, 2 and 5), read from
## `tools/place/data/place_haze_presets.json`. Only the bake reads them: the game reads the
## manifest's `HazeFigures` and the sky's scene. Period rendering owns what the figures mean and the
## shaders; a preset only picks values.
##
## The file is `{"schema": 1, "presets": {<name>: {<every field of FIELDS>}}}`. A preset holds every
## field of `HazeFigures` (`reach` and `curve` above 0, `most` from 0 to 1, `tone_span` two numbers,
## the first under the second, `near_colour` and `far_colour` three numbers from 0 to 1), the sky's
## `sky_horizon` and `sky_zenith` colours (as the haze colours), `sky_texture` (the name of a picture
## in `SKY_FOLDER`, drawn by `tools/art/sky_tiles.py`) and `horizon_soft` (the sky shader's, from
## `HORIZON_SOFT_MIN` to `HORIZON_SOFT_MAX`, its hint's range).
##
## Example:
## [codeblock]
## var presets := PlaceHazePresets.read_file(PlaceHazePresets.FILE, problems)
## var fog := presets.preset("brown_fog", problems)
## [/codeblock]
class_name PlaceHazePresets
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_haze_presets.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The layout root's metadata key that names a place's preset.
const KNOB: String = "haze_preset"
## Where the sky pictures are: `<SKY_FOLDER>/<sky_texture>.png`.
const SKY_FOLDER: String = "res://assets/art/world/sky"
## The range of `spatial_env_sky`'s `horizon_soft` (its hint).
const HORIZON_SOFT_MIN: float = 0.01
const HORIZON_SOFT_MAX: float = 0.6
## A colour channel's steps (the gap between sky and haze is told in these).
const CHANNEL_STEPS: float = 255.0
## A preset's fields, in file order.
const FIELDS: Array[String] = ["reach", "curve", "most", "tone_span", "near_colour", "far_colour",
		"sky_horizon", "sky_zenith", "sky_texture", "horizon_soft"]
const _COLOURS: Array[String] = ["near_colour", "far_colour", "sky_horizon", "sky_zenith"]
const _NUMBERS: Array[String] = ["reach", "curve", "most", "horizon_soft"]


## One preset: a place's haze figures and its sky.
class Preset:
	extends RefCounted
	## Its name in the file.
	var name: String = ""
	## The haze figures the manifest carries; the place's haze colour is their `near_colour`.
	var figures: HazeFigures = null
	## The colour the painted sky has at the horizon.
	var sky_horizon: Color = Color(0, 0, 0, 1)
	## The colour the painted sky has overhead.
	var sky_zenith: Color = Color(0, 0, 0, 1)
	## The sky picture's name in `SKY_FOLDER`, without `.png`.
	var sky_texture: String = ""
	## The sky shader's `horizon_soft`.
	var horizon_soft: float = 0.0

	## Returns the sky picture's path.
	func sky_texture_path() -> String:
		return "%s/%s.png" % [PlaceHazePresets.SKY_FOLDER, sky_texture]

	## Returns the widest gap in a channel between the sky's horizon colour and the haze's far
	## colour, in steps of 255.
	func sky_haze_gap() -> float:
		var far: Color = figures.far_colour
		return maxf(absf(sky_horizon.r - far.r), maxf(absf(sky_horizon.g - far.g), absf(sky_horizon.b - far.b))) \
				* PlaceHazePresets.CHANNEL_STEPS

	## Returns the bake's warning when the sky's horizon and the haze's far colour stand more than
	## `gap_max` steps of 255 apart in a channel (the haze must meet the sky), else "".
	func sky_haze_warning(gap_max: int) -> String:
		var gap: float = sky_haze_gap()
		# A hundredth of a step of slack: a gap of exactly `gap_max` steps written as decimals passes.
		if gap <= float(gap_max) + 0.01:
			return ""
		return "haze preset '%s': the sky's horizon colour is %.1f in 255 from the haze's far colour in a channel, over sky_haze_gap_max %d (the haze must meet the sky)" % [
				name, gap, gap_max]


var _presets: Dictionary[String, Preset] = {}


## Builds the presets from the file's whole object, appending one line to `problems` for each
## fault. Returns null when any line was added.
static func from_dict(data: Dictionary, problems: PackedStringArray) -> PlaceHazePresets:
	var before: int = problems.size()
	if not data.has("schema") or typeof(data["schema"]) not in [TYPE_INT, TYPE_FLOAT] or int(data["schema"]) != SCHEMA:
		problems.append("place_haze_presets: 'schema' is not %d" % SCHEMA)
	var rows: Variant = data.get("presets")
	if typeof(rows) != TYPE_DICTIONARY or (rows as Dictionary).is_empty():
		problems.append("place_haze_presets: 'presets' is missing or holds no preset")
		return null
	var out: PlaceHazePresets = new()
	for key: Variant in rows:
		var row: Variant = rows[key]
		if typeof(row) != TYPE_DICTIONARY:
			problems.append("place_haze_presets: preset '%s' is not an object" % key)
			continue
		var preset: Preset = _preset_of(str(key), row, problems)
		if preset != null:
			out._presets[preset.name] = preset
	return out if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when
## there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceHazePresets:
	if not FileAccess.file_exists(path):
		problems.append("place_haze_presets: no file at %s" % path)
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		problems.append("place_haze_presets: %s is not a JSON object" % path)
		return null
	return from_dict(parsed, problems)


## Returns the presets' names, sorted.
func names() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray(_presets.keys())
	out.sort()
	return out


## Returns the preset named `preset_name`. An unknown name appends a line naming it and listing
## the known ones, and answers null.
func preset(preset_name: String, problems: PackedStringArray) -> Preset:
	if not _presets.has(preset_name):
		problems.append("haze preset '%s' is not known; the known presets: %s" % [preset_name, ", ".join(names())])
		return null
	return _presets[preset_name]


static func _preset_of(preset_name: String, row: Dictionary, problems: PackedStringArray) -> Preset:
	var before: int = problems.size()
	var label: String = "place_haze_presets: preset '%s'" % preset_name
	for field: String in FIELDS:
		if not row.has(field):
			problems.append("%s: '%s' is missing" % [label, field])
	for key: Variant in row:
		if not FIELDS.has(str(key)):
			problems.append("%s: '%s' is not a field" % [label, key])
	if problems.size() != before:
		return null
	for field: String in _NUMBERS:
		if typeof(row[field]) not in [TYPE_INT, TYPE_FLOAT]:
			problems.append("%s: '%s' is not a number" % [label, field])
	for field: String in _COLOURS:
		if not _is_numbers(row[field], 3, 0.0, 1.0):
			problems.append("%s: '%s' is not three numbers from 0 to 1" % [label, field])
	if not _is_numbers(row["tone_span"], 2, -INF, INF) or float(row["tone_span"][0]) >= float(row["tone_span"][1]):
		problems.append("%s: 'tone_span' is not two numbers, the first under the second" % label)
	if typeof(row["sky_texture"]) != TYPE_STRING or (row["sky_texture"] as String).is_empty():
		problems.append("%s: 'sky_texture' is not a picture's name" % label)
	if problems.size() != before:
		return null
	if float(row["reach"]) <= 0.0:
		problems.append("%s: 'reach' is %s, not above 0" % [label, row["reach"]])
	if float(row["curve"]) <= 0.0:
		problems.append("%s: 'curve' is %s, not above 0" % [label, row["curve"]])
	if float(row["most"]) < 0.0 or float(row["most"]) > 1.0:
		problems.append("%s: 'most' is %s, not from 0 to 1" % [label, row["most"]])
	if float(row["horizon_soft"]) < HORIZON_SOFT_MIN or float(row["horizon_soft"]) > HORIZON_SOFT_MAX:
		problems.append("%s: 'horizon_soft' is %s, not from %s to %s" % [label, row["horizon_soft"],
				HORIZON_SOFT_MIN, HORIZON_SOFT_MAX])
	if problems.size() != before:
		return null
	var preset: Preset = Preset.new()
	preset.name = preset_name
	preset.figures = HazeFigures.new()
	preset.figures.reach = float(row["reach"])
	preset.figures.curve = float(row["curve"])
	preset.figures.most = float(row["most"])
	preset.figures.tone_span = Vector2(float(row["tone_span"][0]), float(row["tone_span"][1]))
	preset.figures.near_colour = _colour(row["near_colour"])
	preset.figures.far_colour = _colour(row["far_colour"])
	preset.sky_horizon = _colour(row["sky_horizon"])
	preset.sky_zenith = _colour(row["sky_zenith"])
	preset.sky_texture = row["sky_texture"]
	preset.horizon_soft = float(row["horizon_soft"])
	return preset


static func _is_numbers(value: Variant, count: int, low: float, high: float) -> bool:
	if typeof(value) != TYPE_ARRAY or (value as Array).size() != count:
		return false
	for item: Variant in value:
		if typeof(item) not in [TYPE_INT, TYPE_FLOAT] or float(item) < low or float(item) > high:
			return false
	return true


static func _colour(value: Array) -> Color:
	return Color(float(value[0]), float(value[1]), float(value[2]), 1.0)

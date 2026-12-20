## `hill_town`'s ground before the town stands on it (place pipeline story 058, lead ruling 3): the
## hill alone, read from `place_hill_town_knobs.json`. The layout generator (`generate_layout.gd`)
## and the place script (`place.gd`) both build it here, so the town is generated on the same hill
## it is baked on. No class name: both preload this file.
##
## Example: `var shapes := HillGround.hill_shapes(figures, terrain_knobs, builder.seed_for, problems)`.
extends RefCounted

## The place's own figures.
const FILE: String = "res://tools/place/data/place_hill_town_knobs.json"
## The generator's knobs this town was made with (ruling 2).
const GENERATOR_FILE: String = "res://tools/place/data/place_hill_town_generator_knobs.json"
## The base height the hill stands on, metres.
const BASE: float = 0.0
## The groups the figures file must hold.
const GROUPS: Array[String] = ["generate", "hill", "ground", "wall", "houses", "look", "market", "growth"]


## Returns the figures in `FILE` as a dictionary of groups, or an empty one with a line in
## `problems` when the file is missing, is not JSON or lacks a group.
static func figures(problems: PackedStringArray) -> Dictionary:
	var json: JSON = JSON.new()
	if not FileAccess.file_exists(FILE) or json.parse(FileAccess.get_file_as_string(FILE)) != OK \
			or not json.data is Dictionary:
		problems.append("hill_town: %s is missing or not an object" % FILE)
		return {}
	var top: Dictionary = json.data
	for group: String in GROUPS:
		if not top.get(group) is Dictionary:
			problems.append("hill_town: %s has no '%s' object" % [FILE, group])
			return {}
	return top


## Returns the hill's terrain shapes from the `hill` group of `all_figures`: one ridge, `length`
## long, east to west through `at`.
static func hill_shapes(all_figures: Dictionary, knobs: PlaceTerrainKnobs, seed_for: Callable,
		problems: PackedStringArray) -> Array[PlaceTerrainShape]:
	var hill: Dictionary = all_figures["hill"]
	var at: Vector2 = pair(hill["at"])
	var half: float = float(hill["length"]) * 0.5
	var out: Array[PlaceTerrainShape] = []
	var shape: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"hill", PackedVector3Array([
			Vector3(at.x - half, 0.0, at.y), Vector3(at.x + half, 0.0, at.y)]), {"shape": "ridge",
			"width": float(hill["width"]), "height": float(hill["height"]), "falloff": float(hill["falloff"])},
			knobs, seed_for, problems)
	if shape != null:
		out.append(shape)
	return out


## Returns the two numbers of `value` (a JSON array) as x and z.
static func pair(value: Variant) -> Vector2:
	var list: Array = value
	return Vector2(float(list[0]), float(list[1]))

## The bake's placement checks (ADR-0001 Decision 7; ADR-0013 Decision 8; place pipeline story
## 015): more creature placements than `creatures_awake_max` fail the bake, naming the cap and
## each placement past it, and a placement whose own `leash_range` is more than one `cell_size`
## warns, since a walk home from farther is made of 3 x 3-cell legs and can stop in a dead end
## (ADR-0010 Decision 12).
##
## A creature placement is one whose kind is in the creature kinds (`PlaceMarkKnobs`, standing in
## for the roster's data). A placement's `leash_range` is read from its own settings; the kind's
## profile figure is the roster's and is not checked here. The barring and rank 4 and 5 checks
## wait on the roster's data (story 015, Out of Scope).
##
## Example: `PlacePlacementChecks.check(placements, kinds, 24, 64.0, errors, warnings)`.
class_name PlacePlacementChecks
extends RefCounted

## The ADR-0013 data file that holds `creatures_awake_max` (ADR-0010's world data).
const COLLISION_KNOBS_PATH: String = "res://assets/data/world/world_collision_knobs.json"
## The settings key of a placement's own leash.
const LEASH_KEY: String = "leash_range"


## Checks `placements`: a fault into `errors` when those whose kind is in `creature_kinds` number
## more than `creatures_max`, and a warning into `warnings` for each placement whose `leash_range`
## is more than `cell_size` (a fault when it is not a number). Returns the count of creatures.
static func check(placements: Array[PlacementInfo], creature_kinds: Array[StringName], creatures_max: int,
		cell_size: float, errors: PackedStringArray, warnings: PackedStringArray) -> int:
	var creatures: Array[String] = []
	for info: PlacementInfo in placements:
		if creature_kinds.has(info.kind):
			creatures.append(info.id)
		if not info.data.has(LEASH_KEY):
			continue
		var leash: Variant = info.data[LEASH_KEY]
		if typeof(leash) != TYPE_FLOAT and typeof(leash) != TYPE_INT:
			errors.append("placements: '%s': its %s is not a number: %s" % [info.id, LEASH_KEY, leash])
		elif float(leash) > cell_size:
			warnings.append("placements: '%s': its leash_range %s m is over one cell_size %s m; a walk home from farther is made of 3 x 3-cell legs and can stop in a dead end (ADR-0010 Decision 12)"
					% [info.id, _num(float(leash)), _num(cell_size)])
	if creatures.size() > creatures_max:
		errors.append("placements: %d creature placements, over creatures_awake_max %d (ADR-0013 Decision 8); past the cap: %s"
				% [creatures.size(), creatures_max, ", ".join(PackedStringArray(creatures.slice(creatures_max)))])
	return creatures.size()


## Reads `creatures_awake_max` from the world collision data at `path` (its numbers only; the
## game's own schema checks them at Boot). A fault is a line in `problems` and answers 0.
static func read_creatures_max(path: String, problems: PackedStringArray) -> int:
	var json: JSON = JSON.new()
	if not FileAccess.file_exists(path) or json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("placements: %s is missing or does not parse" % path)
		return 0
	var knobs: Variant = (json.data as Dictionary).get("knobs") if json.data is Dictionary else null
	var value: Variant = (knobs as Dictionary).get("creatures_awake_max") if knobs is Dictionary else null
	if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
		problems.append("placements: %s has no number 'creatures_awake_max'" % path)
		return 0
	return int(value)


static func _num(value: float) -> String:
	return str(int(value)) if value == floorf(value) else str(value)

## Writes `hill_town`'s layout once from the town generator (place pipeline story 058, lead ruling
## 2): the seed and centre in `place_hill_town_knobs.json`, the generator's knobs in
## `place_hill_town_generator_knobs.json`, on the hill `hill_ground.gd` builds. Run by hand, never by
## the bake; with a layout already there the writer only adds what is wanted and missing (story 056).
## Exits 0 when the layout is written or already whole, 1 on any fault (each an engine error line).
##
## Example: `godot --headless --path . -s res://tools/places/hill_town/generate_layout.gd`
extends SceneTree

const HillGround: GDScript = preload("res://tools/places/hill_town/hill_ground.gd")
const PLACE: String = "hill_town"
const LAYOUT: String = "res://assets/places/hill_town/layout.tscn"
const IDS: String = "res://assets/places/hill_town/ids.txt"
## The sun's yaw knob's range, degrees.
const YAW_MOST: float = 360.0
## The sun's pitch knob's range, degrees (the other places' layouts' range).
const PITCH_LEAST: float = 5.0
const PITCH_MOST: float = 90.0
## The place's own sun figures (story 094, `PlaceSunFigures`), each written as a layout knob when
## `generate` names it: the knob's least and most. A town may step its shadow edges at up to
## `SPLIT_MOST` metres and pass over relief up to `REACH_MOST` metres from the lit point.
const SUN_FIGURES: Dictionary[StringName, Vector2] = {&"sun_share_edge": Vector2(0.0625, 4.0),
		&"sun_share_step": Vector2(0.0, 1.0), &"sun_share_least": Vector2(0.0625, 4.0),
		&"sun_relief_reach": Vector2(0.0, 2.0)}


func _initialize() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var figures: Dictionary = HillGround.figures(problems)
	var terrain: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var town_knobs: PlaceTownKnobs = PlaceTownKnobs.read_file(HillGround.GENERATOR_FILE, problems)
	if problems.is_empty():
		var place_seed: int = int(figures["generate"]["seed"])
		var seeds: Callable = func(seed_name: StringName) -> int: return StableHash.stream_seed(place_seed, seed_name)
		var field: PlaceHeightField = PlaceHeightField.new(HillGround.hill_shapes(figures, terrain, seeds, problems),
				terrain, HillGround.BASE, seeds)
		var town: PlaceTownGenerator.Town = PlaceTownGenerator.generate(place_seed, field,
				{"centre": HillGround.pair(figures["generate"]["centre"]), "knobs": town_knobs})
		problems.append_array(town.problems)
		if problems.is_empty():
			var items: Array[PlaceLayoutItem] = [PlaceLayoutItem.knob(&"sun_yaw", float(figures["generate"]["sun_yaw"]),
					0.0, YAW_MOST), PlaceLayoutItem.knob(&"sun_pitch", float(figures["generate"]["sun_pitch"]),
					PITCH_LEAST, PITCH_MOST)]
			for figure: StringName in SUN_FIGURES:
				if (figures["generate"] as Dictionary).has(String(figure)):
					items.append(PlaceLayoutItem.knob(figure, float(figures["generate"][String(figure)]),
							SUN_FIGURES[figure].x, SUN_FIGURES[figure].y))
			items.append_array(town.items)
			problems.append_array(PlaceLayoutWriter.write(PLACE, LAYOUT, IDS, items, place_seed).problems)
	for line: String in problems:
		push_error(line)
	quit(0 if problems.is_empty() else 1)

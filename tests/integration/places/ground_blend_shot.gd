## Run-and-observe for place pipeline story 029 (lead rulings 8 and 16): blended ground drawn as
## `kit_trees_shot.gd` draws its stand (its rig, globals and sun). The place is the one baked in
## `--bake-dir`: a folder named `terrain_proving` draws that place's views, any other the test-only
## place `wood_proving`'s.
##
## Stills of `wood_proving`: 01 the dirt road across the grass, its edges soft; 02 one border of
## the road from close by. Stills of `terrain_proving`: 03 the road coming down the ridge's east
## flank in open light, where grass, road and the ridge's rock meet in one view; 04 the place's
## ground west of the ridge, its road running east to the pass.
##
## Example: as `kit_trees_shot.gd`, with this script's path, once for each place's bake folder.
extends "res://tests/integration/places/kit_trees_shot.gd"

## The bake folder's name that chooses `TERRAIN_VIEWS`.
const TERRAIN_PLACE: String = "terrain_proving"
const GROUND_VIEWS: Array[Array] = [
	["01-road-across-grass", Vector3(24.0, 3.0, 25.0), Vector3(33.0, 0.0, 32.0)],
	["02-one-border-close", Vector3(36.0, 1.3, 28.5), Vector3(37.5, 0.0, 30.2)],
]
const TERRAIN_VIEWS: Array[Array] = [
	["03-terrain-proving-grass-road-and-rock", Vector3(86.0, 5.0, 27.0), Vector3(74.0, 2.0, 32.5)],
	["04-terrain-proving-ground", Vector3(28.0, 6.0, 26.0), Vector3(60.0, 0.0, 33.0)],
]


func _views() -> Array[Array]:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--bake-dir=") and arg.trim_suffix("/").get_file() == TERRAIN_PLACE:
			return TERRAIN_VIEWS
	return GROUND_VIEWS


func _label() -> String:
	return "ground_blend"

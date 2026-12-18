## Run-and-observe for place pipeline story 034 (lead ruling 9): the ground cover of the test-only
## place `wood_proving`, drawn by `kit_trees_shot.gd`'s rig (the production shaders at 960 by 540
## under xvfb) from this story's eyes. The place is baked first to a folder of the caller's
## (`tools/bake_place.gd --place wood_proving --out <dir>`).
##
## Stills: 01 the path from its west end with the grass regions and the flower patch either side;
## 02 the pond from its north-east bank, the reed bed on its far rim and the pads on it; 03 the
## bushes north-east of the clearing with the pines and the great oak behind.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/kit_ground_cover_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const COVER_VIEWS: Array[Array] = [
	["01-path-with-grass-and-flowers", Vector3(13.0, 1.7, 32.0), Vector3(30.0, 0.3, 32.6)],
	["02-pond-with-reeds-and-pads", Vector3(13.6, 1.0, 37.6), Vector3(8.6, -0.35, 42.4)],
	["03-bushes-with-trees-behind", Vector3(39.0, 1.6, 30.5), Vector3(40.5, 1.6, 20.0)],
]


func _views() -> Array[Array]:
	return COVER_VIEWS


func _label() -> String:
	return "kit_ground_cover"

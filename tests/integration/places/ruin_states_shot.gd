## Run-and-observe for place pipeline story 048 (lead ruling 10): the three walls and the
## swallowed house of the test-only place `ruin_proving`, drawn by `kit_trees_shot.gd`'s
## rig (the production shaders at 960 by 540 under xvfb). The place is baked first to a folder of the
## caller's (`tools/bake_place.gd --place ruin_proving --out <dir>`).
##
## Stills: 01 the three walls side by side from the south; 02 the swallowed house from outside;
## 03 from inside it, looking up through the roof; 04 the swallowed wall and its arch, close.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/ruin_states_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const RUIN_VIEWS: Array[Array] = [
	["01-three-walls-side-by-side", Vector3(31.5, 1.7, 41.5), Vector3(31.5, 2.6, 24.0)],
	["02-swallowed-house-from-outside", Vector3(33.0, 1.7, 30.5), Vector3(39.0, 2.6, 37.5)],
	["03-swallowed-house-looking-up", Vector3(39.0, 1.5, 35.9), Vector3(39.0, 4.6, 37.9)],
	["04-swallowed-wall-and-arch", Vector3(38.5, 1.7, 30.5), Vector3(39.5, 2.6, 24.0)],
]


func _views() -> Array[Array]:
	return RUIN_VIEWS


func _label() -> String:
	return "ruin states"

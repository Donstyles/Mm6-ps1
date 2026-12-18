## Run-and-observe for place pipeline story 036 (lead ruling 10): the well, the carts, the crates
## and the shrine pier of the test-only place `prop_proving`, drawn by `kit_trees_shot.gd`'s rig
## (the production shaders at 960 by 540 under xvfb) from this story's eyes. The place is baked
## first to a folder of the caller's (`tools/bake_place.gd --place prop_proving --out <dir>`).
##
## Stills: 01 the well with the whole cart behind it; 02 looking down the well's shaft at the
## water; 03 the shrine pier with crates beside it.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/prop_proving_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const PROP_VIEWS: Array[Array] = [
	["01-well-with-the-cart-behind", Vector3(30.3, 1.7, 32.6), Vector3(34.6, 0.6, 28.4)],
	["02-down-the-wells-shaft", Vector3(32.0, 2.4, 30.8), Vector3(32.0, -2.5, 30.5)],
	["03-shrine-pier-with-crates", Vector3(27.4, 1.7, 32.4), Vector3(27.1, 1.1, 37.2)],
]


func _views() -> Array[Array]:
	return PROP_VIEWS


func _label() -> String:
	return "prop_proving"

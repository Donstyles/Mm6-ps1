## Run-and-observe for place pipeline story 092 (lead ruling 6): the kept enterable house of the
## test-only place `ruin_proving` from inside, looking out through its door and its window at the
## court, drawn by `kit_trees_shot.gd`'s rig (the production shaders at 960 by 540 under xvfb). The
## place is baked first to a folder of the caller's
## (`tools/bake_place.gd --place ruin_proving --out <dir>`).
##
## Still: 01 from the back of the kept house's room at a standing eye, the front wall across the
## frame with the door open and the window beside it, the court and the walls beyond.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/house_door_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## The still's name, its eye and what it looks at, metres (heights over the place's base).
const DOOR_VIEWS: Array[Array] = [
	["01-kept-house-looking-out-through-door-and-window", Vector3(25.0, 1.6, 39.1), Vector3(25.0, 1.35, 35.0)],
]


func _views() -> Array[Array]:
	return DOOR_VIEWS


func _label() -> String:
	return "house door"

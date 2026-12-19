## Run-and-observe for place pipeline story 058 (lead ruling 10; pass A's interim frames): the
## walled town `hill_town`, drawn by `kit_trees_shot.gd`'s rig (the production shaders at 960 by
## 540 under xvfb). The place is baked first to a folder of the caller's
## (`tools/bake_place.gd --place hill_town --out <dir>`).
##
## Stills: a-01 from the arrival outside the lower gate, looking up at the town; a-02 from a street
## inside, looking up the hill; a-03 from the air over the lower gate, the whole town (a builder's
## check for a house in a road or a gap in the wall, not a view the player has).
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/hill_town_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const TOWN_VIEWS: Array[Array] = [
	["interim-a-01-lower-gate-from-the-road", Vector3(91.0, 8.2, 216.0), Vector3(92.2, 17.0, 192.0)],
	["interim-a-02-street-inside-looking-up", Vector3(92.56, 20.2, 179.9), Vector3(96.0, 29.0, 150.0)],
	["interim-a-03-over-the-town", Vector3(92.0, 80.0, 222.0), Vector3(94.0, 30.0, 130.0)],
	["interim-a-04-outside-the-wall-down-sun", Vector3(7.7, 38.0, 101.6), Vector3(28.3, 27.5, 86.4)],
]


func _views() -> Array[Array]:
	return TOWN_VIEWS


func _label() -> String:
	return "hill town"

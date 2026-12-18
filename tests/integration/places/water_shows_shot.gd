## Run-and-observe for place pipeline story 027's defect (baked water never drew; fix ruling 6):
## the pond and the river of the test-only place `terrain_proving`, drawn by `kit_trees_shot.gd`'s
## rig (the production shaders at 960 by 540 under xvfb). The place is baked first to a folder of
## the caller's (`tools/bake_place.gd --place terrain_proving --out <dir>`).
##
## Stills: 01 the pond `mere` (north-east, 20 by 14 m) from its south-west bank with its two decks;
## 02 the river `brook` (north-west, 6 m wide) looking upstream along it from over its lower reach
## (ruling 12 after the first hand-back: no rock face filling the frame).
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/water_shows_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const WATER_VIEWS: Array[Array] = [
	["01-terrain-proving-pond", Vector3(90.0, 5.0, 27.0), Vector3(105.0, -0.4, 13.0)],
	["02-terrain-proving-river", Vector3(8.0, 2.0, 13.6), Vector3(30.0, -0.5, 10.4)],
]


func _views() -> Array[Array]:
	return WATER_VIEWS


func _label() -> String:
	return "water_shows"

## Run-and-observe for place pipeline story 033 (lead ruling 5): the firs, pines, bare trees and far
## forms of the test-only place `wood_proving`, drawn by `kit_trees_shot.gd`'s rig (the production
## shaders at 960 by 540 under xvfb) from this story's eyes. The place is baked first to a folder of
## the caller's (`tools/bake_place.gd --place wood_proving --out <dir>`).
##
## Stills: 01 the fir and pine group south-east of the clearing, across the dirt path; 02 the bare
## tree on the north swell's crest in the north-west corner, alone against the sky; 03 the far forms
## along the east edge behind the near pines and bare trees, from the path's west end, 48 m off.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/kit_conifers_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const WOOD_VIEWS: Array[Array] = [
	["01-fir-and-pine-group", Vector3(29.0, 2.2, 26.0), Vector3(46.0, 6.5, 45.0)],
	["02-bare-tree-against-the-sky", Vector3(17.5, 1.4, 18.0), Vector3(10.0, 7.0, 11.0)],
	["03-far-forms-behind-near-trees", Vector3(10.0, 2.2, 32.0), Vector3(59.0, 6.5, 32.0)],
]


func _views() -> Array[Array]:
	return WOOD_VIEWS


func _label() -> String:
	return "kit_conifers"

## Run-and-observe for place pipeline story 035 (lead ruling 9): the fences and the headstones of
## the test-only place `wood_proving`, drawn by `kit_trees_shot.gd`'s rig (the production shaders at
## 960 by 540 under xvfb) from this story's eyes. The place is baked first to a folder of the
## caller's (`tools/bake_place.gd --place wood_proving --out <dir>`).
##
## Stills: 01 the whole fence along the north side of the path's west end; 02 the broken fence at
## the path's east end, with a gap; 03 the plot of six headstones under the bare tree.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/kit_fence_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const FENCE_VIEWS: Array[Array] = [
	["01-whole-fence-along-the-path", Vector3(3.4, 1.6, 32.4), Vector3(10.5, 0.5, 29.4)],
	["02-broken-fence-with-a-gap", Vector3(51.0, 1.6, 32.4), Vector3(55.2, 0.5, 28.5)],
	["03-headstone-plot", Vector3(45.2, 1.5, 32.3), Vector3(46.1, 0.4, 36.2)],
]


func _views() -> Array[Array]:
	return FENCE_VIEWS


func _label() -> String:
	return "kit_fence"

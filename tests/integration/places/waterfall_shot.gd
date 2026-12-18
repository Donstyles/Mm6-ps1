## Run-and-observe for place pipeline story 030 (lead ruling 11): the waterfall of the test-only
## place `fall_proving`, drawn by `kit_trees_shot.gd`'s rig (the production shaders at 960 by 540
## under xvfb). The place is baked first to a folder of the caller's
## (`tools/bake_place.gd --place fall_proving --out <dir>`, and again with `--haze-preset lilac_valley`).
##
## Stills: 01 the fall from the pool's far bank; 02 from the side, showing the sheet's bow off the
## cliff; 03 close at the foot with the mist. `--tag=<word>` is added to each still's name (the
## haze the bake was made under).
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/waterfall_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir> --tag=default-haze
## [/codeblock]
extends "res://tests/integration/places/kit_trees_shot.gd"

## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const FALL_VIEWS: Array[Array] = [
	["01-fall-from-the-far-bank", Vector3(32.5, 1.7, 45.5), Vector3(32.0, 6.0, 27.0)],
	["02-fall-from-the-side", Vector3(42.5, 5.0, 34.5), Vector3(32.0, 6.0, 27.5)],
	["03-fall-foot-and-mist", Vector3(34.0, 0.7, 36.5), Vector3(32.0, 1.6, 29.5)],
]


func _views() -> Array[Array]:
	var tag: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--tag="):
			tag = "-" + arg.substr("--tag=".length())
	var out: Array[Array] = []
	for view: Array in FALL_VIEWS:
		out.append([str(view[0]) + tag, view[1], view[2]])
	return out


func _label() -> String:
	return "waterfall"

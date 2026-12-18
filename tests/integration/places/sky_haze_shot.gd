## Run-and-observe for place pipeline story 037 (lead rulings 6 and 8): one long view of
## `terrain_proving` from one eye west of the ridge, the ridge and the sky above it in frame, drawn
## as `kit_trees_shot.gd` draws its stand (its rig, the manifest's haze globals and clear colour, its
## sun, and the place's sky scene). The place is baked once a preset to a scratch folder
## (`tools/bake_place.gd --place terrain_proving --haze-preset <name> --out <dir>`), and this script
## is run once a folder with `--preset=<name>`, which only names the still.
##
## Example: as `kit_trees_shot.gd`, with this script's path and `--preset=brown_fog`.
extends "res://tests/integration/places/kit_trees_shot.gd"

## The eye and what it looks at, metres: from the place's west side east to the ridge's crest.
const EYE: Vector3 = Vector3(6.0, 7.0, 40.0)
const LOOK_AT: Vector3 = Vector3(64.0, 12.0, 30.0)


func _views() -> Array[Array]:
	var preset: String = "preset"
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--preset="):
			preset = arg.substr("--preset=".length())
	return [["story-037-terrain-proving-%s" % preset, EYE, LOOK_AT]]


func _label() -> String:
	return "sky_haze"

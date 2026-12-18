## Run-and-observe for place pipeline story 038 (lead rulings 9 and 20): `terrain_proving` from the
## eye of its `crest_overlook` on the ridge's crest, looking east: the ruined tower's far form and
## the far keep's beyond the rim, 30 degrees or more of bearing apart, among the four far layers. Drawn as `sky_haze_shot.gd`
## draws its view (the rig of `kit_trees_shot.gd`, which adds the place's sky and far scenes).
##
## Example: as `kit_trees_shot.gd`, with this script's path.
extends "res://tests/integration/places/kit_trees_shot.gd"

## The eye (the overlook's plan, the bake report's eye height over the crest) and what it looks at.
const EYE: Vector3 = Vector3(64.0, 15.5, 50.0)
const LOOK_AT: Vector3 = Vector3(264.0, 30.0, 50.0)


func _views() -> Array[Array]:
	return [["story-038-terrain-proving-landmark-from-overlook", EYE, LOOK_AT]]


func _label() -> String:
	return "landmark_overlook"

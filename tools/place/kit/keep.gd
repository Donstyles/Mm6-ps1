## The kit's keep (place pipeline story 044): `keep(builder, at, footprint, floors)`, the great tower
## of a castle, built as `PlaceKitTower` builds a tower (walls, floors as rooms with the head lip of
## lead ruling 7, a switchback a storey in alternating lanes, loopholes, a door and a crown with a
## seeded top profile) from the `keep` group of `place_kit_tower_knobs.json`: its own wall
## thickness, floor height, floor thickness, stair width, loopholes a wall a floor and `floors_max`.
## Each floor is a room and takes a light layer (story 009), so a keep's floors count against the
## 18 room layers; `floors_max` is held to at most 18 by the data's rule. Its budget row is `keep`,
## counting its shell; its stairs are their own pieces (lead ruling 5).
##
## `params`: `footprint` (or `plan`), the outer plan x by z metres; `floors`; `height` (default
## `floors` times `floor_height`); `profile` and `shader`, as a tower's.
##
## Example:
## ```
## var keep := PlaceKitKeep.new(house_knobs, tower_knobs, stair_knobs, budgets)
## keep.keep(builder, Vector3(0, 0, 0), Vector2(16, 12), 4, &"castle/keep")
## ```
class_name PlaceKitKeep
extends PlaceKitTower

## The budget row this piece is held to.
const KEEP_KIND: StringName = &"keep"


## Builds keep `piece_name` with its ground's middle at `at`, its outer plan `footprint` (x by z
## metres) and `floors` floors of the `keep` group's `floor_height`. `params` may add `height`,
## `profile` and `shader`. Returns the shell's triangles.
func keep(builder: PlaceBuilder, at: Vector3, footprint: Vector2, floors: int, piece_name: StringName,
		params: Dictionary = {}) -> int:
	var all: Dictionary = params.duplicate()
	all["footprint"] = footprint
	all["floors"] = floors
	return build(builder, Transform3D(Basis.IDENTITY, at), all, Detail.NEAR, piece_name)


## Returns `KEEP_KIND`.
func kind() -> StringName:
	return KEEP_KIND


## Returns the `keep` group.
func _group() -> StringName:
	return &"keep"

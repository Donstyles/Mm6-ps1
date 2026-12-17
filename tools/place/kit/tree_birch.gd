## The birch (place pipeline story 032): a slender pale trunk with seeded dark marks, branches that
## rise steeply and fall at their tips, and small upright leaf cards, so the wood behind shows
## through. Its parts are `PlaceTreeParts`'; what makes it a birch is its row of the kinds' table in
## `place_kit_tree_knobs.json` (its trunk paler than the broadleaf's by `paler_by` or more) and the
## marks this file lays. An original shape: the owner's references set its mood (pale birches in a
## green wood), never its lines.
##
## A mark is a small dark quad standing just off the trunk, facing out, colliding with nothing: the
## size's `marks` of them times the kind's `marks_share`, each at a seeded height between
## `mark_from` of the height and the crown's foot and at a seeded turn about the trunk.
##
## `params` are `PlaceTreeBroadleaf`'s. Built through `PlacePlantSpec.plant` with kind `birch`.
##
## Example: `PlacePlantSpec.new(&"birch", &"wood_birch_1", {"height": 10.0, "spread": 5.0, "density": 0.8})`.
class_name PlaceTreeBirch
extends RefCounted

## The plant kind and its row of the kinds' table.
const KIND: StringName = &"birch"
## What a mark's seed is named after the plant's.
const MARK_SEED: String = "%s/marks"


## Builds birch `plant_name` at `frame` from `params`, its base on `ground` (a callable
## `(x, z) -> y`, or an invalid one for level ground at the frame). Returns its shape, or null when
## refused (a line in `builder.check()` naming the plant).
static func build(builder: PlaceBuilder, frame: Transform3D, plant_name: StringName, params: Dictionary,
		ground: Callable, knobs: PlaceKitTreeKnobs, marks: PlaceMarkKnobs) -> PlaceTreeParts.Shape:
	var shape: PlaceTreeParts.Shape = PlaceTreeParts.build(builder, frame, plant_name, KIND, params, ground, knobs, marks)
	if shape != null:
		shape.triangles += lay_marks(builder, shape, plant_name, knobs)
	return shape


## Lays the trunk marks of `shape` (the tree `plant_name`). Returns how many triangles they made.
static func lay_marks(builder: PlaceBuilder, shape: PlaceTreeParts.Shape, plant_name: StringName,
		knobs: PlaceKitTreeKnobs) -> int:
	var kind: PlaceKitTreeKnobs.Kind = knobs.kinds[KIND]
	var count: int = roundi(knobs.sizes[shape.size].marks * kind.marks_share)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(StringName(MARK_SEED % plant_name))
	var kept_tile: String = builder.current_tile()
	builder.tile(knobs.mark_tile)
	var made: int = 0
	for i: int in count:
		var over: float = shape.height * rng.randf_range(knobs.mark_from, kind.crown_start)
		var angle: float = rng.randf() * TAU
		var out: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		var radius: float = shape.radius_at(over)
		var middle: Vector3 = shape.axis_at(over) + out * radius * (1.0 + knobs.mark_proud)
		var side: Vector3 = Vector3.UP.cross(out) * radius * knobs.mark_width_share * 0.5
		var up: Vector3 = Vector3.UP * knobs.mark_height * 0.5
		made += builder.quad(PlaceTreeParts.SHADER, middle - side - up, middle + side - up, middle + side + up,
				middle - side + up, out, false)
	builder.tile(kept_tile)
	return made

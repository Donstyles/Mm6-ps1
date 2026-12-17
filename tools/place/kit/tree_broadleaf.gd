## The broadleaf tree (place pipeline story 032): a thick dark trunk on root ridges, long low
## branches and a broad crown of wide, leaning leaf cards. Its parts are `PlaceTreeParts`'; what
## makes it a broadleaf is its row of the kinds' table in `place_kit_tree_knobs.json`. An original
## shape: the owner's references set its mood (broad dark crowns), never its lines.
##
## `params`: `height` in metres (4 to 20; the size follows), `spread` in metres across the crown,
## `density` from above 0 to 1 (the share of its leaf cards). Built through
## `PlacePlantSpec.plant` with kind `broadleaf`, which opens and closes the plant.
##
## Example: `PlacePlantSpec.new(&"broadleaf", &"wood_oak_1", {"height": 16.0, "spread": 12.0, "density": 1.0})`.
class_name PlaceTreeBroadleaf
extends RefCounted

## The plant kind and its row of the kinds' table.
const KIND: StringName = &"broadleaf"


## Builds broadleaf `plant_name` at `frame` from `params`, its base on `ground` (a callable
## `(x, z) -> y`, or an invalid one for level ground at the frame). Returns its shape, or null when
## refused (a line in `builder.check()` naming the plant).
static func build(builder: PlaceBuilder, frame: Transform3D, plant_name: StringName, params: Dictionary,
		ground: Callable, knobs: PlaceKitTreeKnobs, marks: PlaceMarkKnobs) -> PlaceTreeParts.Shape:
	return PlaceTreeParts.build(builder, frame, plant_name, KIND, params, ground, knobs, marks)

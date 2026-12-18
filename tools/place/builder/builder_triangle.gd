## One triangle the place builder made (ADR-0001 Decision 6, step 1): its corners, its room, its
## shader, its ground kind, its tile, its part, whether it collides, and the builder call that made it.
##
## The corners are in the engine's front-face order: clockwise seen from the front, the order
## the look test's working meshes used. So `facing()`, the front face's direction, is
## `(c - a).cross(b - a)` and a cell writer copies the corners straight.
##
## Example: `tri.call_label()` is `"wall #12"` for a triangle the twelfth `wall` call made.
class_name BuilderTriangle
extends RefCounted

## `smooth_group` of a worn slab's joint bevel (`PlaceWornStone._strip`; story 087 ruling 29): its
## light is smoothed only among the joint's own faces, never into the slab's top.
const SMOOTH_JOINT: int = 1
## `call_name` of a triangle `PlaceBuilder.card` made.
const CARD_CALL: StringName = &"card"

## The first corner.
var a: Vector3 = Vector3.ZERO
## The second corner.
var b: Vector3 = Vector3.ZERO
## The third corner.
var c: Vector3 = Vector3.ZERO
## Texture coordinates at a, b and c, in metres or in the card's 0 to 1.
var uvs: PackedVector2Array = PackedVector2Array()
## A sprite's corner offsets in view space (x right, y up, metres) at a, b and c; empty for any
## other surface. The sprite shader moves each corner out from the centre by its offset.
var offsets: PackedVector2Array = PackedVector2Array()
## The room number current when it was built, or -1 for none.
var room: int = -1
## The production shader that draws it (`PlaceShaderTable`).
var shader: StringName = &""
## The ground kind current when it was built.
var ground_kind: StringName = &""
## The tile current when it was built: a texture's path, or "" for none (`PlaceBuilder.tile`).
var tile: String = ""
## The ground kinds it is drawn with, blended (place pipeline story 029): the blend shader's base,
## then its first overlay, then its second, one to three of them; empty for any other surface,
## which is drawn with `tile` alone. Set by `PlaceBuilder.terrain` from `PlaceGroundBlend`.
var blend_kinds: PackedStringArray = PackedStringArray()
## Each of `blend_kinds`' texture (a path) and the metres one repeat of it covers.
var blend_tiles: PackedStringArray = PackedStringArray()
var blend_metres: PackedFloat32Array = PackedFloat32Array()
## The blend shader's `UV2` at a, b and c (x: the first overlay's weight over the base, y: the
## second overlay's over both); empty for any surface with no `blend_kinds`.
var weights: PackedVector2Array = PackedVector2Array()
## The index of the part it belongs to in `PlaceBuilder.parts()`, or -1.
var part: int = -1
## The index of the plant it belongs to in `PlaceBuilder.plant_names()`, or -1 (story 031).
var plant: int = -1
## True when it collides (story 012); cards and sprites never do.
var solid: bool = true
## True when it is walked only (ADR-0001 Amendment 2026-12-14 (e); story 087 ruling 16): collision,
## navigation and the world's measure, with no picture, no light sample and no shader.
var walked_only: bool = false
## The light's smoothing group (story 087 ruling 29): a corner's normal is smoothed only over the
## triangles at its vertex in the same group (and within `smooth_degrees`), so 0, every surface's,
## smooths as before and a joint bevel (`SMOOTH_JOINT`) meets the slab's top at a hard edge.
var smooth_group: int = 0
## True for a face lit as the ground at `foot` is, at every corner (a ground cover card, place
## pipeline story 034 ruling 12): the light bake reads one sample there, facing `foot_facing`, for all three
## corners, never calls a corner buried, and leaves the face out of the scene that shades.
var foot_lit: bool = false
## Where a `foot_lit` face reads its light: a point on the ground (the top of a bush's mound, which
## closes over the ground), the place's coordinates.
var foot: Vector3 = Vector3.ZERO
## The unit direction the ground faces at `foot`, the normal the light is read with there.
var foot_facing: Vector3 = Vector3.UP
## The depth of water under a, b and c, metres (the surface less the bed, under 0 where the bed
## stands over it), on a water surface `PlaceBuilder.water` laid (place pipeline story 027's fix,
## rulings 1 and 2); empty for any other face. The light bake lights such a face as open ground
## facing up and the cell writer gives each corner its cover (the vertex colour's alpha) by its depth.
var depths: PackedFloat32Array = PackedFloat32Array()
## The cover (the vertex colour's alpha) at a, b and c of a face of falling water or mist
## (`PlaceKitWaterfall`, place pipeline story 030): 1 shows the tile's own cover, 0 nothing; empty
## for any other face. The light bake lights such a face as open ground facing up at each corner
## (or at `foot` when it is `foot_lit`), never black, and the cell writer writes the cover. A
## corner sunk in the ground, which no light reaches, takes the light at `foot` (the fall's lip).
var covers: PackedFloat32Array = PackedFloat32Array()
## The builder method that made it.
var call_name: StringName = &""
## That method's count in the script, from 1.
var call_number: int = 0


## Returns the front face's unit direction, or zero for a triangle with no area.
func facing() -> Vector3:
	var n: Vector3 = (c - a).cross(b - a)
	if n.length_squared() == 0.0:
		return Vector3.ZERO
	return n.normalized()


## Returns true when the builder made it as a sprite: it carries corner offsets, every corner
## sits at its centre, and it has no area. The weld keeps it whatever its area (story 006b).
func is_sprite() -> bool:
	return not offsets.is_empty()


## Returns true when the builder made it as a cut-out card (`PlaceBuilder.card`): open by nature,
## never masonry (story 032 rulings 8 and 9).
func is_card() -> bool:
	return call_name == CARD_CALL


## Returns true when it is a water surface `PlaceBuilder.water` laid: it carries `depths`.
func is_water() -> bool:
	return depths.size() == 3


## Returns true when it is a face of falling water or mist a waterfall laid: it carries `covers`.
func is_fall() -> bool:
	return covers.size() == 3


## Returns true when it is drawn blended: it carries `blend_kinds` and `weights`.
func is_blended() -> bool:
	return not blend_kinds.is_empty()


## Returns what tells its material from another's: `tile`, or for a blended triangle its kinds
## joined by "__" (one look table a bake, so the kinds name the tiles and their sizes).
func tile_key() -> String:
	return "__".join(blend_kinds) if is_blended() else tile


## Returns the triangle's middle, the mean of its corners.
func middle() -> Vector3:
	return (a + b + c) / 3.0


## Returns the call that made it as the report quotes it: `"<method> #<count>"`.
func call_label() -> String:
	return "%s #%d" % [call_name, call_number]

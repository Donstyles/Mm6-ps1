## Which render layers a dynamic light reaches (ADR-0002 Decision 12, "A light's mask"): pure and
## static, nothing allocated. A light's mask holds the layer of its room and the layer of every
## room joined to that room by an opening within the light's reach (the distance from the light to
## the opening's rectangle) whose door is not shut. Layers 1 and 20 are held back and never set
## here; rooms hold 2 to 19. `LightPool.apply_masks` calls it for each lit light.
##
## Example:
## [codeblock]
## var mask: int = LightMasks.mask_of(room, light_position, reach, manifest, place_view)
## light.light_cull_mask = mask
## [/codeblock]
class_name LightMasks
extends RefCounted


## The cull-mask bit of render layer `layer` (1 to 20); 0 for a layer outside that.
##
## Example: `LightMasks.layer_bit(2)` is 2.
static func layer_bit(layer: int) -> int:
	if layer < 1 or layer > 20:
		return 0
	return 1 << (layer - 1)


## The distance from `point` to `opening`'s rectangle: along the normal to its plane, and past its
## edges along its two axes (Decision 7's `d`, `x` and `y`, taken as one length).
##
## Example: a point 2 m in front of the rectangle's middle is 2.0 m away.
static func distance_to_opening(point: Vector3, opening: OpeningInfo) -> float:
	var offset: Vector3 = point - opening.centre
	var d: float = offset.dot(opening.normal)
	var x: float = maxf(0.0, absf(offset.dot(opening.axis_u)) - opening.half_u)
	var y: float = maxf(0.0, absf(offset.dot(opening.axis_v)) - opening.half_v)
	return sqrt(d * d + x * x + y * y)


## The cull mask for a light of `reach` at `position` standing in room `room` of `manifest`: its
## room's layer plus the layer of each room joined by an opening within `reach`, an opening whose
## door `view.door_shut` says is shut joining nothing. A `room` outside the manifest's rooms gives 0.
## A joined room whose layer is not 2 to 19 (not yet given by the bake) adds nothing.
##
## Example:
## [codeblock]
## var mask: int = LightMasks.mask_of(0, Vector3(-4, 1, 0), 3.0, manifest, view)
## [/codeblock]
static func mask_of(room: int, position: Vector3, reach: float, manifest: PlaceManifest,
		view: PlaceRenderView) -> int:
	if room < 0 or room >= manifest.rooms.size():
		return 0
	var mask: int = layer_bit(manifest.rooms[room].layer)
	for opening: OpeningInfo in manifest.openings:
		var other: int = -1
		if opening.room_a == room:
			other = opening.room_b
		elif opening.room_b == room:
			other = opening.room_a
		if other < 0 or other >= manifest.rooms.size():
			continue
		if distance_to_opening(position, opening) > reach:
			continue
		if opening.door != "" and view != null and view.door_shut(opening.door):
			continue
		mask |= layer_bit(manifest.rooms[other].layer)
	return mask

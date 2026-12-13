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
## room's layer plus the layer of every room reached over a chain of openings (lead ruling
## 2026-12-14, amending ADR-0002 Decision 12). From the light's room, each opening whose rectangle
## lies within `reach` of the LIGHT (not of the previous opening) adds the room on its other side,
## and the same test is repeated from each room added, until none is added; a loop of rooms ends
## because a room is added once. An opening whose door `view.door_shut` says is shut joins nothing,
## so a shut link cuts the chain there. A `room` outside the manifest's rooms gives 0. A room whose
## layer is not 1 to 20 (not yet given by the bake) adds no bit but still carries the chain.
## `scratch` is a byte array the caller keeps between calls, so the search allocates nothing once it
## has grown to the rooms' count; with none handed, one is made.
##
## Example:
## [codeblock]
## var mask: int = LightMasks.mask_of(0, Vector3(-4, 1, 0), 3.0, manifest, view)
## [/codeblock]
static func mask_of(room: int, position: Vector3, reach: float, manifest: PlaceManifest,
		view: PlaceRenderView, scratch: PackedByteArray = PackedByteArray()) -> int:
	var count: int = manifest.rooms.size()
	if room < 0 or room >= count:
		return 0
	scratch.resize(count)
	scratch.fill(0)
	scratch[room] = 1
	var mask: int = layer_bit(manifest.rooms[room].layer)
	var added: bool = true
	while added:
		added = false
		for opening: OpeningInfo in manifest.openings:
			var a: int = opening.room_a
			var b: int = opening.room_b
			if a < 0 or a >= count or b < 0 or b >= count or scratch[a] == scratch[b]:
				continue
			if distance_to_opening(position, opening) > reach:
				continue
			if opening.door != "" and view != null and view.door_shut(opening.door):
				continue
			var joined: int = b if scratch[a] == 1 else a
			scratch[joined] = 1
			mask |= layer_bit(manifest.rooms[joined].layer)
			added = true
	return mask

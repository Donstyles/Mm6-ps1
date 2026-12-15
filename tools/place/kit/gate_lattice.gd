## The kit's lattice gate leaf (place pipeline story 046): the art bible's shortcut hardware
## (Section 3), an open diagonal lattice and a ring in dark iron, at least half open so the far side
## shows, never a slab. The ring is at hand height, square to the leaf so it stands out of both
## faces, and carries the bar on the leaf's back, the wrong side, where it shows too.
##
## It is built as a part (mover style) at rest, shut: `piece_name` is the part's placement id, of
## kind `PART_KIND`. It declares its travel (`PlaceBuilder.travel`, story 069): it swings toward
## its front about its hinge, so its travel is the reach of its free edge, `width` along the
## frame's +z and `width` along its -x (`PlacePart.travel`, a door's swing).
##
## The leaf stands in `frame`: its origin on the sill's top under the leaf's middle, x across, y up,
## z through, its front looking along +z, its hinge on the -x side. `params`: `width` and `height`
## (metres), `lift` (its foot over the sill, default 0), `shader` (default `DEFAULT_SHADER`). The
## lattice is `PlaceKitIron.lattice` with the `lattice_*` figures; the ring is centred
## `ring_height` over the sill, `ring_inset` in from the free edge. Every figure is a field of
## `place_kit_gate_knobs.json` (`PlaceKitGateKnobs`); its faces take `iron_tile`, and the tile
## current before is current after. Refused, by a line in `builder.check()`: a leaf too small for
## its rim and a bar, or one the ring does not fit on.
class_name PlaceKitGateLattice
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"gate_lattice"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"gate"

var _knobs: PlaceKitGateKnobs = null
var _ring_triangles: Vector2i = Vector2i.ZERO
var _ring_centre: Vector3 = Vector3.ZERO


## Makes a lattice leaf laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitGateKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the first and one past the last index, in `builder.triangles()`, of the ring the last
## leaf was laid with.
func last_ring_triangles() -> Vector2i:
	return _ring_triangles


## Returns the centre of the last leaf's ring, in the place's space.
func last_ring_centre() -> Vector3:
	return _ring_centre


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitGateKnobs = _knobs
	var width: float = float(params.get("width", 0.0))
	var height: float = float(params.get("height", 0.0))
	var lift: float = float(params.get("lift", 0.0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var reach: float = k.ring_radius + k.ring_section * 0.5
	if width <= 2.0 * k.lattice_rim + k.lattice_bar or height <= 2.0 * k.lattice_rim + k.lattice_bar:
		builder.add_problem("kit gate lattice '%s': %.2f m by %.2f m, too small for its rim and a bar"
				% [piece_name, width, height])
		return 0
	if k.ring_height - reach < lift or k.ring_height + reach > lift + height or k.ring_inset >= width * 0.5:
		builder.add_problem("kit gate lattice '%s': its ring at %.2f m does not fit on a leaf from %.2f m to %.2f m"
				% [piece_name, k.ring_height, lift, lift + height])
		return 0
	var kept_tile: String = builder.current_tile()
	builder.part(String(piece_name), PART_KIND)
	builder.travel((frame.basis.z.normalized() - frame.basis.x.normalized()) * width)
	builder.tile(k.iron_tile)
	var made: int = PlaceKitIron.lattice(builder, shader, frame * Transform3D(Basis.IDENTITY, Vector3(0.0, lift, 0.0)),
			width, height, k.lattice_thick, k.lattice_bar, k.lattice_pitch, k.lattice_rim)
	var centre: Vector3 = Vector3(width * 0.5 - k.ring_inset, k.ring_height, 0.0)
	var first: int = builder.triangles().size()
	made += PlaceKitIron.ring(builder, shader, frame, centre, k.ring_radius, k.ring_section, roundi(k.ring_sides))
	_ring_triangles = Vector2i(first, builder.triangles().size())
	_ring_centre = frame * centre
	var s: float = k.latch_section
	made += PlaceKitIron.block(builder, shader, frame,
			Vector3(centre.x - k.latch_back, k.ring_height - s * 0.5, -k.lattice_thick - s),
			Vector3(width * 0.5 + k.latch_reach, k.ring_height + s * 0.5, -k.lattice_thick), INF)
	builder.tile(kept_tile)
	builder.end_part()
	return made

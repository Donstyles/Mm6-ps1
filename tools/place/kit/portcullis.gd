## The kit's portcullis (place pipeline story 046): a heavier leaf of the same open diagonal
## lattice in dark iron as the gate (art bible Section 3, "Shortcut hardware": when hardware could
## suit its region or match the signature, choose the signature), with no ring: it is worked from
## elsewhere.
##
## It is built as a part (mover style) at rest, down: `piece_name` is the part's placement id, of
## kind `PART_KIND`. It declares its travel (`PlaceBuilder.travel`, story 069): it rises its own
## height along the frame's +y.
##
## It stands in `frame` as the gate leaf does (`PlaceKitGateLattice`): its origin on the sill's top
## under its middle, x across, y up, z through. `params`: `width` and `height` (metres), `lift`
## (its foot over the sill, default 0), `shader` (default `DEFAULT_SHADER`). The lattice is
## `PlaceKitIron.lattice` with the `portcullis_*` figures of `place_kit_gate_knobs.json`
## (`PlaceKitGateKnobs`); its faces take `iron_tile`, and the tile current before is current after.
## Refused, by a line in `builder.check()`: a leaf too small for its rim and a bar.
class_name PlaceKitPortcullis
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"portcullis"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"portcullis"

var _knobs: PlaceKitGateKnobs = null


## Makes a portcullis laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitGateKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitGateKnobs = _knobs
	var width: float = float(params.get("width", 0.0))
	var height: float = float(params.get("height", 0.0))
	var lift: float = float(params.get("lift", 0.0))
	if width <= 2.0 * k.portcullis_rim + k.portcullis_bar or height <= 2.0 * k.portcullis_rim + k.portcullis_bar:
		builder.add_problem("kit portcullis '%s': %.2f m by %.2f m, too small for its rim and a bar"
				% [piece_name, width, height])
		return 0
	var kept_tile: String = builder.current_tile()
	builder.part(String(piece_name), PART_KIND)
	builder.travel(frame.basis.y.normalized() * height)
	builder.tile(k.iron_tile)
	var made: int = PlaceKitIron.lattice(builder, StringName(str(params.get("shader", DEFAULT_SHADER))),
			frame * Transform3D(Basis.IDENTITY, Vector3(0.0, lift, 0.0)), width, height, k.portcullis_thick,
			k.portcullis_bar, k.portcullis_pitch, k.portcullis_rim)
	builder.tile(kept_tile)
	builder.end_part()
	return made

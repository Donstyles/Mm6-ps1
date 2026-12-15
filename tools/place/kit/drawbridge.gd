## The kit's drawbridge (place pipeline story 046): a deck of timber planks bound by two iron
## straps (art bible Section 4: timber in Ochre, Iron for shortcut hardware), raised against its
## frame at rest and lowered over its hinge to be walked.
##
## It is built as a part (mover style) at rest, raised: `piece_name` is the part's placement id, of
## kind `PART_KIND`. It declares its travel (`PlaceBuilder.travel`, story 069): lowered, the deck
## lies flat from the hinge out along the frame's +z, its top flush with the hinge; its box at rest
## moved by (0, -`deck_thick`, `length` - `deck_thick`) in the frame's axes covers that, so the
## swept box holds the whole quarter turn.
##
## It stands in `frame`: its origin on the hinge line's middle, x along the hinge, y up, z out; the
## deck stands from the hinge `length` up and `deck_thick` out, its inner face on the frame's front,
## the straps on its outer face (under it, lowered). `params`: `width` and `length` (metres),
## `shader` (default `DEFAULT_SHADER`). The planks are as many as are nearest `width` over
## `plank_width`, `plank_gap` apart, each face cut at most `face_step` long; every figure is a field
## of `place_kit_gate_knobs.json` (`PlaceKitGateKnobs`). The planks take `timber_tile` and the
## straps `iron_tile`, and the tile current before is current after. Refused, by a line in
## `builder.check()`: a deck too short for its straps or narrower than a plank.
class_name PlaceKitDrawbridge
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"drawbridge"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"drawbridge"

var _knobs: PlaceKitGateKnobs = null
var _hinge: PackedVector3Array = PackedVector3Array()


## Makes a drawbridge laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitGateKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the two ends of the last deck's hinge line, in the place's space.
func last_hinge() -> PackedVector3Array:
	return _hinge


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitGateKnobs = _knobs
	var width: float = float(params.get("width", 0.0))
	var length: float = float(params.get("length", 0.0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	if width < k.plank_width or length <= 2.0 * (k.strap_inset + k.strap_width):
		builder.add_problem("kit drawbridge '%s': %.2f m wide and %.2f m long, too small for a plank and its straps"
				% [piece_name, width, length])
		return 0
	var kept_tile: String = builder.current_tile()
	var t: float = k.deck_thick
	builder.part(String(piece_name), PART_KIND)
	builder.travel(frame.basis * Vector3(0.0, -t, length - t))
	builder.tile(k.timber_tile)
	var made: int = 0
	var planks: int = maxi(1, roundi(width / k.plank_width))
	var each: float = width / planks
	for i: int in planks:
		var x0: float = -width * 0.5 + i * each + (k.plank_gap * 0.5 if i > 0 else 0.0)
		var x1: float = -width * 0.5 + (i + 1) * each - (k.plank_gap * 0.5 if i < planks - 1 else 0.0)
		made += PlaceKitIron.block(builder, shader, frame, Vector3(x0, 0.0, 0.0), Vector3(x1, length, t), k.face_step)
	builder.tile(k.iron_tile)
	for y: float in [k.strap_inset, length - k.strap_inset - k.strap_width]:
		made += PlaceKitIron.block(builder, shader, frame, Vector3(-width * 0.5, y, t),
				Vector3(width * 0.5, y + k.strap_width, t + k.strap_thick), k.face_step)
	builder.tile(kept_tile)
	builder.end_part()
	_hinge = PackedVector3Array([frame * Vector3(-width * 0.5, 0.0, 0.0), frame * Vector3(width * 0.5, 0.0, 0.0)])
	return made

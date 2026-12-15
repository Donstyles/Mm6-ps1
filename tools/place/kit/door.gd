## The kit's door (place pipeline story 050): a timber slab in a frame of two jambs and a head,
## swinging about its hinge to its pose `open`.
##
## The frame is the place's (built in the tile current before); the slab is built as a part (mover
## style) at rest, shut: `piece_name` is the part's placement id, of kind `PART_KIND`. It records
## its pose `OPEN` (`PlaceBuilder.pose`, story 050 lead ruling 1): a turn of `door_swing` degrees
## about its hinge, its free edge swinging toward the frame's +z; and declares its travel as the
## gate leaf does (story 069), the reach of its free edge. Open, the slab lies against the hinge
## jamb's side of the opening and leaves the rest clear (`last_clear`); shut, it fills the opening
## but for its gap all round. Its `open_poses` is `OPEN` (story 053 lead ruling 2).
##
## It stands in `frame`: its origin on the floor under the opening's middle, x across, y up, z
## through, its front (the swing side) looking along +z, its hinge on the -x side at the slab's
## front face. `params`: `width` and `height`, the clear opening between the jambs and under the
## head (metres), `shader` (default `DEFAULT_SHADER`). Every figure is a field of
## `place_kit_mechanism_knobs.json` (`PlaceKitMechanismKnobs`); the slab takes `timber_tile`, and
## the tile current before is current after. Refused, by a line in `builder.check()`: a door whose
## open pose would leave less clear than `door_clear_width` by `door_clear_height`.
class_name PlaceKitDoor
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"door"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"door"
## The slab's swung pose.
const OPEN: StringName = &"open"

var _knobs: PlaceKitMechanismKnobs = null
var _clear: Vector2 = Vector2.ZERO
var _hinge: Vector3 = Vector3.ZERO


## Makes a door laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitMechanismKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Builds a door, part `part_id`, with `builder` in `frame` sized by `params`, at NEAR: the call a
## place script makes, the id first so the part id check reads it (`PartIdScan`, story 051 lead
## ruling 6). Returns how many triangles it made.
func door(part_id: String, builder: PlaceBuilder, frame: Transform3D, params: Dictionary) -> int:
	return build(builder, frame, params, Detail.NEAR, StringName(part_id))


## Returns the last door's clear opening with the slab open: metres across (from the open slab's
## face to the far jamb) and high (floor to head).
func last_clear() -> Vector2:
	return _clear


## Returns a point on the last door's hinge axis (on the floor), in the place's space; the axis is
## the frame's y.
func last_hinge() -> Vector3:
	return _hinge


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitMechanismKnobs = _knobs
	var width: float = float(params.get("width", 0.0))
	var height: float = float(params.get("height", 0.0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var t: float = k.door_thick
	var g: float = k.door_gap
	var clear: Vector2 = Vector2(width - g - t, height)
	if clear.x < k.door_clear_width or clear.y < k.door_clear_height:
		builder.add_problem("kit door '%s': %.2f m by %.2f m leaves %.2f m by %.2f m open, under %.2f m by %.2f m"
				% [piece_name, width, height, clear.x, clear.y, k.door_clear_width, k.door_clear_height])
		return 0
	var made: int = 0
	var hw: float = width * 0.5
	var fd: float = k.frame_depth * 0.5
	var top: float = height + k.head_height
	for x0: float in [-hw - k.jamb_width, hw]:
		made += PlaceKitIron.block(builder, shader, frame, Vector3(x0, 0.0, -fd), Vector3(x0 + k.jamb_width, top, fd),
				k.face_step)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hw, height, -fd), Vector3(hw, top, fd), k.face_step)
	var kept_tile: String = builder.current_tile()
	builder.part(String(piece_name), PART_KIND)
	builder.move_seconds(_knobs.door_seconds)
	builder.travel((frame.basis.z.normalized() - frame.basis.x.normalized()) * (width - 2.0 * g))
	var hinge: Vector3 = Vector3(-hw + g, 0.0, t * 0.5)
	var swing: Transform3D = Transform3D(Basis(Vector3.UP, -deg_to_rad(k.door_swing)), Vector3.ZERO)
	var local_move: Transform3D = Transform3D(Basis.IDENTITY, hinge) * swing * Transform3D(Basis.IDENTITY, -hinge)
	builder.pose(String(piece_name), OPEN, frame * local_move * frame.affine_inverse())
	builder.open_poses([OPEN] as Array[StringName])
	builder.tile(k.timber_tile)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hw + g, g, -t * 0.5), Vector3(hw - g, height - g, t * 0.5),
			k.face_step)
	builder.tile(kept_tile)
	builder.end_part()
	_clear = clear
	_hinge = frame * hinge
	return made

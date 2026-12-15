## The kit's gate frame and the leaves it holds (place pipeline story 046): an iron frame (two
## jambs, a head and a sill) standing in an opening, and the calls that hang a lattice gate
## (`PlaceKitGateLattice`), a portcullis (`PlaceKitPortcullis`) or a drawbridge
## (`PlaceKitDrawbridge`) in it, each a part at rest with its travel declared, and declare the
## opening it closes. A place script never holds an opening number (lead ruling 3).
##
## The frame stands in `frame`: its origin on the ground under the opening's middle, x across, y
## up, z through, its front looking along +z (into the room in front). It is `span` wide and
## `height` high outside, `frame_depth` through; each jamb is `jamb_width` wide, the head
## `head_height` high, and the sill `sill_height` deep, its top flush with the ground so it is
## walked over. Its clear area (`frame_rect`) is the rectangle inside the jambs, from the sill to the
## head. Each leaf fills it but for `leaf_gap` on every side, at rest: a lattice gate shut, swinging
## toward the front; a portcullis down, rising; a drawbridge raised against the frame's front, its
## hinge on the sill's top front edge (`sill_edge`), lowering to the front. Every figure is a field
## of `place_kit_gate_knobs.json` (`PlaceKitGateKnobs`). The frame is laid in the room current, its
## faces each cut at most `face_step` long and taking `iron_tile`; the tile current before is
## current after. It is not a part: it collides and is walked as the place's own.
##
## `build(builder, frame, {"span", "height"}, detail, piece_name)` lays a frame anywhere;
## `gate_frame(wall, span)` lays one in an `AshlarWall`'s arched opening (story 042), as high as the
## opening's clear rectangle, centred in it and in the wall's thickness. Refused, by a line in
## `builder.check()`: a frame too small for its jambs, head and a leaf; a span wider than the wall's
## opening. A leaf asked for before any frame builds nothing and returns 0.
##
## Example:
## ```
## var gate := PlaceKitGate.new(gate_knobs, budgets)
## var rect := gate.gate_frame(wall, 2.4)
## gate.gate_lattice("gate_court/gate/north")
## gate.opening(&"court", &"outside", rect)   # its door is the gate's id
## ```
class_name PlaceKitGate
extends PlaceKitPiece

## The budget row the frame is held to.
const KIND: StringName = &"gate_frame"

var _knobs: PlaceKitGateKnobs = null
var _lattice: PlaceKitGateLattice = null
var _portcullis: PlaceKitPortcullis = null
var _drawbridge: PlaceKitDrawbridge = null
var _builder: PlaceBuilder = null
var _frame: Transform3D = Transform3D.IDENTITY
var _span: float = 0.0
var _height: float = 0.0
var _door: String = ""


## Makes a gate frame and its leaves laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitGateKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs
	_lattice = PlaceKitGateLattice.new(knobs, budgets)
	_portcullis = PlaceKitPortcullis.new(knobs, budgets)
	_drawbridge = PlaceKitDrawbridge.new(knobs, budgets)


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the lattice leaf piece, which holds the last ring laid.
func lattice_piece() -> PlaceKitGateLattice:
	return _lattice


## Returns the portcullis piece.
func portcullis_piece() -> PlaceKitPortcullis:
	return _portcullis


## Returns the drawbridge piece, which holds the last hinge laid.
func drawbridge_piece() -> PlaceKitDrawbridge:
	return _drawbridge


## Lays a frame `span` wide in the arched opening of `wall` (the `AshlarWall` last built with one),
## with the builder that laid the wall, and returns the frame's clear rectangle (`frame_rect`);
## null for a wall with no opening or a refused frame. `piece_name` names it in budget lines.
func gate_frame(wall: AshlarWall, span: float, piece_name: StringName = &"gate_frame") -> OpeningRect:
	var rect: OpeningRect = wall.opening_rect() if wall != null else null
	var builder: PlaceBuilder = wall.opening_builder() if wall != null else null
	if rect == null or builder == null:
		return null
	if span > 2.0 * rect.half_u + 1e-6:
		builder.add_problem("kit gate frame '%s': %.2f m wide in an opening %.2f m wide" % [piece_name, span,
				2.0 * rect.half_u])
		return null
	var frame: Transform3D = Transform3D(Basis(rect.axis_u, rect.axis_v, rect.normal),
			rect.centre - rect.axis_v * rect.half_v)
	if build(builder, frame, {"span": span, "height": 2.0 * rect.half_v}, Detail.NEAR, piece_name) == 0:
		return null
	return frame_rect()


## Returns the clear rectangle of the frame last laid, its normal along the frame's +z; null before
## the first.
func frame_rect() -> OpeningRect:
	if _builder == null:
		return null
	var k: PlaceKitGateKnobs = _knobs
	var axes: Basis = _frame.basis.orthonormalized()
	var rect: OpeningRect = OpeningRect.new()
	rect.centre = _frame * Vector3(0.0, (_height - k.head_height) * 0.5, 0.0)
	rect.normal = axes.z
	rect.axis_u = axes.x
	rect.axis_v = axes.y
	rect.half_u = _span * 0.5 - k.jamb_width
	rect.half_v = (_height - k.head_height) * 0.5
	return rect


## Returns the two ends of the sill's top front edge of the frame last laid, in the place's space:
## the line a drawbridge's hinge lies on. Empty before the first.
func sill_edge() -> PackedVector3Array:
	if _builder == null:
		return PackedVector3Array()
	var z: float = _knobs.frame_depth * 0.5
	return PackedVector3Array([_frame * Vector3(-_span * 0.5, 0.0, z), _frame * Vector3(_span * 0.5, 0.0, z)])


## Hangs a lattice gate, part `part_id`, shut in the frame last laid. Returns its triangles.
func gate_lattice(part_id: String) -> int:
	if _builder == null:
		return 0
	_door = part_id
	return _lattice.build(_builder, _frame, _leaf_params(), Detail.NEAR, StringName(part_id))


## Hangs a portcullis, part `part_id`, down in the frame last laid. Returns its triangles.
func portcullis(part_id: String) -> int:
	if _builder == null:
		return 0
	_door = part_id
	return _portcullis.build(_builder, _frame, _leaf_params(), Detail.NEAR, StringName(part_id))


## Hangs a drawbridge, part `part_id`, raised against the front of the frame last laid, its hinge on
## the sill's top front edge. Returns its triangles.
func drawbridge(part_id: String) -> int:
	if _builder == null:
		return 0
	_door = part_id
	var hinge: Transform3D = _frame * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, _knobs.frame_depth * 0.5))
	return _drawbridge.build(_builder, hinge, {"width": _span, "length": _height}, Detail.NEAR,
			StringName(part_id))


## Declares the opening `rect` from `room_a` (in front) to `room_b` with the builder that laid the
## frame; its door is `door`, or, when that is "", the part last hung in the frame.
func opening(room_a: StringName, room_b: StringName, rect: OpeningRect, door: String = "") -> void:
	if _builder == null:
		return
	_builder.opening(room_a, room_b, rect, door if not door.is_empty() else _door)


# The leaf's size: the clear area less `leaf_gap` on every side, standing `leaf_gap` over the sill.
func _leaf_params() -> Dictionary:
	var g: float = _knobs.leaf_gap
	return {"width": _span - 2.0 * (_knobs.jamb_width + g), "height": _height - _knobs.head_height - 2.0 * g,
			"lift": g}


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitGateKnobs = _knobs
	var span: float = float(params.get("span", 0.0))
	var height: float = float(params.get("height", 0.0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var least: float = 2.0 * (k.jamb_width + k.leaf_gap) + k.ring_inset * 2.0
	if span <= least or height <= k.head_height + k.ring_height + k.ring_radius + k.ring_section + 2.0 * k.leaf_gap:
		builder.add_problem("kit gate frame '%s': %.2f m wide and %.2f m high, too small for its jambs, head and a leaf"
				% [piece_name, span, height])
		return 0
	_builder = builder
	_frame = frame
	_span = span
	_height = height
	_door = ""
	var kept_tile: String = builder.current_tile()
	builder.tile(k.iron_tile)
	var hs: float = span * 0.5
	var hd: float = k.frame_depth * 0.5
	var top: float = height - k.head_height
	var made: int = 0
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hs, 0.0, -hd), Vector3(-hs + k.jamb_width, top, hd),
			k.face_step)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(hs - k.jamb_width, 0.0, -hd), Vector3(hs, top, hd),
			k.face_step)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hs, top, -hd), Vector3(hs, height, hd), k.face_step)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hs, -k.sill_height, -hd), Vector3(hs, 0.0, hd),
			k.face_step)
	builder.tile(kept_tile)
	return made

## The kit's lift (place pipeline story 050): an iron cage of the art bible's shortcut hardware
## (Section 3, an open diagonal lattice and a ring) on a timber floor, climbing a shaft from the
## ground to an upper landing.
##
## The shaft, its pit floor and the upper landing are the place's (built in the tile current
## before); the cage is built as a part (mover style) at rest, down: `piece_name` is the part's
## placement id, of kind `PART_KIND`. It records its pose `UP` (`PlaceBuilder.pose`, story 050 lead
## ruling 1): `rise` along the frame's +y, and declares that as its travel (story 069). It is
## `travels` when its floor's middle lies in another room up than down (the rooms' boxes, first
## room holding the point). The shaft leaves `shaft_gap` clear round the cage on its three walled
## sides and under it, and the upper landing that much in front of its open side, so the cage
## climbs clear. Its `open_poses` is every pose, rest and `UP` (story 053 lead ruling 2): it is ridden.
##
## It stands in `frame`: its origin on the cage floor's top at rest, under its middle, x across, y
## up, z out through its open front (the landings' side). `params`: `width` and `depth` (the cage's
## floor, metres), `rise` (metres), `shader` (default `DEFAULT_SHADER`). The cage's walls are
## `PlaceKitIron.lattice` with the `cage_*` figures standing on its floor's edges, back and sides;
## the ring is on the right wall's inside, `ring_inset` in from the front, `ring_height` over the
## floor. Every figure is a field of `place_kit_mechanism_knobs.json` (`PlaceKitMechanismKnobs`); the
## cage takes `iron_tile`, its floor `timber_tile`, and the tile current before is current after.
## Refused, by a line in `builder.check()`: a floor whose clear inside the walls does not hold
## `ridden_disc`, or no rise.
class_name PlaceKitLift
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"lift"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"lift"
## The cage's raised pose.
const UP: StringName = &"up"

var _knobs: PlaceKitMechanismKnobs = null
var _disc: float = 0.0
var _floor: AABB = AABB()


## Makes a lift laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitMechanismKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Builds a lift, part `part_id`, with `builder` in `frame` sized by `params`, at NEAR: the call a
## place script makes, the id first so the part id check reads it (`PartIdScan`, story 051 lead
## ruling 6). Returns how many triangles it made.
func lift(part_id: String, builder: PlaceBuilder, frame: Transform3D, params: Dictionary) -> int:
	return build(builder, frame, params, Detail.NEAR, StringName(part_id))


## Returns the widest disc the last cage's floor holds clear of its walls, metres across.
func last_disc() -> float:
	return _disc


## Returns the last cage floor's clear inside, in the frame's axes from its origin: x and z the
## floor's clear extent, y 0 (its top).
func last_floor() -> AABB:
	return _floor


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitMechanismKnobs = _knobs
	var width: float = float(params.get("width", 0.0))
	var depth: float = float(params.get("depth", 0.0))
	var rise: float = float(params.get("rise", 0.0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var wall: float = 2.0 * k.cage_thick
	var inside: AABB = AABB(Vector3(-width * 0.5 + wall, 0.0, -depth * 0.5 + wall),
			Vector3(width - 2.0 * wall, 0.0, depth - wall))
	var disc: float = minf(inside.size.x, inside.size.z)
	if disc < k.ridden_disc or rise <= 0.0:
		builder.add_problem("kit lift '%s': a %.2f m by %.2f m cage holds a %.2f m disc (under %.2f m) or has no rise (%.2f m)"
				% [piece_name, width, depth, disc, k.ridden_disc, rise])
		return 0
	var made: int = _shaft(builder, shader, frame, width, depth, rise)
	var hw: float = width * 0.5
	var hd: float = depth * 0.5
	var up_move: Vector3 = frame.basis.y.normalized() * rise
	var travels: bool = _room_of(builder, frame * Vector3.ZERO) != _room_of(builder, frame * Vector3.ZERO + up_move)
	var kept_tile: String = builder.current_tile()
	builder.part(String(piece_name), PART_KIND, false, travels)
	builder.travel(up_move)
	builder.move_seconds(_knobs.lift_seconds)
	builder.pose(String(piece_name), UP, Transform3D(Basis.IDENTITY, up_move))
	builder.open_poses([PlacePart.REST, UP] as Array[StringName])
	builder.tile(k.timber_tile)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hw, -k.cage_floor_thick, -hd), Vector3(hw, 0.0, hd),
			k.face_step)
	builder.tile(k.iron_tile)
	var walls: Array[Transform3D] = [
		frame * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -hd + k.cage_thick)),
		frame * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-hw + k.cage_thick, 0.0, k.cage_thick)),
		frame * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(hw - k.cage_thick, 0.0, k.cage_thick)),
	]
	var lengths: PackedFloat32Array = PackedFloat32Array([width, depth - wall, depth - wall])
	for w: int in walls.size():
		made += PlaceKitIron.lattice(builder, shader, walls[w], lengths[w], k.cage_height, k.cage_thick, k.cage_bar,
				k.cage_pitch, k.cage_rim)
	var ring_at: Vector3 = Vector3(lengths[2] * 0.5 - k.ring_inset, k.ring_height, 0.0)
	made += PlaceKitIron.ring(builder, shader, walls[2], ring_at, k.ring_radius, k.ring_section, roundi(k.ring_sides))
	builder.tile(kept_tile)
	builder.end_part()
	_disc = disc
	_floor = inside
	return made


# Lays the shaft round the cage: its back and two side walls from under the pit floor to
# `shaft_head` over the cage's top at the top pose, the pit floor `shaft_gap` under the cage's
# floor, and the upper landing in front, its top flush with the cage floor's top raised.
func _shaft(builder: PlaceBuilder, shader: StringName, frame: Transform3D, width: float, depth: float,
		rise: float) -> int:
	var k: PlaceKitMechanismKnobs = _knobs
	var g: float = k.shaft_gap
	var hw: float = width * 0.5 + g
	var hd: float = depth * 0.5 + g
	var s: float = k.shaft_wall
	var pit_top: float = -k.cage_floor_thick - g
	var bottom: float = pit_top - k.pit_thick
	var top: float = rise + k.cage_height + k.shaft_head
	var made: int = 0
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hw - s, bottom, -hd - s), Vector3(hw + s, top, -hd),
			k.face_step)
	for x0: float in [-hw - s, hw]:
		made += PlaceKitIron.block(builder, shader, frame, Vector3(x0, bottom, -hd), Vector3(x0 + s, top, hd), k.face_step)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hw, bottom, -hd), Vector3(hw, pit_top, hd), k.face_step)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hw - s, rise - k.landing_thick, hd),
			Vector3(hw + s, rise, hd + k.landing_depth), k.face_step)
	return made


# The index of the first room of `builder` whose boxes hold `point`; -1 when none does.
static func _room_of(builder: PlaceBuilder, point: Vector3) -> int:
	var rooms: Array[RoomInfo] = builder.rooms()
	for r: int in rooms.size():
		for box: AABB in rooms[r].boxes:
			if box.has_point(point):
				return r
	return -1

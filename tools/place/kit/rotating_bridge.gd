## The kit's rotating bridge (place pipeline story 050): a timber deck turning on a pier about its
## middle, between two landings at each of its poses, so it joins one pair of landings at rest and
## the other once turned.
##
## The pier and the landings are the place's (built in the tile current before); the deck is built
## as a part (mover style) at rest: `piece_name` is the part's placement id, of kind `PART_KIND`.
## It records its pose `TURNED` (`PlaceBuilder.pose`, story 050 lead ruling 1): a turn of
## `bridge_turn` degrees about the pier's axis, toward the frame's -z. Its ends are rounded on the
## circle the deck turns in, and each landing's face toward it is the circle `landing_gap` wider,
## so the deck's ends meet their landings that far apart in plan at each pose and at its top's
## height, and the deck turns past every landing clear. Its `open_poses` is `TURNED` (story 053
## lead ruling 2): a puzzle turns the deck to span the way it opens; at rest it spans the way the
## place already had, which no puzzle gates.
##
## It stands in `frame`: its origin on the pier's axis at the deck's top, x along the deck at rest,
## y up. `params`: `length` (end to end along the middle, metres), `width` (metres), `height` (the
## deck's top over the pier's foot, metres), `shader` (default `DEFAULT_SHADER`). Each rounded end
## and landing face is `deck_arc_sides` straight pieces; every figure is a field of
## `place_kit_mechanism_knobs.json` (`PlaceKitMechanismKnobs`). The deck takes `timber_tile`, and
## the tile current before is current after. Refused, by a line in `builder.check()`: a deck
## narrower than its pier or than the ridden disc, not longer than it is wide, or a pier shorter
## than the deck is thick.
class_name PlaceKitRotatingBridge
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"rotating_bridge"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"bridge"
## The deck's turned pose.
const TURNED: StringName = &"turned"

var _knobs: PlaceKitMechanismKnobs = null
var _ends: PackedVector3Array = PackedVector3Array()


## Makes a rotating bridge laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitMechanismKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Builds a rotating bridge, part `part_id`, with `builder` in `frame` sized by `params`, at NEAR: the call a
## place script makes, the id first so the part id check reads it (`PartIdScan`, story 051 lead
## ruling 6). Returns how many triangles it made.
func rotating_bridge(part_id: String, builder: PlaceBuilder, frame: Transform3D, params: Dictionary) -> int:
	return build(builder, frame, params, Detail.NEAR, StringName(part_id))


## Returns the last bridge's landing directions in the place's space, flat unit vectors from the
## pier's axis: the two at rest, then the two turned.
func last_ends() -> PackedVector3Array:
	return _ends


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitMechanismKnobs = _knobs
	var length: float = float(params.get("length", 0.0))
	var width: float = float(params.get("width", 0.0))
	var height: float = float(params.get("height", 0.0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	if width < maxf(k.pier_width, k.ridden_disc) or length <= width or height <= k.deck_thick:
		builder.add_problem("kit rotating bridge '%s': %.2f m long, %.2f m wide and %.2f m high does not fit its pier (%.2f m), the ridden disc (%.2f m) and its deck (%.2f m)"
				% [piece_name, length, width, height, k.pier_width, k.ridden_disc, k.deck_thick])
		return 0
	var made: int = 0
	var radius: float = length * 0.5
	var sides: int = roundi(k.deck_arc_sides)
	var hp: float = k.pier_width * 0.5
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hp, -height, -hp), Vector3(hp, -k.deck_thick, hp),
			k.face_step)
	var turn: float = deg_to_rad(k.bridge_turn)
	_ends = PackedVector3Array()
	for angle: float in [0.0, turn]:
		for side: float in [0.0, PI]:
			var at: Transform3D = frame * Transform3D(Basis(Vector3.UP, angle + side), Vector3.ZERO)
			made += _landing(builder, shader, at, radius + k.landing_gap, width)
			var out: Vector3 = at.basis.x
			_ends.append(Vector3(out.x, 0.0, out.z).normalized())
	var kept_tile: String = builder.current_tile()
	builder.part(String(piece_name), PART_KIND)
	builder.move_seconds(_knobs.bridge_seconds)
	var spin: Transform3D = Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO)
	builder.pose(String(piece_name), TURNED, frame * spin * frame.affine_inverse())
	builder.open_poses([TURNED] as Array[StringName])
	builder.tile(k.timber_tile)
	var outline: PackedVector2Array = PackedVector2Array()
	var half: float = asin(width * 0.5 / radius)
	for end: float in [0.0, PI]:
		for i: int in sides + 1:
			var a: float = end - half + 2.0 * half * i / sides
			outline.append(Vector2(radius * cos(a), radius * sin(a)))
	# Local x along the deck, local y across it (the frame's +z), local z down: the prism runs from
	# the deck's top down through its thickness.
	var down: Transform3D = frame * Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3.ZERO)
	made += PlaceKitIron.prism(builder, shader, down, outline, 0.0, k.deck_thick)
	builder.tile(kept_tile)
	builder.end_part()
	return made


# Lays one landing in `at` (x out from the pier's axis, y up, its top at y 0): from the circle of
# `inner` radius out `landing_depth`, `width` across, `landing_thick` deep; its face toward the deck
# is the circle in `deck_arc_sides` pieces. A closed solid of quads, wound outward.
func _landing(builder: PlaceBuilder, shader: StringName, at: Transform3D, inner: float, width: float) -> int:
	var k: PlaceKitMechanismKnobs = _knobs
	var sides: int = roundi(k.deck_arc_sides)
	var half: float = asin(width * 0.5 / inner)
	var outer: float = inner + k.landing_depth
	var low: float = -k.landing_thick
	var arc: PackedVector3Array = PackedVector3Array()
	var line: PackedVector3Array = PackedVector3Array()
	for i: int in sides + 1:
		var a: float = -half + 2.0 * half * i / sides
		arc.append(Vector3(inner * cos(a), 0.0, -inner * sin(a)))
		line.append(Vector3(outer, 0.0, -inner * sin(a)))
	var made: int = 0
	var up: Vector3 = at.basis.y
	for i: int in sides:
		var a0: Vector3 = arc[i]
		var a1: Vector3 = arc[i + 1]
		var b0: Vector3 = line[i]
		var b1: Vector3 = line[i + 1]
		var drop: Vector3 = Vector3(0.0, low, 0.0)
		made += builder.quad(shader, at * a0, at * a1, at * b1, at * b0, up)
		made += builder.quad(shader, at * (a0 + drop), at * (b0 + drop), at * (b1 + drop), at * (a1 + drop), -up)
		var toward: Vector3 = at.basis * -((a0 + a1) * 0.5).normalized()
		made += builder.quad(shader, at * a0, at * (a0 + drop), at * (a1 + drop), at * a1, toward)
		made += builder.quad(shader, at * b0, at * b1, at * (b1 + drop), at * (b0 + drop), at.basis.x)
	var drop_end: Vector3 = Vector3(0.0, low, 0.0)
	for end: int in [0, sides]:
		var side_out: Vector3 = at.basis * (Vector3(0.0, 0.0, 1.0) if end == 0 else Vector3(0.0, 0.0, -1.0))
		made += builder.quad(shader, at * arc[end], at * line[end], at * (line[end] + drop_end),
				at * (arc[end] + drop_end), side_out)
	return made

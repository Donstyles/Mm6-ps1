## The kit's headstone (place pipeline story 035 lead ruling 4): `headstone(style)` at a point, one
## of three styles, each a few faceted pieces of the stone tile:
## - `slab`: an upright slab with a round top, the arc cut in `arc_segments` facets;
## - `cross`: a plain cross, a square upright and a thinner bar through it;
## - `block`: a low squared block, its top edges bevelled.
##
## `frame`'s origin is the stone's foot on the ground and its x the way its face runs; the stone
## leans at most `lean_max` degrees about its foot by `builder.seed_for(piece_name)`, and its base's
## middle lies `sink` (0.15 m) under the foot. Its figures are the `headstone*` rows of
## `place_kit_prop_knobs.json`; it is held to the `headstone` row of `place_kit_budgets.json`.
##
## **Collision.** A stone collides as its one main piece, the faces drawn (a slab, a block, a
## cross's upright; the cross's bar collides with nothing). Its ground kind is `stone`.
##
## Example:
## ```
## var stones := PlaceHeadstone.new(props, budgets)
## stones.build(builder, Transform3D(Basis(), foot), {"style": "cross"}, PlaceKitPiece.Detail.NEAR, &"grave_a")
## ```
class_name PlaceHeadstone
extends PlaceKitPiece

## The budget row a headstone is held to.
const KIND: StringName = &"headstone"
## The styles.
const SLAB: StringName = &"slab"
const CROSS: StringName = &"cross"
const BLOCK: StringName = &"block"
const STYLES: Array[StringName] = [SLAB, CROSS, BLOCK]
## What a headstone sounds like struck: its ground kind.
const GROUND: StringName = &"stone"

var _knobs: PlaceKitPropKnobs = null
var _last_axis: Vector3 = Vector3.UP
var _last_base: Vector3 = Vector3.ZERO
var _last_top: float = 0.0


## Makes headstones from the figures `knobs`, held to `budgets`.
func _init(knobs: PlaceKitPropKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns the budget row: `headstone`.
func kind() -> StringName:
	return KIND


## Returns how far the last stone built leans from upright, degrees.
func last_lean() -> float:
	return rad_to_deg(acos(clampf(_last_axis.y, -1.0, 1.0)))


## Returns the last stone's unit axis, from its base to its top.
func last_axis() -> Vector3:
	return _last_axis


## Returns the middle of the last stone's base, under the ground.
func last_base() -> Vector3:
	return _last_base


## Returns how tall the last stone stands along its axis from its foot, metres.
func last_height() -> float:
	return _last_top


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var style: StringName = StringName(str(params.get("style", "")))
	if not STYLES.has(style):
		builder.add_problem("kit headstone '%s': style '%s' is not one of %s" % [piece_name, style, STYLES])
		return 0
	var shared: PlaceKitPropKnobs.Row = _knobs.headstone()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(piece_name)
	var tilt: float = deg_to_rad(rng.randf() * shared.n(&"lean_max"))
	var bearing: float = rng.randf() * TAU
	var axis: Vector3 = Vector3(sin(tilt) * cos(bearing), cos(tilt), sin(tilt) * sin(bearing))
	var face: Vector3 = frame.basis.x.normalized()
	face = (face - axis * face.dot(axis)).normalized()
	var local: Transform3D = Transform3D(Basis(face, axis, face.cross(axis)), frame.origin)
	var low: float = -shared.n(&"sink") / axis.y
	_last_axis = axis
	_last_base = local * Vector3(0.0, low, 0.0)
	var kept_tile: String = builder.current_tile()
	var kept_ground: StringName = builder.current_ground()
	builder.tile(shared.path(&"tile"))
	builder.ground(GROUND)
	var made: int = 0
	if style == SLAB:
		made = _slab(builder, local, low, _knobs.rows[PlaceKitPropKnobs.SLAB])
	elif style == CROSS:
		made = _cross(builder, local, low, _knobs.rows[PlaceKitPropKnobs.CROSS])
	else:
		made = _block(builder, local, low, _knobs.rows[PlaceKitPropKnobs.BLOCK])
	builder.tile(kept_tile)
	if kept_ground != &"":
		builder.ground(kept_ground)
	return made


# The round-topped slab: two faces fanned from a foot corner and the strip round its sides and arc.
func _slab(builder: PlaceBuilder, local: Transform3D, low: float, row: PlaceKitPropKnobs.Row) -> int:
	var half: float = row.n(&"width") * 0.5
	var deep: float = row.n(&"thick") * 0.5
	var shoulder: float = row.n(&"height") - half
	var segments: int = row.whole(&"arc_segments")
	_last_top = row.n(&"height")
	var outline: PackedVector2Array = PackedVector2Array([Vector2(-half, low), Vector2(half, low)])
	for k: int in segments + 1:
		var angle: float = PI * float(k) / float(segments)
		outline.append(Vector2(half * cos(angle), shoulder + half * sin(angle)))
	var count: int = outline.size()
	var made: int = 0
	for z: float in [deep, -deep]:
		for i: int in range(1, count - 1):
			made += builder.tri(DEFAULT_SHADER, local * _at(outline[0], z), local * _at(outline[i], z),
					local * _at(outline[i + 1], z), local.basis.z * z)
	var middle: Vector2 = Vector2(0.0, shoulder * 0.5)
	for i: int in range(1, count):
		var p: Vector2 = outline[i]
		var q: Vector2 = outline[(i + 1) % count]
		var out: Vector2 = (p + q) * 0.5 - middle
		made += builder.quad(DEFAULT_SHADER, local * _at(p, -deep), local * _at(q, -deep), local * _at(q, deep),
				local * _at(p, deep), local.basis * Vector3(out.x, out.y, 0.0))
	return made


# The plain cross: a square upright that collides and a thinner bar through it that does not.
func _cross(builder: PlaceBuilder, local: Transform3D, low: float, row: PlaceKitPropKnobs.Row) -> int:
	var half: float = row.n(&"thick") * 0.5
	var height: float = row.n(&"height")
	var bar_y: float = height * row.n(&"bar_at")
	var bar_half: float = row.n(&"bar_height") * 0.5
	var bar_deep: float = half * row.n(&"bar_thick_share")
	_last_top = height
	return _box(builder, local, Vector3(-half, low, -half), Vector3(half, height, half), false, true, true) \
			+ _box(builder, local, Vector3(-row.n(&"width") * 0.5, bar_y - bar_half, -bar_deep),
					Vector3(row.n(&"width") * 0.5, bar_y + bar_half, bar_deep), true, true, false)


# The low squared block: four sides, a bevel round the top and the top.
func _block(builder: PlaceBuilder, local: Transform3D, low: float, row: PlaceKitPropKnobs.Row) -> int:
	var half: Vector2 = Vector2(row.n(&"width"), row.n(&"thick")) * 0.5
	var height: float = row.n(&"height")
	var bevel: float = row.n(&"bevel")
	_last_top = height
	var made: int = _box(builder, local, Vector3(-half.x, low, -half.y), Vector3(half.x, height - bevel, half.y),
			false, false, true)
	var lower: PackedVector3Array = PackedVector3Array()
	var upper: PackedVector3Array = PackedVector3Array()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		lower.append(local * Vector3(corner.x * half.x, height - bevel, corner.y * half.y))
		upper.append(local * Vector3(corner.x * (half.x - bevel), height, corner.y * (half.y - bevel)))
	for c: int in 4:
		var next: int = (c + 1) % 4
		var out: Vector3 = (lower[c] + lower[next]) * 0.5 - local * Vector3(0.0, height - bevel, 0.0) + local.basis.y * bevel
		made += builder.quad(DEFAULT_SHADER, lower[c], lower[next], upper[next], upper[c], out)
	made += builder.quad(DEFAULT_SHADER, upper[0], upper[1], upper[2], upper[3], local.basis.y)
	return made


# A box from `lo` to `hi` in `local`'s space: its four sides, with its underside and its top when asked.
func _box(builder: PlaceBuilder, local: Transform3D, lo: Vector3, hi: Vector3, under: bool, top: bool,
		solid: bool) -> int:
	var b: Basis = local.basis
	var made: int = 0
	made += builder.quad(DEFAULT_SHADER, local * Vector3(lo.x, lo.y, hi.z), local * Vector3(hi.x, lo.y, hi.z),
			local * Vector3(hi.x, hi.y, hi.z), local * Vector3(lo.x, hi.y, hi.z), b.z, solid)
	made += builder.quad(DEFAULT_SHADER, local * Vector3(lo.x, lo.y, lo.z), local * Vector3(hi.x, lo.y, lo.z),
			local * Vector3(hi.x, hi.y, lo.z), local * Vector3(lo.x, hi.y, lo.z), -b.z, solid)
	made += builder.quad(DEFAULT_SHADER, local * Vector3(hi.x, lo.y, lo.z), local * Vector3(hi.x, lo.y, hi.z),
			local * Vector3(hi.x, hi.y, hi.z), local * Vector3(hi.x, hi.y, lo.z), b.x, solid)
	made += builder.quad(DEFAULT_SHADER, local * Vector3(lo.x, lo.y, lo.z), local * Vector3(lo.x, lo.y, hi.z),
			local * Vector3(lo.x, hi.y, hi.z), local * Vector3(lo.x, hi.y, lo.z), -b.x, solid)
	if top:
		made += builder.quad(DEFAULT_SHADER, local * Vector3(lo.x, hi.y, lo.z), local * Vector3(hi.x, hi.y, lo.z),
				local * Vector3(hi.x, hi.y, hi.z), local * Vector3(lo.x, hi.y, hi.z), b.y, solid)
	if under:
		made += builder.quad(DEFAULT_SHADER, local * Vector3(lo.x, lo.y, lo.z), local * Vector3(hi.x, lo.y, lo.z),
				local * Vector3(hi.x, lo.y, hi.z), local * Vector3(lo.x, lo.y, hi.z), -b.y, solid)
	return made


# The point of an elevation outline at depth `z`.
static func _at(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)

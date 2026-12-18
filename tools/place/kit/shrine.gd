## The kit's shrine pier (place pipeline story 036 lead rulings 3 and 6): a small stone pier with
## an arched niche, the niche's opening `PlaceScaleGivers.shrine_niche_width` by
## `shrine_niche_height` (0.9 by 1.4 m to the arch's crown), never scaled. No figure is built: the
## figure is Figures' (ADR-0014).
##
## It stands in `frame`, the placement mark's own: its origin on the ground under the pier's
## middle, y up, the niche opening toward the frame's +z. `params`: none; a size is refused
## (`PlaceKitPiece.scale_refusal`). The mark carries the shrine's id, and the manifest keeps it as
## it keeps every placement's (`PlaceSnap.placements_of`); the pier is built where the mark stands.
## The niche's sill is `sill` over the ground, its arch a half round of `arc_segments` facets, its
## recess `recess` deep; a cap slab overhangs the pier. Its faces are cut on the niche's own lines
## so no face ends against another's edge. Every face collides. Held to the `shrine` budget row.
##
## Example:
## ```
## var shrines := PlaceShrine.new(props, scale, budgets)
## shrines.build(builder, mark.transform, {}, PlaceKitPiece.Detail.NEAR, &"wayside")
## ```
class_name PlaceShrine
extends PlaceKitPiece

## The budget row and the scale-giver.
const KIND: StringName = &"shrine"
## What a pier sounds like struck: its ground kind.
const GROUND: StringName = &"stone"

var _knobs: PlaceKitPropKnobs = null
var _scale: PlaceScaleGivers = null
var _last_frame: Transform3D = Transform3D.IDENTITY


## Makes shrine piers from the figures `knobs`, at `scale`'s niche, held to `budgets`.
func _init(knobs: PlaceKitPropKnobs, scale: PlaceScaleGivers, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs
	_scale = scale


## Returns the budget row: `shrine`.
func kind() -> StringName:
	return KIND


## Returns the scale-giver: `shrine`.
func scale_giver() -> StringName:
	return KIND


## Returns the last pier's own frame: upright at the mark, x across the niche, z out of it.
func last_frame() -> Transform3D:
	return _last_frame


func _build(builder: PlaceBuilder, frame: Transform3D, _params: Dictionary, _detail: Detail,
		_piece_name: StringName) -> int:
	var row: PlaceKitPropKnobs.Row = _knobs.rows[PlaceKitPropKnobs.SHRINE]
	var f: Transform3D = Transform3D(Basis(Vector3.UP, atan2(-frame.basis.x.z, frame.basis.x.x)), frame.origin)
	_last_frame = f
	var half: float = _scale.shrine_niche_width * 0.5
	var wide: float = row.n(&"pier_width") * 0.5
	var front: float = row.n(&"pier_depth") * 0.5
	var back: float = front - row.n(&"recess")
	var sill: float = row.n(&"sill")
	var spring: float = sill + _scale.shrine_niche_height - half
	var top: float = sill + _scale.shrine_niche_height + row.n(&"over")
	var levels: PackedFloat32Array = PackedFloat32Array([-row.n(&"sink"), sill, spring, top])
	var segments: int = row.whole(&"arc_segments")
	var arc: PackedVector2Array = PackedVector2Array()
	for k: int in segments + 1:
		var turn: float = PI * float(k) / float(segments)
		arc.append(Vector2(-half * cos(turn), spring + half * sin(turn)))
	arc[0] = Vector2(-half, spring)
	arc[segments] = Vector2(half, spring)
	var kept_tile: String = builder.current_tile()
	var kept_ground: StringName = builder.current_ground()
	builder.tile(row.path(&"tile"))
	builder.ground(GROUND)
	var sh: StringName = DEFAULT_SHADER
	var out: Vector3 = f.basis.z
	var across: Vector3 = f.basis.x
	var made: int = 0
	# The jambs, the sides and the back, in the niche's own levels.
	for j: int in 3:
		var y0: float = levels[j]
		var y1: float = levels[j + 1]
		for s: float in [-1.0, 1.0]:
			made += builder.quad(sh, f * Vector3(s * wide, y0, front), f * Vector3(s * half, y0, front),
					f * Vector3(s * half, y1, front), f * Vector3(s * wide, y1, front), out)
			made += builder.quad(sh, f * Vector3(s * wide, y0, -front), f * Vector3(s * wide, y0, front),
					f * Vector3(s * wide, y1, front), f * Vector3(s * wide, y1, -front), across * s)
		made += builder.quad(sh, f * Vector3(-wide, y0, -front), f * Vector3(wide, y0, -front),
				f * Vector3(wide, y1, -front), f * Vector3(-wide, y1, -front), -out)
	# Under the sill, the sill, and the recess's two sides.
	made += builder.quad(sh, f * Vector3(-half, levels[0], front), f * Vector3(half, levels[0], front),
			f * Vector3(half, sill, front), f * Vector3(-half, sill, front), out)
	made += builder.quad(sh, f * Vector3(-half, sill, back), f * Vector3(half, sill, back),
			f * Vector3(half, sill, front), f * Vector3(-half, sill, front), Vector3.UP)
	for s: float in [-1.0, 1.0]:
		made += builder.quad(sh, f * Vector3(s * half, sill, back), f * Vector3(s * half, sill, front),
				f * Vector3(s * half, spring, front), f * Vector3(s * half, spring, back), -across * s)
	# The recess's back: a wall under the springing and a fan under the arch.
	made += builder.quad(sh, f * Vector3(-half, sill, back), f * Vector3(half, sill, back),
			f * Vector3(half, spring, back), f * Vector3(-half, spring, back), out)
	for k: int in segments:
		var a: Vector2 = arc[k]
		var b: Vector2 = arc[k + 1]
		# The face over the arch, the arch's soffit and the back wall's fan.
		made += builder.quad(sh, f * Vector3(a.x, a.y, front), f * Vector3(b.x, b.y, front),
				f * Vector3(b.x, top, front), f * Vector3(a.x, top, front), out)
		var mid: Vector2 = (a + b) * 0.5 - Vector2(0.0, spring)
		made += builder.quad(sh, f * Vector3(a.x, a.y, back), f * Vector3(b.x, b.y, back),
				f * Vector3(b.x, b.y, front), f * Vector3(a.x, a.y, front), -(across * mid.x + Vector3.UP * mid.y))
		if k > 0:
			made += builder.tri(sh, f * Vector3(arc[0].x, spring, back), f * Vector3(a.x, a.y, back), f * Vector3(b.x, b.y, back), out)
	var over: float = row.n(&"cap_over")
	made += PlaceKitPropShapes.box(builder, sh, f, Vector3(-wide - over, top, -front - over),
			Vector3(wide + over, top + row.n(&"cap_thick"), front + over))
	builder.tile(kept_tile)
	if kept_ground != &"":
		builder.ground(kept_ground)
	return made

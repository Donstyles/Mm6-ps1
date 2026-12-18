## The kit's well (place pipeline story 036 lead rulings 3 and 4): a ring of faceted stone
## `PlaceScaleGivers.well_ring_width` (1.4 m) across and `well_ring_height` (0.9 m) over the
## ground, never scaled, about a shaft `shaft_depth` (3 m) deep cut into the terrain, with deep
## water at its foot.
##
## It stands in `frame`: its origin on the ground at the shaft's middle, y up. `params`: none; a
## size is refused (`PlaceKitPiece.scale_refusal`). The kit asks the builder for a hole in the
## terrain under the ring's inner side (`PlaceBuilder.terrain_hole`, the shaft's own outline of
## `sides` facets), and lines it: one faceted wall from the ring's top down to the shaft's foot,
## in rows of at most `row_height`, a level top `stone_thick` wide and the ring's outer face down
## to `sink` under the ground, its corners knocked up to `knock` off round by seed. The foot is a
## stone floor; `water_depth` over it lies a surface of ground kind `deep_water`
## (`PlaceBuilder.pool`, the faces `water` lays, lit and covered as they are). Every stone face
## collides. The ring is over a walker's step, so nobody falls in and the opening has no lid.
## Held to the `well` budget row. Chance comes from `builder.seed_for(piece_name)`.
##
## Example:
## ```
## var wells := PlaceWell.new(props, scale, budgets, terrain_knobs)
## wells.build(builder, Transform3D(Basis(), spot), {}, PlaceKitPiece.Detail.NEAR, &"yard_well")
## ```
class_name PlaceWell
extends PlaceKitPiece

## The budget row and the scale-giver.
const KIND: StringName = &"well"
## What the ring sounds like struck: its ground kind.
const GROUND: StringName = &"stone"
## The water's shader (period-rendering's water).
const WATER_SHADER: StringName = &"spatial_env_water"

var _knobs: PlaceKitPropKnobs = null
var _scale: PlaceScaleGivers = null
var _terrain: PlaceTerrainKnobs = null
var _last_outline: PackedVector2Array = PackedVector2Array()
var _last_foot: float = 0.0
var _last_water: float = 0.0


## Makes wells from the figures `knobs`, at `scale`'s ring, held to `budgets`; `terrain` is the
## terrain's knobs, by which the bake covers the water.
func _init(knobs: PlaceKitPropKnobs, scale: PlaceScaleGivers, budgets: PlaceKitBudgets, terrain: PlaceTerrainKnobs) -> void:
	super(budgets)
	_knobs = knobs
	_scale = scale
	_terrain = terrain


## Returns the budget row: `well`.
func kind() -> StringName:
	return KIND


## Returns the scale-giver: `well`.
func scale_giver() -> StringName:
	return KIND


## Returns the last well's shaft in plan (x, z): the outline of the hole cut in the terrain.
func last_outline() -> PackedVector2Array:
	return _last_outline


## Returns the height of the last well's shaft foot, and of its water's surface.
func last_foot() -> float:
	return _last_foot


## Returns the height of the last well's water surface.
func last_water() -> float:
	return _last_water


func _build(builder: PlaceBuilder, frame: Transform3D, _params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var row: PlaceKitPropKnobs.Row = _knobs.rows[PlaceKitPropKnobs.WELL]
	var sides: int = row.whole(&"sides")
	var outer_r: float = _scale.well_ring_width * 0.5
	var inner_r: float = outer_r - row.n(&"stone_thick")
	if inner_r <= 0.0:
		builder.add_problem("kit well '%s': its stones are thicker than half its ring" % piece_name)
		return 0
	var f: Transform3D = Transform3D(Basis(), frame.origin)
	var top: float = _scale.well_ring_height
	var foot: float = -row.n(&"shaft_depth")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(piece_name)
	var inner: PackedVector3Array = PlaceKitPropShapes.ring(f, Vector3.ZERO, inner_r, sides, true)
	var outer: PackedVector3Array = PackedVector3Array()
	_last_outline = PackedVector2Array()
	for k: int in sides:
		var turn: float = TAU * (float(k) + 0.5) / float(sides)
		var r: float = outer_r - rng.randf() * row.n(&"knock")
		outer.append(f * Vector3(cos(turn) * r, 0.0, sin(turn) * r))
		_last_outline.append(Vector2(inner[k].x, inner[k].z))
	_last_foot = frame.origin.y + foot
	_last_water = _last_foot + row.n(&"water_depth")
	if builder.terrain_hole(piece_name, _last_outline) == 0:
		return 0
	var kept_tile: String = builder.current_tile()
	var kept_ground: StringName = builder.current_ground()
	builder.tile(row.path(&"tile"))
	builder.ground(GROUND)
	var sh: StringName = DEFAULT_SHADER
	var rows: int = maxi(1, ceili((top - foot) / row.n(&"row_height")))
	var up: Vector3 = Vector3.UP
	var made: int = 0
	var floor_mid: Vector3 = f * Vector3(0.0, foot, 0.0)
	var rim: PackedVector3Array = PackedVector3Array()
	for k: int in sides:
		var next: int = (k + 1) % sides
		var inward: Vector3 = f.origin - (inner[k] + inner[next]) * 0.5
		for j: int in rows:
			var y0: float = lerpf(foot, top, float(j) / float(rows))
			var y1: float = lerpf(foot, top, float(j + 1) / float(rows))
			made += builder.quad(sh, inner[k] + up * y0, inner[next] + up * y0, inner[next] + up * y1, inner[k] + up * y1, inward)
		made += builder.quad(sh, inner[k] + up * top, inner[next] + up * top, outer[next] + up * top, outer[k] + up * top, up)
		made += builder.quad(sh, outer[k] - up * row.n(&"sink"), outer[next] - up * row.n(&"sink"), outer[next] + up * top,
				outer[k] + up * top, -inward)
		made += builder.tri(sh, floor_mid, inner[k] + up * foot, inner[next] + up * foot, up)
		rim.append(inner[k] + up * (foot + row.n(&"water_depth")))
	builder.tile(kept_tile)
	if kept_ground != &"":
		builder.ground(kept_ground)
	made += builder.pool(WATER_SHADER, piece_name, rim, row.n(&"water_depth"), _terrain)
	return made

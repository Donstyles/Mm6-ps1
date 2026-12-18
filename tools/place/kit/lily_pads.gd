## Lily pads (place pipeline story 034 lead rulings 2 and 3): flat discs of 6 to 8 sides lying on a
## pond's surface, no card. A pad lies `pad_lift` over the water's surface at its point (within
## `pad_level_within` of it), only where the water is deeper than `pad_depth_min`, and no two pads
## of a region are closer than the sum of their radii: a candidate that fails is dropped, never
## moved. Nothing here collides. The figures are the `lily_pads` row and the lines of
## `place_kit_cover_knobs.json`. Built through `PlacePlantSpec.plant` (kind `lily_pads`), which goes
## by `PlaceGroundCover.plant`.
##
## Example: `PlacePlantSpec.new(&"lily_pads", &"mere_pads", {"region": outline, "density": 0.6})`.
class_name PlaceLilyPads
extends RefCounted

## The plant kind.
const KIND: StringName = &"lily_pads"
## The shader a pad is drawn with (ADR-0002's baked environment shader).
const SHADER: StringName = &"spatial_env_baked"

## What `lay` made: each pad's middle and radius, and the triangles.
class Pads:
	extends RefCounted
	var middles: PackedVector3Array = PackedVector3Array()
	var radii: PackedFloat32Array = PackedFloat32Array()
	var triangles: int = 0


## Lays a pad at each of `points` (x and z) that passes the rules above, read against `ground`, with
## the open plant of `builder`; chance from `rng`. Each pad is held to `budgets`' `lily_pads` row,
## a failure a line in `builder.check()` naming `region_name`. Returns what it made.
static func lay(builder: PlaceBuilder, region_name: StringName, points: PackedVector2Array, ground: PlaceCoverGround,
		knobs: PlaceKitCoverKnobs, budgets: PlaceKitBudgets, rng: RandomNumberGenerator) -> Pads:
	var out: Pads = Pads.new()
	var row: PlaceKitCoverKnobs.Row = knobs.rows[KIND]
	var kept: String = builder.current_tile()
	builder.tile(row.path(&"tile"))
	for p: Vector2 in points:
		var radius: float = rng.randf_range(row.n(&"radius_min"), row.n(&"radius_max"))
		var sides: int = rng.randi_range(row.whole(&"sides_min"), row.whole(&"sides_max"))
		var turn: float = rng.randf() * TAU
		var spot: PlaceCoverGround.Spot = ground.spot(p.x, p.y)
		if not spot.found or not spot.wet or spot.depth <= knobs.pad_depth_min:
			continue
		var middle: Vector3 = Vector3(p.x, spot.surface + knobs.pad_lift, p.y)
		var clear: bool = true
		for i: int in out.middles.size():
			if Vector2(out.middles[i].x - p.x, out.middles[i].z - p.y).length() < out.radii[i] + radius:
				clear = false
				break
		if not clear:
			continue
		var made: int = 0
		for s: int in sides:
			var from: float = turn + TAU * float(s) / float(sides)
			var to: float = turn + TAU * float(s + 1) / float(sides)
			made += builder.tri(SHADER, middle, middle + Vector3(cos(from), 0.0, sin(from)) * radius,
					middle + Vector3(cos(to), 0.0, sin(to)) * radius, Vector3.UP, false)
		out.middles.append(middle)
		out.radii.append(radius)
		out.triangles += made
		var line: String = budgets.cover_over(KIND, region_name, 0, made)
		if line != "":
			builder.add_problem(line)
			break
	builder.tile(kept)
	return out

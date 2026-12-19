## A house's roof (place pipeline story 047): a pitched roof of real boards on rafters, never a
## sheet (art bible Section 3, "Everything built has thickness and edges: a roof is boards on
## rafters, not a sheet"), covered in stone slab or thatch (Section 6).
##
## Laid in the house's frame: x across the house, y up, z along the ridge. Rafter pairs, each a
## closed prism `rafter_width` wide and `rafter_depth` deep, stand at most `rafter_spacing` apart
## from verge to verge; their undersides pass through the walls' tops at the outer faces and run on
## `eave` past them. The covering is laid in courses up each slope, each course a run of closed
## boards (prisms `thick` through, so each has a top and an underside) as long as the covering's
## `length_min` to `length_max`, its lower edge resting on the course below (lifted so the two meet)
## and its upper edge on the rafters, each course lapping the last by its `lap` give or take a
## quarter of it. A ridge piece closes the apex. Every figure is the `roof` group's or the covering's
## (`slab` or `thatch`) in `place_kit_house_knobs.json`; every number drawn comes from the house's
## stream. Rafters take the timber tile; slab takes the tile current, thatch the timber tile (no
## thatch tile exists yet). Everything is laid in the room current; the tile current before is current
## after.
##
## A swallowed house's roof (story 048 lead ruling 6) is laid with a `hole`: the stretch of the
## ridge's length (z from `hole.x` to `hole.y`) where the roof is gone. No rafter stands in it, the
## ridge piece stops at its two sides, and each course of the covering breaks off at its own drawn
## distance (within `ragged` metres, from `hole_draws`) from each side, so the hole's edges are
## ragged; with `back_bare` the covering from the hole to the verge at the lesser z (a house's back) is gone as well,
## and the rafters and the ridge piece there stand bare. Without a hole the roof is the kept one, triangle for triangle.
##
## Example: `roof.build(builder, house_frame, 6.0, 8.0, 3.2, &"slab", draws, &"spatial_env_baked")`.
class_name PlaceKitRoof
extends RefCounted

## The shortest stub of a broken board that is still laid, metres: under it a board is a sliver.
const BROKEN_LEAST: float = 0.1

var _knobs: PlaceKitHouseKnobs = null
var _boards: Array[Dictionary] = []
var _from: int = 0
var _to: int = 0
var _ridge_top: float = 0.0


## Makes a roof laid by `knobs`.
func _init(knobs: PlaceKitHouseKnobs) -> void:
	_knobs = knobs


## Returns each board of the roof last laid: `{"from", "to"}` (its triangles' range in the
## builder), `"normal"` (its top's normal, in the place's space) and `"thick"` (metres).
func boards() -> Array[Dictionary]:
	return _boards.duplicate()


## Returns the range of the builder's triangles the roof last laid, from x up to y.
func triangle_range() -> Vector2i:
	return Vector2i(_from, _to)


## Returns the height of the ridge piece's top over the house's ground, in the house's frame.
func ridge_top() -> float:
	return _ridge_top


## Lays the roof over a house `span` wide and `length` long whose walls stand `eaves_height` high,
## under `frame`, covered with `covering`, drawing from `draws`. Returns how many triangles it made.
func build(builder: PlaceBuilder, frame: Transform3D, span: float, length: float, eaves_height: float,
		covering: StringName, draws: PlaceKitDraws, shader: StringName, hole: Vector2 = Vector2.ZERO,
		ragged: float = 0.0, hole_draws: PlaceKitDraws = null, back_bare: bool = false) -> int:
	var holed: bool = hole.y > hole.x and hole_draws != null
	var k: PlaceKitHouseKnobs = _knobs
	var pitch: float = deg_to_rad(k.figure(covering, &"pitch_deg"))
	var thick: float = k.figure(covering, &"thick")
	var course: float = k.figure(covering, &"course")
	var lap: float = k.figure(covering, &"lap")
	var eave: float = k.figure(&"roof", &"eave")
	var rafter_w: float = k.figure(&"roof", &"rafter_width")
	var drop: float = k.figure(&"roof", &"rafter_depth") / cos(pitch)
	var hw: float = span * 0.5
	var z1: float = length * 0.5 + k.figure(&"roof", &"verge")
	var z0: float = -z1
	var foot_y: float = eaves_height - eave * tan(pitch)
	var apex_y: float = eaves_height + hw * tan(pitch)
	_boards.clear()
	_from = builder.triangles().size()
	var kept_tile: String = builder.current_tile()
	var made: int = 0
	builder.tile(k.timber_tile)
	var rafters: int = maxi(2, ceili((z1 - z0 - rafter_w) / k.figure(&"roof", &"rafter_spacing") - 1e-6) + 1)
	for i: int in rafters:
		var zc: float = lerpf(z0 + rafter_w * 0.5, z1 - rafter_w * 0.5, float(i) / (rafters - 1))
		if holed and zc + rafter_w * 0.5 > hole.x and zc - rafter_w * 0.5 < hole.y:
			continue
		for side: float in [-1.0, 1.0]:
			var outline: PackedVector2Array = PackedVector2Array([Vector2(side * (hw + eave), foot_y),
					Vector2(0.0, apex_y), Vector2(0.0, apex_y + drop), Vector2(side * (hw + eave), foot_y + drop)])
			made += PlaceKitIron.prism(builder, shader, frame, outline, zc - rafter_w * 0.5, zc + rafter_w * 0.5)
	builder.tile(kept_tile if covering == &"slab" else k.timber_tile)
	var slope: float = (hw + eave) / cos(pitch)
	var lift: float = thick * (1.0 + lap / course)
	for side: float in [-1.0, 1.0]:
		var eave_top: Vector2 = Vector2(side * (hw + eave), foot_y + drop)
		var up: Vector2 = Vector2(-side * cos(pitch), sin(pitch))
		var out: Vector2 = Vector2(side * sin(pitch), cos(pitch))
		var s0: float = 0.0
		while true:
			var s1: float = minf(s0 + course, slope)
			var low: Vector2 = eave_top + up * s0 + out * lift
			var high: Vector2 = eave_top + up * s1
			var along: Vector2 = (high - low).normalized()
			var normal: Vector2 = Vector2(-along.y, along.x)
			if normal.dot(out) < 0.0:
				normal = -normal
			var outline: PackedVector2Array = PackedVector2Array([low, high, high + normal * thick, low + normal * thick])
			var cuts: PackedFloat64Array = _lengths(z0, z1, covering, draws)
			if holed:
				cuts = _broken(cuts, z0 if back_bare else hole.x - hole_draws.between(0.0, ragged),
						hole.y + hole_draws.between(0.0, ragged))
			for j: int in range(0, cuts.size() - 1, 2 if holed else 1):
				var start: int = builder.triangles().size()
				made += PlaceKitIron.prism(builder, shader, frame, outline, cuts[j], cuts[j + 1])
				_boards.append({"from": start, "to": builder.triangles().size(),
						"normal": (frame.basis * Vector3(normal.x, normal.y, 0.0)).normalized(), "thick": thick})
			if s1 >= slope - 1e-6:
				break
			s0 = s1 - lap + draws.between(-0.25, 0.25) * lap
	var r: float = k.figure(&"roof", &"ridge_size")
	var top_y: float = apex_y + drop + thick
	var ridge: PackedVector2Array = PackedVector2Array([Vector2(-r, top_y - 0.2 * r), Vector2(0.0, top_y - r),
			Vector2(r, top_y - 0.2 * r), Vector2(0.0, top_y + 0.6 * r)])
	if holed:
		made += PlaceKitIron.prism(builder, shader, frame, ridge, z0, hole.x)
		made += PlaceKitIron.prism(builder, shader, frame, ridge, hole.y, z1)
	else:
		made += PlaceKitIron.prism(builder, shader, frame, ridge, z0, z1)
	_ridge_top = top_y + 0.6 * r
	builder.tile(kept_tile)
	_to = builder.triangles().size()
	return made


# The boards of one course (joints `cuts`) with the stretch from `a` to `b` broken out: pairs
# (start, end, start, end, ...) of what is left of each board, a stub under `BROKEN_LEAST` dropped.
func _broken(cuts: PackedFloat64Array, a: float, b: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	for j: int in cuts.size() - 1:
		for part: Vector2 in [Vector2(cuts[j], minf(cuts[j + 1], a)), Vector2(maxf(cuts[j], b), cuts[j + 1])]:
			if part.y - part.x >= BROKEN_LEAST:
				out.append(part.x)
				out.append(part.y)
	out.append(0.0)
	return out


# The joints along one course from `z0` to `z1`: pieces drawn from the covering's `length_min` to
# `length_max`, the last two halving what is left when a drawn piece would leave too little.
func _lengths(z0: float, z1: float, covering: StringName, draws: PlaceKitDraws) -> PackedFloat64Array:
	var least: float = _knobs.figure(covering, &"length_min")
	var most: float = _knobs.figure(covering, &"length_max")
	var cuts: PackedFloat64Array = PackedFloat64Array([z0])
	var at: float = z0
	while z1 - at > most:
		var step: float = draws.between(least, most)
		if z1 - (at + step) < least:
			step = (z1 - at) * 0.5
		at += step
		cuts.append(at)
	cuts.append(z1)
	return cuts

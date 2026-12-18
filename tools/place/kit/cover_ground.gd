## The ground and water under a point, read from what a builder has laid (place pipeline story 034
## lead ruling 2): the terrain face there (`PlaceBuilder.terrain`'s triangles), its ground kind and
## slope, and the depth of water over it (`PlaceBuilder.water`'s surface, story 027). Ground cover
## asks it where each candidate point may stand. Pure: it reads triangles, no physics.
##
## Made after the terrain and the water are laid; faces built later are not seen.
##
## Example:
## ```
## var ground := PlaceCoverGround.new(builder.triangles())
## var spot := ground.spot(12.0, 30.5)
## if spot.found and spot.kind == &"grass" and spot.slope < 35.0: stand a clump at spot.y
## ```
class_name PlaceCoverGround
extends RefCounted

## The builder calls whose triangles are the ground and the water's surface.
const TERRAIN_CALL: StringName = &"terrain"
const WATER_CALL: StringName = &"water"
## The side of the lookup grid's squares, metres.
const GRID: float = 2.0
## How far outside a face's edge a point still counts as on it (a share of the face).
const EDGE: float = 1e-6

## What lies under one point.
class Spot:
	extends RefCounted
	## Whether a terrain face lies under the point.
	var found: bool = false
	## The face's height at the point, metres.
	var y: float = 0.0
	## The face's ground kind.
	var kind: StringName = &""
	## The face's slope from level, degrees.
	var slope: float = 0.0
	## The face's unit direction on its upper side; up when no face was found.
	var facing: Vector3 = Vector3.UP
	## Whether a water surface is drawn over the point, and its height there.
	var wet: bool = false
	var surface: float = 0.0
	## The water's depth over the face: `surface - y`; -INF with no water.
	var depth: float = -INF

var _ground: Array[BuilderTriangle] = []
var _water: Array[BuilderTriangle] = []
var _ground_grid: Dictionary[Vector2i, PackedInt32Array] = {}
var _water_grid: Dictionary[Vector2i, PackedInt32Array] = {}


## Reads the terrain faces and water surfaces of `triangles` (a builder's).
func _init(triangles: Array[BuilderTriangle] = []) -> void:
	for t: BuilderTriangle in triangles:
		if t.call_name == TERRAIN_CALL and not t.walked_only:
			_add(_ground, _ground_grid, t)
		elif t.call_name == WATER_CALL:
			_add(_water, _water_grid, t)


## Returns how many terrain faces and how many water faces were read.
func counts() -> Vector2i:
	return Vector2i(_ground.size(), _water.size())


## Returns what lies under (`x`, `z`): the highest terrain face there and the water over it.
func spot(x: float, z: float) -> Spot:
	var out: Spot = Spot.new()
	var cell: Vector2i = Vector2i(floori(x / GRID), floori(z / GRID))
	for i: int in _ground_grid.get(cell, PackedInt32Array()):
		var t: BuilderTriangle = _ground[i]
		var y: float = height_on(t, x, z)
		if is_nan(y) or (out.found and y <= out.y):
			continue
		out.found = true
		out.y = y
		out.kind = t.ground_kind
		var n: Vector3 = (t.c - t.a).cross(t.b - t.a).normalized()
		out.slope = rad_to_deg(acos(clampf(absf(n.y), 0.0, 1.0)))
		out.facing = n if n.y >= 0.0 else -n
	for i: int in _water_grid.get(cell, PackedInt32Array()):
		var y: float = height_on(_water[i], x, z)
		if is_nan(y) or (out.wet and y <= out.surface):
			continue
		out.wet = true
		out.surface = y
	if out.found and out.wet:
		out.depth = out.surface - out.y
	return out


## Returns the height of triangle `t`'s plane at (`x`, `z`) when the point lies on it seen from
## above; NAN when it lies off it or the triangle stands on edge.
static func height_on(t: BuilderTriangle, x: float, z: float) -> float:
	var d: float = (t.b.z - t.c.z) * (t.a.x - t.c.x) + (t.c.x - t.b.x) * (t.a.z - t.c.z)
	if absf(d) < 1e-12:
		return NAN
	var u: float = ((t.b.z - t.c.z) * (x - t.c.x) + (t.c.x - t.b.x) * (z - t.c.z)) / d
	var v: float = ((t.c.z - t.a.z) * (x - t.c.x) + (t.a.x - t.c.x) * (z - t.c.z)) / d
	var w: float = 1.0 - u - v
	if u < -EDGE or v < -EDGE or w < -EDGE:
		return NAN
	return u * t.a.y + v * t.b.y + w * t.c.y


## Returns the candidate points of `region` (a polygon in x and z) at `density` a square metre: one
## point in each square of a grid of `1 / sqrt(density)` metres over the region's box, moved within
## its square by `rng`, kept when it lies inside the polygon. Row by row, so one seed gives one list.
static func candidates(region: PackedVector2Array, density: float, rng: RandomNumberGenerator) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if region.size() < 3 or density <= 0.0:
		return out
	var low: Vector2 = region[0]
	var high: Vector2 = region[0]
	for p: Vector2 in region:
		low = low.min(p)
		high = high.max(p)
	var step: float = 1.0 / sqrt(density)
	var across: int = maxi(ceili((high.x - low.x) / step), 1)
	var down: int = maxi(ceili((high.y - low.y) / step), 1)
	for j: int in down:
		for i: int in across:
			var p: Vector2 = low + Vector2(float(i) + rng.randf(), float(j) + rng.randf()) * step
			if Geometry2D.is_point_in_polygon(p, region):
				out.append(p)
	return out


## Returns the rectangle `width` metres along `frame`'s x and `length` along its z, about its
## origin, as a region: four points in x and z.
static func rect(frame: Transform3D, width: float, length: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p: Vector3 = frame * Vector3(corner.x * width * 0.5, 0.0, corner.y * length * 0.5)
		out.append(Vector2(p.x, p.z))
	return out


func _add(list: Array[BuilderTriangle], grid: Dictionary[Vector2i, PackedInt32Array], t: BuilderTriangle) -> void:
	var index: int = list.size()
	list.append(t)
	var low: Vector2i = Vector2i(floori(minf(t.a.x, minf(t.b.x, t.c.x)) / GRID), floori(minf(t.a.z, minf(t.b.z, t.c.z)) / GRID))
	var high: Vector2i = Vector2i(floori(maxf(t.a.x, maxf(t.b.x, t.c.x)) / GRID), floori(maxf(t.a.z, maxf(t.b.z, t.c.z)) / GRID))
	for j: int in range(low.y, high.y + 1):
		for i: int in range(low.x, high.x + 1):
			var cell: Vector2i = Vector2i(i, j)
			if not grid.has(cell):
				grid[cell] = PackedInt32Array()
			grid[cell].append(index)

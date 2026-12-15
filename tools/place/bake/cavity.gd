## The cavity term (place pipeline story 049): light baked in the vertices is darkest in recesses and
## where things meet the ground. Short rays, at most `cavity_reach` long, from each light sample over
## a fixed set of directions find how closed in it is, and the sample's sky and sun parts are
## multiplied by `1 - cavity_strength * closed`. `s` is never touched. It runs as its own bake step
## after story 008's light and before the splits for `s` (`PlaceBakeSteps.StepCavity`), through
## `PlaceLightBake.apply_cavity`, so the samples the splits work later take it too.
##
## **The rays.** One fixed pattern of `cavity_rays` directions spread evenly over the whole sphere
## (a golden-angle spiral, no chance drawn); a sample casts those on its normal's side, each weighted
## by its cosine to the normal. A ray that meets a face `t` metres out counts `1 - t / cavity_reach`
## closed, so a near wall counts most and nothing past the reach counts at all. `closed` is the
## weighted mean. On open ground nothing is in reach, `closed` is 0 and the light is unchanged.
##
## **The start.** A ray starts `ray_lift` from its vertex, along the mean of its own normal and the
## vertex's open side (the mean of the distinct facings of every shading face that meets the
## vertex). In an inner corner or at a wall's foot the vertex lies in the other face's plane; a
## start along its own normal alone would sit on that face, and whether a ray along it met the face
## would be left to rounding. Off it, the ray meets it plainly.
##
## The scene is the light's: every builder triangle `PlaceLightBake.shades` keeps, cast against as a
## `TriangleMesh` (no physics server). The result depends only on a sample's position and normal and
## the triangles, so two bakes are the same and a cell border changes nothing.
##
## Example: `var cavity := PlaceCavity.apply(mesh, triangles, parts, light, knobs, 0.6)`.
class_name PlaceCavity
extends RefCounted

## The golden angle, in radians, that spreads the fixed ray pattern.
const GOLDEN_ANGLE: float = PI * (3.0 - sqrt(5.0))
## How near a face passes to a vertex to meet it there, in metres.
const TOUCH: float = 1e-3
## The side of the grid the faces are filed in for `open_side`, in metres.
const GRID: float = 2.0
## Two facings at least this near (their dot) count once in `open_side`.
const SAME_FACING: float = 0.9998
## Under this length a direction is taken as none.
const LEAST_LENGTH: float = 1e-6

## The longest ray, in metres.
var reach: float = 0.0
## How far a ray starts from its vertex, in metres.
var lift: float = 0.0
## The share of a fully closed-in sample's light taken away, 0 to 1.
var strength: float = 0.0
## For the report: samples worked and rays cast.
var samples: int = 0
var rays: int = 0

var _scene: TriangleMesh = null
var _sphere: PackedVector3Array = PackedVector3Array()
## Each shading face's corners, three per face, and its facing, in the scene's order.
var _corners: PackedVector3Array = PackedVector3Array()
var _facing: PackedVector3Array = PackedVector3Array()
## Per grid square: the faces whose box (grown by `TOUCH`) reaches into it, ascending.
var _grid: Dictionary[Vector3i, PackedInt32Array] = {}


## Makes the term over the faces of `triangles` that shade (`PlaceLightBake.shades` with `parts`),
## with `knobs`' `cavity_reach`, `cavity_rays` and `ray_lift`, at `of_strength` (0 to 1).
func _init(triangles: Array[BuilderTriangle], parts: Array[PlacePart], knobs: PlaceLightKnobs,
		of_strength: float) -> void:
	reach = knobs.cavity_reach
	lift = knobs.ray_lift
	strength = clampf(of_strength, 0.0, 1.0)
	_sphere = sphere(knobs.cavity_rays)
	var faces: PackedVector3Array = PackedVector3Array()
	for t: BuilderTriangle in triangles:
		if not PlaceLightBake.shades(t, parts):
			continue
		var face: int = _facing.size()
		faces.append_array([t.a, t.b, t.c])
		_corners.append_array([t.a, t.b, t.c])
		_facing.append(t.facing())
		_file(face, t.a, t.b, t.c)
	if faces.is_empty():
		return
	_scene = TriangleMesh.new()
	if not _scene.create_from_faces(faces):
		_scene = null


## Darkens the light of `mesh` (lit by `light`, whose corner state is the mesh's; its triangles from
## `triangles`) by the term at `of_strength` with `knobs`, and returns the term for its report
## figures. At strength 0 it changes nothing, casts no ray and returns null.
static func apply(mesh: BakeMesh, triangles: Array[BuilderTriangle], parts: Array[PlacePart],
		light: PlaceLightBake, knobs: PlaceLightKnobs, of_strength: float) -> PlaceCavity:
	if of_strength <= 0.0:
		return null
	var cavity: PlaceCavity = new(triangles, parts, knobs, of_strength)
	light.apply_cavity(mesh, triangles, cavity.factor)
	return cavity


## Returns `count` unit directions spread evenly over the whole sphere in a fixed golden-angle
## spiral, from straight up to straight down.
static func sphere(count: int) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for i: int in count:
		var y: float = 1.0 - (i + 0.5) * 2.0 / count
		var r: float = sqrt(maxf(1.0 - y * y, 0.0))
		var phi: float = i * GOLDEN_ANGLE
		out.append(Vector3(r * cos(phi), y, r * sin(phi)))
	return out


## Returns the factor a sample at `p` with normal `n` (unit) has its light multiplied by:
## `1 - strength * closed(p, n)`.
func factor(p: Vector3, n: Vector3) -> float:
	return 1.0 - strength * closed(p, n)


## Returns how closed in a sample at `p` with normal `n` is, 0 (nothing within `reach`) to 1: the
## cosine-weighted mean over the pattern's rays on the normal's side of `1 - t / reach` for a ray
## meeting a face `t` metres out, and 0 for one meeting none.
func closed(p: Vector3, n: Vector3) -> float:
	samples += 1
	var origin: Vector3 = start(p, n)
	var sum: float = 0.0
	var weight: float = 0.0
	for d: Vector3 in _sphere:
		var c: float = d.dot(n)
		if c <= 0.0:
			continue
		weight += c
		if _scene == null:
			continue
		rays += 1
		var hit: Dictionary = _scene.intersect_segment(origin, origin + d * reach)
		if hit.is_empty():
			continue
		var t: float = ((hit["position"] as Vector3) - origin).length()
		sum += c * clampf(1.0 - t / reach, 0.0, 1.0)
	return 0.0 if weight <= 0.0 else sum / weight


## Returns where the rays of a sample at `p` with normal `n` start: `lift` from `p` along the mean of
## `n` and `open_side(p)`, or along `n` alone when that mean leans off the normal's side.
func start(p: Vector3, n: Vector3) -> Vector3:
	var along: Vector3 = n + open_side(p)
	if along.length() < LEAST_LENGTH or along.dot(n) <= 0.0:
		return p + n * lift
	return p + along.normalized() * lift


## Returns the open side of a vertex at `p`: the mean of the distinct facings of the shading faces
## within `TOUCH` of it, unit, or zero when none meets it or they cancel.
func open_side(p: Vector3) -> Vector3:
	var key: Vector3i = Vector3i(floori(p.x / GRID), floori(p.y / GRID), floori(p.z / GRID))
	if not _grid.has(key):
		return Vector3.ZERO
	var seen: PackedVector3Array = PackedVector3Array()
	for face: int in _grid[key]:
		var f: Vector3 = _facing[face]
		if f == Vector3.ZERO or not _touches(face, p):
			continue
		var known: bool = false
		for g: Vector3 in seen:
			if g.dot(f) >= SAME_FACING:
				known = true
				break
		if not known:
			seen.append(f)
	var sum: Vector3 = Vector3.ZERO
	for g: Vector3 in seen:
		sum += g
	return Vector3.ZERO if sum.length() < LEAST_LENGTH else sum.normalized()


# Files face `face` (corners `a`, `b`, `c`) in every grid square its box, grown by `TOUCH`, reaches.
func _file(face: int, a: Vector3, b: Vector3, c: Vector3) -> void:
	var lo: Vector3 = a.min(b).min(c) - Vector3.ONE * TOUCH
	var hi: Vector3 = a.max(b).max(c) + Vector3.ONE * TOUCH
	for x: int in range(floori(lo.x / GRID), floori(hi.x / GRID) + 1):
		for y: int in range(floori(lo.y / GRID), floori(hi.y / GRID) + 1):
			for z: int in range(floori(lo.z / GRID), floori(hi.z / GRID) + 1):
				var key: Vector3i = Vector3i(x, y, z)
				if not _grid.has(key):
					_grid[key] = PackedInt32Array()
				_grid[key].append(face)


# True when `p` lies within `TOUCH` of face `face`: near its plane, and inside its three edges or
# within `TOUCH` past one.
func _touches(face: int, p: Vector3) -> bool:
	var a: Vector3 = _corners[face * 3]
	var b: Vector3 = _corners[face * 3 + 1]
	var c: Vector3 = _corners[face * 3 + 2]
	var normal: Vector3 = (b - a).cross(c - a)
	if normal.length() < LEAST_LENGTH:
		return false
	normal = normal.normalized()
	if absf((p - a).dot(normal)) > TOUCH:
		return false
	var ring: PackedVector3Array = PackedVector3Array([a, b, c])
	for k: int in 3:
		var from: Vector3 = ring[k]
		var inward: Vector3 = normal.cross(ring[(k + 1) % 3] - from).normalized()
		if (p - from).dot(inward) < -TOUCH:
			return false
	return true

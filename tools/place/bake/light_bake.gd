## Steps 4, 5 and 7's light (ADR-0001 Decision 6; ADR-0002 asks 1, 2, 6 and 12): sun and sky light
## and the share of sun `s` baked at every corner of the bake's mesh, over the whole place. Rays
## are cast against a `TriangleMesh` of every grounded builder triangle but sprites and movers'
## (a mover casts the engine's shadow, never a baked one), so they reach `light_ray_length`
## across cells and rooms, and need no physics server (story 008, ruling 3).
##
## **A sample.** A corner's light depends only on its vertex's position and its normal: the normal
## is the area-weighted mean of the facings of the builder triangles at the vertex within
## `smooth_degrees` of the corner's own triangle, each builder triangle counted once. So a vertex
## on a cell border has one light on both sides, the same as when baked in one piece. A ray starts
## `ray_lift` up the normal. The sky part is the sky's light times the share of `sky_rays`
## (cosine-spread over the normal's half, in a fixed golden-angle pattern) that hit nothing; a
## ray pointing below the horizon counts as blocked. `s` is the share of `sun_rays`, spread over a
## cone of `sun_spread_degrees` round the sun, that face the surface and hit nothing; the sun part
## is the sun's light times the normal's cosine to the sun. Plain surfaces take `s` 0 and no light.
## No chance is drawn: the patterns are fixed, so two machines give one picture.
##
## **Bounce** (story 018). A sky ray pointing below the horizon sees no sky; when it hits something
## within `light_ray_length` it takes the ground's bounce instead: `bounce_albedo` times the light of
## open ground in full sun (the sky's light plus the sun's times the sun's height), times its share
## of `sky_rays`. It is part of the sky part, so a mover's shadow never takes it away. So a wall
## turned from the sun, a vault and an eave are lit from below and fall to the shadow tone, never
## near black; a floor facing up has no ray below the horizon and is unchanged. `bounce_albedo` 0
## is story 008's bake exactly.
##
## Example: `var light := PlaceLightBake.new(sun, knobs); light.set_scene(tris, parts); light.bake(mesh, tris)`.
class_name PlaceLightBake
extends RefCounted

## The golden angle, in radians, that spreads the fixed ray patterns.
const GOLDEN_ANGLE: float = PI * (3.0 - sqrt(5.0))

## The unit direction toward the sun.
var sun: Vector3 = Vector3.UP
## The figures.
var knobs: PlaceLightKnobs = null
## For the report: light samples worked (one per vertex and normal).
var samples: int = 0
## For the report: rays cast.
var rays: int = 0

var _scene: TriangleMesh = null
var _sky_local: PackedVector3Array = PackedVector3Array()
var _sun_rays: PackedVector3Array = PackedVector3Array()
## Per vertex id: the samples worked there, each `[normal, sky, sun, s]`.
var _cache: Dictionary[int, Array] = {}


## Makes a bake for the sun toward `sun_direction` (unit) with `light_knobs`.
func _init(sun_direction: Vector3, light_knobs: PlaceLightKnobs) -> void:
	sun = sun_direction.normalized()
	knobs = light_knobs
	for i: int in knobs.sky_rays:
		var u: float = (i + 0.5) / knobs.sky_rays
		var r: float = sqrt(u)
		var phi: float = i * GOLDEN_ANGLE
		_sky_local.append(Vector3(r * cos(phi), sqrt(1.0 - u), r * sin(phi)))
	var frame: Basis = _frame(sun)
	var spread: float = tan(deg_to_rad(knobs.sun_spread_degrees))
	for i: int in knobs.sun_rays:
		var r: float = spread * sqrt((i + 0.5) / knobs.sun_rays)
		var phi: float = i * GOLDEN_ANGLE
		_sun_rays.append((sun + frame.x * (r * cos(phi)) + frame.z * (r * sin(phi))).normalized())


## Returns the unit direction toward the sun from the layout knobs `sun_yaw` and `sun_pitch`, in
## degrees: yaw 0 is toward -z (north) and turns toward +x at 90; pitch is above the horizon.
static func sun_direction(yaw_degrees: float, pitch_degrees: float) -> Vector3:
	var yaw: float = deg_to_rad(yaw_degrees)
	var pitch: float = deg_to_rad(pitch_degrees)
	return Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)).normalized()


## Returns the light bounced up from open ground in full sun: `bounce_albedo` times the sky's light
## plus the sun's times the sun's height (alpha 1). Black when `bounce_albedo` is 0.
func bounce_light() -> Color:
	var sky: Color = knobs.sky_colour()
	var colour: Color = knobs.sun_colour()
	var height: float = maxf(sun.y, 0.0)
	var a: float = knobs.bounce_albedo
	return Color((sky.r + colour.r * height) * a, (sky.g + colour.g * height) * a, (sky.b + colour.b * height) * a, 1.0)


## Returns true when `shader` and `part` make a triangle that shades others in the bake: grounded,
## not a sprite, not a mover's.
static func shades(triangle: BuilderTriangle, parts: Array[PlacePart]) -> bool:
	if not PlaceShaderTable.is_grounded(triangle.shader) or not triangle.offsets.is_empty():
		return false
	if triangle.part >= 0 and triangle.part < parts.size() and parts[triangle.part].style == PlacePart.Style.MOVER:
		return false
	return true


## Builds the scene the rays are cast against from `triangles`, leaving out what `shades` refuses.
func set_scene(triangles: Array[BuilderTriangle], parts: Array[PlacePart]) -> void:
	var faces: PackedVector3Array = PackedVector3Array()
	for t: BuilderTriangle in triangles:
		if shades(t, parts):
			faces.append_array([t.a, t.b, t.c])
	_scene = null
	_cache.clear()
	if faces.is_empty():
		return
	_scene = TriangleMesh.new()
	if not _scene.create_from_faces(faces):
		_scene = null


## Returns true when the segment from `from` to `to` hits the scene, either face.
func hits(from: Vector3, to: Vector3) -> bool:
	rays += 1
	if _scene == null:
		return false
	return not _scene.intersect_segment(from, to).is_empty()


## Bakes the light and `s` of every corner of `mesh` (whose triangles came from `triangles`) into
## `mesh.corner_share`, `corner_sky` and `corner_sun`. A sample already worked at a vertex with
## the same normal is reused, so a second call after a split works only the new vertices.
func bake(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> void:
	var at_vertex: Dictionary[int, PackedInt32Array] = vertex_sources(mesh)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	var black: Color = Color(0, 0, 0, 1)
	for i: int in count:
		var tri: BuilderTriangle = triangles[mesh.sources[i / 3]]
		if not PlaceShaderTable.is_grounded(tri.shader):
			mesh.corner_share[i] = 0.0
			mesh.corner_sky[i] = black
			mesh.corner_sun[i] = black
			continue
		var v: int = mesh.corners[i]
		var n: Vector3 = normal_at(triangles, at_vertex[v], mesh.sources[i / 3])
		var sample: Array = _sample(v, mesh.positions[v], n)
		mesh.corner_sky[i] = sample[1]
		mesh.corner_sun[i] = sample[2]
		mesh.corner_share[i] = sample[3]


## Returns, for each vertex id of `mesh`, the builder triangles using it, ascending, once each.
static func vertex_sources(mesh: BakeMesh) -> Dictionary[int, PackedInt32Array]:
	var found: Dictionary[int, Dictionary] = {}
	for i: int in mesh.corners.size():
		var v: int = mesh.corners[i]
		if not found.has(v):
			found[v] = {}
		(found[v] as Dictionary)[mesh.sources[i / 3]] = true
	var out: Dictionary[int, PackedInt32Array] = {}
	for v: int in found:
		var list: PackedInt32Array = PackedInt32Array((found[v] as Dictionary).keys())
		list.sort()
		out[v] = list
	return out


## Returns the smoothed normal of builder triangle `source` at a vertex used by `at_vertex`.
func normal_at(triangles: Array[BuilderTriangle], at_vertex: PackedInt32Array, source: int) -> Vector3:
	var own: Vector3 = triangles[source].facing()
	if own == Vector3.ZERO:
		return Vector3.UP
	var limit: float = cos(deg_to_rad(knobs.smooth_degrees))
	var sum: Vector3 = Vector3.ZERO
	for u: int in at_vertex:
		var t: BuilderTriangle = triangles[u]
		var facing: Vector3 = t.facing()
		if facing != Vector3.ZERO and facing.dot(own) >= limit:
			sum += facing * ((t.c - t.a).cross(t.b - t.a).length() * 0.5)
	return own if sum.length_squared() == 0.0 else sum.normalized()


# The sample at vertex `v` (position `p`) for normal `n`: `[n, sky, sun, s]`, worked once.
func _sample(v: int, p: Vector3, n: Vector3) -> Array:
	if not _cache.has(v):
		_cache[v] = []
	for sample: Array in _cache[v]:
		if sample[0] == n:
			return sample
	samples += 1
	var origin: Vector3 = p + n * knobs.ray_lift
	var reach: float = knobs.light_ray_length
	var frame: Basis = _frame(n)
	var open: int = 0
	var bounced: int = 0
	for local: Vector3 in _sky_local:
		var d: Vector3 = frame.x * local.x + frame.y * local.y + frame.z * local.z
		if d.y >= 0.0:
			if not hits(origin, origin + d * reach):
				open += 1
		elif knobs.bounce_albedo > 0.0 and hits(origin, origin + d * reach):
			bounced += 1
	var sky_share: float = float(open) / float(knobs.sky_rays)
	var bounce_share: float = float(bounced) / float(knobs.sky_rays)
	var sky: Color = knobs.sky_colour()
	var bounce: Color = bounce_light()
	var sky_part: Color = Color(sky.r * sky_share + bounce.r * bounce_share,
			sky.g * sky_share + bounce.g * bounce_share, sky.b * sky_share + bounce.b * bounce_share, 1.0)
	var facing_sun: float = n.dot(sun)
	var s: float = 0.0
	var sun_part: Color = Color(0, 0, 0, 1)
	if facing_sun > 0.0:
		var lit: int = 0
		for d: Vector3 in _sun_rays:
			if n.dot(d) > 0.0 and not hits(origin, origin + d * reach):
				lit += 1
		s = float(lit) / float(knobs.sun_rays)
		var colour: Color = knobs.sun_colour()
		sun_part = Color(colour.r * facing_sun, colour.g * facing_sun, colour.b * facing_sun, 1.0)
	var sample: Array = [n, sky_part, sun_part, s]
	(_cache[v] as Array).append(sample)
	return sample


# A fixed frame with `y` along `n`: x and z square to it, chosen without chance.
static func _frame(n: Vector3) -> Basis:
	var helper: Vector3 = Vector3.UP if absf(n.y) < 0.99 else Vector3.RIGHT
	var x: Vector3 = helper.cross(n).normalized()
	var z: Vector3 = n.cross(x).normalized()
	return Basis(x, n, z)

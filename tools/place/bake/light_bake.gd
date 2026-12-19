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
## **Buried corners** (story 018; story 087 ruling 38). A sample starts inside closed masonry or
## under the ground (a wall's sunk foot, paving run in under a wall) when its ray straight up from
## its start hits something and at least `BURIED_BACK_SHARE` of the rays the sample casts (sky,
## bounce and sun) meet a face from behind (`is_buried`). A ray meets one from behind when, at some
## face along it, it has crossed more faces from behind than from the front (`_leaves_a_solid`): each
## face crossed from behind is paired with one crossed from the front before it, the solid the ray
## went into and now leaves, and a face from behind with no such pair is the side of a solid the ray
## started in. Where no solid is sunk into another that is its first face met from behind, and inside
## one sunk into another (the parapet's foot 0.35 m into the walkway, a shutter block in a house's
## wall) it still comes out of the outer solid. What the ray meets after that is never read (story
## 093 ruling 2): summed over the whole length, a ray out of a house's wall that then met a hillside
## or the house across the street from the front came to 0, and a face hidden in the wall read "not
## buried" on rising ground or in a tight street. The first face alone deciding misleads inside a
## solid with another sunk into it, where most rays first go into the sunk one from the front. The
## ground is an open surface, and a ray from under it meets it from behind with no pair, so a point
## under it is buried on a slope too. Two faces in one plane turned opposite ways (the top of a
## shutter block and the foot of the lintel block set on it) are both read: the solid faces are kept
## as two sides by which way they are turned (`_side_of`) and the ray walks both, because one scene
## gives only one of two faces met at one distance, and the lost one left the count a face short.
## The up ray alone misled both
## ways: a corner under a one-sided overhanging top in the open met the top from behind, and one
## inside the rampart met the parapet's sunk foot from the front. Nothing there is ever seen, but its black light was drawn up into the seen face or
## ground beside it by the triangles that cross the wall's foot, and the sun splits cut those
## triangles into a row of dark ticks. So a buried corner takes the light and `s` of the darkest
## open corner next to it along its triangles' edges (sky plus sun times `s`, summed over the
## channels; the lower corner on a tie), over triangles facing within `smooth_degrees` of its own,
## in up to `FILL_ROUNDS` rounds (a corner filled in one round counts as open in the next). The
## darkest neighbour is the one nearest the masonry that buried it, so the ground and the face keep
## the shade they have where they meet, and which side of a warped face a vertex fell on does not
## show. A mean of the neighbours drew lighter light in from farther out, a stripe per column.
## The fill reads only the mesh, in corner order, so it is deterministic and a cell border changes
## nothing.
##
## **The last round** (story 093 ruling 8). A seen face can have every corner inside a solid and its
## middle in the open: a rail sunk in a post at both ends, the back of a recess. No round fills such
## a corner, for no corner beside it is open. So a corner no round filled takes the light and `s` of
## its own face (`last_fill`): a sample worked, as any sample is (sky, bounce, sun, `s`, solid `s`,
## the cavity term), at the nearest point of its drawn triangle that is not buried, the point lifted
## `ray_lift` up the triangle's facing and facing as it does. The points are tried in this order: the
## middles of the two edges at the corner, the nearer first (on a tie the edge to the triangle's
## next corner), then the centroid, then the far edge's middle. Its `fill_round` is `LAST_ROUND`, and
## no other corner fills from it. A buried corner whose triangle has no such point (a wall's end
## sealed against another piece, a sunk bottom) keeps its own light: it is never seen.
##
## **A card is not masonry** (story 032 ruling 8). A cut-out card shades like any grounded face (a
## canopy darkens the ground under it), but the bury test's rays (the up ray and the crossings) are
## cast against the solid faces only, the scene less its cards: a branch inside a leaf cluster met
## the cards' backs on most of its rays and was called buried, with no open neighbour to fill from.
##
## **A ground cover card is lit as the ground at its foot** (story 034 ruling 12). A face marked
## `foot_lit` takes, at every corner, the one sample of the ground at its `foot`, facing as the
## ground does there (`foot_facing`): no
## shade of its own, never buried. Such a face is left out of the scene that shades (`shades`), so a
## clump darkens neither itself nor the ground under it.
##
## **A water surface is lit as open ground facing up** (story 027's fix, ruling 1). A face
## `PlaceBuilder.water` laid (`BuilderTriangle.is_water`) is drawn by a plain shader, which takes its
## whole light from the vertex colour, so each of its corners takes the sample a grounded face facing
## up at that point would (sky, bounce and the sun's share, the cavity term with them) and is never
## called buried. It is no part of the scene that shades, and the sun split never cuts it.
##
## **A card never drives the sun split** (story 032 ruling 13). Each sample also keeps the `s` the
## solid faces alone would give it (`solid_share` per corner): the sun rays a card stopped are cast
## again against the solid scene. The sun split looks for its edges in that, so a leaf card's shadow
## edge cuts no ground; the baked `s` still reads the cards, at the vertices the ground already has.
## Where a place has no card the two are the same figure and no ray is added.
##
## Example: `var light := PlaceLightBake.new(sun, knobs); light.set_scene(tris, parts); light.bake(mesh, tris)`.
class_name PlaceLightBake
extends RefCounted

## The golden angle, in radians, that spreads the fixed ray patterns.
const GOLDEN_ANGLE: float = PI * (3.0 - sqrt(5.0))
## The most rounds a buried corner's light is filled in from its open neighbours.
const FILL_ROUNDS: int = 6
## `fill_round` of a buried corner no round filled: it keeps its own light.
const NEVER_FILLED: int = 255
## `fill_round` of a buried corner no round filled that took the light of an open point of its own
## face in the last round (story 093 ruling 8). Over `FILL_ROUNDS`, so no round fills from it.
const LAST_ROUND: int = 254
## The least share of a sample's rays, first meeting a face from behind, that buries it when its up
## ray hits something too (story 087 ruling 38). Inside closed masonry nearly every ray does; in the
## open under an overhang only the few toward the overhang's back do.
const BURIED_BACK_SHARE: float = 0.5
## The most faces a ray's crossings are counted over for `is_buried`, and how far past each it
## starts again, in metres.
const CROSSINGS_MOST: int = 16
const CROSSING_STEP: float = 1e-4
## The ray frame's blend (`_frame`, story 087 ruling 29): the RIGHT-based frame at up to
## `FRAME_RIGHT_DEGREES` of tilt, the UP-based frame past `FRAME_UP_DEGREES` (`absf(n.y)` under
## `FRAME_UP_Y`, the frame's switch before the blend), and a blend between.
const FRAME_RIGHT_DEGREES: float = 4.0
const FRAME_UP_Y: float = 0.99
const FRAME_UP_DEGREES: float = 8.109614
## The least squared length of the blended tangent used; under it the RIGHT-based frame stands.
const FRAME_BLEND_LEAST: float = 1e-12

## The unit direction toward the sun.
var sun: Vector3 = Vector3.UP
## The figures.
var knobs: PlaceLightKnobs = null
## The place's `sun_relief_reach`, in metres (story 094 ruling 3): a sun ray starts this far from the
## sample toward the sun, so a caster nearer than it casts no baked sun shadow there. The sky and
## bounce rays, the bury test and the cavity term start where they did. 0, the default: the sun ray
## starts at the sample, the bake before story 094 exactly. Set before the first sample is worked.
var sun_relief_reach: float = 0.0
## For the report: light samples worked (one per vertex and normal).
var samples: int = 0
## For the report: rays cast.
var rays: int = 0
## For the report: corners found buried, and how many of them took their neighbours' light, as of the light step.
## The sun split does not keep these current; read them before the split steps run.
var buried_corners: int = 0
var filled_corners: int = 0
## For the report: corners no round filled that took their own face's light in the last round, as
## of the light step like the two above.
var last_corners: int = 0

## **The corner state of the mesh last baked** (story 080), so the sun split works only what a
## round changes: per corner, in the mesh's corner order, the light and `s` of its own sample before
## the fill (`raw_share`, `raw_sky`, `raw_sun`), 1 where that sample started buried (`raw_buried`),
## and the fill round that gave it its neighbour's light (`fill_round`: 0 open, 1 to `FILL_ROUNDS`,
## `LAST_ROUND` or `NEVER_FILLED`). `has_state_for` says whether it is the state of a given mesh.
var raw_share: PackedFloat32Array = PackedFloat32Array()
var raw_sky: PackedColorArray = PackedColorArray()
var raw_sun: PackedColorArray = PackedColorArray()
var raw_buried: PackedByteArray = PackedByteArray()
var fill_round: PackedByteArray = PackedByteArray()
## The cavity term (story 049) once `apply_cavity` has run: a `Callable(position: Vector3, normal:
## Vector3) -> float` giving the factor a sample's sky and sun parts are multiplied by (`s` is never
## touched). Invalid until then: no term, the bake before story 049.
var cavity_factor: Callable = Callable()

## Per corner, in the mesh's order: the `s` the solid faces alone give it (no card's shade), after
## the buried corners' fill; the sun split's edge search reads it (story 032 ruling 13).
var solid_share: PackedFloat32Array = PackedFloat32Array()

var _scene: TriangleMesh = null
## The scene less its cards, which the bury test's rays are cast against: `_scene` itself where the
## place has no card.
var _solid: TriangleMesh = null
## The solid faces again as two scenes, by which way each face is turned (`_side_of`), and per scene
## its faces' facings in its order: the bury test's crossings are walked over both (story 093), so
## two faces in one plane turned opposite ways are both met.
var _solid_sides: Array[TriangleMesh] = []
var _side_facing: Array[PackedVector3Array] = []
var _sky_local: PackedVector3Array = PackedVector3Array()
var _sun_rays: PackedVector3Array = PackedVector3Array()
## Per vertex id: the samples worked there, each `[normal, sky, sun, s, buried]`.
var _cache: Dictionary[int, Array] = {}
# Per foot of a `foot_lit` face: the ground's sample there, as `_work` gives it.
var _foot_cache: Dictionary[Vector3, Array] = {}
## Per point of a face the last round asked about (`last_fill`): the samples worked there, each
## `[facing, sky, sun, s, buried, solid s]`; a buried one holds no light and cast no light ray.
var _face_cache: Dictionary[Vector3, Array] = {}
## Per face of `_solid`, in its order: the builder triangle's facing.
var _scene_facing: PackedVector3Array = PackedVector3Array()
## The triangles, their builder triangles and the vertex count of the mesh the corner state is of.
var _state_corners: PackedInt32Array = PackedInt32Array()
var _state_sources: PackedInt32Array = PackedInt32Array()
var _state_vertices: int = -1
## The start and normal of the sample being worked, read (once) by `is_buried` when it is asked
## about that same start, so it counts the rays that sample casts.
var _cast_from: Vector3 = Vector3(INF, INF, INF)
var _cast_normal: Vector3 = Vector3.UP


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
## not a sprite, not a mover's, not a ground cover card lit from its foot (story 034 ruling 12).
static func shades(triangle: BuilderTriangle, parts: Array[PlacePart]) -> bool:
	if triangle.walked_only or not PlaceShaderTable.is_grounded(triangle.shader) or not triangle.offsets.is_empty():
		return false
	if triangle.foot_lit:
		return false
	if triangle.part >= 0 and triangle.part < parts.size() and parts[triangle.part].style == PlacePart.Style.MOVER:
		return false
	return true


## Builds the scene the rays are cast against from `triangles`, leaving out what `shades` refuses,
## and the solid scene of the bury test, which leaves out the cards too.
func set_scene(triangles: Array[BuilderTriangle], parts: Array[PlacePart]) -> void:
	var faces: PackedVector3Array = PackedVector3Array()
	var solid_faces: PackedVector3Array = PackedVector3Array()
	_scene_facing = PackedVector3Array()
	var side_faces: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var side_facing: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	for t: BuilderTriangle in triangles:
		if shades(t, parts):
			faces.append_array([t.a, t.b, t.c])
			if not t.is_card():
				solid_faces.append_array([t.a, t.b, t.c])
				_scene_facing.append(t.facing())
				var side: int = _side_of(t.facing())
				side_faces[side].append_array([t.a, t.b, t.c])
				side_facing[side].append(t.facing())
	_scene = null
	_solid = null
	_solid_sides = []
	_side_facing = []
	_cache.clear()
	_foot_cache.clear()
	_face_cache.clear()
	if faces.is_empty():
		return
	_scene = TriangleMesh.new()
	if not _scene.create_from_faces(faces):
		_scene = null
		return
	if solid_faces.size() == faces.size():
		_solid = _scene
	elif not solid_faces.is_empty():
		_solid = TriangleMesh.new()
		if not _solid.create_from_faces(solid_faces):
			_solid = null
	if _solid == null:
		return
	for side: int in 2:
		# A side with no face is kept as null: no ray meets it.
		var half: TriangleMesh = TriangleMesh.new()
		if side_faces[side].is_empty() or not half.create_from_faces(side_faces[side]):
			half = null
		_solid_sides.append(half)
		_side_facing.append(side_facing[side])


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
	solid_share = PackedFloat32Array()
	solid_share.resize(count)
	var black: Color = Color(0, 0, 0, 1)
	var buried: PackedByteArray = PackedByteArray()
	buried.resize(count)
	for i: int in count:
		var tri: BuilderTriangle = triangles[mesh.sources[i / 3]]
		if tri.is_water():
			var open: Array = _sample(mesh.corners[i], mesh.positions[mesh.corners[i]], Vector3.UP)
			mesh.corner_sky[i] = open[1]
			mesh.corner_sun[i] = open[2]
			mesh.corner_share[i] = open[3]
			solid_share[i] = open[5]
			continue
		if tri.is_fall():
			# Falling water and mist (story 030 rulings 4 and 6): open ground facing up, at the
			# corner or at the face's foot. A plain surface: it keeps no `s`.
			var fall: Array = _foot_sample(tri.foot, tri.foot_facing) if tri.foot_lit \
					else _sample(mesh.corners[i], mesh.positions[mesh.corners[i]], Vector3.UP)
			if not tri.foot_lit and (fall[4] or _is_dark(fall)):
				# A corner sunk in the ground (a strand's top under the notch's side, the run-in's
				# start under the stream) takes the light of the open lip, never black.
				fall = _foot_sample(tri.foot, tri.foot_facing)
			mesh.corner_sky[i] = fall[1]
			mesh.corner_sun[i] = fall[2]
			mesh.corner_share[i] = fall[3]
			solid_share[i] = fall[5]
			continue
		if not PlaceShaderTable.is_grounded(tri.shader):
			mesh.corner_share[i] = 0.0
			mesh.corner_sky[i] = black
			mesh.corner_sun[i] = black
			continue
		if tri.foot_lit:
			var ground: Array = _foot_sample(tri.foot, tri.foot_facing)
			mesh.corner_sky[i] = ground[1]
			mesh.corner_sun[i] = ground[2]
			mesh.corner_share[i] = ground[3]
			solid_share[i] = ground[5]
			continue
		var v: int = mesh.corners[i]
		var n: Vector3 = normal_at(triangles, at_vertex[v], mesh.sources[i / 3])
		var sample: Array = _sample(v, mesh.positions[v], n)
		mesh.corner_sky[i] = sample[1]
		mesh.corner_sun[i] = sample[2]
		mesh.corner_share[i] = sample[3]
		buried[i] = 1 if sample[4] else 0
		solid_share[i] = sample[3] if sample[4] else sample[5]
	raw_share = mesh.corner_share.duplicate()
	raw_sky = mesh.corner_sky.duplicate()
	raw_sun = mesh.corner_sun.duplicate()
	raw_buried = buried.duplicate()
	_fill_buried(mesh, triangles, buried)
	_state_corners = mesh.corners.duplicate()
	_state_sources = mesh.sources.duplicate()
	_state_vertices = mesh.positions.size()


## Returns true when the corner state (`raw_share` to `fill_round`) is that of `mesh` as it stands:
## the same triangles of the same builder triangles over the same vertices.
func has_state_for(mesh: BakeMesh) -> bool:
	return _state_vertices == mesh.positions.size() and _state_corners == mesh.corners \
			and _state_sources == mesh.sources


## Takes the corner state of `mesh` as worked by the sun split (story 080), which keeps the arrays
## given. The split calls it after it rebuilds the mesh, so a later split starts from it.
## `solid` is `solid_share` of that mesh.
func keep_state(mesh: BakeMesh, share: PackedFloat32Array, sky: PackedColorArray, sun_light: PackedColorArray,
		was_buried: PackedByteArray, rounds: PackedByteArray, solid: PackedFloat32Array) -> void:
	solid_share = solid
	raw_share = share
	raw_sky = sky
	raw_sun = sun_light
	raw_buried = was_buried
	fill_round = rounds
	_state_corners = mesh.corners.duplicate()
	_state_sources = mesh.sources.duplicate()
	_state_vertices = mesh.positions.size()


## Multiplies the sky and sun parts of every sample worked so far by `factor` (see `cavity_factor`),
## keeps `factor` for every sample worked after (the sun splits' new vertices), and bakes `mesh` (lit
## by this bake, its corner state this mesh's) again from the kept samples, so each corner and the
## buried corners' fill read the darkened light exactly as if the term had been part of the first
## bake. Casts no light ray. Story 049: run once, after the light and before the splits.
func apply_cavity(mesh: BakeMesh, triangles: Array[BuilderTriangle], factor: Callable) -> void:
	cavity_factor = factor
	for v: int in _cache:
		var p: Vector3 = mesh.positions[v]
		for sample: Array in _cache[v]:
			var k: float = float(factor.call(p, sample[0] as Vector3))
			sample[1] = _scaled(sample[1] as Color, k)
			sample[2] = _scaled(sample[2] as Color, k)
	for p: Vector3 in _face_cache:
		for sample: Array in _face_cache[p]:
			var k: float = float(factor.call(p, sample[0] as Vector3))
			sample[1] = _scaled(sample[1] as Color, k)
			sample[2] = _scaled(sample[2] as Color, k)
	bake(mesh, triangles)


## Returns the sample at vertex `v` (position `p`) for the smoothed normal `n`, worked once and kept:
## `[n, sky, sun, s, buried, solid s]`, as `bake` takes it (`solid s`: see `solid_share`).
func sample_at(v: int, p: Vector3, n: Vector3) -> Array:
	return _sample(v, p, n)


## Returns every sample worked so far, for the light cache (story 080): parallel arrays `vertex`,
## `normal`, `sky`, `sun`, `share`, `solid` and `buried`, in the order they were worked; the last
## round's samples the same way under `face_point`, `face_normal`, `face_sky`, `face_sun`,
## `face_share`, `face_solid` and `face_buried`; with the counts.
func samples_data() -> Dictionary:
	var vertex: PackedInt32Array = PackedInt32Array()
	var normal: PackedVector3Array = PackedVector3Array()
	var sky: PackedColorArray = PackedColorArray()
	var sun_light: PackedColorArray = PackedColorArray()
	var share: PackedFloat64Array = PackedFloat64Array()
	var solid: PackedFloat64Array = PackedFloat64Array()
	var was_buried: PackedByteArray = PackedByteArray()
	for v: int in _cache:
		for sample: Array in _cache[v]:
			vertex.append(v)
			normal.append(sample[0])
			sky.append(sample[1])
			sun_light.append(sample[2])
			share.append(sample[3])
			solid.append(sample[5])
			was_buried.append(1 if sample[4] else 0)
	var face_point: PackedVector3Array = PackedVector3Array()
	var face_normal: PackedVector3Array = PackedVector3Array()
	var face_sky: PackedColorArray = PackedColorArray()
	var face_sun: PackedColorArray = PackedColorArray()
	var face_share: PackedFloat64Array = PackedFloat64Array()
	var face_solid: PackedFloat64Array = PackedFloat64Array()
	var face_buried: PackedByteArray = PackedByteArray()
	for p: Vector3 in _face_cache:
		for sample: Array in _face_cache[p]:
			face_point.append(p)
			face_normal.append(sample[0])
			face_sky.append(sample[1])
			face_sun.append(sample[2])
			face_share.append(sample[3])
			face_solid.append(sample[5])
			face_buried.append(1 if sample[4] else 0)
	return {"vertex": vertex, "normal": normal, "sky": sky, "sun": sun_light, "share": share, "solid": solid, "buried": was_buried,
			"face_point": face_point, "face_normal": face_normal, "face_sky": face_sky, "face_sun": face_sun,
			"face_share": face_share, "face_solid": face_solid, "face_buried": face_buried,
			"samples": samples, "rays": rays, "buried_corners": buried_corners, "filled_corners": filled_corners,
			"last_corners": last_corners}


## Puts back the samples `samples_data` gave, in place of any worked so far, with the counts.
## Returns false, changing nothing, when `data` is not whole.
func take_samples(data: Dictionary) -> bool:
	var vertex: Variant = data.get("vertex")
	var normal: Variant = data.get("normal")
	var sky: Variant = data.get("sky")
	var sun_light: Variant = data.get("sun")
	var share: Variant = data.get("share")
	var was_buried: Variant = data.get("buried")
	var solid: Variant = data.get("solid")
	if not (vertex is PackedInt32Array and normal is PackedVector3Array and sky is PackedColorArray
			and sun_light is PackedColorArray and share is PackedFloat64Array and was_buried is PackedByteArray
			and solid is PackedFloat64Array and (solid as PackedFloat64Array).size() == (vertex as PackedInt32Array).size()):
		return false
	var count: int = (vertex as PackedInt32Array).size()
	if (normal as PackedVector3Array).size() != count or (sky as PackedColorArray).size() != count \
			or (sun_light as PackedColorArray).size() != count or (share as PackedFloat64Array).size() != count \
			or (was_buried as PackedByteArray).size() != count:
		return false
	var face_point: Variant = data.get("face_point")
	var face_normal: Variant = data.get("face_normal")
	var face_sky: Variant = data.get("face_sky")
	var face_sun: Variant = data.get("face_sun")
	var face_share: Variant = data.get("face_share")
	var face_solid: Variant = data.get("face_solid")
	var face_buried: Variant = data.get("face_buried")
	if not (face_point is PackedVector3Array and face_normal is PackedVector3Array and face_sky is PackedColorArray
			and face_sun is PackedColorArray and face_share is PackedFloat64Array and face_solid is PackedFloat64Array
			and face_buried is PackedByteArray):
		return false
	var face_count: int = (face_point as PackedVector3Array).size()
	if (face_normal as PackedVector3Array).size() != face_count or (face_sky as PackedColorArray).size() != face_count \
			or (face_sun as PackedColorArray).size() != face_count or (face_share as PackedFloat64Array).size() != face_count \
			or (face_solid as PackedFloat64Array).size() != face_count or (face_buried as PackedByteArray).size() != face_count:
		return false
	_face_cache.clear()
	for k: int in face_count:
		var p: Vector3 = face_point[k]
		if not _face_cache.has(p):
			_face_cache[p] = []
		(_face_cache[p] as Array).append([face_normal[k], face_sky[k], face_sun[k], float(face_share[k]), face_buried[k] == 1,
				float(face_solid[k])])
	_cache.clear()
	for k: int in count:
		var v: int = vertex[k]
		if not _cache.has(v):
			_cache[v] = []
		(_cache[v] as Array).append([normal[k], sky[k], sun_light[k], float(share[k]), was_buried[k] == 1, float(solid[k])])
	samples = int(data.get("samples", 0))
	rays = int(data.get("rays", 0))
	buried_corners = int(data.get("buried_corners", 0))
	filled_corners = int(data.get("filled_corners", 0))
	last_corners = int(data.get("last_corners", 0))
	return true


## Returns true when any sample worked at vertex `v` started buried (inside closed masonry or under the
## ground): never seen, so the sun split's finer step leaves its edges alone.
func vertex_buried(v: int) -> bool:
	for sample: Array in _cache.get(v, []):
		if sample[4]:
			return true
	return false


## Returns true when a sample started at `origin` is buried (inside closed masonry, or under the
## ground): the ray straight up from it hits something solid (a card is not; story 032 ruling 8), and at least `BURIED_BACK_SHARE` of the rays
## cast from it meet a face from behind (at some face along the ray, more crossed from behind than
## from the front, whatever it meets after: `_leaves_a_solid`). Those are
## the rays of the sample being worked there (its normal's sky, bounce and sun rays); asked about any
## other start, or for a sample that casts none, the sky pattern round straight up.
func is_buried(origin: Vector3) -> bool:
	var n: Vector3 = _cast_normal if _cast_from == origin else Vector3.UP
	_cast_from = Vector3(INF, INF, INF)
	rays += 1
	if _solid == null or _solid.intersect_segment(origin, origin + Vector3.UP * knobs.light_ray_length).is_empty():
		return false
	var directions: PackedVector3Array = _ray_set(n)
	if directions.is_empty():
		directions = _ray_set(Vector3.UP)
	var back: int = 0
	for d: Vector3 in directions:
		if _leaves_a_solid(origin, d):
			back += 1
	return float(back) >= BURIED_BACK_SHARE * float(directions.size())


## Returns one line for each grounded drawn triangle of `mesh` (from `triangles`) whose every corner
## is `NEVER_FILLED` (buried, no open neighbour) while its centroid or an edge's midpoint, each lifted
## `ray_lift` up its facing, is not buried: a seen face would keep a buried corner's own black (story
## 087 rulings 37 and 38). The last round (`last_fill`, story 093 ruling 8) gives such a corner its
## face's light from one of those same points, so a line here is a face that round did not reach.
## Empty unless the corner state is `mesh`'s.
func unfilled_faults(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	if not has_state_for(mesh) or fill_round.size() != mesh.corners.size():
		return lines
	for t: int in mesh.triangle_count():
		var tri: BuilderTriangle = triangles[mesh.sources[t]]
		if tri.walked_only or tri.is_sprite() or not PlaceShaderTable.is_grounded(tri.shader):
			continue
		if fill_round[t * 3] != NEVER_FILLED or fill_round[t * 3 + 1] != NEVER_FILLED or fill_round[t * 3 + 2] != NEVER_FILLED:
			continue
		var a: Vector3 = mesh.positions[mesh.corners[t * 3]]
		var b: Vector3 = mesh.positions[mesh.corners[t * 3 + 1]]
		var c: Vector3 = mesh.positions[mesh.corners[t * 3 + 2]]
		var lift: Vector3 = tri.facing() * knobs.ray_lift
		for p: Vector3 in [(a + b + c) / 3.0, (a + b) * 0.5, (b + c) * 0.5, (c + a) * 0.5]:
			_cast_from = p + lift
			_cast_normal = tri.facing()
			if not is_buried(p + lift):
				lines.append("light: %s's triangle %s, %s, %s keeps its buried corners' own light, yet %s on it is not buried"
						% [tri.call_label(), a, b, c, p])
				break
	return lines


## Returns the sample the last round gives corner `k` (0 to 2) of a drawn triangle `a`, `b`, `c` of
## builder triangle `tri`, whose corner no round filled: `[facing, sky, sun, s, false, solid s]`,
## worked as any sample at the nearest point of the triangle that is not buried (the class notes
## give the order), each point lifted `ray_lift` up `tri`'s facing as `unfilled_faults` lifts it.
## Empty when every point is buried, and for a triangle `unfilled_faults` passes over (walked only,
## a sprite, not grounded). Each point is worked once and kept.
func last_fill(tri: BuilderTriangle, a: Vector3, b: Vector3, c: Vector3, k: int) -> Array:
	if tri.walked_only or tri.is_sprite() or not PlaceShaderTable.is_grounded(tri.shader):
		return []
	var facing: Vector3 = tri.facing()
	if facing == Vector3.ZERO:
		return []
	var own: Vector3 = [a, b, c][k]
	# Edge `e` runs from corner `e` to the next: the two at corner `k` are `k` and the one before it.
	var middles: Array[Vector3] = [(a + b) * 0.5, (b + c) * 0.5, (c + a) * 0.5]
	var first: int = k
	var second: int = (k + 2) % 3
	if own.distance_squared_to(middles[second]) < own.distance_squared_to(middles[first]):
		first = second
		second = k
	for p: Vector3 in [middles[first], middles[second], (a + b + c) / 3.0, middles[(k + 1) % 3]]:
		var sample: Array = _face_sample(p, facing)
		if not sample[4]:
			return sample
	return []


# The last round's sample at point `p` of a face turned toward `n`, worked once and kept: the sample
# `_work` gives there, or one with no light and no light ray cast when the point is buried.
func _face_sample(p: Vector3, n: Vector3) -> Array:
	if not _face_cache.has(p):
		_face_cache[p] = []
	for sample: Array in _face_cache[p]:
		if sample[0] == n:
			return sample
	var origin: Vector3 = p + n * knobs.ray_lift
	_cast_from = origin
	_cast_normal = n
	var black: Color = Color(0, 0, 0, 1)
	var sample: Array = [n, black, black, 0.0, true, 0.0] if is_buried(origin) else _work(p, n)
	(_face_cache[p] as Array).append(sample)
	return sample


# The face of the scene a segment from `from` to `to` first meets: -1 when it meets none, -2 when
# it meets one the scene does not number. Counts a ray.
func _first_face(from: Vector3, to: Vector3) -> int:
	rays += 1
	if _scene == null:
		return -1
	var hit: Dictionary = _scene.intersect_segment(from, to)
	if hit.is_empty():
		return -1
	return int(hit.get("face_index", -2))


# True when a ray along `d` met face `face` of the scene from behind.
func _from_behind(face: int, d: Vector3) -> bool:
	return face >= 0 and face < _scene_facing.size() and _scene_facing[face].dot(d) > 0.0


# The directions a sample with normal `n` casts: its sky pattern above the horizon (and below it
# when `bounce_albedo` is over 0), and its sun rays when it faces the sun.
func _ray_set(n: Vector3) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	var frame: Basis = _frame(n)
	for local: Vector3 in _sky_local:
		var d: Vector3 = frame.x * local.x + frame.y * local.y + frame.z * local.z
		if d.y >= 0.0 or knobs.bounce_albedo > 0.0:
			out.append(d)
	if n.dot(sun) > 0.0:
		for d: Vector3 in _sun_rays:
			if n.dot(d) > 0.0:
				out.append(d)
	return out


# True when a ray from `origin` along unit `d` comes out of a solid it started in: at some solid
# face (no card) it crosses within `light_ray_length`, over at most `CROSSINGS_MOST` of them, it has
# crossed more from behind than from the front. A face from the front is the way into a solid and
# the next unpaired one from behind the way out of it, so the count goes over 0 only at the side of
# a solid (or the underside of the ground) the ray never went into. It stops there: nothing the ray
# meets after it has left that solid is read (story 093 ruling 2). The ray walks the two sides of
# the solid faces (`_solid_sides`) together, nearest face first, and of two met within
# `CROSSING_STEP` of each other the one from behind first (out of one solid, then into the next).
func _leaves_a_solid(origin: Vector3, d: Vector3) -> bool:
	if _solid_sides.is_empty():
		rays += 1
		return false
	var reach: float = knobs.light_ray_length
	var to: Vector3 = origin + d * reach
	# Per side: where along the ray its search starts, how far its next face is (under 0: not yet
	# looked for; INF: none) and whether that face is met from behind.
	var start: PackedFloat64Array = PackedFloat64Array([0.0, 0.0])
	var met: PackedFloat64Array = PackedFloat64Array([-1.0, -1.0])
	var behind: PackedByteArray = PackedByteArray([0, 0])
	var sum: int = 0
	for i: int in CROSSINGS_MOST:
		for side: int in 2:
			if met[side] >= 0.0:
				continue
			met[side] = INF
			if start[side] >= reach or _solid_sides[side] == null:
				continue
			rays += 1
			var hit: Dictionary = _solid_sides[side].intersect_segment(origin + d * start[side], to)
			if hit.is_empty():
				continue
			var face: int = int(hit.get("face_index", -1))
			met[side] = maxf(((hit["position"] as Vector3) - origin).dot(d), start[side])
			behind[side] = 1 if face >= 0 and face < _side_facing[side].size() and _side_facing[side][face].dot(d) > 0.0 else 0
		if met[0] == INF and met[1] == INF:
			return false
		var near: int = 0 if met[0] <= met[1] else 1
		if absf(met[0] - met[1]) <= CROSSING_STEP:
			near = 0 if behind[0] == 1 else 1
		sum += 1 if behind[near] == 1 else -1
		if sum > 0:
			return true
		start[near] = met[near] + CROSSING_STEP
		met[near] = -1.0
	return false


# Which of the two sides of the solid faces a face turned toward `facing` is kept in: 0 or 1, and
# never the same for two faces turned opposite ways.
static func _side_of(facing: Vector3) -> int:
	if facing.y != 0.0:
		return 0 if facing.y > 0.0 else 1
	if facing.x != 0.0:
		return 0 if facing.x > 0.0 else 1
	return 0 if facing.z > 0.0 else 1


# Gives every buried corner (`buried[i]` 1) of a grounded triangle the light and `s` of the darkest
# open corner next to it, and in the last round one no round filled the light of its own face, as
# the class notes say.
func _fill_buried(mesh: BakeMesh, triangles: Array[BuilderTriangle], buried: PackedByteArray) -> void:
	var at_vertex: Dictionary[int, PackedInt32Array] = {}
	var pending: PackedInt32Array = PackedInt32Array()
	for i: int in mesh.corners.size():
		var v: int = mesh.corners[i]
		if not at_vertex.has(v):
			at_vertex[v] = PackedInt32Array()
		at_vertex[v].append(i)
		if buried[i] == 1:
			pending.append(i)
	buried_corners = pending.size()
	filled_corners = 0
	last_corners = 0
	fill_round = PackedByteArray()
	fill_round.resize(mesh.corners.size())
	for i: int in pending:
		fill_round[i] = NEVER_FILLED
	var limit: float = cos(deg_to_rad(knobs.smooth_degrees))
	for round_number: int in FILL_ROUNDS:
		var filled: Dictionary[int, Array] = {}
		var left: PackedInt32Array = PackedInt32Array()
		for i: int in pending:
			var v: int = mesh.corners[i]
			var own: Vector3 = triangles[mesh.sources[i / 3]].facing()
			var best: int = -1
			var best_light: float = INF
			for c: int in at_vertex[v]:
				var t: int = c / 3
				var other: BuilderTriangle = triangles[mesh.sources[t]]
				if not PlaceShaderTable.is_grounded(other.shader) or other.facing().dot(own) < limit:
					continue
				for k: int in 3:
					var j: int = t * 3 + k
					if mesh.corners[j] == v or buried[j] == 1:
						continue
					var light: float = _brightness(mesh.corner_sky[j]) + _brightness(mesh.corner_sun[j]) * mesh.corner_share[j]
					if light < best_light or (light == best_light and j < best):
						best = j
						best_light = light
			if best < 0:
				left.append(i)
				continue
			filled[i] = [mesh.corner_sky[best], mesh.corner_sun[best], mesh.corner_share[best], solid_share[best]]
		if filled.is_empty():
			break
		for i: int in filled:
			mesh.corner_sky[i] = filled[i][0]
			mesh.corner_sun[i] = filled[i][1]
			mesh.corner_share[i] = filled[i][2]
			solid_share[i] = filled[i][3]
			buried[i] = 0
			fill_round[i] = round_number + 1
		filled_corners += filled.size()
		pending = left
		if pending.is_empty():
			break
	for i: int in mesh.corners.size():
		if fill_round[i] != NEVER_FILLED:
			continue
		var t: int = i / 3
		var sample: Array = last_fill(triangles[mesh.sources[t]], mesh.positions[mesh.corners[t * 3]],
				mesh.positions[mesh.corners[t * 3 + 1]], mesh.positions[mesh.corners[t * 3 + 2]], i % 3)
		if sample.is_empty():
			continue
		mesh.corner_sky[i] = sample[1]
		mesh.corner_sun[i] = sample[2]
		mesh.corner_share[i] = sample[3]
		solid_share[i] = sample[5]
		fill_round[i] = LAST_ROUND
		last_corners += 1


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


## Returns the smoothed normal of builder triangle `source` at a vertex used by `at_vertex`: the
## triangles there in `source`'s `smooth_group` within `smooth_degrees` of its facing (story 087
## ruling 29: a joint bevel and a slab top meet at a hard edge).
func normal_at(triangles: Array[BuilderTriangle], at_vertex: PackedInt32Array, source: int) -> Vector3:
	var own: Vector3 = triangles[source].facing()
	if own == Vector3.ZERO:
		return Vector3.UP
	var limit: float = cos(deg_to_rad(knobs.smooth_degrees))
	var group: int = triangles[source].smooth_group
	var sum: Vector3 = Vector3.ZERO
	for u: int in at_vertex:
		var t: BuilderTriangle = triangles[u]
		var facing: Vector3 = t.facing()
		if facing != Vector3.ZERO and t.smooth_group == group and facing.dot(own) >= limit:
			sum += facing * ((t.c - t.a).cross(t.b - t.a).length() * 0.5)
	return own if sum.length_squared() == 0.0 else sum.normalized()


# The sample at vertex `v` (position `p`) for normal `n`: `[n, sky, sun, s, buried]`, worked once.
func _sample(v: int, p: Vector3, n: Vector3) -> Array:
	if not _cache.has(v):
		_cache[v] = []
	for sample: Array in _cache[v]:
		if sample[0] == n:
			return sample
	var sample: Array = _work(p, n)
	(_cache[v] as Array).append(sample)
	return sample


# True when `sample` (as `_work` gives it) holds no light at all: no sky and no sun.
static func _is_dark(sample: Array) -> bool:
	var sky: Color = sample[1]
	return maxf(sky.r, maxf(sky.g, sky.b)) <= 0.0 and float(sample[3]) <= 0.0


# The sample of the ground at `foot`, facing `facing` as the ground does there, that a `foot_lit`
# face takes at every corner (story 034 ruling 12): worked once a foot. It is never called buried.
func _foot_sample(foot: Vector3, facing: Vector3) -> Array:
	if not _foot_cache.has(foot):
		var sample: Array = _work(foot, facing)
		sample[4] = false
		_foot_cache[foot] = sample
	return _foot_cache[foot]


# Works the sample at `p` for normal `n`: `[n, sky, sun, s, buried, solid s]`.
func _work(p: Vector3, n: Vector3) -> Array:
	samples += 1
	var origin: Vector3 = p + n * knobs.ray_lift
	var reach: float = knobs.light_ray_length
	var frame: Basis = _frame(n)
	var open: int = 0
	var bounced: int = 0
	for local: Vector3 in _sky_local:
		var d: Vector3 = frame.x * local.x + frame.y * local.y + frame.z * local.z
		if d.y >= 0.0 or knobs.bounce_albedo > 0.0:
			var face: int = _first_face(origin, origin + d * reach)
			if d.y >= 0.0 and face == -1:
				open += 1
			elif d.y < 0.0 and face != -1:
				bounced += 1
	var sky_share: float = float(open) / float(knobs.sky_rays)
	var bounce_share: float = float(bounced) / float(knobs.sky_rays)
	var sky: Color = knobs.sky_colour()
	var bounce: Color = bounce_light()
	var sky_part: Color = Color(sky.r * sky_share + bounce.r * bounce_share,
			sky.g * sky_share + bounce.g * bounce_share, sky.b * sky_share + bounce.b * bounce_share, 1.0)
	var facing_sun: float = n.dot(sun)
	var s: float = 0.0
	var solid_s: float = 0.0
	var sun_part: Color = Color(0, 0, 0, 1)
	if facing_sun > 0.0:
		var lit: int = 0
		var solid_lit: int = 0
		for d: Vector3 in _sun_rays:
			if n.dot(d) > 0.0:
				var from: Vector3 = origin if sun_relief_reach <= 0.0 else origin + d * sun_relief_reach
				if _first_face(from, origin + d * reach) == -1:
					lit += 1
					solid_lit += 1
				elif _solid != _scene and not _hits_solid(from, origin + d * reach):
					solid_lit += 1
		s = float(lit) / float(knobs.sun_rays)
		solid_s = float(solid_lit) / float(knobs.sun_rays)
		var colour: Color = knobs.sun_colour()
		sun_part = Color(colour.r * facing_sun, colour.g * facing_sun, colour.b * facing_sun, 1.0)
	if cavity_factor.is_valid():
		var k: float = float(cavity_factor.call(p, n))
		sky_part = _scaled(sky_part, k)
		sun_part = _scaled(sun_part, k)
	_cast_from = origin
	_cast_normal = n
	return [n, sky_part, sun_part, s, is_buried(origin), solid_s]


# True when the segment from `from` to `to` hits a solid face (no card), either face. Counts a ray.
func _hits_solid(from: Vector3, to: Vector3) -> bool:
	rays += 1
	return _solid != null and not _solid.intersect_segment(from, to).is_empty()


# A fixed frame with `y` along `n`: x and z square to it, chosen without chance. x is `t` x `n` for a
# helper tangent `t`: `RIGHT` projected onto the surface at up to `FRAME_RIGHT_DEGREES` of tilt from
# up or down, `UP` projected past `FRAME_UP_DEGREES` (where `absf(n.y)` is under 0.99), and between
# them `normalize((1 - w) * P(UP) + w * P(RIGHT))`, P(v) being v projected onto the surface and made
# unit, with `w` a smoothstep from 1 to 0 over the tilt (story 087 rulings 29 and 33), so the sky
# pattern turns with the tilt and does not spin at 8.1 degrees. Flat ground and steep faces keep the
# frame they had exactly. The two tangents are opposite for an up-facing normal leaning toward +x (a
# down-facing one toward -x): no frame turns continuously from one to the other round the whole band
# (their turns round it differ), so on that one line the blend passes through zero, at about 6.05
# degrees (`w` 0.5), and its x turns over there.
static func _frame(n: Vector3) -> Basis:
	var up: float = absf(n.y)
	var helper: Vector3 = Vector3.UP
	if up >= FRAME_UP_Y:
		helper = Vector3.RIGHT
		var tilt: float = rad_to_deg(acos(minf(up, 1.0)))
		if tilt > FRAME_RIGHT_DEGREES:
			var w: float = 1.0 - smoothstep(FRAME_RIGHT_DEGREES, FRAME_UP_DEGREES, tilt)
			var along_up: Vector3 = (Vector3.UP - n * n.y).normalized()
			var along_right: Vector3 = (Vector3.RIGHT - n * n.x).normalized()
			var blend: Vector3 = along_up * (1.0 - w) + along_right * w
			if blend.length_squared() > FRAME_BLEND_LEAST:
				helper = blend
	var x: Vector3 = helper.cross(n).normalized()
	var z: Vector3 = n.cross(x).normalized()
	return Basis(x, n, z)


# `c` with its three channels times `k` (alpha 1).
static func _scaled(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, 1.0)


# The sum of a colour's three channels.
static func _brightness(c: Color) -> float:
	return c.r + c.g + c.b

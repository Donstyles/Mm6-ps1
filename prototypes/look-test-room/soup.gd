# PROTOTYPE - NOT FOR PRODUCTION
# Look test: quads go in, meshes with soft light baked into their vertex colours come out.
# The bake follows design/art/art-bible.md Section 2: a pale key light, shade that deepens
# toward the region's shadow tone, darkness gathering in recesses and where things meet
# the ground, shadows as soft patches with no drawn edge.
# Second pass, after the owner's word of 2026-12-08 ("not geometric, just crudely modelled"):
#  - every solid vertex is pushed through one slow noise field, so no wall is ruler-straight
#    and no corner quite square, yet shared edges stay shut;
#  - normals are smoothed across shallow edges before the bake, so light rolls over a form
#    instead of breaking at every face;
#  - vertices carry two blend weights, so moss and earth fade into stone inside one material.
# Fourth pass, after the owner's "More references" of 2026-12-12 (a wood with a ceiling,
# light lying on the road in patches): the bake also notes, for every sample, how much of
# its sun is held back by leaves and not by stone. The shaders lay sun flecks there.
extends RefCounted

const ROW := 0.5            # spacing of light samples on walls and floors, metres
const UP := Vector3.UP
const UNBAKED := 0.0        # tint alpha that marks a vertex as lit by hand
const SMOOTH_DEGREES := 52.0
const LEAF := 2             # vertex flag: a leaf spray, which light passes through

class Surf:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var w := PackedVector2Array()
	var tint := PackedColorArray()
	var col := PackedColorArray()
	var soft := PackedByteArray()
	var alpha := PackedFloat32Array()

var surfs: Dictionary = {}
var occ := PackedVector3Array()     # triangles that block light
var occ_spheres: Array = []         # [centre, radius]: tree crowns, for the bake only
var lights: Array = []              # made lights: {pos, col, radius, power}
var flecked: Dictionary = {}        # materials whose vertex alpha carries the sun-fleck weight
var sun := Vector3(-0.42, 0.74, 0.52).normalized()

# Light ramp: multipliers on the tile's own colour.
# Fifth pass: the shade was a clean blue-green against an orange light, the pairing of a
# drawing. It is now a dim grey that leans a little cool, under a light that leans a little warm.
var deep_mul := Color(0.14, 0.15, 0.15)
var shade_mul := Color(0.43, 0.47, 0.475)
var light_mul := Color(1.05, 0.98, 0.85)
var leaf_floor := Color(0.36, 0.42, 0.37)
var shade_at := 0.4
var sky_gain := 0.5
var sun_gain := 0.85
var bounce := 0.10
# Sky that leaves stand in front of is not all lost: some comes through them, and comes
# through green. Without this the floor of a closed wood bakes to black.
var leaf_sky := 0.34
var leaf_tint := Color(0.03, 0.045, 0.0)

# The hand that made the place was not steady: three sizes of wobble, in metres.
var warp_default := 1.0
var _warp_x := FastNoiseLite.new()
var _warp_y := FastNoiseLite.new()
var _warp_z := FastNoiseLite.new()
var _grain := FastNoiseLite.new()


func _init() -> void:
	var seed := 4107
	for nz: FastNoiseLite in [_warp_x, _warp_y, _warp_z]:
		nz.noise_type = FastNoiseLite.TYPE_PERLIN
		nz.seed = seed
		nz.frequency = 0.13
		nz.fractal_type = FastNoiseLite.FRACTAL_FBM
		nz.fractal_octaves = 3
		nz.fractal_lacunarity = 2.7
		nz.fractal_gain = 0.42
		seed += 31
	_grain.noise_type = FastNoiseLite.TYPE_PERLIN
	_grain.seed = 977
	_grain.frequency = 1.0


func warp(p: Vector3, k: float) -> Vector3:
	if k <= 0.0:
		return p
	return p + Vector3(_warp_x.get_noise_3dv(p), _warp_y.get_noise_3dv(p) * 0.5, _warp_z.get_noise_3dv(p)) * (0.34 * k)


# Smooth noise in about -1..1 for shapes that want their own lumps.
func grain(p: Vector3) -> float:
	return _grain.get_noise_3dv(p) * 1.6


func _surf(mat: String) -> Surf:
	if not surfs.has(mat):
		surfs[mat] = Surf.new()
	return surfs[mat]


# World-space mapping in metres; the shader divides by the tile's size.
static func uvw(p: Vector3, n: Vector3) -> Vector2:
	var ax := absf(n.x)
	var ay := absf(n.y)
	var az := absf(n.z)
	if ay >= ax and ay >= az:
		return Vector2(p.x, p.z)
	if ax >= az:
		return Vector2(p.z, -p.y)
	return Vector2(p.x, -p.y)


func ramp(l: float) -> Color:
	l = clampf(l, 0.0, 1.0)
	if l < shade_at:
		return deep_mul.lerp(shade_mul, l / shade_at)
	return shade_mul.lerp(light_mul, (l - shade_at) / (1.0 - shade_at))


# Light for far things the bake does not reach.
func hand_lit(n: Vector3, scale: float = 1.0) -> Color:
	var l := 0.2 + 0.2 * (0.5 + 0.5 * n.y) + 0.62 * maxf(0.0, n.dot(sun))
	var c := ramp(l)
	return Color(c.r * scale, c.g * scale, c.b * scale, UNBAKED)


# a, b, c, d go round the quad; hint says which way it faces.
# Options: uv [4], n (bake normal, no smoothing), ns [4] (the same, per corner), tint,
# tints [4], w (Vector2 blend weights), ws [4], occ (bool), warp (float), soft (bool),
# alpha (float) or alphas [4] (for blended surfaces).
func quad(mat: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, o: Dictionary = {}) -> void:
	var flat: Array[Vector3] = [a, b, c, d]
	var k: float = o.get("warp", warp_default)
	if k > 0.0:
		a = warp(a, k)
		b = warp(b, k)
		c = warp(c, k)
		d = warp(d, k)
	var nn := (b - a).cross(d - a)
	if nn.length_squared() < 1e-10:
		nn = (c - b).cross(d - b)
	if nn.length_squared() < 1e-12:
		return
	nn = nn.normalized()
	var uvs: Array = o.get("uv", [])
	var tints: Array = o.get("tints", [])
	var ns: Array = o.get("ns", [])
	var ws: Array = o.get("ws", [])
	var alphas: Array = o.get("alphas", [])
	if nn.dot(hint) < 0.0:
		var t := b
		b = d
		d = t
		nn = -nn
		flat = [flat[0], flat[3], flat[2], flat[1]]
		if uvs.size() == 4:
			uvs = [uvs[0], uvs[3], uvs[2], uvs[1]]
		if tints.size() == 4:
			tints = [tints[0], tints[3], tints[2], tints[1]]
		if ns.size() == 4:
			ns = [ns[0], ns[3], ns[2], ns[1]]
		if ws.size() == 4:
			ws = [ws[0], ws[3], ws[2], ws[1]]
		if alphas.size() == 4:
			alphas = [alphas[0], alphas[3], alphas[2], alphas[1]]
	var fixed: bool = ns.size() == 4 or o.has("n") or not o.get("soft", true)
	var bn: Vector3 = o.get("n", nn)
	var tint: Color = o.get("tint", Color.WHITE)
	var w: Vector2 = o.get("w", Vector2.ZERO)
	var alpha: float = o.get("alpha", 1.0)
	var flat_n: Vector3 = (flat[1] - flat[0]).cross(flat[3] - flat[0])
	if flat_n.length_squared() < 1e-10:
		flat_n = nn
	var s := _surf(mat)
	var ps: Array[Vector3] = [a, b, c, d]
	var solid: bool = o.get("occ", true)
	for corners: Array in [[0, 2, 1], [0, 3, 2]]:
		# A quad with two corners in one place is a triangle: leave its empty half out.
		if (ps[corners[1]] - ps[corners[0]]).cross(ps[corners[2]] - ps[corners[0]]).length_squared() < 1e-12:
			continue
		for i: int in corners:
			s.v.append(ps[i])
			s.n.append(ns[i] if ns.size() == 4 else bn)
			s.uv.append(uvs[i] if uvs.size() == 4 else uvw(flat[i], flat_n))
			s.tint.append(tints[i] if tints.size() == 4 else tint)
			s.w.append(ws[i] if ws.size() == 4 else w)
			s.soft.append(0 if fixed else 1)
			s.alpha.append(alphas[i] if alphas.size() == 4 else alpha)
		if solid:
			occ.append_array(PackedVector3Array([ps[corners[0]], ps[corners[2]], ps[corners[1]]]))


func tri(mat: String, a: Vector3, b: Vector3, c: Vector3, hint: Vector3, o: Dictionary = {}) -> void:
	var oo := o
	var copied := false
	for key: String in ["uv", "tints", "ns", "ws", "alphas"]:
		if o.has(key) and (o[key] as Array).size() == 3:
			if not copied:
				oo = o.duplicate()
				copied = true
			var three: Array = o[key]
			oo[key] = [three[0], three[1], three[2], three[2]]
	quad(mat, a, b, c, c, hint, oo)


func occluder_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	occ.append_array(PackedVector3Array([a, b, c, a, c, d]))


static func splits(lo: float, hi: float, step: float = ROW) -> PackedFloat32Array:
	var out := PackedFloat32Array([lo])
	var i := int(floor(lo / step)) + 1
	while i * step < hi - 0.01:
		if i * step > lo + 0.01:
			out.append(i * step)
		i += 1
	out.append(hi)
	return out


# A vertical face between two ground points, cut into rows so the bake has samples.
func vrows(mat: String, p0: Vector3, p1: Vector3, y0: float, y1: float, hint: Vector3, o: Dictionary = {}) -> void:
	if y1 - y0 < 0.01:
		return
	var ys := splits(y0, y1)
	for k in ys.size() - 1:
		quad(mat, p0 + UP * ys[k], p1 + UP * ys[k], p1 + UP * ys[k + 1], p0 + UP * ys[k + 1], hint, o)


# Axis-aligned box. o.skip holds letters of faces to leave out (x X y Y z Z, lower = min side),
# o.top names another material for the top face.
func box(mat: String, lo: Vector3, hi: Vector3, o: Dictionary = {}) -> void:
	var xs := splits(lo.x, hi.x)
	var ys := splits(lo.y, hi.y)
	var zs := splits(lo.z, hi.z)
	var skip: String = o.get("skip", "")
	var top: String = o.get("top", mat)
	for i in xs.size() - 1:
		for k in zs.size() - 1:
			if not skip.contains("Y"):
				quad(top, Vector3(xs[i], hi.y, zs[k]), Vector3(xs[i + 1], hi.y, zs[k]), Vector3(xs[i + 1], hi.y, zs[k + 1]), Vector3(xs[i], hi.y, zs[k + 1]), UP, o)
			if not skip.contains("y"):
				quad(mat, Vector3(xs[i], lo.y, zs[k]), Vector3(xs[i + 1], lo.y, zs[k]), Vector3(xs[i + 1], lo.y, zs[k + 1]), Vector3(xs[i], lo.y, zs[k + 1]), Vector3.DOWN, o)
	for i in xs.size() - 1:
		for j in ys.size() - 1:
			if not skip.contains("Z"):
				quad(mat, Vector3(xs[i], ys[j], hi.z), Vector3(xs[i + 1], ys[j], hi.z), Vector3(xs[i + 1], ys[j + 1], hi.z), Vector3(xs[i], ys[j + 1], hi.z), Vector3.BACK, o)
			if not skip.contains("z"):
				quad(mat, Vector3(xs[i], ys[j], lo.z), Vector3(xs[i + 1], ys[j], lo.z), Vector3(xs[i + 1], ys[j + 1], lo.z), Vector3(xs[i], ys[j + 1], lo.z), Vector3.FORWARD, o)
	for k in zs.size() - 1:
		for j in ys.size() - 1:
			if not skip.contains("X"):
				quad(mat, Vector3(hi.x, ys[j], zs[k]), Vector3(hi.x, ys[j], zs[k + 1]), Vector3(hi.x, ys[j + 1], zs[k + 1]), Vector3(hi.x, ys[j + 1], zs[k]), Vector3.RIGHT, o)
			if not skip.contains("x"):
				quad(mat, Vector3(lo.x, ys[j], zs[k]), Vector3(lo.x, ys[j], zs[k + 1]), Vector3(lo.x, ys[j + 1], zs[k + 1]), Vector3(lo.x, ys[j + 1], zs[k]), Vector3.LEFT, o)


# A block under any transform: fallen stones, lifted slabs, crates. Each corner is knocked a
# little off true (o.knock, a share of the block's size), so no two blocks match.
func block(mat: String, xf: Transform3D, half: Vector3, o: Dictionary = {}) -> void:
	var top: String = o.get("top", mat)
	var knock: float = o.get("knock", 0.12)
	var c: Array[Vector3] = []
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var corner := Vector3(half.x * sx, half.y * sy, half.z * sz)
				var world := xf * corner
				var jog := Vector3(grain(world * 2.3), grain(world * 2.3 + Vector3(9.1, 0, 0)), grain(world * 2.3 + Vector3(0, 0, 7.7)))
				c.append(xf * (corner + jog * half * knock))
	# index = sx*4 + sy*2 + sz
	var bx := xf.basis
	var oo := o.duplicate()
	if not oo.has("warp"):
		oo["warp"] = 0.0
	quad(top, c[2], c[3], c[7], c[6], bx.y, oo)
	quad(mat, c[0], c[1], c[5], c[4], -bx.y, oo)
	quad(mat, c[4], c[5], c[7], c[6], bx.x, oo)
	quad(mat, c[0], c[1], c[3], c[2], -bx.x, oo)
	quad(mat, c[1], c[5], c[7], c[3], bx.z, oo)
	quad(mat, c[0], c[4], c[6], c[2], -bx.z, oo)


# A lump: a ball pushed about by noise, for boulders, fallen stone, fire stones, mounds.
# radii are the half-sizes along the lump's own axes. o: segs, rings, rough (0..1),
# xf (Basis), sink (share of the height pressed flat underneath), w_top (blend weight laid
# on faces that look up: moss on a boulder), seed (Vector3 offset into the noise).
func lump(mat: String, centre: Vector3, radii: Vector3, o: Dictionary = {}) -> void:
	var segs: int = o.get("segs", 8)
	var rings: int = o.get("rings", 5)
	var rough: float = o.get("rough", 0.45)
	var bx: Basis = o.get("xf", Basis())
	var sink: float = o.get("sink", 0.25)
	var w_top: float = o.get("w_top", 0.0)
	var seed: Vector3 = o.get("seed", centre * 1.7)
	# One point of the lump: a ball pulled out of round by slow noise, flat where it sits.
	var point := func(theta: float, phi: float) -> Vector3:
		var dir := Vector3(sin(phi) * cos(theta), cos(phi), sin(phi) * sin(theta))
		var rad := 1.0 + grain(dir * 1.3 + seed) * rough + grain(dir * 3.1 + seed * 1.9) * rough * 0.35
		return bx * (Vector3(dir.x * radii.x, maxf(dir.y, -1.0 + sink * 2.0) * radii.y, dir.z * radii.z) * rad)
	var grid: Array = []
	var step := 0.09
	for j in rings + 1:
		var phi := PI * j / rings
		var row: Array = []
		for i in segs:
			var theta := TAU * i / segs + (0.5 * TAU / segs if j % 2 == 1 else 0.0)
			var dir := Vector3(sin(phi) * cos(theta), cos(phi), sin(phi) * sin(theta))
			# The normal follows the bumps, eased toward the plain ball so no facet shows.
			var ball := (bx * Vector3(dir.x / radii.x, dir.y / radii.y, dir.z / radii.z)).normalized()
			var nrm := ball
			if j > 0 and j < rings:
				var across: Vector3 = point.call(theta + step, phi) - point.call(theta - step, phi)
				var down: Vector3 = point.call(theta, phi + step) - point.call(theta, phi - step)
				var felt := down.cross(across)
				if felt.length() > 1e-5:
					felt = felt.normalized()
					if felt.dot(ball) < 0.0:
						felt = -felt
					nrm = (felt * 0.7 + ball * 0.3).normalized()
			row.append([centre + (point.call(theta, phi) as Vector3), nrm])
		grid.append(row)
	var oo := o.duplicate()
	if not oo.has("warp"):
		oo["warp"] = 0.0
	for j in rings:
		for i in segs:
			var ga: Array = grid[j][i]
			var gb: Array = grid[j][(i + 1) % segs]
			var gc: Array = grid[j + 1][(i + 1) % segs]
			var gd: Array = grid[j + 1][i]
			var a: Vector3 = ga[0]
			var b: Vector3 = gb[0]
			var c: Vector3 = gc[0]
			var d: Vector3 = gd[0]
			var out := (a + b + c + d) * 0.25 - centre
			var ws: Array = []
			for g: Array in [ga, gb, gc, gd]:
				var p: Vector3 = g[0]
				var upness: float = (g[1] as Vector3).y
				ws.append(Vector2(clampf(upness * 1.3 - 0.15 + grain(p * 1.1) * 0.6, 0.0, 1.0) * w_top, 0.0))
			var ns: Array = [ga[1], gb[1], gc[1], gd[1]]
			if j == 0:
				oo["ws"] = [ws[0], ws[2], ws[3]]
				oo["ns"] = [ns[0], ns[2], ns[3]]
				tri(mat, a, c, d, out, oo)
			elif j == rings - 1:
				oo["ws"] = [ws[0], ws[1], ws[2]]
				oo["ns"] = [ns[0], ns[1], ns[2]]
				tri(mat, a, b, c, out, oo)
			else:
				oo["ws"] = ws
				oo["ns"] = ns
				quad(mat, a, b, c, d, out, oo)


# A tube that follows a path: trunks, limbs, roots, posts, ropes. One ring per point, each
# ring a little out of round (o.rough). Rings share their corners, so the tube bends without
# a seam. o.cap closes the far end, o.cap0 the near one. The texture runs along the path in
# metres; o.tile is the size of the material's tile, so it goes round a whole number of times.
func tube_path(mat: String, pts: Array, radii: Array, sides: int, o: Dictionary = {}) -> void:
	var rough: float = o.get("rough", 0.12)
	var count := pts.size()
	var u := Vector3.RIGHT
	var first: Vector3 = (pts[1] - pts[0]).normalized()
	if absf(first.dot(u)) > 0.9:
		u = Vector3.BACK
	var rings: Array = []
	var along := PackedFloat32Array()
	var run := 0.0
	for i in count:
		var p: Vector3 = pts[i]
		var tangent: Vector3 = (pts[mini(i + 1, count - 1)] - pts[maxi(i - 1, 0)]).normalized()
		u = (u - tangent * u.dot(tangent)).normalized()
		var vv := tangent.cross(u)
		var ring: Array = []
		for k in sides:
			var ang := TAU * k / sides
			var d := u * cos(ang) + vv * sin(ang)
			var r: float = radii[i] * (1.0 + grain(p * 1.9 + d * 1.3) * rough)
			ring.append([p + d * r, d])
		rings.append(ring)
		if i > 0:
			run += p.distance_to(pts[i - 1])
		along.append(run)
	var widest := 0.0
	for r: float in radii:
		widest = maxf(widest, r)
	var tile: float = o.get("tile", 1.0)
	var around := maxf(tile, roundf(TAU * widest / tile) * tile)
	var oo := o.duplicate()
	if not oo.has("warp"):
		oo["warp"] = 0.0
	for i in count - 1:
		for k in sides:
			var k1 := (k + 1) % sides
			var a: Array = rings[i][k]
			var b: Array = rings[i][k1]
			var c: Array = rings[i + 1][k1]
			var d: Array = rings[i + 1][k]
			var u0 := around * k / sides
			var u1 := around * (k + 1) / sides
			oo["uv"] = [Vector2(u0, -along[i]), Vector2(u1, -along[i]), Vector2(u1, -along[i + 1]), Vector2(u0, -along[i + 1])]
			oo["ns"] = [a[1], b[1], c[1], d[1]]
			quad(mat, a[0], b[0], c[0], d[0], (a[1] as Vector3) + (b[1] as Vector3), oo)
	if o.get("cap", false):
		var last: Array = rings[count - 1]
		var tip: Vector3 = pts[count - 1]
		var face: Vector3 = (pts[count - 1] - pts[count - 2]).normalized()
		var cap := o.duplicate()
		cap["warp"] = oo["warp"]
		cap["n"] = face
		for k in sides:
			tri(mat, tip, last[k][0], last[(k + 1) % sides][0], face, cap)
	if o.get("cap0", false):
		var ring0: Array = rings[0]
		var back: Vector3 = (pts[0] - pts[1]).normalized()
		var cap := o.duplicate()
		cap["warp"] = oo["warp"]
		cap["n"] = back
		for k in sides:
			tri(mat, pts[0], ring0[k][0], ring0[(k + 1) % sides][0], back, cap)


# A cut-out card standing on base_centre. right is half the width, up the full height.
func card(mat: String, base_centre: Vector3, right: Vector3, up: Vector3, o: Dictionary = {}) -> void:
	var oo := o.duplicate()
	oo["occ"] = false
	oo["warp"] = 0.0
	if not oo.has("uv"):
		oo["uv"] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	if not oo.has("n"):
		oo["n"] = (UP * 0.6 + sun * 0.6).normalized()
	var a := base_centre - right
	var b := base_centre + right
	quad(mat, a, b, b + up, a + up, right.cross(up), oo)


# A leaf spray that always faces the eye: crowns and bushes read as soft masses from every
# side and never show a card edge-on. All its corners sit at the centre; the shader moves
# them out by the offsets kept in the second texture coordinate. size is its full width.
func sprite(mat: String, centre: Vector3, size: float, o: Dictionary = {}) -> void:
	var roll: float = o.get("roll", 0.0)
	var tint: Color = o.get("tint", Color.WHITE)
	var n: Vector3 = o.get("n", (UP * 0.6 + sun * 0.6).normalized())
	var flip: bool = o.get("flip", false)
	var sf := _surf(mat)
	var corners := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for i: int in [0, 2, 1, 0, 3, 2]:
		var corner: Vector2 = corners[i]
		sf.v.append(centre)
		sf.n.append(n)
		sf.uv.append(Vector2((0.5 - corner.x * 0.5) if flip else (0.5 + corner.x * 0.5), 0.5 - corner.y * 0.5))
		sf.w.append(corner.rotated(roll) * size * 0.5)
		sf.tint.append(tint)
		sf.soft.append(LEAF)
		sf.alpha.append(1.0)


static func _minus(a0: float, a1: float, b0: float, b1: float) -> Array:
	# The parts of [a0, a1] not inside [b0, b1].
	var out: Array = []
	if a1 - a0 < 0.02:
		return out
	if b1 - b0 < 0.02 or b0 >= a1 or b1 <= a0:
		out.append([a0, a1])
		return out
	if b0 - a0 > 0.02:
		out.append([a0, b0])
	if a1 - b1 > 0.02:
		out.append([b1, a1])
	return out


# One masonry wall from a to b. top_fn gives the height at a distance along it; the top is
# drawn through those heights, so a broken skyline is a ragged line and never a staircase.
# The wall is thicker at its foot than at its head (o.batter) and starts below the ground
# (o.base). o.arches is a list of {c, r, spring}: round arches. o.moss_fn(s, y) gives the
# growth on the face at that spot, 0 to 1; the top is always grown over. o.tone tints the
# whole wall: a gate front of paler stone.
func wall(a: Vector3, b: Vector3, thick: float, top_fn: Callable, o: Dictionary = {}) -> void:
	var mat: String = o.get("mat", "wall")
	var quoin: String = o.get("quoin", "dressed")
	var arches: Array = o.get("arches", [])
	var ring_w: float = o.get("ring", 0.4)
	var batter: float = o.get("batter", 0.16)
	var base: float = o.get("base", -0.6)
	var moss_fn: Callable = o.get("moss_fn", func(_s: float, y: float) -> float: return clampf(1.0 - y / 2.4, 0.0, 1.0))
	var cap_w: float = o.get("cap_w", 0.8)
	var tone: Color = o.get("tone", Color.WHITE)
	var salt: float = a.x * 0.37 + a.z * 0.91
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var nrm := dir.cross(UP)
	var half_at := func(y: float) -> float:
		return thick * 0.5 + batter * pow(clampf(1.0 - y / 3.6, 0.0, 1.0), 1.5)
	var at := func(sv: float, y: float, side: float) -> Vector3:
		return a + dir * sv + nrm * (half_at.call(y) * side) + UP * y
	var bs: Array[float] = []
	var n := int(round(length / ROW))
	for i in n + 1:
		var sv := minf(i * ROW, length)
		var keep := true
		for ar: Dictionary in arches:
			if sv > ar.c - ar.r - 0.12 and sv < ar.c + ar.r + 0.12:
				keep = false
		if keep:
			bs.append(sv)
	for ar: Dictionary in arches:
		var segs: int = ar.get("segs", 10)
		for i in segs + 1:
			bs.append(ar.c - ar.r + 2.0 * ar.r * i / segs)
	bs.sort()
	var cols := bs.size() - 1
	var tb := PackedFloat32Array()
	for j in cols + 1:
		tb.append(top_fn.call(bs[j]))
	var lo_l := PackedFloat32Array()
	var lo_r := PackedFloat32Array()
	var arch_of := PackedInt32Array()
	var live := PackedByteArray()
	for i in cols:
		var s0 := bs[i]
		var s1 := bs[i + 1]
		var l := base
		var r := base
		var which := -1
		for k in arches.size():
			var ar: Dictionary = arches[k]
			if s0 > ar.c - ar.r - 0.001 and s1 < ar.c + ar.r + 0.001:
				l = ar.spring + sqrt(maxf(0.0, ar.r * ar.r - (s0 - ar.c) * (s0 - ar.c)))
				r = ar.spring + sqrt(maxf(0.0, ar.r * ar.r - (s1 - ar.c) * (s1 - ar.c)))
				which = k
		var standing := maxf(tb[i], tb[i + 1]) > 0.08
		if which >= 0 and minf(tb[i], tb[i + 1]) < maxf(l, r) + 0.08:
			standing = false
		lo_l.append(l)
		lo_r.append(r)
		arch_of.append(which)
		live.append(1 if standing else 0)
	for i in cols:
		if live[i] == 0:
			continue
		var s0 := bs[i]
		var s1 := bs[i + 1]
		var t0 := maxf(tb[i], lo_l[i])
		var t1 := maxf(tb[i + 1], lo_r[i])
		# Levels this column is cut at: its foot, whole rows, then its own sloping top.
		var foot := maxf(lo_l[i], lo_r[i])
		var head := minf(t0, t1)
		var ys: Array = [[lo_l[i], lo_r[i]]]
		var y := (floorf((foot + 0.1) / ROW) + 1.0) * ROW
		while y < head - 0.12:
			ys.append([y, y])
			y += ROW
		ys.append([t0, t1])
		# Growth holds on a level top and lets go of a steep broken edge.
		var level := clampf(1.25 - absf(t1 - t0) / (s1 - s0) * 0.9, 0.0, 1.0)
		var cap0 := cap_w * level * clampf(0.55 + grain(Vector3(s0 * 0.8, salt, 3.0)), 0.0, 1.0)
		var cap1 := cap_w * level * clampf(0.55 + grain(Vector3(s1 * 0.8, salt, 3.0)), 0.0, 1.0)
		for side: float in [1.0, -1.0]:
			for k in ys.size() - 1:
				var y0l: float = ys[k][0]
				var y0r: float = ys[k][1]
				var y1l: float = ys[k + 1][0]
				var y1r: float = ys[k + 1][1]
				var top_row := k == ys.size() - 2
				var ws := [
					Vector2(moss_fn.call(s0, y0l), 0.0), Vector2(moss_fn.call(s1, y0r), 0.0),
					Vector2(maxf(moss_fn.call(s1, y1r), cap1 * 0.8 if top_row else 0.0), 0.0),
					Vector2(maxf(moss_fn.call(s0, y1l), cap0 * 0.8 if top_row else 0.0), 0.0)]
				var tones := [_tone(s0, y0l, salt) * tone, _tone(s1, y0r, salt) * tone, _tone(s1, y1r, salt) * tone, _tone(s0, y1l, salt) * tone]
				quad(mat, at.call(s0, y0l, side), at.call(s1, y0r, side), at.call(s1, y1r, side), at.call(s0, y1l, side), nrm * side, {"ws": ws, "tints": tones})
		quad(mat, at.call(s0, t0, 1.0), at.call(s1, t1, 1.0), at.call(s1, t1, -1.0), at.call(s0, t0, -1.0), UP,
				{"ws": [Vector2(cap0, 0.0), Vector2(cap1, 0.0), Vector2(cap1, 0.0), Vector2(cap0, 0.0)], "tint": tone})
		if arch_of[i] >= 0:
			var ar: Dictionary = arches[arch_of[i]]
			var centre: Vector3 = a + dir * ar.c + UP * ar.spring
			var mid: Vector3 = a + dir * (s0 + s1) * 0.5 + UP * (lo_l[i] + lo_r[i]) * 0.5
			quad(quoin, at.call(s0, lo_l[i], 1.0), at.call(s1, lo_r[i], 1.0), at.call(s1, lo_r[i], -1.0), at.call(s0, lo_l[i], -1.0), centre - mid, {"tint": tone})
	# Faces across the wall where a column stands beside none or beside an arch: ends and jambs.
	for j in cols + 1:
		var l0 := 0.0
		var l1 := 0.0
		var r0 := 0.0
		var r1 := 0.0
		var by_arch := false
		if j > 0 and live[j - 1] == 1:
			l0 = lo_r[j - 1]
			l1 = maxf(tb[j], l0)
			by_arch = by_arch or arch_of[j - 1] >= 0
		if j < cols and live[j] == 1:
			r0 = lo_l[j]
			r1 = maxf(tb[j], r0)
			by_arch = by_arch or arch_of[j] >= 0
		for piece: Array in _minus(l0, l1, r0, r1):
			_cross(quoin if (by_arch and piece[1] <= 4.0) else mat, at, bs[j], piece[0], piece[1], dir, moss_fn, tone)
		for piece: Array in _minus(r0, r1, l0, l1):
			_cross(quoin if (by_arch and piece[1] <= 4.0) else mat, at, bs[j], piece[0], piece[1], -dir, moss_fn, tone)
	# Dressed stones round each arch, standing a little proud of the wall.
	for ar: Dictionary in arches:
		var proud := 0.06
		var centre2 := Vector2(ar.c, ar.spring)
		for i in cols:
			if live[i] == 0 or arch_of[i] < 0:
				continue
			if not (bs[i] > ar.c - ar.r - 0.001 and bs[i + 1] < ar.c + ar.r + 0.001):
				continue
			var i0 := Vector2(bs[i], lo_l[i])
			var i1 := Vector2(bs[i + 1], lo_r[i])
			var o0 := i0 + (i0 - centre2).normalized() * ring_w
			var o1 := i1 + (i1 - centre2).normalized() * ring_w
			var a0 := (i0 - centre2).angle()
			var a1 := (i1 - centre2).angle()
			var arc: float = ar.r + ring_w * 0.5
			var uvs := [Vector2(0.0, a0 * arc), Vector2(0.0, a1 * arc), Vector2(ring_w, a1 * arc), Vector2(ring_w, a0 * arc)]
			for side: float in [1.0, -1.0]:
				var push := nrm * (proud * side)
				var pi0: Vector3 = at.call(i0.x, i0.y, side)
				var pi1: Vector3 = at.call(i1.x, i1.y, side)
				var po0: Vector3 = at.call(o0.x, o0.y, side)
				var po1: Vector3 = at.call(o1.x, o1.y, side)
				quad(quoin, pi0 + push, pi1 + push, po1 + push, po0 + push, nrm * side, {"uv": uvs, "occ": false, "tint": tone})
				# The stones' own edges, so no slit shows between them and the wall.
				var ar_c: float = ar.c
				var ar_spring: float = ar.spring
				var outward: Vector3 = dir * ((o0.x + o1.x) * 0.5 - ar_c) + UP * ((o0.y + o1.y) * 0.5 - ar_spring)
				quad(quoin, po0, po1, po1 + push, po0 + push, outward, {"occ": false, "tint": tone})
				quad(quoin, pi0, pi1, pi1 + push, pi0 + push, -outward, {"occ": false, "tint": tone})
		for side: float in [1.0, -1.0]:
			var push := nrm * (proud * side)
			for edge: float in [-1.0, 1.0]:
				var s_in: float = ar.c + ar.r * edge
				var s_out: float = ar.c + (ar.r + ring_w) * edge
				var ys := splits(base, ar.spring)
				for k in ys.size() - 1:
					var q0: Vector3 = at.call(s_in, ys[k], side)
					var q1: Vector3 = at.call(s_out, ys[k], side)
					var q2: Vector3 = at.call(s_out, ys[k + 1], side)
					var q3: Vector3 = at.call(s_in, ys[k + 1], side)
					quad(quoin, q0 + push, q1 + push, q2 + push, q3 + push, nrm * side, {"occ": false, "tint": tone})
					quad(quoin, q1, q1 + push, q2 + push, q2, dir * edge, {"occ": false, "tint": tone})
					quad(quoin, q0, q0 + push, q3 + push, q3, -dir * edge, {"occ": false, "tint": tone})


# Stone is not one tone from end to end: slow patches, a little warmer or cooler.
func _tone(sv: float, y: float, salt: float) -> Color:
	var v := 0.97 + grain(Vector3(sv * 0.35, y * 0.35, salt)) * 0.16 + grain(Vector3(sv * 1.3, y * 1.3, salt + 9.0)) * 0.05
	var warm := grain(Vector3(sv * 0.22, y * 0.3, salt + 31.0)) * 0.04
	return Color(v + warm, v, v - warm)


func _cross(mat: String, at: Callable, sv: float, y0: float, y1: float, facing: Vector3, moss_fn: Callable, tone: Color = Color.WHITE) -> void:
	if y1 - y0 < 0.02:
		return
	var ys := splits(y0, y1)
	for k in ys.size() - 1:
		var w0 := Vector2(moss_fn.call(sv, ys[k]), 0.0)
		var w1 := Vector2(moss_fn.call(sv, ys[k + 1]), 0.0)
		quad(mat, at.call(sv, ys[k], 1.0), at.call(sv, ys[k], -1.0), at.call(sv, ys[k + 1], -1.0), at.call(sv, ys[k + 1], 1.0), facing, {"ws": [w0, w0, w1, w1], "tint": tone})


# --- smooth normals -----------------------------------------------------------------

static func _key(p: Vector3) -> Vector3i:
	return Vector3i(roundi(p.x * 200.0), roundi(p.y * 200.0), roundi(p.z * 200.0))


# Faces that meet at less than SMOOTH_DEGREES share one normal at the corner they share, so
# the bake lights a bulging wall or a boulder as one rounded thing.
func smooth_normals() -> void:
	var cos_max := cos(deg_to_rad(SMOOTH_DEGREES))
	var acc: Dictionary = {}
	for mat: String in surfs:
		var sf: Surf = surfs[mat]
		var t := 0
		while t < sf.v.size():
			if sf.soft[t] == 1:
				var fn := (sf.v[t + 1] - sf.v[t]).cross(sf.v[t + 2] - sf.v[t])
				if fn.dot(sf.n[t]) < 0.0:
					fn = -fn
				var unit := fn.normalized()
				for k in 3:
					var key := _key(sf.v[t + k])
					if not acc.has(key):
						acc[key] = []
					(acc[key] as Array).append([fn, unit])
			t += 3
	for mat: String in surfs:
		var sf: Surf = surfs[mat]
		for i in sf.v.size():
			if sf.soft[i] != 1:
				continue
			var own := sf.n[i]
			var sum := Vector3.ZERO
			for pair: Array in acc[_key(sf.v[i])]:
				if (pair[1] as Vector3).dot(own) > cos_max:
					sum += pair[0]
			if sum.length_squared() > 1e-12:
				sf.n[i] = sum.normalized()


# --- the bake -----------------------------------------------------------------------

static func _frame(n: Vector3) -> Basis:
	var t := n.cross(Vector3(0.0, 0.0, 1.0)) if absf(n.z) < 0.9 else n.cross(Vector3(1.0, 0.0, 0.0))
	t = t.normalized()
	return Basis(t, n.cross(t), n)


static func _radical(i: int) -> float:
	var f := 0.5
	var r := 0.0
	while i > 0:
		if i & 1:
			r += f
		i >>= 1
		f *= 0.5
	return r


# crowns is the id of the body that holds the tree crowns: sun stopped by it is sun stopped by
# leaves, and where that happens a surface of a `flecked` material is given a fleck weight in
# its vertex alpha (0 none, 1 wholly under leaves and facing the sun).
func bake(space: PhysicsDirectSpaceState3D, crowns: int = 0) -> Dictionary:
	smooth_normals()
	var q := PhysicsRayQueryParameters3D.new()
	q.hit_back_faces = true
	q.hit_from_inside = false
	# A bundle of rays toward the sun gives the shadow its soft edge.
	var sun_frame := _frame(sun)
	var sun_dirs: Array[Vector3] = []
	var spread := tan(deg_to_rad(5.0))
	for i in 10:
		var rr := sqrt((i + 0.5) / 10.0) * spread
		var aa := TAU * _radical(i + 1)
		sun_dirs.append((sun_frame * Vector3(cos(aa) * rr, sin(aa) * rr, 1.0)).normalized())
	# Cosine-weighted rays over the hemisphere: how much sky a point sees.
	var sky_dirs: Array[Vector3] = []
	for i in 20:
		var u1 := (i + 0.5) / 20.0
		var rr := sqrt(u1)
		var aa := TAU * _radical(i + 1)
		sky_dirs.append(Vector3(cos(aa) * rr, sin(aa) * rr, sqrt(1.0 - u1)))
	var cache: Dictionary = {}
	var points := 0
	for mat: String in surfs:
		var sf: Surf = surfs[mat]
		var flecks: bool = flecked.has(mat)
		sf.col.resize(sf.v.size())
		for i in sf.v.size():
			var t := sf.tint[i]
			if t.a == UNBAKED:
				sf.col[i] = Color(t.r * 0.5, t.g * 0.5, t.b * 0.5, 0.0 if flecks else sf.alpha[i])
				continue
			var p := sf.v[i]
			var n := sf.n[i]
			var key := Vector4i(roundi(p.x * 100.0), roundi(p.y * 100.0), roundi(p.z * 100.0), roundi(n.x * 7.0) * 256 + roundi(n.y * 7.0) * 16 + roundi(n.z * 7.0))
			var lit: Color
			if cache.has(key):
				lit = cache[key]
			else:
				lit = _light_at(space, q, p, n, sun_dirs, sky_dirs, crowns)
				cache[key] = lit
				points += 1
			if sf.soft[i] == LEAF:
				# Leaves let light through: the inside of a crown is dim and green, never black.
				lit = Color(maxf(lit.r, leaf_floor.r), maxf(lit.g, leaf_floor.g), maxf(lit.b, leaf_floor.b))
			sf.col[i] = Color(minf(lit.r * t.r, 2.0) * 0.5, minf(lit.g * t.g, 2.0) * 0.5, minf(lit.b * t.b, 2.0) * 0.5, lit.a if flecks else sf.alpha[i])
	return {"points": points}


# The colour is the light; its alpha is the share of the sun that leaves hold back.
func _light_at(space: PhysicsDirectSpaceState3D, q: PhysicsRayQueryParameters3D, p: Vector3, n: Vector3, sun_dirs: Array[Vector3], sky_dirs: Array[Vector3], crowns: int) -> Color:
	var from := p + n * 0.06
	q.from = from
	var s := 0.0
	var leafy := 0
	var ndl := n.dot(sun)
	if ndl > 0.0:
		var free := 0
		for d in sun_dirs:
			q.to = from + d * 90.0
			var stop := space.intersect_ray(q)
			if stop.is_empty():
				free += 1
			elif stop.collider_id == crowns:
				leafy += 1
		s = ndl * free / sun_dirs.size()
	var frame := _frame(n)
	var sky := 0.0
	var under := 0.0
	for d in sky_dirs:
		var w := frame * d
		q.to = from + w * 60.0
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			sky += 1.0
		elif hit.collider_id == crowns:
			sky += leaf_sky
			under += 1.0
		elif from.distance_squared_to(hit.position) > 6.0:
			sky += bounce
	sky /= sky_dirs.size()
	under /= sky_dirs.size()
	var c := ramp(0.02 + sky_gain * sky + sun_gain * s)
	c.r += leaf_tint.r * under
	c.g += leaf_tint.g * under
	c.b += leaf_tint.b * under
	for l: Dictionary in lights:
		var to_l: Vector3 = l.pos - from
		var dist := to_l.length()
		if dist >= l.radius:
			continue
		q.to = l.pos
		if not space.intersect_ray(q).is_empty():
			continue
		var facing := maxf(0.25, n.dot(to_l / dist))
		var fall: float = 1.0 - dist / l.radius
		var k: float = l.power * facing * fall * fall
		c.r += l.col.r * k
		c.g += l.col.g * k
		c.b += l.col.b * k
	c.a = clampf(ndl * 1.6, 0.0, 1.0) * leafy / sun_dirs.size()
	return c


func build_nodes(parent: Node3D, mats: Dictionary) -> int:
	var tris := 0
	for mat: String in surfs:
		var sf: Surf = surfs[mat]
		if sf.v.is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = sf.v
		arr[Mesh.ARRAY_TEX_UV] = sf.uv
		arr[Mesh.ARRAY_TEX_UV2] = sf.w
		arr[Mesh.ARRAY_COLOR] = sf.col
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(0, mats[mat])
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.name = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		tris += sf.v.size() / 3
	return tris

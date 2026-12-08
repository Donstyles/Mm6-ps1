# PROTOTYPE - NOT FOR PRODUCTION
# Look test: quads go in, meshes with soft light baked into their vertex colours come out.
# The bake follows design/art/art-bible.md Section 2: a pale key light, shade that deepens
# toward the region's shadow tone, darkness gathering in recesses and where things meet
# the ground, shadows as soft patches with no drawn edge.
extends RefCounted

const ROW := 0.5            # spacing of light samples on walls and floors, metres
const UP := Vector3.UP
const UNBAKED := 0.0        # tint alpha that marks a vertex as lit by hand

class Surf:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var tint := PackedColorArray()
	var col := PackedColorArray()

var surfs: Dictionary = {}
var occ := PackedVector3Array()     # triangles that block light
var occ_spheres: Array = []         # [centre, radius]: tree crowns, for the bake only
var lights: Array = []              # made lights: {pos, col, radius, power}
var sun := Vector3(-0.42, 0.74, 0.52).normalized()

# Light ramp: multipliers on the tile's painted colour.
var deep_mul := Color(0.13, 0.16, 0.16)
var shade_mul := Color(0.40, 0.51, 0.54)
var light_mul := Color(1.04, 0.99, 0.88)
var shade_at := 0.4
var sky_gain := 0.5
var sun_gain := 0.85
var bounce := 0.10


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
# Options: uv [4], n (bake normal), ns [4], tint, tints [4], occ (bool).
func quad(mat: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, o: Dictionary = {}) -> void:
	var nn := (b - a).cross(d - a)
	if nn.length_squared() < 1e-10:
		nn = (c - b).cross(a - b)
	if nn.length_squared() < 1e-12:
		return
	nn = nn.normalized()
	var uvs: Array = o.get("uv", [])
	var tints: Array = o.get("tints", [])
	var ns: Array = o.get("ns", [])
	if nn.dot(hint) < 0.0:
		var t := b
		b = d
		d = t
		nn = -nn
		if uvs.size() == 4:
			uvs = [uvs[0], uvs[3], uvs[2], uvs[1]]
		if tints.size() == 4:
			tints = [tints[0], tints[3], tints[2], tints[1]]
		if ns.size() == 4:
			ns = [ns[0], ns[3], ns[2], ns[1]]
	var bn: Vector3 = o.get("n", nn)
	var tint: Color = o.get("tint", Color.WHITE)
	var s := _surf(mat)
	var ps := [a, b, c, d]
	for i: int in [0, 2, 1, 0, 3, 2]:
		s.v.append(ps[i])
		s.n.append(ns[i] if ns.size() == 4 else bn)
		s.uv.append(uvs[i] if uvs.size() == 4 else uvw(ps[i], nn))
		s.tint.append(tints[i] if tints.size() == 4 else tint)
	if o.get("occ", true):
		occ.append_array(PackedVector3Array([a, b, c, a, c, d]))


func tri(mat: String, a: Vector3, b: Vector3, c: Vector3, hint: Vector3, o: Dictionary = {}) -> void:
	quad(mat, a, b, c, c, hint, o)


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


# A box under any transform: fallen stones, lifted slabs, crates.
func box_xf(mat: String, xf: Transform3D, half: Vector3, o: Dictionary = {}) -> void:
	var top: String = o.get("top", mat)
	var c: Array[Vector3] = []
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				c.append(xf * Vector3(half.x * sx, half.y * sy, half.z * sz))
	# index = sx*4 + sy*2 + sz
	var bx := xf.basis
	quad(top, c[2], c[3], c[7], c[6], bx.y, o)
	quad(mat, c[0], c[1], c[5], c[4], -bx.y, o)
	quad(mat, c[4], c[5], c[7], c[6], bx.x, o)
	quad(mat, c[0], c[1], c[3], c[2], -bx.x, o)
	quad(mat, c[1], c[5], c[7], c[3], bx.z, o)
	quad(mat, c[0], c[4], c[6], c[2], -bx.z, o)


# A tapered many-sided segment: trunks, branches, roots, posts. Returns the next v.
func tube(mat: String, c0: Vector3, r0: float, c1: Vector3, r1: float, sides: int, v0: float = 0.0, o: Dictionary = {}) -> float:
	var axis := c1 - c0
	var length := axis.length()
	var w := axis / length
	var u := Vector3.RIGHT
	var vv := Vector3.BACK
	if not o.get("flat", false):
		u = w.cross(Vector3(0.31, 0.2, 0.93)).normalized()
		vv = w.cross(u)
	var around := maxf(1.0, roundf(TAU * maxf(r0, r1)))
	var oo := o.duplicate()
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var d0 := u * cos(a0) + vv * sin(a0)
		var d1 := u * cos(a1) + vv * sin(a1)
		var u0 := around * i / sides
		var u1 := around * (i + 1) / sides
		oo["uv"] = [Vector2(u0, -v0), Vector2(u1, -v0), Vector2(u1, -v0 - length), Vector2(u0, -v0 - length)]
		oo["ns"] = [d0, d1, d1, d0]
		quad(mat, c0 + d0 * r0, c0 + d1 * r0, c1 + d1 * r1, c1 + d0 * r1, d0 + d1, oo)
	return v0 + length


# A cut-out card standing on base_centre. right is half the width, up the full height.
func card(mat: String, base_centre: Vector3, right: Vector3, up: Vector3, o: Dictionary = {}) -> void:
	var oo := o.duplicate()
	oo["occ"] = false
	if not oo.has("uv"):
		oo["uv"] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	if not oo.has("n"):
		oo["n"] = (UP * 0.6 + sun * 0.6).normalized()
	var a := base_centre - right
	var b := base_centre + right
	quad(mat, a, b, b + up, a + up, right.cross(up), oo)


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


# One masonry wall from a to b. top_fn gives the height at a distance along it, so a broken
# skyline is a function. o.arches is a list of {c, r, spring}: round arches.
# o.mat_fn(y) names the wall material for a row starting at height y.
func wall(a: Vector3, b: Vector3, thick: float, top_fn: Callable, o: Dictionary = {}) -> void:
	var mat: String = o.get("mat", "rubble")
	var low: String = o.get("low", mat)
	var low_h: float = o.get("low_h", 0.0)
	var cap: String = o.get("cap", "mosscap")
	var quoin: String = o.get("quoin", "dressed")
	var arches: Array = o.get("arches", [])
	var ring_w: float = o.get("ring", 0.4)
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var nrm := dir.cross(UP)
	var h := thick * 0.5
	var bs: Array[float] = []
	var n := int(round(length / ROW))
	for i in n + 1:
		var s := minf(i * ROW, length)
		var keep := true
		for ar: Dictionary in arches:
			if s > ar.c - ar.r - 0.12 and s < ar.c + ar.r + 0.12:
				keep = false
		if keep:
			bs.append(s)
	for ar: Dictionary in arches:
		var segs: int = ar.get("segs", 10)
		for i in segs + 1:
			bs.append(ar.c - ar.r + 2.0 * ar.r * i / segs)
	bs.sort()
	var cols := bs.size() - 1
	var tops := PackedFloat32Array()
	var bl := PackedFloat32Array()
	var br := PackedFloat32Array()
	var arch_of := PackedInt32Array()
	for i in cols:
		var s0 := bs[i]
		var s1 := bs[i + 1]
		var l := 0.0
		var r := 0.0
		var which := -1
		for k in arches.size():
			var ar: Dictionary = arches[k]
			if s0 > ar.c - ar.r - 0.001 and s1 < ar.c + ar.r + 0.001:
				l = ar.spring + sqrt(maxf(0.0, ar.r * ar.r - (s0 - ar.c) * (s0 - ar.c)))
				r = ar.spring + sqrt(maxf(0.0, ar.r * ar.r - (s1 - ar.c) * (s1 - ar.c)))
				which = k
		var top: float = top_fn.call((s0 + s1) * 0.5)
		if top < maxf(l, r) + 0.05:
			top = 0.0
		tops.append(top)
		bl.append(l)
		br.append(r)
		arch_of.append(which)
	for i in cols:
		var top := tops[i]
		if top < 0.05:
			continue
		var p0 := a + dir * bs[i]
		var p1 := a + dir * bs[i + 1]
		var lo := maxf(bl[i], br[i])
		for side: float in [1.0, -1.0]:
			var off := nrm * (h * side)
			var y_from := 0.0
			if lo > 0.0:
				y_from = minf(top, (floorf((lo + 0.1) / ROW) + 1.0) * ROW)
				quad(mat, p0 + off + UP * bl[i], p1 + off + UP * br[i], p1 + off + UP * y_from, p0 + off + UP * y_from, nrm * side)
			var ys := splits(y_from, top)
			for k in ys.size() - 1:
				var m := low if ys[k] < low_h - 0.01 else mat
				quad(m, p0 + off + UP * ys[k], p1 + off + UP * ys[k], p1 + off + UP * ys[k + 1], p0 + off + UP * ys[k + 1], nrm * side)
		quad(cap, p0 + nrm * h + UP * top, p1 + nrm * h + UP * top, p1 - nrm * h + UP * top, p0 - nrm * h + UP * top, UP)
		if lo > 0.0:
			var ar: Dictionary = arches[arch_of[i]]
			var centre: Vector3 = a + dir * ar.c + UP * ar.spring
			var mid := (p0 + p1) * 0.5 + UP * (bl[i] + br[i]) * 0.5
			quad(quoin, p0 + nrm * h + UP * bl[i], p1 + nrm * h + UP * br[i], p1 - nrm * h + UP * br[i], p0 - nrm * h + UP * bl[i], centre - mid)
	# Faces across the wall where neighbouring columns differ: jambs and broken ends.
	for j in cols + 1:
		var l0 := 0.0
		var l1 := 0.0
		var r0 := 0.0
		var r1 := 0.0
		var by_arch := false
		if j > 0 and tops[j - 1] > 0.05:
			l0 = br[j - 1]
			l1 = tops[j - 1]
			by_arch = by_arch or arch_of[j - 1] >= 0
		if j < cols and tops[j] > 0.05:
			r0 = bl[j]
			r1 = tops[j]
			by_arch = by_arch or arch_of[j] >= 0
		var p := a + dir * bs[j]
		for piece: Array in _minus(l0, l1, r0, r1):
			var m := quoin if (by_arch and piece[1] <= 4.0) else mat
			vrows(m, p + nrm * h, p - nrm * h, piece[0], piece[1], dir)
		for piece: Array in _minus(r0, r1, l0, l1):
			var m := quoin if (by_arch and piece[1] <= 4.0) else mat
			vrows(m, p + nrm * h, p - nrm * h, piece[0], piece[1], -dir)
	# Dressed stones round each arch, standing a little proud of the wall.
	for ar: Dictionary in arches:
		var proud := 0.05
		var centre2 := Vector2(ar.c, ar.spring)
		for i in cols:
			if tops[i] < 0.05 or bl[i] <= 0.0:
				continue
			if not (bs[i] > ar.c - ar.r - 0.001 and bs[i + 1] < ar.c + ar.r + 0.001):
				continue
			var i0 := Vector2(bs[i], bl[i])
			var i1 := Vector2(bs[i + 1], br[i])
			var o0 := i0 + (i0 - centre2).normalized() * ring_w
			var o1 := i1 + (i1 - centre2).normalized() * ring_w
			var a0 := (i0 - centre2).angle()
			var a1 := (i1 - centre2).angle()
			var arc: float = ar.r + ring_w * 0.5
			var uvs := [Vector2(0.0, a0 * arc), Vector2(0.0, a1 * arc), Vector2(ring_w, a1 * arc), Vector2(ring_w, a0 * arc)]
			for side: float in [1.0, -1.0]:
				var off := nrm * ((h + proud) * side)
				quad(quoin, a + dir * i0.x + UP * i0.y + off, a + dir * i1.x + UP * i1.y + off, a + dir * o1.x + UP * o1.y + off, a + dir * o0.x + UP * o0.y + off, nrm * side, {"uv": uvs, "occ": false})
		for side: float in [1.0, -1.0]:
			var off := nrm * ((h + proud) * side)
			for edge: float in [-1.0, 1.0]:
				var s_in: float = ar.c + ar.r * edge
				var s_out: float = ar.c + (ar.r + ring_w) * edge
				vrows(quoin, a + dir * s_in + off, a + dir * s_out + off, 0.0, ar.spring, nrm * side, {"occ": false})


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


func bake(space: PhysicsDirectSpaceState3D) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.new()
	q.hit_back_faces = true
	q.hit_from_inside = false
	# A small bundle of rays toward the sun gives the shadow its soft edge.
	var sun_frame := _frame(sun)
	var sun_dirs: Array[Vector3] = []
	var spread := tan(deg_to_rad(3.5))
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
		sf.col.resize(sf.v.size())
		for i in sf.v.size():
			var t := sf.tint[i]
			if t.a == UNBAKED:
				sf.col[i] = Color(t.r * 0.5, t.g * 0.5, t.b * 0.5, 1.0)
				continue
			var p := sf.v[i]
			var n := sf.n[i]
			var key := Vector4i(roundi(p.x * 100.0), roundi(p.y * 100.0), roundi(p.z * 100.0), roundi(n.x * 7.0) * 256 + roundi(n.y * 7.0) * 16 + roundi(n.z * 7.0))
			var lit: Color
			if cache.has(key):
				lit = cache[key]
			else:
				lit = _light_at(space, q, p, n, sun_dirs, sky_dirs)
				cache[key] = lit
				points += 1
			sf.col[i] = Color(minf(lit.r * t.r, 2.0) * 0.5, minf(lit.g * t.g, 2.0) * 0.5, minf(lit.b * t.b, 2.0) * 0.5, 1.0)
	return {"points": points}


func _light_at(space: PhysicsDirectSpaceState3D, q: PhysicsRayQueryParameters3D, p: Vector3, n: Vector3, sun_dirs: Array[Vector3], sky_dirs: Array[Vector3]) -> Color:
	var from := p + n * 0.05
	q.from = from
	var s := 0.0
	var ndl := n.dot(sun)
	if ndl > 0.0:
		var free := 0
		for d in sun_dirs:
			q.to = from + d * 90.0
			if space.intersect_ray(q).is_empty():
				free += 1
		s = ndl * free / sun_dirs.size()
	var frame := _frame(n)
	var sky := 0.0
	for d in sky_dirs:
		var w := frame * d
		q.to = from + w * 60.0
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			sky += 1.0
		elif from.distance_squared_to(hit.position) > 6.0:
			sky += bounce
	sky /= sky_dirs.size()
	var c := ramp(0.02 + sky_gain * sky + sun_gain * s)
	for l: Dictionary in lights:
		var to_l: Vector3 = l.pos - from
		var dist := to_l.length()
		if dist >= l.radius:
			continue
		q.to = l.pos
		if not space.intersect_ray(q).is_empty():
			continue
		var facing := maxf(0.2, n.dot(to_l / dist))
		var fall: float = 1.0 - dist / l.radius
		var k: float = l.power * facing * fall * fall
		c.r += l.col.r * k
		c.g += l.col.g * k
		c.b += l.col.b * k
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

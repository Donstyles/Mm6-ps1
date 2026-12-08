# PROTOTYPE - NOT FOR PRODUCTION
# The place: a walled wayside court the wood is taking back. A dark gate passage opens
# through a round arch onto the court; the far wall has fallen, and past the gap the
# ground drops to a wooded valley with a leaning tower in the haze.
# Built from design/art/art-bible.md: one masonry, round arches, a road that runs to a
# threshold, growth climbing the lower third, a broken skyline, one made light.
extends RefCounted

const Soup := preload("res://soup.gd")
const UP := Vector3.UP
const WALL_T := 0.6
const WALL_H := 4.5

var s: Soup
var rng := RandomNumberGenerator.new()
var shots: Array = []
var seam_cells: Array[Vector3] = []
var moss_cells: Array[Vector3] = []


func _init(soup: Soup) -> void:
	s = soup
	rng.seed = 20261208


func build() -> void:
	_ground()
	_walls()
	_passage()
	_stair()
	_well()
	_pool()
	_camp()
	_find()
	_trees()
	_growth()
	_rubble()
	_far()
	shots = [
		{"name": "1_threshold", "pos": Vector3(0.3, 1.6, 8.5), "look": Vector3(0.9, 2.6, -8.0), "fov": 60.0},
		{"name": "2_court", "pos": Vector3(4.9, 1.6, 4.6), "look": Vector3(-3.0, 1.9, -4.5), "fov": 66.0},
		{"name": "3_camp", "pos": Vector3(0.6, 1.6, 0.4), "look": Vector3(-4.2, 1.5, 4.8), "fov": 62.0},
		{"name": "4_overlook", "pos": Vector3(0.4, 1.65, -6.6), "look": Vector3(6.0, 5.0, -150.0), "fov": 60.0},
		{"name": "5_stair_top", "pos": Vector3(-5.9, 4.4, -3.0), "look": Vector3(3.5, 0.6, -2.5), "fov": 66.0},
	]


# --- noise ----------------------------------------------------------------------------

static func _hash(ix: int, iz: int) -> float:
	var h := (ix * 374761393 + iz * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h & 0xffff) / 65535.0


static func vnoise(x: float, z: float) -> float:
	var ix := floori(x)
	var iz := floori(z)
	var fx := x - ix
	var fz := z - iz
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	return lerpf(lerpf(_hash(ix, iz), _hash(ix + 1, iz), fx), lerpf(_hash(ix, iz + 1), _hash(ix + 1, iz + 1), fx), fz)


# --- ground ---------------------------------------------------------------------------

func _court_mat(cx: float, cz: float) -> String:
	var n := vnoise(cx * 0.45 + 3.1, cz * 0.45 - 1.7)
	var n2 := vnoise(cx * 1.3 - 8.0, cz * 1.3 + 4.0)
	var wall_d := minf(minf(cx + 7.0, 7.0 - cx), minf(cz + 8.0, 6.0 - cz))
	var path_x := lerpf(0.0, 0.5, clampf((6.0 - cz) / 14.0, 0.0, 1.0))
	if absf(cx - path_x) < 1.2 + n2 * 0.6:
		return "paving"
	if Vector2(cx + 2.75, cz + 1.5).length() < 2.2:
		return "paving"
	if cx > 2.4 and cx < 6.6 and cz > -7.0 and cz < -2.4:
		return "paving"
	if wall_d < 0.8 + n * 1.7:
		return "mossground"
	if n > 0.63:
		return "mossground"
	return "paving"


func _terrace_mat(cx: float, cz: float) -> String:
	var n := vnoise(cx * 0.4 + 11.0, cz * 0.4 + 5.0)
	var n2 := vnoise(cx * 1.2 + 2.0, cz * 1.2 - 6.0)
	if absf(cx - 0.6) < 1.1 and cz > -14.5 and n2 + n * 0.3 > 0.45:
		return "paving"
	return "mossground"


func _cells(x0: float, x1: float, z0: float, z1: float, fn: Callable) -> void:
	var nx := int(round((x1 - x0) / Soup.ROW))
	var nz := int(round((z1 - z0) / Soup.ROW))
	for i in nx:
		for k in nz:
			var x := x0 + i * Soup.ROW
			var z := z0 + k * Soup.ROW
			var c := Vector3(x + 0.25, 0.0, z + 0.25)
			var m: String = fn.call(c.x, c.z)
			s.quad(m, Vector3(x, 0, z), Vector3(x + 0.5, 0, z), Vector3(x + 0.5, 0, z + 0.5), Vector3(x, 0, z + 0.5), UP, {"occ": false})
			if m == "mossground":
				moss_cells.append(c)
				for d: Vector2 in [Vector2(0.5, 0.0), Vector2(0.0, 0.5), Vector2(-0.5, 0.0), Vector2(0.0, -0.5)]:
					if fn.call(c.x + d.x, c.z + d.y) != "mossground":
						seam_cells.append(c + Vector3(d.x, 0.0, d.y) * 0.5)
						break


func _ground() -> void:
	_cells(-7.0, 7.0, -8.0, 6.0, _court_mat)
	_cells(-1.5, 1.5, 6.0, 11.5, func(_x: float, _z: float) -> String: return "paving")
	_cells(-16.0, 16.0, -20.0, -8.0, _terrace_mat)
	# Coarse ground past the terrace's sides, seen only in slivers.
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var z := -20.0 + k * 4.0
			var xa := 16.0 * side
			var xb := 60.0 * side
			s.quad("mossground", Vector3(xa, 0, z), Vector3(xb, 0, z), Vector3(xb, 0, z + 4.0), Vector3(xa, 0, z + 4.0), UP, {"occ": false, "tint": s.hand_lit(UP, 0.8)})
	# One sheet under everything stops light leaking up through the ground.
	s.occluder_quad(Vector3(-70, -0.03, -20), Vector3(70, -0.03, -20), Vector3(70, -0.03, 30), Vector3(-70, -0.03, 30))


# --- masonry --------------------------------------------------------------------------

func _top_plain(sv: float, salt: float) -> float:
	return WALL_H + (0.25 if vnoise(sv * 0.8, salt) > 0.68 else 0.0) - (0.25 if vnoise(sv * 0.7 + 9.0, salt) > 0.74 else 0.0)


func top_south(sv: float) -> float:
	return _top_plain(sv, 1.5)


func top_west(sv: float) -> float:
	return _top_plain(sv, 4.5)


func top_east(sv: float) -> float:
	var z := sv - 8.5
	if z < -5.6:
		return 4.0
	if z < -2.6:
		return snappedf(2.9 + vnoise(sv * 1.1, 7.0) * 1.2, 0.25)
	if z < -1.9:
		return 4.0
	return _top_plain(sv, 8.5)


func top_north(sv: float) -> float:
	var x := sv - 7.5
	var j := (vnoise(sv * 1.9, 9.3) - 0.5) * 0.7
	var h := 0.0
	if x < -4.4:
		h = WALL_H + (0.25 if vnoise(sv, 3.0) > 0.6 else 0.0)
	elif x < -1.5:
		h = lerpf(4.25, 0.75, (x + 4.4) / 2.9) + j
	elif x < 2.5:
		h = 0.0
	elif x < 4.6:
		h = lerpf(0.6, 3.0, (x - 2.5) / 2.1) + j
	elif x < 6.4:
		h = 3.5 + j * 0.5
	else:
		h = 4.25
	return snappedf(h, 0.25) if h > 0.3 else 0.0


func _walls() -> void:
	var grown := {"low": "rubble_low", "low_h": 3.0}
	var south := grown.duplicate()
	south["arches"] = [{"c": 7.5, "r": 1.3, "spring": 2.0}]
	s.wall(Vector3(-7.5, 0, 6.3), Vector3(7.5, 0, 6.3), WALL_T, top_south, south)
	s.wall(Vector3(-7.5, 0, -8.3), Vector3(7.5, 0, -8.3), WALL_T, top_north, grown)
	s.wall(Vector3(-7.3, 0, -8.5), Vector3(-7.3, 0, 6.5), WALL_T, top_west, grown)
	var east := grown.duplicate()
	east["arches"] = [{"c": 9.5, "r": 0.8, "spring": 1.8, "segs": 8}]
	east["ring"] = 0.32
	s.wall(Vector3(7.3, 0, -8.5), Vector3(7.3, 0, 6.5), WALL_T, top_east, east)
	# The door in the east arch: planks set back in the opening.
	var x := 7.42
	for i in 8:
		var z0 := 0.2 + 1.6 * i / 8.0
		var z1 := 0.2 + 1.6 * (i + 1) / 8.0
		var y0 := 1.8 + sqrt(maxf(0.0, 0.64 - (z0 - 1.0) * (z0 - 1.0)))
		var y1 := 1.8 + sqrt(maxf(0.0, 0.64 - (z1 - 1.0) * (z1 - 1.0)))
		s.quad("timber", Vector3(x, 0, z0), Vector3(x, 0, z1), Vector3(x, y1, z1), Vector3(x, y0, z0), Vector3.LEFT,
				{"uv": [Vector2(0.0, z0), Vector2(0.0, z1), Vector2(y1, z1), Vector2(y0, z0)]})
	s.box("dressed", Vector3(6.75, 0, 0.1), Vector3(7.05, 0.14, 1.9))


func _passage() -> void:
	var plain := func(_sv: float) -> float: return 4.0
	s.wall(Vector3(-1.8, 0, 6.6), Vector3(-1.8, 0, 11.1), WALL_T, plain, {"cap": "rubble"})
	s.wall(Vector3(1.8, 0, 6.6), Vector3(1.8, 0, 11.1), WALL_T, plain, {"cap": "rubble"})
	s.wall(Vector3(-2.0, 0, 11.4), Vector3(2.0, 0, 11.4), WALL_T, plain, {"cap": "rubble"})
	s.box("timber", Vector3(-1.5, 3.5, 6.6), Vector3(1.5, 3.7, 11.1))
	for z: float in [7.5, 9.0, 10.4]:
		s.box("timber", Vector3(-1.5, 3.24, z - 0.13), Vector3(1.5, 3.5, z + 0.13), {"skip": "Y"})


func _stair() -> void:
	var x0 := -7.0
	var x1 := -5.8
	for k in 14:
		var y0 := 0.2 * k
		var y1 := 0.2 * (k + 1)
		var za := 2.0 - 0.3 * k
		var zb := za - 0.3
		s.quad("dressed", Vector3(x0, y0, za), Vector3(x1, y0, za), Vector3(x1, y1, za), Vector3(x0, y1, za), Vector3.BACK)
		s.quad("paving", Vector3(x0, y1, za), Vector3(x1, y1, za), Vector3(x1, y1, zb), Vector3(x0, y1, zb), UP)
		s.vrows("rubble_low" if y1 < 3.0 else "rubble", Vector3(x1, 0, za), Vector3(x1, 0, zb), 0.0, y1, Vector3.RIGHT)
	s.box("rubble_low", Vector3(-7.0, 0, -4.6), Vector3(-5.0, 2.8, -2.2), {"top": "paving", "skip": "xy"})
	s.box("rubble_low", Vector3(-7.0, 0, -5.4), Vector3(-5.3, 1.75, -4.6), {"top": "mosscap", "skip": "xy"})
	s.box("rubble_low", Vector3(-7.0, 0, -6.1), Vector3(-5.7, 0.75, -5.4), {"top": "mosscap", "skip": "xy"})


func _well() -> void:
	var c := Vector3(-2.75, 0, -1.5)
	var ro := 0.95
	var ri := 0.62
	var h := 0.8
	var dark := Color(0.07, 0.09, 0.09, Soup.UNBAKED)
	for i in 8:
		var a0 := TAU * i / 8.0 + PI / 8.0
		var a1 := TAU * (i + 1) / 8.0 + PI / 8.0
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		s.quad("dressed", c + d0 * ro, c + d1 * ro, c + d1 * ro + UP * h, c + d0 * ro + UP * h, d0 + d1)
		s.quad("dressed", c + d0 * ri + UP * h, c + d1 * ri + UP * h, c + d1 * ro + UP * h, c + d0 * ro + UP * h, UP)
		var rim := s.hand_lit(-(d0 + d1).normalized(), 0.7)
		s.quad("rubble", c + d0 * ri + UP * h, c + d1 * ri + UP * h, c + d1 * ri + UP * 0.03, c + d0 * ri + UP * 0.03, -(d0 + d1), {"tints": [rim, rim, dark, dark], "occ": false})
		s.tri("rubble", c + UP * 0.03, c + d0 * ri + UP * 0.03, c + d1 * ri + UP * 0.03, UP, {"tint": dark, "occ": false})
	# Two posts, a beam and a small plank roof: later repairs in timber.
	for sx: float in [-1.0, 1.0]:
		s.box("timber", c + Vector3(sx * 0.78 - 0.07, h, -0.07), c + Vector3(sx * 0.78 + 0.07, 2.35, 0.07))
	s.box("timber", c + Vector3(-0.95, 2.05, -0.06), c + Vector3(0.95, 2.17, 0.06))
	for sz: float in [-1.0, 1.0]:
		var ridge0 := c + Vector3(-1.1, 2.8, 0.0)
		var ridge1 := c + Vector3(1.1, 2.8, 0.0)
		var eave0 := c + Vector3(-1.1, 2.3, 0.75 * sz)
		var eave1 := c + Vector3(1.1, 2.3, 0.75 * sz)
		s.quad("timber", eave0, eave1, ridge1, ridge0, Vector3(0, 0.83, 0.55 * sz))
		s.quad("timber", eave0, eave1, ridge1, ridge0, Vector3(0, -0.83, -0.55 * sz), {"occ": false})


func _pool() -> void:
	var lo := Vector3(3.0, 0, -6.5)
	var hi := Vector3(6.0, 0.3, -3.0)
	var k := 0.35
	s.box("dressed", Vector3(lo.x, 0, hi.z - k), Vector3(hi.x, hi.y, hi.z), {"skip": "y"})
	s.box("dressed", Vector3(lo.x, 0, lo.z), Vector3(hi.x, hi.y, lo.z + k), {"skip": "y"})
	s.box("dressed", Vector3(lo.x, 0, lo.z + k), Vector3(lo.x + k, hi.y, hi.z - k), {"skip": "y"})
	s.box("dressed", Vector3(hi.x - k, 0, lo.z + k), Vector3(hi.x, hi.y, hi.z - k), {"skip": "y"})
	var xs := Soup.splits(lo.x + k, hi.x - k)
	var zs := Soup.splits(lo.z + k, hi.z - k)
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			s.quad("water", Vector3(xs[i], 0.14, zs[j]), Vector3(xs[i + 1], 0.14, zs[j]), Vector3(xs[i + 1], 0.14, zs[j + 1]), Vector3(xs[i], 0.14, zs[j + 1]), UP, {"occ": false})
	s.quad("lily", Vector3(3.45, 0.155, -6.1), Vector3(5.45, 0.155, -6.1), Vector3(5.45, 0.155, -4.1), Vector3(3.45, 0.155, -4.1), UP,
			{"occ": false, "n": UP, "uv": [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]})
	# One kerb stone has slid off.
	s.box_xf("dressed", Transform3D(Basis.from_euler(Vector3(0.12, 0.5, 0.3)), Vector3(2.55, 0.14, -3.6)), Vector3(0.3, 0.14, 0.2))


func _camp() -> void:
	var f := Vector3(-3.2, 0, 4.3)
	for i in 7:
		var a := TAU * i / 7.0
		var xf := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.2, 0.2), a, rng.randf_range(-0.2, 0.2))), f + Vector3(cos(a), 0, sin(a)) * 0.42 + UP * 0.07)
		s.box_xf("rubble", xf, Vector3(0.12, 0.09, 0.1), {"occ": false})
	for spot: Array in [[0.0, 0.0, 1.5], [-1.2, 0.5, 1.2], [0.7, 0.6, 1.0]]:
		var p: Vector3 = f + Vector3(spot[0], 0.034, spot[1])
		var r: float = spot[2]
		s.quad("earthblob", p + Vector3(-r, 0, -r), p + Vector3(r, 0, -r), p + Vector3(r, 0, r), p + Vector3(-r, 0, r), UP,
				{"occ": false, "n": UP, "uv": [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]})
	var lit := Color(1, 1, 1, Soup.UNBAKED)
	for a: float in [0.4, 1.97]:
		var right := Vector3(cos(a), 0, sin(a)) * 0.25
		s.card("flame", f + UP * 0.05, right, UP * 0.75, {"tint": lit})
	s.lights.append({"pos": f + UP * 0.5, "col": Color(0.91, 0.44, 0.16), "radius": 5.5, "power": 1.25})
	# A bedroll and a crate: someone is here now.
	s.box_xf("earth", Transform3D(Basis.from_euler(Vector3(0, 0.35, 0)), Vector3(-4.7, 0.07, 5.0)), Vector3(0.85, 0.07, 0.3))
	s.box_xf("timber", Transform3D(Basis.from_euler(Vector3(0, 0.2, 0)), Vector3(-5.6, 0.27, 3.9)), Vector3(0.3, 0.27, 0.3))


func _find() -> void:
	# A made shape, straight and right-angled, in ochre inside the deepest moss.
	var xf := Transform3D(Basis.from_euler(Vector3(0.0, 0.3, 0.06)), Vector3(6.2, 0.24, -7.35))
	s.box_xf("timber", xf, Vector3(0.45, 0.24, 0.28))
	s.box_xf("timber", xf * Transform3D(Basis(), Vector3(0, 0.29, 0)), Vector3(0.47, 0.05, 0.3))


# --- trees ----------------------------------------------------------------------------

func _unit() -> Vector3:
	var z := rng.randf_range(-1.0, 1.0)
	var a := rng.randf() * TAU
	var r := sqrt(1.0 - z * z)
	return Vector3(r * cos(a), z, r * sin(a))


func tree(base: Vector3, height: float, lean: Vector3, crown_r: float, r0: float = 0.34, cards: int = 30) -> void:
	var top := base + UP * height + lean
	var j := func() -> Vector3: return Vector3(rng.randf_range(-0.12, 0.12), 0, rng.randf_range(-0.12, 0.12))
	var p0 := base - UP * 0.2
	var p1: Vector3 = base + UP * height * 0.33 + lean * 0.18 + j.call()
	var p2: Vector3 = base + UP * height * 0.68 + lean * 0.58 + j.call()
	var v := 0.0
	v = s.tube("bark", p0, r0 * 1.3, p1, r0 * 0.85, 6, v, {"flat": true})
	v = s.tube("bark", p1, r0 * 0.85, p2, r0 * 0.66, 6, v, {"flat": true})
	v = s.tube("bark", p2, r0 * 0.66, top, r0 * 0.42, 6, v, {"flat": true})
	for k in 4:
		var a := TAU * k / 4.0 + rng.randf_range(-0.5, 0.5)
		var out := Vector3(cos(a), 0, sin(a))
		s.tube("bark", base + UP * 0.45 + out * r0 * 0.4, r0 * 0.5, base + out * rng.randf_range(1.0, 1.9) - UP * 0.12, 0.06, 4, 0.0, {"occ": false})
	var centre := top + UP * crown_r * 0.2
	for k in 3:
		var a := TAU * k / 3.0 + rng.randf() * 1.5
		var from := p2.lerp(top, rng.randf_range(0.2, 0.9))
		var to := from + Vector3(cos(a), 0.5, sin(a)).normalized() * crown_r * rng.randf_range(0.55, 0.8)
		s.tube("bark", from, r0 * 0.32, to, 0.05, 4, 0.0, {"occ": false})
	for k in cards:
		var d := _unit() * pow(rng.randf(), 0.4)
		var c := centre + Vector3(d.x * crown_r, d.y * crown_r * 0.55, d.z * crown_r)
		var yaw := rng.randf() * TAU
		var right := Vector3(cos(yaw), 0, sin(yaw))
		var tilt := rng.randf_range(-0.6, 0.6)
		var upv := (UP * cos(tilt) + right.cross(UP) * sin(tilt)) * 2.0
		var depth := clampf(0.55 + 0.3 * d.y + 0.35 * d.dot(s.sun), 0.45, 1.0)
		s.card("leafcard" if k % 2 == 0 else "leafcard2", c - upv * 0.5, right, upv, {"tint": Color(depth, depth, depth)})
	for k in 5:
		var d := _unit()
		s.occ_spheres.append([centre + Vector3(d.x, d.y * 0.4, d.z) * crown_r * 0.55, crown_r * 0.4])


func _trees() -> void:
	# The court's own tree stands in the south-west corner and leans in over the camp.
	tree(Vector3(-6.0, 0, 4.9), 6.0, Vector3(1.7, 0, -1.3), 3.4, 0.42, 64)
	tree(Vector3(-6.3, 0, -7.3), 5.2, Vector3(0.7, 0, 0.5), 2.9, 0.3, 44)
	# The wood outside. The middle of the terrace stays open: that gap is the threshold.
	var outside := [
		[-5.2, -13.0, 7.5, 3.6], [-9.5, -11.0, 8.5, 4.0], [5.2, -14.5, 7.0, 3.4], [9.5, -12.0, 9.0, 4.2],
		[-3.4, -18.5, 6.5, 3.2], [7.5, -18.8, 7.5, 3.6], [13.0, -16.0, 8.0, 4.0], [-13.5, -15.5, 8.5, 4.0],
		[11.5, -4.0, 9.0, 4.2], [12.5, 3.0, 8.0, 4.0], [10.8, 9.0, 8.5, 4.0],
		[-12.5, -3.0, 9.0, 4.2], [-12.0, 6.0, 8.0, 3.8], [-14.0, -9.0, 9.5, 4.4],
		[-6.0, 14.0, 8.5, 4.0], [5.5, 15.0, 9.0, 4.2], [0.5, 17.0, 9.5, 4.2],
	]
	for t: Array in outside:
		var lean := Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-0.8, 0.8))
		tree(Vector3(t[0], 0, t[1]), t[2], lean, t[3], 0.36, 38)
	# Trees on the slope below the terrace: their crowns close the gap between near and far.
	for k in 16:
		var x := rng.randf_range(-34.0, 34.0)
		var z := rng.randf_range(-36.0, -23.0)
		if absf(x - 2.0) < 4.0:
			continue
		tree(Vector3(x, valley_h(x, z), z), rng.randf_range(8.0, 11.0), Vector3(rng.randf_range(-0.8, 0.8), 0, -0.5), rng.randf_range(3.6, 4.6), 0.4, 26)


# --- growth ---------------------------------------------------------------------------

func _tuft(mat: String, c: Vector3, size: float, tint: float = 1.0) -> void:
	var yaw := rng.randf() * PI
	for k in 2:
		var a := yaw + k * PI * 0.5
		var right := Vector3(cos(a), 0, sin(a)) * size * 0.5
		s.card(mat, c, right, UP * size, {"tint": Color(tint, tint, tint)})


func _ivy_run(a: Vector3, b: Vector3, face: Vector3, p_keep: float, corner_boost: bool) -> void:
	# Growth climbing a wall face: overlapping cut-out clumps standing just off the stone.
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var at := rng.randf_range(0.0, 0.3)
	var layer := 0
	while at < length - 1.2:
		var near_end := at < 1.4 or at > length - 3.0
		var size := minf(rng.randf_range(1.5, 2.3), length - at)
		if rng.randf() < p_keep or (corner_boost and near_end):
			layer = (layer + 1) % 4
			var p0 := a + dir * at + face * (0.03 + 0.008 * layer)
			var p1 := p0 + dir * size
			var flip := rng.randf() < 0.5
			var u0 := 1.0 if flip else 0.0
			var u1 := 0.0 if flip else 1.0
			var mat := "ivy" if rng.randf() < 0.6 else "ivy2"
			var uvs := [Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0), Vector2(u0, 0)]
			s.quad(mat, p0, p1, p1 + UP * size, p0 + UP * size, face, {"occ": false, "uv": uvs})
			if corner_boost and near_end:
				var lift := UP * size * 0.7
				s.quad("ivy2", p0 + lift + face * 0.006, p1 + lift + face * 0.006, p1 + lift + UP * size, p0 + lift + UP * size, face, {"occ": false, "uv": uvs})
		at += size * rng.randf_range(0.5, 0.8)


func _hang_run(a: Vector3, b: Vector3, face: Vector3, top_fn: Callable, s_off: float, p_keep: float) -> void:
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var at := rng.randf_range(0.0, 1.0)
	var layer := 0
	while at < length - 2.0:
		var size := rng.randf_range(1.5, 2.1)
		var top := minf(top_fn.call(s_off + at + 0.3), top_fn.call(s_off + at + size - 0.3))
		if rng.randf() < p_keep and top > 2.6:
			layer = (layer + 1) % 4
			var p0 := a + dir * at + face * (0.035 + 0.008 * layer)
			var p1 := p0 + dir * size
			s.quad("mosshang", p0 + UP * (top - size + 0.12), p1 + UP * (top - size + 0.12), p1 + UP * (top + 0.12), p0 + UP * (top + 0.12), face,
					{"occ": false, "uv": [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]})
		at += size * rng.randf_range(0.6, 1.3)


func _growth() -> void:
	# Ivy on the court's four inner faces, thickest at the corners.
	_ivy_run(Vector3(-7.0, 0, -8.0), Vector3(-1.0, 0, -8.0), Vector3.BACK, 0.7, true)
	_ivy_run(Vector3(3.0, 0, -8.0), Vector3(7.0, 0, -8.0), Vector3.BACK, 0.8, true)
	_ivy_run(Vector3(-7.0, 0, -8.0), Vector3(-7.0, 0, 6.0), Vector3.RIGHT, 0.55, true)
	_ivy_run(Vector3(7.0, 0, -8.0), Vector3(7.0, 0, 0.0), Vector3.LEFT, 0.7, true)
	_ivy_run(Vector3(7.0, 0, 2.0), Vector3(7.0, 0, 6.0), Vector3.LEFT, 0.7, true)
	_ivy_run(Vector3(-7.0, 0, 6.0), Vector3(-1.9, 0, 6.0), Vector3.FORWARD, 0.6, true)
	_ivy_run(Vector3(1.9, 0, 6.0), Vector3(7.0, 0, 6.0), Vector3.FORWARD, 0.6, true)
	# Growth hanging from the wall tops.
	_hang_run(Vector3(-7.0, 0, 6.0), Vector3(7.0, 0, 6.0), Vector3.FORWARD, top_south, 0.5, 0.55)
	_hang_run(Vector3(-7.0, 0, -8.0), Vector3(7.0, 0, -8.0), Vector3.BACK, top_north, 0.5, 0.6)
	_hang_run(Vector3(-7.0, 0, -8.0), Vector3(-7.0, 0, 6.0), Vector3.RIGHT, top_west, 0.5, 0.5)
	_hang_run(Vector3(7.0, 0, -8.0), Vector3(7.0, 0, 6.0), Vector3.LEFT, top_east, 0.5, 0.5)
	# Moss creeping over the paving wherever stone meets growth: a dithered-edge overlay.
	var lift := 0.012
	for c in seam_cells:
		if rng.randf() > 0.42:
			continue
		var yaw := rng.randf() * TAU
		var r := Vector3(cos(yaw), 0, sin(yaw)) * rng.randf_range(0.8, 1.1)
		var f := Vector3(-r.z, 0, r.x)
		lift += 0.0007
		if lift > 0.03:
			lift = 0.012
		var p := c + UP * lift
		s.quad("mossblob", p - r - f, p + r - f, p + r + f, p - r + f, UP,
				{"occ": false, "n": UP, "uv": [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]})
	# Grass and fern.
	for c in moss_cells:
		var roll := rng.randf()
		var j := Vector3(rng.randf_range(-0.2, 0.2), 0, rng.randf_range(-0.2, 0.2))
		var in_court := c.z > -8.0 and absf(c.x) < 7.0
		if Vector2(c.x + 3.2, c.z - 4.3).length() < 1.9:
			continue
		if roll < (0.34 if in_court else 0.14):
			_tuft("grass", c + j, rng.randf_range(0.8, 1.1), rng.randf_range(0.85, 1.0))
		elif roll < (0.39 if in_court else 0.17):
			_tuft("fern", c + j, rng.randf_range(0.9, 1.3), rng.randf_range(0.85, 1.0))
	# Grass along the wall tops.
	for i in 26:
		var x := -6.5 + i * 0.5
		if rng.randf() < 0.5:
			_tuft("grass", Vector3(x, top_south(x + 7.5), 6.3), 0.8)
		var tn := top_north(x + 7.5)
		if tn > 0.5 and rng.randf() < 0.6:
			_tuft("grass", Vector3(x, tn, -8.3), 0.8)


func _rubble() -> void:
	# Fallen stone in the breach, and paving lifted by roots.
	for i in 14:
		var p := Vector3(rng.randf_range(-2.4, 3.6), 0, rng.randf_range(-10.2, -6.6))
		var half := Vector3(rng.randf_range(0.18, 0.42), rng.randf_range(0.1, 0.22), rng.randf_range(0.14, 0.3))
		var xf := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.25, 0.25), rng.randf() * TAU, rng.randf_range(-0.25, 0.25))), p + UP * half.y * 0.7)
		s.box_xf("rubble" if rng.randf() < 0.7 else "dressed", xf, half)
	for slab: Array in [[-4.6, 3.0, 0.14, 0.5], [-3.9, 1.9, -0.1, 1.9], [-5.0, 1.2, 0.12, 2.6]]:
		var xf := Transform3D(Basis.from_euler(Vector3(slab[2], slab[3], slab[2] * 0.6)), Vector3(slab[0], 0.07, slab[1]))
		s.box_xf("paving", xf, Vector3(0.5, 0.05, 0.36))
	# Rock where the terrace ends.
	for i in 12:
		var x := -15.0 + i * 2.7 + rng.randf_range(-0.5, 0.5)
		var half := Vector3(rng.randf_range(1.2, 2.3), rng.randf_range(0.3, 0.5), rng.randf_range(0.8, 1.5))
		var xf := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.35, 0.35), rng.randf() * TAU, rng.randf_range(-0.35, 0.35))), Vector3(x, -0.1 + rng.randf_range(0.0, 0.2), -19.6 + rng.randf_range(-0.8, 0.5)))
		if absf(x - 1.5) < 2.2:
			continue
		s.box_xf("rock", xf, half, {"top": "mosscap"})


# --- the far view ---------------------------------------------------------------------

func valley_h(x: float, z: float) -> float:
	var t := smoothstep(20.0, 46.0, -z)
	var n := vnoise(x * 0.011 + 40.0, z * 0.011) * 16.0 + vnoise(x * 0.035 + 5.0, z * 0.035 + 9.0) * 6.0
	var far := clampf((-z - 270.0) / 250.0, 0.0, 1.0)
	var side := clampf((absf(x) - 150.0) / 170.0, 0.0, 1.0)
	var hill_a := 30.0 * exp(-((x + 75.0) * (x + 75.0) + (z + 100.0) * (z + 100.0)) / 2400.0)
	var hill_b := 27.0 * exp(-((x - 90.0) * (x - 90.0) + (z + 120.0) * (z + 120.0)) / 3000.0)
	var hill_c := 22.0 * exp(-((x + 10.0) * (x + 10.0) + (z + 215.0) * (z + 215.0)) / 6000.0)
	return t * (-27.0 + n + hill_a + hill_b + hill_c + far * far * 95.0 + side * side * 60.0)


func _dome(c: Vector3, r: float, h: float) -> void:
	var shade := rng.randf_range(0.78, 1.0)
	for i in 6:
		var a0 := TAU * i / 6.0
		var a1 := TAU * (i + 1) / 6.0
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var out := (d0 + d1).normalized()
		var side_n := (out + UP * 0.5).normalized()
		var top_n := (out * 0.5 + UP).normalized()
		s.quad("canopy", c + d0 * r, c + d1 * r, c + d1 * r * 0.86 + UP * h * 0.55, c + d0 * r * 0.86 + UP * h * 0.55, side_n, {"occ": false, "tint": s.hand_lit(side_n, shade)})
		s.quad("canopy", c + d0 * r * 0.86 + UP * h * 0.55, c + d1 * r * 0.86 + UP * h * 0.55, c + d1 * r * 0.45 + UP * h * 0.92, c + d0 * r * 0.45 + UP * h * 0.92, top_n, {"occ": false, "tint": s.hand_lit(top_n, shade)})
		s.tri("canopy", c + d0 * r * 0.45 + UP * h * 0.92, c + d1 * r * 0.45 + UP * h * 0.92, c + UP * h, UP, {"occ": false, "tint": s.hand_lit(UP, shade)})


func _far() -> void:
	# The valley floor and the far ridge, as one coarse sheet of forest roof.
	var cell := 20.0
	for ix in range(-16, 16):
		for iz in range(1, 26):
			var x0 := ix * cell
			var x1 := x0 + cell
			var z0 := -iz * cell
			var z1 := z0 - cell
			var a := Vector3(x0, valley_h(x0, z0), z0)
			var b := Vector3(x1, valley_h(x1, z0), z0)
			var c := Vector3(x1, valley_h(x1, z1), z1)
			var d := Vector3(x0, valley_h(x0, z1), z1)
			var n := (b - a).cross(d - a).normalized()
			if n.y < 0.0:
				n = -n
			s.quad("rock" if iz == 1 else "canopy", a, b, c, d, UP, {"occ": false, "tint": s.hand_lit(n, 0.9)})
	# Tree crowns as real shapes, so every band of haze has a lumpy edge.
	for k in 900:
		var x := rng.randf_range(-280.0, 280.0)
		var z := rng.randf_range(-500.0, -38.0)
		if k % 3 == 0:
			x = rng.randf_range(-140.0, 150.0)
			z = rng.randf_range(-240.0, -60.0)
		var r := rng.randf_range(4.5, 8.5)
		_dome(Vector3(x, valley_h(x, z) - 1.5, z), r, r * rng.randf_range(1.0, 1.7))
	_tower(Vector3(8.0, valley_h(8.0, -135.0) - 2.0, -135.0), 62.0, 17.0, 13.5, Vector3(5.0, 0, -1.5))


func _tower(base: Vector3, height: float, w0: float, w1: float, lean: Vector3) -> void:
	# The landmark: it leans, its crown is broken, and it is real stone above the treeline.
	var rows := 10
	var turn := 0.42
	for k in rows:
		var t0 := float(k) / rows
		var t1 := float(k + 1) / rows
		var c0 := base + UP * height * t0 + lean * t0
		var c1 := base + UP * height * t1 + lean * t1
		var h0 := lerpf(w0, w1, t0) * 0.5
		var h1 := lerpf(w0, w1, t1) * 0.5
		for f in 4:
			var ang := f * PI * 0.5 + turn
			var nx := Vector3(cos(ang), 0, sin(ang))
			var tx := Vector3(-sin(ang), 0, cos(ang))
			s.quad("rubble_kept", c0 + nx * h0 - tx * h0, c0 + nx * h0 + tx * h0, c1 + nx * h1 + tx * h1, c1 + nx * h1 - tx * h1, nx, {"occ": false, "tint": s.hand_lit(nx)})
	# The broken crown: the wall stands high on one side and is gone on the other.
	var top := base + UP * height + lean
	var hw := w1 * 0.5
	var parts := 5
	for f in 4:
		var ang := f * PI * 0.5 + turn
		var nx := Vector3(cos(ang), 0, sin(ang))
		var tx := Vector3(-sin(ang), 0, cos(ang))
		for part in parts:
			var u0 := -hw + w1 * part / parts
			var u1 := u0 + w1 / parts
			var round_t := (f + (part + 0.5) / parts) / 4.0
			var keep := maxf(0.0, cos(TAU * (round_t - 0.93)))
			var extra := snappedf(pow(keep, 1.4) * 17.0 + rng.randf_range(0.0, 2.5), 1.5)
			if extra < 1.0:
				continue
			var a := top + nx * hw + tx * u0
			var b := top + nx * hw + tx * u1
			var up := UP * extra + lean * (extra / height)
			s.quad("rubble_kept", a, b, b + up, a + up, nx, {"occ": false, "tint": s.hand_lit(nx)})
			s.quad("rubble_kept", a, b, b + up, a + up, -nx, {"occ": false, "tint": s.hand_lit(-nx, 0.7)})
	# Dark openings give the tower its size.
	var dark := Color(0.2, 0.25, 0.25, Soup.UNBAKED)
	for spot: Array in [[0.5, 0, -1.5], [0.5, 0, 2.5], [0.74, 0, 0.5], [0.6, 3, 0.0], [0.8, 3, 2.0], [0.3, 0, 0.5]]:
		var t: float = spot[0]
		var ang: float = spot[1] * PI * 0.5 + turn
		var nx := Vector3(cos(ang), 0, sin(ang))
		var tx := Vector3(-sin(ang), 0, cos(ang))
		var c: Vector3 = base + UP * height * t + lean * t + nx * (lerpf(w0, w1, t) * 0.5 + 0.15) + tx * float(spot[2])
		s.quad("rubble_kept", c - tx * 0.8, c + tx * 0.8, c + tx * 0.8 + UP * 4.0, c - tx * 0.8 + UP * 4.0, nx, {"occ": false, "tint": dark})

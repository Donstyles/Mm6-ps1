# PROTOTYPE - NOT FOR PRODUCTION
# Test level: a 3x3 block of 64 m cells with the shapes a real level has, made as static
# trimesh bodies through PhysicsServer3D, each cell cut into chunks of about 2,500 triangles.
extends RefCounted

const CELL := 64.0
const N := 3
const CHUNK_TRIS := 2500
const RAMP40 := 40.0
const RAMP45 := 45.0

var front_sign := -1.0          # measured by the winding test in main.gd
var backface := true
var cell_faces := []            # [i*3+j] PackedVector3Array, ground plus features (centre cell)
var part_faces := {}            # name -> PackedVector3Array (closed boxes)
var shape_refs := []            # keep shapes alive
var bodies := []                # every body RID
var cell_of_body := {}          # RID id -> "i,j"
var chunk_count := 0
var tri_count := 0
var ground_tris := 0
var feature_tris := 0
var part_tris := 0


# ---------------------------------------------------------------- ground
## Rolling height field, flat in the middle of the centre cell where the features stand.
static func roll(x: float, z: float) -> float:
	return 3.0 * sin(x * 0.085 + 0.3) * cos(z * 0.07 + 0.5) + 1.2 * sin(z * 0.13 + x * 0.04)


static func weight(x: float, z: float) -> float:
	var d := maxf(maxf(absf(x - 96.0) - 26.0, absf(z - 96.0) - 26.0), 0.0)
	return smoothstep(0.0, 8.0, d)


static func hf(x: float, z: float) -> float:
	return roll(x, z) * weight(x, z)


## Grid of a column: columns 0 and 2 use 1.6 m quads (40 per cell), column 1 uses 3.2 m (20 per
## cell), so the seams x = 64 and x = 128 carry a T-junction at every other fine vertex.
static func col_n(col: int) -> int:
	return 20 if col == 1 else 40


## Exact coordinate of grid line k in a column (same float on both sides of a seam).
static func gcoord(cell_origin: float, k: int, n: int) -> float:
	if k == n:
		return cell_origin + CELL
	var num := 640 * k / n          # tenths of a metre: 16*k for n=40, 32*k for n=20
	return cell_origin + float(num) / 10.0


## Height of a vertex. On a seam of a fine column, every odd vertex is a T-junction: it is put
## exactly on the coarse neighbour's edge, as a welded bake leaves it.
static func vh(x: float, z: float, col: int, kz: int) -> float:
	if col != 1 and (x == 64.0 or x == 128.0) and kz % 2 == 1:
		var row := int(floor(z / CELL))
		var z0 := gcoord(row * CELL, kz - 1, 40)
		var z1 := gcoord(row * CELL, kz + 1, 40)
		return 0.5 * (hf(x, z0) + hf(x, z1))
	return hf(x, z)


## Normal (up side) of the ground triangle under (x, z), from the same triangulation.
static func facet_normal(x: float, z: float) -> Vector3:
	var col := clampi(int(floor(x / CELL)), 0, 2)
	var row := clampi(int(floor(z / CELL)), 0, 2)
	var n := col_n(col)
	var step := CELL / n
	var ix := clampi(int(floor((x - col * CELL) / step)), 0, n - 1)
	var iz := clampi(int(floor((z - row * CELL) / step)), 0, n - 1)
	var xa := gcoord(col * CELL, ix, n); var xb := gcoord(col * CELL, ix + 1, n)
	var za := gcoord(row * CELL, iz, n); var zd := gcoord(row * CELL, iz + 1, n)
	var kz0 := iz if n == 40 else iz * 2
	var kz1 := iz + 1 if n == 40 else (iz + 1) * 2
	var a := Vector3(xa, vh(xa, za, col, kz0), za)
	var b := Vector3(xb, vh(xb, za, col, kz0), za)
	var d := Vector3(xa, vh(xa, zd, col, kz1), zd)
	var e := Vector3(xb, vh(xb, zd, col, kz1), zd)
	var u := (x - xa) / (xb - xa)
	var v := (z - za) / (zd - za)
	var nn: Vector3
	if u >= v:
		nn = (b - a).cross(e - a)
	else:
		nn = (e - a).cross(d - a)
	nn = nn.normalized()
	return nn if nn.y > 0 else -nn


## Analytic gradient slope in degrees (for reporting where seams cross slopes).
static func slope_deg(x: float, z: float) -> float:
	return rad_to_deg(acos(clampf(facet_normal(x, z).y, -1.0, 1.0)))


# ---------------------------------------------------------------- triangle helpers
func tri(f: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.dot(outward) * front_sign < 0.0:
		f.append_array(PackedVector3Array([a, c, b]))
	else:
		f.append_array(PackedVector3Array([a, b, c]))


func quad(f: PackedVector3Array, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, outward: Vector3) -> void:
	tri(f, p0, p1, p2, outward)
	tri(f, p0, p2, p3, outward)


func box(f: PackedVector3Array, mn: Vector3, mx: Vector3) -> void:
	var c := [Vector3(mn.x, mn.y, mn.z), Vector3(mx.x, mn.y, mn.z), Vector3(mx.x, mn.y, mx.z), Vector3(mn.x, mn.y, mx.z),
		Vector3(mn.x, mx.y, mn.z), Vector3(mx.x, mx.y, mn.z), Vector3(mx.x, mx.y, mx.z), Vector3(mn.x, mx.y, mx.z)]
	quad(f, c[4], c[5], c[6], c[7], Vector3.UP)
	quad(f, c[0], c[1], c[2], c[3], Vector3.DOWN)
	quad(f, c[0], c[1], c[5], c[4], Vector3.BACK * -1.0)   # -z
	quad(f, c[3], c[2], c[6], c[7], Vector3(0, 0, 1))
	quad(f, c[0], c[3], c[7], c[4], Vector3(-1, 0, 0))
	quad(f, c[1], c[2], c[6], c[5], Vector3(1, 0, 0))


## Ramp prism along x from x0 to x1, rising to height hgt at x1 (up=true) or at x0 (up=false).
func ramp(f: PackedVector3Array, x0: float, x1: float, z0: float, z1: float, hgt: float, up: bool) -> void:
	var ha := 0.0 if up else hgt
	var hb := hgt if up else 0.0
	var a0 := Vector3(x0, ha, z0); var b0 := Vector3(x1, hb, z0)
	var a1 := Vector3(x0, ha, z1); var b1 := Vector3(x1, hb, z1)
	var s := (b0 - a0)
	var top_out := Vector3(-s.y, s.x, 0).normalized()
	quad(f, a0, b0, b1, a1, top_out)
	quad(f, Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z1), Vector3.DOWN)
	var tall_x := x1 if up else x0
	var out_x := 1.0 if up else -1.0
	quad(f, Vector3(tall_x, 0, z0), Vector3(tall_x, 0, z1), Vector3(tall_x, hgt, z1), Vector3(tall_x, hgt, z0), Vector3(out_x, 0, 0))
	var low_x := x0 if up else x1
	tri(f, Vector3(low_x, 0, z0), Vector3(tall_x, 0, z0), Vector3(tall_x, hgt, z0), Vector3(0, 0, -1))
	tri(f, Vector3(low_x, 0, z1), Vector3(tall_x, 0, z1), Vector3(tall_x, hgt, z1), Vector3(0, 0, 1))


# ---------------------------------------------------------------- the place
func make_ground(col: int, row: int) -> PackedVector3Array:
	var f := PackedVector3Array()
	var n := col_n(col)
	var ox := col * CELL; var oz := row * CELL
	for iz in n:
		for ix in n:
			var xa := gcoord(ox, ix, n); var xb := gcoord(ox, ix + 1, n)
			var za := gcoord(oz, iz, n); var zd := gcoord(oz, iz + 1, n)
			var kz0 := iz if n == 40 else iz * 2
			var kz1 := iz + 1 if n == 40 else (iz + 1) * 2
			var a := Vector3(xa, vh(xa, za, col, kz0), za)
			var b := Vector3(xb, vh(xb, za, col, kz0), za)
			var d := Vector3(xa, vh(xa, zd, col, kz1), zd)
			var e := Vector3(xb, vh(xb, zd, col, kz1), zd)
			tri(f, a, b, e, Vector3.UP)
			tri(f, a, e, d, Vector3.UP)
	return f


## Features of the centre cell (flat ground at y = 0 in x, z in [70, 122]).
func make_features() -> PackedVector3Array:
	var f := PackedVector3Array()
	var t40 := tan(deg_to_rad(RAMP40))
	var run40 := 2.0 / t40
	# Lane 1 (z 75..78): ramp at the slope limit up, platform, 1 m ledge, platform, ramp down.
	ramp(f, 76.0, 76.0 + run40, 75.0, 78.0, 2.0, true)
	box(f, Vector3(76.0 + run40, 0, 75.0), Vector3(80.0, 2.0, 78.0))
	box(f, Vector3(80.0, 0, 76.0), Vector3(90.0, 2.0, 77.0))
	box(f, Vector3(90.0, 0, 75.0), Vector3(94.0 - run40, 2.0, 78.0))
	ramp(f, 94.0 - run40, 94.0, 75.0, 78.0, 2.0, false)
	# Lane 2 (z 81..84): ramp just over the limit (45 deg), platform.
	ramp(f, 76.0, 78.0, 81.0, 84.0, 2.0, true)
	box(f, Vector3(78.0, 0, 81.0), Vector3(80.0, 2.0, 84.0))
	# Lane 3 (z 87..90): stairs of 0.4 m risers, 0.5 m treads, up to a landing and down.
	for k in range(1, 6):
		box(f, Vector3(76.0 + 0.5 * (k - 1), 0, 87.0), Vector3(76.0 + 0.5 * k, 0.4 * k, 90.0))
	box(f, Vector3(78.5, 0, 87.0), Vector3(81.0, 2.0, 90.0))
	for k in range(1, 5):
		box(f, Vector3(81.0 + 0.5 * (k - 1), 0, 87.0), Vector3(81.0 + 0.5 * k, 2.0 - 0.4 * k, 90.0))
	# Lane 4 (z 93..96): stairs of 0.5 m risers (just over step_height).
	for k in range(1, 5):
		box(f, Vector3(76.0 + 0.5 * (k - 1), 0, 93.0), Vector3(76.0 + 0.5 * k, 0.5 * k, 96.0))
	box(f, Vector3(78.0, 0, 93.0), Vector3(80.0, 2.0, 96.0))
	# Wall at x 100..100.3, z 72..120, 3 m high, with a 1.0 m gap at z 99.5..100.5 and a door gap
	# at z 109.5..110.5 (the door is a part).
	box(f, Vector3(100.0, 0, 72.0), Vector3(100.3, 3.0, 99.5))
	box(f, Vector3(100.0, 0, 100.5), Vector3(100.3, 3.0, 109.5))
	box(f, Vector3(100.0, 0, 110.5), Vector3(100.3, 3.0, 120.0))
	return f


func build_geometry() -> void:
	cell_faces.clear()
	for i in N:
		for j in N:
			var f := make_ground(i, j)
			ground_tris += f.size() / 3
			if i == 1 and j == 1:
				var ft := make_features()
				feature_tris = ft.size() / 3
				f.append_array(ft)
			cell_faces.append(f)
	var door := PackedVector3Array()
	box(door, Vector3(100.05, 0, 109.4), Vector3(100.25, 2.5, 110.6))
	var lift := PackedVector3Array()
	box(lift, Vector3(108.0, 0, 99.0), Vector3(110.0, 0.2, 101.0))
	part_faces = {"door": door, "lift": lift}
	part_tris = (door.size() + lift.size()) / 3
	tri_count = ground_tris + feature_tris + part_tris


func _body(space: RID, faces: PackedVector3Array, tag: String) -> RID:
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = backface
	s.set_faces(faces)
	shape_refs.append(s)
	var b := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_collision_layer(b, 1)
	PhysicsServer3D.body_set_collision_mask(b, 0)
	PhysicsServer3D.body_add_shape(b, s.get_rid())
	PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D())
	PhysicsServer3D.body_set_space(b, space)
	bodies.append(b)
	cell_of_body[b.get_id()] = tag
	return b


## Cells cut into chunks of at most CHUNK_TRIS triangles (by triangle order: strips of rows),
## each chunk its own server static body, shape first; parts one body each.
func build_bodies(space: RID) -> void:
	for idx in cell_faces.size():
		var f: PackedVector3Array = cell_faces[idx]
		var ntri := f.size() / 3
		var nch := ceili(float(ntri) / CHUNK_TRIS)
		var per := ceili(float(ntri) / nch)
		for c in nch:
			var a := c * per
			var b := mini(ntri, (c + 1) * per)
			_body(space, f.slice(a * 3, b * 3), "%d,%d" % [idx / 3, idx % 3])
			chunk_count += 1
	for k in part_faces:
		_body(space, part_faces[k], "part:" + k)


## Faces for navigation baking of cell (i, j): the cell and its neighbours (the bake's AABB trims).
func nav_faces(i: int, j: int) -> PackedVector3Array:
	var f := PackedVector3Array()
	for di in [-1, 0, 1]:
		for dj in [-1, 0, 1]:
			var a: int = i + di; var b: int = j + dj
			if a >= 0 and a < N and b >= 0 and b < N:
				f.append_array(cell_faces[a * 3 + b])
	return f

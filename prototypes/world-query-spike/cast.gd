# PROTOTYPE - NOT FOR PRODUCTION
# Q7: shape casts (cast_motion, get_rest_info, collide_shape) against trimesh
# level pieces. Everything runs in one _process call on frame 3.
extends Node3D

const Lib = preload("res://lib.gd")

var front_sign := 1.0
var shapes := {}
var frame := 0
var st: PhysicsDirectSpaceState3D


func _ready() -> void:
	var cyl := CylinderShape3D.new(); cyl.radius = 0.4; cyl.height = 1.8
	var cap := CapsuleShape3D.new(); cap.radius = 0.4; cap.height = 1.8
	var bx := Lib.box(Vector3(0.8, 1.8, 0.8))
	shapes = {"cylinder r0.4 h1.8": cyl, "capsule r0.4 h1.8": cap, "box 0.8x1.8x0.8": bx}
	# winding test: one single-sided triangle whose (b-a)x(c-a) normal points down
	var f := PackedVector3Array([Vector3(100, 0, 0), Vector3(101, 0, 0), Vector3(100, 0, 1)])
	add_body(f)


func add_body(f: PackedVector3Array, backface := false) -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = Lib.trimesh(f, backface)
	b.add_child(cs)
	add_child(b)


func build_level() -> void:
	var up := Vector3.UP
	# floor: four 20 m x 20 m cells (separate bodies, as the game's cells would be), 0.5 m quads
	var tri := 0
	for cx in [-20.0, 0.0]:
		for cz in [-20.0, 0.0]:
			var f := PackedVector3Array()
			Lib.add_rect(f, Vector3(cx, 0, cz), Vector3(20, 0, 0), Vector3(0, 0, 20), 40, 40, up, front_sign)
			tri += f.size() / 3
			add_body(f)
	# wall at x=5, z in [-15,-5], facing -x
	var w := PackedVector3Array()
	Lib.add_rect(w, Vector3(5, 0, -15), Vector3(0, 0, 10), Vector3(0, 3, 0), 20, 6, Vector3(-1, 0, 0), front_sign)
	add_body(w)
	# step block x in [5,9], z in [5,15], 0.3 m high
	var s := PackedVector3Array()
	Lib.add_rect(s, Vector3(5, 0.3, 5), Vector3(4, 0, 0), Vector3(0, 0, 10), 8, 20, up, front_sign)
	Lib.add_rect(s, Vector3(5, 0, 5), Vector3(0, 0, 10), Vector3(0, 0.3, 0), 20, 1, Vector3(-1, 0, 0), front_sign)
	Lib.add_rect(s, Vector3(9, 0, 5), Vector3(0, 0, 10), Vector3(0, 0.3, 0), 20, 1, Vector3(1, 0, 0), front_sign)
	Lib.add_rect(s, Vector3(5, 0, 5), Vector3(4, 0, 0), Vector3(0, 0.3, 0), 8, 1, Vector3(0, 0, -1), front_sign)
	Lib.add_rect(s, Vector3(5, 0, 15), Vector3(4, 0, 0), Vector3(0, 0.3, 0), 8, 1, Vector3(0, 0, 1), front_sign)
	add_body(s)
	# inner corner: wall x=-10 (z in [-18,-8]) facing +x, wall z=-18 (x in [-10,0]) facing +z
	var c := PackedVector3Array()
	Lib.add_rect(c, Vector3(-10, 0, -18), Vector3(0, 0, 10), Vector3(0, 3, 0), 20, 6, Vector3(1, 0, 0), front_sign)
	Lib.add_rect(c, Vector3(-10, 0, -18), Vector3(10, 0, 0), Vector3(0, 3, 0), 20, 6, Vector3(0, 0, 1), front_sign)
	add_body(c)
	print("CAST|floor triangles=", tri, " in 4 cell bodies; front_sign=", front_sign)


func _process(_d: float) -> void:
	frame += 1
	st = get_world_3d().direct_space_state
	if frame == 2:
		var hit := Lib.ray_hit(st, Vector3(100.3, 0, 0.3))
		# ray comes from +y; the triangle's cross-product normal points -y
		front_sign = -1.0 if hit else 1.0
		print("CAST|winding test: ray from above hits down-normal triangle=", hit)
		build_level()
	elif frame == 4:
		run_cases()
		run_slides()
		print("DONE")
		get_tree().quit()


func q(shape: Shape3D, center: Vector3, motion := Vector3.ZERO, margin := 0.0) -> PhysicsShapeQueryParameters3D:
	var p := PhysicsShapeQueryParameters3D.new()
	p.shape = shape
	p.transform = Transform3D(Basis(), center)
	p.motion = motion
	p.margin = margin
	p.collision_mask = 1
	return p


func v3(v: Vector3) -> String:
	return "(%.2f,%.2f,%.2f)" % [v.x, v.y, v.z]


## One sweep: fractions, plus the normal from get_rest_info at the unsafe
## transform and at the safe transform with a 0.02 margin, and the number of
## contact pairs collide_shape reports at the unsafe transform.
func sweep(shape: Shape3D, center: Vector3, motion: Vector3) -> Dictionary:
	var r := st.cast_motion(q(shape, center, motion))
	var d := {"safe": r[0], "unsafe": r[1], "n_unsafe": "-", "n_safe": "-", "pairs": 0, "point": "-"}
	if r[1] < 1.0:
		var at_unsafe := center + motion * r[1]
		var ri := st.get_rest_info(q(shape, at_unsafe))
		if not ri.is_empty():
			d.n_unsafe = v3(ri.normal); d.point = v3(ri.point)
		else:
			d.n_unsafe = "empty"
		var ri2 := st.get_rest_info(q(shape, center + motion * r[0], Vector3.ZERO, 0.02))
		d.n_safe = v3(ri2.normal) if not ri2.is_empty() else "empty"
		d.pairs = st.collide_shape(q(shape, at_unsafe), 16).size() / 2
	# overlap at the start transform (cast_motion does not report a start overlap)
	d.start_overlap = st.intersect_shape(q(shape, center), 4).size()
	return d


func run_cases() -> void:
	var h := 0.9
	var cases := [
		# name, center (for a shape of half height 0.9), motion, expected
		["drop onto floor from 0.5 m", Vector3(-5, h + 0.5, -2.5), Vector3(0, -1, 0), "safe ~0.5, n (0,1,0)"],
		["drop onto floor, centre over a cell seam x=0,z=0", Vector3(0, h + 0.5, 0), Vector3(0, -1, 0), "safe ~0.5, n (0,1,0)"],
		["into wall (front) from 1.6 m", Vector3(3, h + 0.01, -10), Vector3(2, 0, 0), "safe ~0.8 (centre stops 0.4 short), n (-1,0,0)"],
		["into wall (back face) from the far side", Vector3(7, h + 0.01, -10), Vector3(-2, 0, 0), "single-sided: passes, 1.0"],
		["into wall, 100 m motion (tunnelling)", Vector3(0, h + 0.01, -10), Vector3(100, 0, 0), "safe ~0.046"],
		["start overlapping the wall", Vector3(5, h + 0.01, -10), Vector3(1, 0, 0), "0/0 or passes"],
		["into step side (0.3 m), bottom 0.01 above floor", Vector3(3, h + 0.01, 10), Vector3(2, 0, 0), "safe ~0.8, n (-1,0,0)"],
		["over step edge, bottom 5 mm above step top", Vector3(4, h + 0.305, 10), Vector3(2, 0, 0), "1.0 (no hit)"],
		["along step top 5 mm above, off the far edge", Vector3(6, h + 0.305, 10), Vector3(4, 0, 0), "1.0"],
		["drop half over the step edge", Vector3(5, h + 0.7, 10), Vector3(0, -1, 0), "safe ~0.4 (lands on top), n up"],
		["into inner corner, diagonal", Vector3(-8, h + 0.01, -16), Vector3(-2, 0, -2), "safe ~0.8"],
		["along wall, 1 cm off it (graze)", Vector3(-9.59, h + 0.01, -10), Vector3(0, 0, -5), "1.0 (no hit)"],
	]
	for sname in shapes:
		var sh: Shape3D = shapes[sname]
		for c in cases:
			var d := sweep(sh, c[1], c[2])
			print("CASE|%s|%s|safe=%.4f|unsafe=%.4f|n_unsafe=%s|n_safe_margin=%s|pairs=%d|point=%s|start_overlap_bodies=%d|expect=%s" % [
				sname, c[0], d.safe, d.unsafe, d.n_unsafe, d.n_safe, d.pairs, d.point, d.start_overlap, c[3]])


func run_slides() -> void:
	var paths := [
		["x -19..1 at z=-2.5 (crosses cell seam x=0)", Vector3(-19, 0, -2.5), Vector3(1, 0, 0)],
		["x -19..1 along cell seam z=0", Vector3(-19, 0, 0.0), Vector3(1, 0, 0)],
		["diagonal (1,0,0.1) from (-19,-4)", Vector3(-19, 0, -4), Vector3(1, 0, 0.1).normalized()],
	]
	for sname in shapes:
		var sh: Shape3D = shapes[sname]
		for clr in [0.0, 0.001, 0.01, 0.04]:
			for p in paths:
				var under := []
				for i in 250:
					var c: Vector3 = p[1] + p[2] * (0.08 * i) + Vector3(0, 0.9 + clr, 0)
					var d := sweep(sh, c, p[2] * 0.08)
					if d.safe < 1.0:
						under.append("i%d x=%.2f safe=%.3f unsafe=%.3f n=%s" % [i, c.x, d.safe, d.unsafe, d.n_unsafe])
				var shown := under.slice(0, 6)
				print("SLIDE|%s|clearance=%.3f|%s|steps_under_1=%d/250|%s" % [sname, clr, p[0], under.size(), " ; ".join(shown)])

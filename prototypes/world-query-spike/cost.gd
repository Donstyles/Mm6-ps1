# PROTOTYPE - NOT FOR PRODUCTION
# Q8: cost of queries from _process. 10,000 queries per run, 5 runs, median of
# the per-run mean. Each batch runs in its own _process call.
extends Node3D

const Lib = preload("res://lib.gd")
const N := 10000
const RUNS := 5

var frame := 0
var jobs: Array = []
var body: StaticBody3D
var smalls: Array = []
var cyl: CylinderShape3D
var sph: SphereShape3D
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	cyl = CylinderShape3D.new(); cyl.radius = 0.4; cyl.height = 1.8
	sph = SphereShape3D.new(); sph.radius = 10.0
	jobs.append(["base", 0])
	for n in [32, 100, 224]:
		jobs.append(["mesh", n])
		jobs.append(["ray", n])
		jobs.append(["cast", n])
		if n == 100:
			jobs.append(["castcap", n])
			jobs.append(["castbox", n])
		jobs.append(["unmesh", n])
	for k in [0, 50, 200]:
		jobs.append(["smalls", k])
		jobs.append(["sphere", k])
		jobs.append(["unsmalls", k])


func _process(_d: float) -> void:
	frame += 1
	if frame < 3 or frame % 3 != 0:
		return   # leave two frames (and ticks) between jobs
	if jobs.is_empty():
		print("DONE")
		get_tree().quit()
		return
	var j: Array = jobs.pop_front()
	var st := get_world_3d().direct_space_state
	match j[0]:
		"mesh":
			var f := Lib.grid_faces(Vector3.ZERO, 20.0, j[1], 0.15)
			body = Lib.node_body(self, StaticBody3D.new(), Lib.trimesh(f), Vector3.ZERO, "shape_first")
			print("COSTMESH|cells=%d|triangles=%d" % [j[1], f.size() / 3])
		"unmesh":
			body.free()
		"base":
			report("baseline: GDScript loop with rng and params, no query", time_runs(func() -> int: return baseline()))
		"ray":
			report("ray vs trimesh %d tris" % (2 * j[1] * j[1]), time_runs(func() -> int: return rays(st)))
		"cast":
			report("cylinder cast_motion vs trimesh %d tris" % (2 * j[1] * j[1]), time_runs(func() -> int: return casts(st, cyl)))
		"castcap":
			var cap := CapsuleShape3D.new(); cap.radius = 0.4; cap.height = 1.8
			report("capsule cast_motion vs trimesh %d tris" % (2 * j[1] * j[1]), time_runs(func() -> int: return casts(st, cap)))
		"castbox":
			var bx := Lib.box(Vector3(0.8, 1.8, 0.8))
			report("box cast_motion vs trimesh %d tris" % (2 * j[1] * j[1]), time_runs(func() -> int: return casts(st, bx)))
		"smalls":
			rng.seed = 7
			var bx := Lib.box(Vector3(0.5, 0.5, 0.5))
			for i in j[1]:
				var p := Vector3(rng.randf_range(-12, 12), rng.randf_range(-2, 2), rng.randf_range(-12, 12))
				smalls.append(Lib.node_body(self, StaticBody3D.new(), bx, p, "shape_first"))
		"unsmalls":
			for s in smalls:
				s.free()
			smalls.clear()
		"sphere":
			var p := PhysicsShapeQueryParameters3D.new()
			p.shape = sph
			p.transform = Transform3D()
			var found := st.intersect_shape(p, 512).size()
			report("intersect_shape sphere r10 with %d small bodies about (finds %d)" % [j[1], found],
				time_runs(func() -> int: return spheres(st, p)))


func time_runs(f: Callable) -> Array:
	var per := []
	var hits := 0
	for r in RUNS:
		var t0 := Time.get_ticks_usec()
		hits = f.call()
		per.append(float(Time.get_ticks_usec() - t0) / N)
	per.sort()
	return [per[RUNS / 2], per[0], per[-1], hits]


func report(name: String, r: Array) -> void:
	print("COST|%s|median_us=%.3f|min_us=%.3f|max_us=%.3f|hits_in_last_run=%d/%d" % [name, r[0], r[1], r[2], r[3], N])


func rays(st: PhysicsDirectSpaceState3D) -> int:
	rng.seed = 1
	var hits := 0
	var q := PhysicsRayQueryParameters3D.new()
	for i in N:
		var x := rng.randf_range(-9.5, 9.5)
		var z := rng.randf_range(-9.5, 9.5)
		q.from = Vector3(x, 3, z)
		q.to = Vector3(x + 1, -3, z + 0.5)
		if not st.intersect_ray(q).is_empty():
			hits += 1
	return hits


func casts(st: PhysicsDirectSpaceState3D, shape: Shape3D) -> int:
	rng.seed = 2
	var hits := 0
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.motion = Vector3(0.3, -0.6, 0.2)
	for i in N:
		var x := rng.randf_range(-8, 8)
		var z := rng.randf_range(-8, 8)
		q.transform = Transform3D(Basis(), Vector3(x, 0.9 + 0.3, z))
		var r := st.cast_motion(q)
		if r[1] < 1.0:
			hits += 1
	return hits


func spheres(st: PhysicsDirectSpaceState3D, p: PhysicsShapeQueryParameters3D) -> int:
	var c := 0
	for i in N:
		c = st.intersect_shape(p, 512).size()
	return c


func baseline() -> int:
	rng.seed = 1
	var q := PhysicsRayQueryParameters3D.new()
	var c := 0
	for i in N:
		var x := rng.randf_range(-9.5, 9.5)
		var z := rng.randf_range(-9.5, 9.5)
		q.from = Vector3(x, 3, z)
		q.to = Vector3(x + 1, -3, z + 0.5)
		c += 1
	return c

# PROTOTYPE - NOT FOR PRODUCTION
# Threaded load spike runner: frame clock, helpers, and suites q1 (progress), q2 (frame cost),
# q3 (sliced order) and q4 (unload). q5, q6 and q7 live in fail.gd, nav.gd and place.gd.
# Run: timeout 600 godot --headless --path . -s res://main.gd -- --suite=q1 [--paced]
#   --paced sets Engine.max_fps = 60 (real 60 frames a second); without it run with
#   --fixed-fps 60 so each frame is as long as its work.
extends SceneTree

const D := "res://data/"
const REPS := 5

var frame := 0
var frame_t: PackedInt64Array = []   # Time.get_ticks_usec() at the start of each frame's _process
var args := {}
var place_root: Node3D
var space: RID
var nav_map: RID

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	if args.has("paced"):
		Engine.max_fps = 60
	place_root = Node3D.new()
	place_root.name = "PlaceRoot"
	root.add_child(place_root)
	print("ENGINE|", Engine.get_version_info().string, "|physics=",
		ProjectSettings.get_setting("physics/3d/physics_engine"), "|separate_thread=",
		ProjectSettings.get_setting("physics/3d/run_on_separate_thread"), "|map_async=",
		ProjectSettings.get_setting("navigation/world/map_use_async_iterations"), "|region_async=",
		ProjectSettings.get_setting("navigation/world/region_use_async_iterations"), "|max_fps=",
		Engine.max_fps, "|cpus=", OS.get_processor_count(), "|suite=", args.get("suite", ""))
	_run.call_deferred()

func _process(_delta: float) -> bool:
	frame += 1
	frame_t.append(Time.get_ticks_usec())
	return false

func _run() -> void:
	await process_frame
	await process_frame
	space = root.get_world_3d().space
	nav_map = root.get_world_3d().navigation_map
	var s: String = args.get("suite", "q1")
	match s:
		"data": await _data_check()
		"q1": await q1()
		"q1b": await q1b()
		"q2": await q2()
		"q3": await q3()
		"q4": await q4()
		"q5": await (load("res://fail.gd").new() as RefCounted).run(self)
		"q6": await (load("res://nav.gd").new() as RefCounted).run(self)
		"q7": await (load("res://place.gd").new() as RefCounted).run(self)
	print("DONE|suite=", s, "|frames=", frame)
	quit()

# ---------- helpers ----------

static func us() -> int:
	return Time.get_ticks_usec()

static func med(a: Array) -> float:
	if a.is_empty():
		return -1.0
	var b := a.duplicate()
	b.sort()
	return float(b[b.size() / 2]) if b.size() % 2 == 1 else (b[b.size() / 2 - 1] + b[b.size() / 2]) / 2.0

static func worst(a: Array) -> float:
	return -1.0 if a.is_empty() else float(a.max())

func stat(tag: String, vals: Array, unit := "ms") -> void:
	var shown := vals.map(func(v): return snappedf(v, 0.01))
	print("STAT|", tag, "|median=", snappedf(med(vals), 0.01), unit, "|worst=",
		snappedf(worst(vals), 0.01), unit, "|n=", vals.size(), "|", shown)

# Longest interval between frame starts for frames (from, to]; an interval is the whole of the
# previous frame: our work, the engine's work and, when paced, the wait.
func worst_interval_ms(from_f: int, to_f: int) -> float:
	var w := 0.0
	for f in range(maxi(from_f + 1, 2), mini(to_f, frame) + 1):
		w = maxf(w, (frame_t[f - 1] - frame_t[f - 2]) / 1000.0)
	return w

func ray_hits(origin: Vector3, rid: RID) -> bool:
	var ds := PhysicsServer3D.space_get_direct_state(space)
	var q := PhysicsRayQueryParameters3D.create(origin + Vector3(0, 10, 0), origin + Vector3(0, -10, 0))
	var r := ds.intersect_ray(q)
	return not r.is_empty() and r.get("rid", RID()) == rid

static func cell_origin(name: String) -> Vector3:
	if name == "large":
		return Vector3(200, 0, 0)
	var p := name.split("_")
	return Vector3(int(p[1]) * 32.0, 0, int(p[2]) * 32.0)

static func cell_size(name: String) -> float:
	return 64.0 if name == "large" else 32.0

# Polls until every path is no longer IN_PROGRESS, one poll per frame. Returns frames waited.
func wait_loaded(paths: Array) -> int:
	var f0 := frame
	while true:
		var busy := false
		for p in paths:
			if ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				busy = true
		if not busy:
			return frame - f0
		await process_frame
	return -1

func wait_uncached(paths: Array) -> void:
	for i in 10:
		var any := false
		for p in paths:
			if ResourceLoader.has_cached(p):
				any = true
		if not any:
			return
		await process_frame
	print("WARN|still cached|", paths)

# ---------- data check ----------

func _data_check() -> void:
	var m := ResourceLoader.load(D + "c_0_0/mesh.res") as ArrayMesh
	var arr := m.surface_get_arrays(0)
	var fmt := m.surface_get_format(0)
	print("DATA|mesh surfaces=", m.get_surface_count(), "|verts0=", (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(),
		"|custom0_floats=", (arr[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array).size() if arr[Mesh.ARRAY_CUSTOM0] != null else -1,
		"|custom0_fmt=", (fmt >> Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) & Mesh.ARRAY_FORMAT_CUSTOM_MASK,
		"|has_normal=", (fmt & Mesh.ARRAY_FORMAT_NORMAL) != 0, "|has_color=", (fmt & Mesh.ARRAY_FORMAT_COLOR) != 0,
		"|has_uv=", (fmt & Mesh.ARRAY_FORMAT_TEX_UV) != 0)
	var t := ResourceLoader.load(D + "c_0_0/tex_0.res") as ImageTexture
	print("DATA|texture class=", t.get_class(), "|size=", t.get_size(), "|format=", t.get_image().get_format(),
		"|compressed=", t.get_image().is_compressed())
	var s := ResourceLoader.load(D + "c_0_0/collision.res") as ConcavePolygonShape3D
	print("DATA|shape faces/3=", s.get_faces().size() / 3, "|backface=", s.backface_collision)
	var n := ResourceLoader.load(D + "c_0_0/nav.res") as NavigationMesh
	print("DATA|nav polys=", n.get_polygon_count(), "|verts=", n.vertices.size())
	print("DATA|deps cell.scn=", ResourceLoader.get_dependencies(D + "c_0_0/cell.scn"))
	print("DATA|deps full.scn=", ResourceLoader.get_dependencies(D + "c_0_0/full.scn"))
	var large := ResourceLoader.load(D + "large/collision.res") as ConcavePolygonShape3D
	print("DATA|large shape faces/3=", large.get_faces().size() / 3)

# ---------- Q1: progress ----------

func q1() -> void:
	var targets := ["c_1_1/cell.scn", "c_1_1/full.scn", "c_1_1/mesh.res", "c_1_1/collision.res",
		"c_1_1/nav.res", "c_1_1/tex_0.res", "large/cell.scn", "large/full.scn"]
	for t in targets:
		for sub in [false, true]:
			var totals := []
			var frames := []
			var steps := []
			for rep in REPS:
				var p: String = D + t
				await wait_uncached([p])
				var t0 := us()
				var f0 := frame
				var err := ResourceLoader.load_threaded_request(p, "", sub)
				var seq: Array[String] = []
				var last := -2.0
				var poll_worst := 0
				var mono := true
				while true:
					var pr := []
					var tp := us()
					var st := ResourceLoader.load_threaded_get_status(p, pr)
					poll_worst = maxi(poll_worst, us() - tp)
					var prog: float = pr[0] if pr.size() > 0 else -1.0
					if prog < last:
						mono = false
					if prog != last:
						seq.append("f%d@%.1fms=%.3f" % [frame - f0, (us() - t0) / 1000.0, prog])
						last = prog
					if st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
						break
					await process_frame
				var tg := us()
				var res := ResourceLoader.load_threaded_get(p)
				var get_us := us() - tg
				totals.append((tg - t0) / 1000.0)
				frames.append(frame - f0)
				steps.append(seq.size())
				print("Q1|", t, "|sub=", sub, "|rep=", rep, "|req_err=", err, "|frames=", frame - f0,
					"|ms=", snappedf((tg - t0) / 1000.0, 0.01), "|get_us=", get_us, "|poll_worst_us=", poll_worst,
					"|monotonic=", mono, "|class=", res.get_class() if res else "null", "|progress=", seq)
				res = null
				await process_frame
			stat("Q1|%s|sub=%s|load_ms" % [t, sub], totals)
			stat("Q1|%s|sub=%s|frames" % [t, sub], frames, "")
			stat("Q1|%s|sub=%s|distinct_progress_values" % [t, sub], steps, "")

# Q1b: progress sampled in a tight loop on the main thread (measurement only, it blocks the frame),
# to see whether progress has any steps between 0 and 1, and how long the thread really takes.
# Also: whether dependencies stay cached after a sub-threaded load is collected and dropped.
func q1b() -> void:
	var targets := ["c_1_1/cell.scn", "c_1_1/full.scn", "c_1_1/mesh.res", "c_1_1/collision.res",
		"c_1_1/nav.res", "c_1_1/tex_0.res", "large/cell.scn", "large/full.scn", "place_all.scn"]
	for t in targets:
		for sub in [false, true]:
			var totals := []
			for rep in REPS:
				var p: String = D + t
				await wait_uncached([p])
				var t0 := us()
				ResourceLoader.load_threaded_request(p, "", sub)
				var seq: Array[String] = []
				var last := -2.0
				var polls := 0
				while true:
					var pr := []
					var st := ResourceLoader.load_threaded_get_status(p, pr)
					polls += 1
					var prog: float = pr[0] if pr.size() > 0 else -1.0
					if prog != last:
						seq.append("%.2fms=%.3f" % [(us() - t0) / 1000.0, prog])
						last = prog
					if st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
						break
					OS.delay_usec(50)
				var total := (us() - t0) / 1000.0
				totals.append(total)
				var res := ResourceLoader.load_threaded_get(p)
				print("Q1B|", t, "|sub=", sub, "|rep=", rep, "|thread_ms=", snappedf(total, 0.01), "|polls=", polls,
					"|progress=", seq)
				res = null
				await process_frame
				await process_frame
				var deps_cached := []
				for dep in ResourceLoader.get_dependencies(p):
					var dp := dep.get_slice("::", 2) if dep.contains("::") else dep
					deps_cached.append(ResourceLoader.has_cached(dp))
				print("Q1B|", t, "|sub=", sub, "|rep=", rep, "|after drop: cached=", ResourceLoader.has_cached(p),
					"|deps_cached=", deps_cached)
			stat("Q1B|%s|sub=%s|thread_ms" % [t, sub], totals)

# ---------- Q2: where the time goes when one cell arrives ----------

func q2() -> void:
	for cell in ["c_1_1", "large"]:
		for variant in ["node", "server"]:
			var rows := {}
			for rep in REPS:
				var r: Dictionary
				if variant == "node":
					r = await _q2_node(cell)
				else:
					r = await _q2_server(cell)
				for k in r:
					if not rows.has(k):
						rows[k] = []
					rows[k].append(r[k])
			for k in rows:
				if k == "hit":
					print("Q2|", cell, "|", variant, "|probe_hit=", rows[k])
				else:
					stat("Q2|%s|%s|%s" % [cell, variant, k], rows[k])
	for cell in ["c_1_1", "large"]:
		var rows := {}
		for rep in REPS:
			var r: Dictionary = await _q2_build(cell)
			for k in r:
				if not rows.has(k):
					rows[k] = []
				rows[k].append(r[k])
		for k in rows:
			stat("Q2|%s|build|%s" % [cell, k], rows[k])

# Packed scene with a StaticBody3D and a NavigationRegion3D, all in the frame it is loaded.
func _q2_node(cell: String) -> Dictionary:
	var p := D + cell + "/full.scn"
	await wait_uncached([p])
	var f0 := frame
	var r := {}
	var t := us()
	ResourceLoader.load_threaded_request(p)
	r["request"] = (us() - t) / 1000.0
	await wait_loaded([p])
	var fl := frame
	t = us()
	var ps := ResourceLoader.load_threaded_get(p) as PackedScene
	r["get"] = (us() - t) / 1000.0
	t = us()
	var inst := ps.instantiate() as Node3D
	r["instantiate"] = (us() - t) / 1000.0
	inst.position = cell_origin(cell)
	t = us()
	place_root.add_child(inst)
	r["add_child"] = (us() - t) / 1000.0
	var body := inst.get_node("Body") as StaticBody3D
	t = us()
	r["hit"] = ray_hits(cell_origin(cell) + Vector3(5, 0, 5), body.get_rid())
	r["first_ray"] = (us() - t) / 1000.0
	r["frame_work"] = r["get"] + r["instantiate"] + r["add_child"] + r["first_ray"]
	r["load_wall"] = (frame_t[fl - 1] - frame_t[f0 - 1]) / 1000.0
	await process_frame
	await process_frame
	r["worst_interval_while_loading"] = worst_interval_ms(f0, fl)
	r["interval_after_arrival_frame"] = worst_interval_ms(fl, fl + 1)
	t = us()
	place_root.remove_child(inst)
	inst.free()
	r["unload"] = (us() - t) / 1000.0
	ps = null
	return r

# ADR-0001 form: cell.scn (meshes) + collision.res, the body made through PhysicsServer3D.
func _q2_server(cell: String) -> Dictionary:
	var ps_path := D + cell + "/cell.scn"
	var col_path := D + cell + "/collision.res"
	await wait_uncached([ps_path, col_path])
	var f0 := frame
	var r := {}
	ResourceLoader.load_threaded_request(ps_path)
	ResourceLoader.load_threaded_request(col_path)
	await wait_loaded([ps_path, col_path])
	var fl := frame
	var t := us()
	var shape := ResourceLoader.load_threaded_get(col_path) as ConcavePolygonShape3D
	r["get_shape"] = (us() - t) / 1000.0
	t = us()
	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis(), cell_origin(cell)))
	r["body_create_add_shape"] = (us() - t) / 1000.0
	t = us()
	PhysicsServer3D.body_set_space(body, space)
	r["body_set_space"] = (us() - t) / 1000.0
	t = us()
	r["hit"] = ray_hits(cell_origin(cell) + Vector3(5, 0, 5), body)
	r["first_ray"] = (us() - t) / 1000.0
	t = us()
	var ps := ResourceLoader.load_threaded_get(ps_path) as PackedScene
	r["get_scene"] = (us() - t) / 1000.0
	t = us()
	var inst := ps.instantiate() as Node3D
	r["instantiate"] = (us() - t) / 1000.0
	inst.position = cell_origin(cell)
	t = us()
	place_root.add_child(inst)
	r["add_child"] = (us() - t) / 1000.0
	r["frame_work"] = r["get_shape"] + r["body_create_add_shape"] + r["body_set_space"] + r["first_ray"] \
		+ r["get_scene"] + r["instantiate"] + r["add_child"]
	r["load_wall"] = (frame_t[fl - 1] - frame_t[f0 - 1]) / 1000.0
	await process_frame
	await process_frame
	r["worst_interval_while_loading"] = worst_interval_ms(f0, fl)
	r["interval_after_arrival_frame"] = worst_interval_ms(fl, fl + 1)
	t = us()
	PhysicsServer3D.body_set_collision_layer(body, 0)
	PhysicsServer3D.free_rid(body)
	place_root.remove_child(inst)
	inst.free()
	r["unload"] = (us() - t) / 1000.0
	return r

# Where the Jolt trimesh is built: shape loaded on the loader thread, then each step timed apart.
func _q2_build(cell: String) -> Dictionary:
	var col_path := D + cell + "/collision.res"
	await wait_uncached([col_path])
	ResourceLoader.load_threaded_request(col_path)
	await wait_loaded([col_path])
	var shape := ResourceLoader.load_threaded_get(col_path) as ConcavePolygonShape3D
	var r := {}
	var xf := Transform3D(Basis(), cell_origin(cell))
	# 1. body without a space: create, add shape
	var t := us()
	var b1 := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b1, PhysicsServer3D.BODY_MODE_STATIC)
	r["b1_create"] = (us() - t) / 1000.0
	t = us()
	PhysicsServer3D.body_add_shape(b1, shape.get_rid())
	r["b1_add_shape_no_space"] = (us() - t) / 1000.0
	t = us()
	PhysicsServer3D.body_set_state(b1, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
	r["b1_set_transform"] = (us() - t) / 1000.0
	await process_frame
	t = us()
	PhysicsServer3D.body_set_space(b1, space)
	r["b1_set_space_next_frame"] = (us() - t) / 1000.0
	t = us()
	var hit1 := ray_hits(cell_origin(cell) + Vector3(5, 0, 5), b1)
	r["b1_first_ray"] = (us() - t) / 1000.0
	t = us()
	ray_hits(cell_origin(cell) + Vector3(6, 0, 6), b1)
	r["b1_second_ray"] = (us() - t) / 1000.0
	# 2. a second body on the same shape resource, after the first was built
	t = us()
	var b2 := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b2, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(b2, shape.get_rid())
	PhysicsServer3D.body_set_state(b2, PhysicsServer3D.BODY_STATE_TRANSFORM, xf.translated(Vector3(0, 100, 0)))
	PhysicsServer3D.body_set_space(b2, space)
	r["b2_same_shape_all_steps"] = (us() - t) / 1000.0
	PhysicsServer3D.free_rid(b1)
	PhysicsServer3D.free_rid(b2)
	# 3. a scratch space that is never activated: build there, then move the body to the world
	var scratch := PhysicsServer3D.space_create()
	var shape2 := ResourceLoader.load(col_path, "", ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
	t = us()
	var b3 := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b3, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(b3, shape2.get_rid())
	PhysicsServer3D.body_set_state(b3, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
	PhysicsServer3D.body_set_space(b3, scratch)
	r["b3_into_scratch_space"] = (us() - t) / 1000.0
	await process_frame
	t = us()
	PhysicsServer3D.body_set_space(b3, space)
	r["b3_scratch_to_world_next_frame"] = (us() - t) / 1000.0
	var hit3 := ray_hits(cell_origin(cell) + Vector3(5, 0, 5), b3)
	PhysicsServer3D.free_rid(b3)
	PhysicsServer3D.free_rid(scratch)
	# 4. the shape made on the main thread from its faces, for reference (the loader thread did this)
	var faces := shape.get_faces()
	t = us()
	var s4 := ConcavePolygonShape3D.new()
	s4.backface_collision = true
	s4.set_faces(faces)
	r["main_thread_set_faces_ref"] = (us() - t) / 1000.0
	# 5. a body built on a worker thread (server calls off the main thread: tried, not documented)
	var shape5 := ResourceLoader.load(col_path, "", ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
	var holder := [RID()]
	var scratch5 := PhysicsServer3D.space_create()
	var task := WorkerThreadPool.add_task(func():
		var b := PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
		PhysicsServer3D.body_add_shape(b, shape5.get_rid())
		PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
		PhysicsServer3D.body_set_space(b, scratch5)
		holder[0] = b)
	while not WorkerThreadPool.is_task_completed(task):
		await process_frame
	WorkerThreadPool.wait_for_task_completion(task)
	t = us()
	PhysicsServer3D.body_set_space(holder[0], space)
	r["b5_worker_built_to_world"] = (us() - t) / 1000.0
	var hit5 := ray_hits(cell_origin(cell) + Vector3(5, 0, 5), holder[0])
	PhysicsServer3D.free_rid(holder[0])
	PhysicsServer3D.free_rid(scratch5)
	print("Q2|", cell, "|build|hits b1=", hit1, " b3=", hit3, " b5=", hit5)
	shape = null
	shape2 = null
	shape5 = null
	await process_frame
	return r

# ---------- Q3: the sliced order ----------

func q3() -> void:
	for cell in ["c_1_1", "large"]:
		for order in ["one_frame", "sliced", "sliced_chunks"]:
			var rows := {}
			for rep in REPS:
				var r: Dictionary = await _q3_one(cell, order)
				for k in r:
					if not rows.has(k):
						rows[k] = []
					rows[k].append(r[k])
			for k in rows:
				stat("Q3|%s|%s|%s" % [cell, order, k], rows[k], "" if k.begins_with("frames") else "ms")
	await _q3_worker()

# one_frame: every main-thread step in the frame the files arrive (body straight into the world).
# sliced: one step a frame: body into the world + probe / instantiate / add_child / nav region.
# sliced_chunks: the collision as chunks of about 2,500 triangles; one chunk a frame is built in a
#   scratch space that is never stepped; then every chunk body is moved to the world and probed in
#   one frame; then instantiate / add_child / nav region, one a frame.
func _q3_one(cell: String, order: String) -> Dictionary:
	var n_chunks := 16 if cell == "large" else 4
	var col_paths: Array = []
	if order == "sliced_chunks":
		for i in n_chunks:
			col_paths.append(D + cell + "/chunk_%d.res" % i)
	else:
		col_paths.append(D + cell + "/collision.res")
	var scn := D + cell + "/cell.scn"
	var navp := D + cell + "/nav.res"
	var paths: Array = col_paths + [scn, navp]
	await wait_uncached(paths)
	var r := {}
	var f0 := frame
	for p in paths:
		ResourceLoader.load_threaded_request(p)
	var origin := cell_origin(cell)
	var xf := Transform3D(Basis(), origin)
	var st := {"bodies": [], "scene": null, "inst": null, "region": RID(), "scratch": RID(), "shapes": []}
	var steps: Array = []   # [name, path it needs, callable]
	if order == "sliced_chunks":
		st.scratch = PhysicsServer3D.space_create()
		for i in n_chunks:
			var cp: String = col_paths[i]
			steps.append(["chunk", cp, func():
				var sh := ResourceLoader.load_threaded_get(cp) as Shape3D
				st.shapes.append(sh)
				var b := PhysicsServer3D.body_create()
				PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
				PhysicsServer3D.body_add_shape(b, sh.get_rid())
				PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
				PhysicsServer3D.body_set_space(b, st.scratch)
				st.bodies.append(b)])
		steps.append(["to_world_probe", col_paths[0], func():
			for b in st.bodies:
				PhysicsServer3D.body_set_space(b, space)
			var ok := false
			for b in st.bodies:
				ok = ok or ray_hits(origin + Vector3(5, 0, 5), b)
			if not ok:
				print("Q3|PROBE_MISS|", cell)])
	else:
		steps.append(["body_world_probe", col_paths[0], func():
			var sh := ResourceLoader.load_threaded_get(col_paths[0]) as Shape3D
			st.shapes.append(sh)
			var b := PhysicsServer3D.body_create()
			PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
			PhysicsServer3D.body_add_shape(b, sh.get_rid())
			PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
			PhysicsServer3D.body_set_space(b, space)
			st.bodies.append(b)
			if not ray_hits(origin + Vector3(5, 0, 5), b):
				print("Q3|PROBE_MISS|", cell)])
	steps.append(["instantiate", scn, func():
		st.scene = ResourceLoader.load_threaded_get(scn)
		st.inst = (st.scene as PackedScene).instantiate()
		(st.inst as Node3D).position = origin])
	steps.append(["add_child", scn, func(): place_root.add_child(st.inst)])
	steps.append(["nav", navp, func():
		var nm := ResourceLoader.load_threaded_get(navp) as NavigationMesh
		st.region = NavigationServer3D.region_create()
		NavigationServer3D.region_set_transform(st.region, xf)
		NavigationServer3D.region_set_navigation_mesh(st.region, nm)
		NavigationServer3D.region_set_map(st.region, nav_map)])
	if order == "one_frame":
		await wait_loaded(paths)
	var i := 0
	var slice_times: Array = []
	var f_first := -1
	var f_queryable := -1
	while i < steps.size():
		var need: String = steps[i][1]
		if ResourceLoader.load_threaded_get_status(need) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await process_frame
			continue
		if f_first < 0:
			f_first = frame
		var t := us()
		(steps[i][2] as Callable).call()
		var dt := (us() - t) / 1000.0
		slice_times.append(dt)
		var nm: String = steps[i][0]
		if nm.ends_with("probe"):
			f_queryable = frame
		if nm != "chunk":
			r["step_" + nm] = dt
		i += 1
		if order != "one_frame" and i < steps.size():
			await process_frame
	if order == "sliced_chunks":
		r["step_chunk_worst"] = worst(slice_times.slice(0, n_chunks))
	var fe := frame
	var nf := frame
	var a := origin + Vector3(3, 0, 3)
	var b2 := origin + Vector3(cell_size(cell) - 3, 0, cell_size(cell) - 3)
	while NavigationServer3D.map_get_path(nav_map, a, b2, true).is_empty() and frame - nf < 120:
		await process_frame
	r["frames_nav_answer_after_nav_step"] = frame - nf
	await process_frame
	await process_frame
	r["frames_request_to_queryable"] = f_queryable - f0
	r["frames_request_to_last_step"] = fe - f0
	r["worst_slice"] = worst(slice_times)
	r["worst_interval_from_request"] = worst_interval_ms(f0, frame)
	if order == "one_frame":
		r["one_frame_total"] = slice_times.reduce(func(x, y): return x + y, 0.0)
	# unload, the architecture's rule: not ready, layer off, free, in one call
	var t2 := us()
	for b in st.bodies:
		PhysicsServer3D.body_set_collision_layer(b, 0)
		PhysicsServer3D.free_rid(b)
	NavigationServer3D.free_rid(st.region)
	place_root.remove_child(st.inst)
	(st.inst as Node).free()
	r["unload"] = (us() - t2) / 1000.0
	if st.scratch.is_valid():
		PhysicsServer3D.free_rid(st.scratch)
	st.clear()
	await process_frame
	return r

# The build on a worker thread into a scratch space (server calls off the main thread: tried, not
# documented as safe). 20 tries a size: how often the later move to the world is free.
func _q3_worker() -> void:
	for cell in ["c_1_1", "large"]:
		var costs := []
		var hits := 0
		for rep in 20:
			var col_path: String = D + cell + "/collision.res"
			var shape := ResourceLoader.load(col_path, "", ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
			var xf := Transform3D(Basis(), cell_origin(cell))
			var holder := [RID()]
			var scratch := PhysicsServer3D.space_create()
			var tw := us()
			var task := WorkerThreadPool.add_task(func():
				var b := PhysicsServer3D.body_create()
				PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
				PhysicsServer3D.body_add_shape(b, shape.get_rid())
				PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
				PhysicsServer3D.body_set_space(b, scratch)
				holder[0] = b)
			# the main thread keeps querying the world while the worker builds
			var q := 0
			while not WorkerThreadPool.is_task_completed(task):
				ray_hits(Vector3(16, 0, 16), RID())
				q += 1
				await process_frame
			WorkerThreadPool.wait_for_task_completion(task)
			var worker_ms := (us() - tw) / 1000.0
			var t := us()
			PhysicsServer3D.body_set_space(holder[0], space)
			var dt := (us() - t) / 1000.0
			costs.append(dt)
			if ray_hits(cell_origin(cell) + Vector3(5, 0, 5), holder[0]):
				hits += 1
			print("Q3W|", cell, "|rep=", rep, "|worker_wall_ms=", snappedf(worker_ms, 0.01), "|main_move_ms=",
				snappedf(dt, 0.01), "|queries_during=", q)
			PhysicsServer3D.free_rid(holder[0])
			PhysicsServer3D.free_rid(scratch)
			shape = null
			await process_frame
		stat("Q3W|%s|main_thread_move_after_worker_build" % cell, costs)
		print("Q3W|", cell, "|probe_hits=", hits, "/20")

# ---------- Q4: unload and memory ----------

func q4() -> void:
	var cell := "c_1_1"
	var paths := [D + cell + "/collision.res", D + cell + "/cell.scn", D + cell + "/nav.res"]
	var unload_ms := []
	for rep in REPS:
		await wait_uncached(paths)
		await process_frame
		var mem0 := Performance.get_monitor(Performance.MEMORY_STATIC)
		var res0 := Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
		var obj0 := Performance.get_monitor(Performance.OBJECT_COUNT)
		for p in paths:
			ResourceLoader.load_threaded_request(p)
		await wait_loaded(paths)
		var shape := ResourceLoader.load_threaded_get(paths[0]) as ConcavePolygonShape3D
		var ps := ResourceLoader.load_threaded_get(paths[1]) as PackedScene
		var nm := ResourceLoader.load_threaded_get(paths[2]) as NavigationMesh
		var body := PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
		PhysicsServer3D.body_add_shape(body, shape.get_rid())
		PhysicsServer3D.body_set_space(body, space)
		var inst := ps.instantiate() as Node3D
		place_root.add_child(inst)
		var region := NavigationServer3D.region_create()
		NavigationServer3D.region_set_navigation_mesh(region, nm)
		NavigationServer3D.region_set_map(region, nav_map)
		await process_frame
		await process_frame
		var mem1 := Performance.get_monitor(Performance.MEMORY_STATIC)
		var res1 := Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
		var ready := {cell: true}
		var t := us()
		ready[cell] = false
		PhysicsServer3D.body_set_collision_layer(body, 0)
		PhysicsServer3D.free_rid(body)
		NavigationServer3D.free_rid(region)
		place_root.remove_child(inst)
		inst.free()
		var dt := (us() - t) / 1000.0
		unload_ms.append(dt)
		var hit_after := ray_hits(Vector3(37, 0, 37), body)
		var cached_while_held := [ResourceLoader.has_cached(paths[0]), ResourceLoader.has_cached(paths[1])]
		var t2 := us()
		shape = null
		ps = null
		nm = null
		var drop_ms := (us() - t2) / 1000.0
		var cached_after_drop := [ResourceLoader.has_cached(paths[0]), ResourceLoader.has_cached(paths[1]),
			ResourceLoader.has_cached(D + cell + "/tex_0.res")]
		await process_frame
		await process_frame
		var mem2 := Performance.get_monitor(Performance.MEMORY_STATIC)
		var res2 := Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
		var obj2 := Performance.get_monitor(Performance.OBJECT_COUNT)
		print("Q4|rep=", rep, "|unload_one_call_ms=", snappedf(dt, 0.001), "|drop_refs_ms=", snappedf(drop_ms, 0.001),
			"|ray_after=", hit_after, "|cached_while_held=", cached_while_held, "|cached_after_drop(col,scn,tex)=",
			cached_after_drop, "|static_mem_MB before/loaded/after=", snappedf(mem0 / 1048576.0, 0.01), "/",
			snappedf(mem1 / 1048576.0, 0.01), "/", snappedf(mem2 / 1048576.0, 0.01), "|resources before/loaded/after=",
			res0, "/", res1, "/", res2, "|objects before/after=", obj0, "/", obj2)
	stat("Q4|unload_one_call", unload_ms)
	# cache modes
	var p := D + cell + "/collision.res"
	await wait_uncached([p])
	var a := ResourceLoader.load(p) as Resource
	a.set_meta("mark", 1)
	var b := ResourceLoader.load(p) as Resource
	var c := ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_IGNORE) as Resource
	ResourceLoader.load_threaded_request(p)
	var fq := frame
	await wait_loaded([p])
	var th := ResourceLoader.load_threaded_get(p)
	print("Q4|cache|REUSE while held: same=", a == b, "|IGNORE: same=", a == c, " mark=", c.has_meta("mark"),
		"|threaded request while cached: same=", th == a, " frames=", frame - fq)
	var t3 := us()
	var d := ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_REPLACE) as Resource
	print("Q4|cache|REPLACE while held: same_object=", d == a, " old_has_mark=", a.has_meta("mark"),
		" new_has_mark=", d.has_meta("mark"), " ms=", (us() - t3) / 1000.0)
	var aid := a.get_instance_id()
	a = null; b = null; c = null; d = null; th = null
	await process_frame
	var cached_before := ResourceLoader.has_cached(p)
	var e := ResourceLoader.load(p) as Resource
	print("Q4|cache|after every ref dropped: cached_before_load=", cached_before, " new object=",
		e.get_instance_id() != aid, " mark=", e.has_meta("mark"))

# PROTOTYPE - NOT FOR PRODUCTION
# Q7: a whole place of 9 cells loaded behind a Loading screen as a task that does one bounded
# slice a frame and reports progress after each slice.
extends RefCounted

const D := "res://data/"
const REPS := 5
var m

class Step:
	var name: String
	var needs: String
	var call: Callable
	func _init(n: String, p: String, c: Callable) -> void:
		name = n
		needs = p
		call = c

func run(main) -> void:
	m = main
	# baseline: idle frames
	var f0: int = m.frame
	for i in 120:
		await m.process_frame
	var iv := []
	for f in range(f0 + 2, m.frame + 1):
		iv.append((m.frame_t[f - 1] - m.frame_t[f - 2]) / 1000.0)
	m.stat("Q7|idle_frame_interval", iv.slice(0, 120))
	for variant in ["chunks_one_step", "chunks_budget_4ms", "whole_shape_one_step", "full_scn_one_step"]:
		var rows := {}
		for rep in REPS:
			var r: Dictionary = await _place(variant, rep == 0)
			for k in r:
				if not rows.has(k):
					rows[k] = []
				rows[k].append(r[k])
		for k in rows:
			m.stat("Q7|%s|%s" % [variant, k], rows[k], "" if k.begins_with("frames") or k.begins_with("ok") else "ms")
	var sync := []
	for rep in REPS:
		sync.append(await _all_sync())
	m.stat("Q7|reference: everything with ResourceLoader.load in one frame", sync)

func _cells() -> Array:
	var c := []
	for cz in 3:
		for cx in 3:
			c.append("c_%d_%d" % [cx, cz])
	return c

func _place(variant: String, verbose: bool) -> Dictionary:
	var cells := _cells()
	var files: Array = []
	var steps: Array[Step] = []
	var st := {"bodies": {}, "regions": [], "insts": [], "scratch": PhysicsServer3D.space_create(), "keep": []}
	var queryable := {}
	for cell in cells:
		var origin: Vector3 = m.cell_origin(cell)
		var xf := Transform3D(Basis(), origin)
		st.bodies[cell] = []
		var scn: String = D + cell + "/" + ("full.scn" if variant == "full_scn_one_step" else "cell.scn")
		files.append(scn)
		if variant.begins_with("chunks"):
			for i in 4:
				var cp: String = D + cell + "/chunk_%d.res" % i
				files.append(cp)
				steps.append(Step.new("chunk", cp, func():
					var sh := ResourceLoader.load_threaded_get(cp) as Shape3D
					st.keep.append(sh)
					var b := PhysicsServer3D.body_create()
					PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
					PhysicsServer3D.body_add_shape(b, sh.get_rid())
					PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
					PhysicsServer3D.body_set_space(b, st.scratch)
					st.bodies[cell].append(b)))
			steps.append(Step.new("to_world_probe", scn, func():
				for b in st.bodies[cell]:
					PhysicsServer3D.body_set_space(b, m.space)
				queryable[cell] = st.bodies[cell].any(func(b): return m.ray_hits(origin + Vector3(5, 0, 5), b))))
		elif variant == "whole_shape_one_step":
			var cp2: String = D + cell + "/collision.res"
			files.append(cp2)
			steps.append(Step.new("body_world_probe", cp2, func():
				var sh := ResourceLoader.load_threaded_get(cp2) as Shape3D
				st.keep.append(sh)
				var b := PhysicsServer3D.body_create()
				PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
				PhysicsServer3D.body_add_shape(b, sh.get_rid())
				PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
				PhysicsServer3D.body_set_space(b, m.space)
				st.bodies[cell].append(b)
				queryable[cell] = m.ray_hits(origin + Vector3(5, 0, 5), b)))
		var holder := {}
		steps.append(Step.new("instantiate", scn, func():
			var ps := ResourceLoader.load_threaded_get(scn) as PackedScene
			holder.inst = ps.instantiate()
			(holder.inst as Node3D).position = origin))
		steps.append(Step.new("add_child", scn, func():
			m.place_root.add_child(holder.inst)
			st.insts.append(holder.inst)
			if variant == "full_scn_one_step":
				var body := (holder.inst as Node).get_node("Body") as StaticBody3D
				queryable[cell] = m.ray_hits(origin + Vector3(5, 0, 5), body.get_rid())))
		if variant != "full_scn_one_step":
			var navp: String = D + cell + "/nav.res"
			files.append(navp)
			steps.append(Step.new("nav", navp, func():
				var nm := ResourceLoader.load_threaded_get(navp) as NavigationMesh
				var reg := NavigationServer3D.region_create()
				NavigationServer3D.region_set_transform(reg, xf)
				NavigationServer3D.region_set_navigation_mesh(reg, nm)
				NavigationServer3D.region_set_map(reg, m.nav_map)
				st.regions.append(reg)))
	for p in files:
		await m.wait_uncached([p])
	# units of progress: each file done, each main-thread step done, and navigation answering
	var total := files.size() + steps.size() + 1
	var files_done := {}
	var steps_done := 0
	var nav_ok := false
	var budget_us := 4000 if variant == "chunks_budget_4ms" else 0
	var r := {}
	var progress: Array = []
	var slice_ms: Array = []
	var f0: int = m.frame
	var t0 := Time.get_ticks_usec()
	var requested := false
	var a: Vector3 = Vector3(3, 0, 3)
	var b2: Vector3 = Vector3(93, 0, 93)
	while true:
		# ---- one slice (this is the LoadingTask step in F0) ----
		var ts := Time.get_ticks_usec()
		if not requested:
			for p in files:
				ResourceLoader.load_threaded_request(p)
			requested = true
		for p in files:
			if not files_done.has(p) and ResourceLoader.load_threaded_get_status(p) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				files_done[p] = true
		while steps_done < steps.size():
			var s: Step = steps[steps_done]
			if not files_done.has(s.needs):
				break
			s.call.call()
			steps_done += 1
			if budget_us == 0 or Time.get_ticks_usec() - ts > budget_us:
				break
		if steps_done == steps.size() and not nav_ok:
			var path := NavigationServer3D.map_get_path(m.nav_map, a, b2, true)
			nav_ok = not path.is_empty() and path[path.size() - 1].distance_to(Vector3(93, path[path.size() - 1].y, 93)) < 1.0
		var prog := float(files_done.size() + steps_done + (1 if nav_ok else 0)) / total
		slice_ms.append((Time.get_ticks_usec() - ts) / 1000.0)
		progress.append(prog)
		# ---- end of slice ----
		if nav_ok:
			break
		if m.frame - f0 > 1000:
			print("Q7|TIMEOUT|", variant)
			break
		await m.process_frame
	var fe: int = m.frame
	var total_ms := (Time.get_ticks_usec() - t0) / 1000.0
	await m.process_frame
	await m.process_frame
	# longest run of frames with no change in progress
	var run := 0
	var longest := 0
	var mono := true
	for i in range(1, progress.size()):
		if progress[i] < progress[i - 1]:
			mono = false
		if progress[i] == progress[i - 1]:
			run += 1
			longest = maxi(longest, run)
		else:
			run = 0
	var all_q := cells.all(func(c): return queryable.get(c, false))
	if verbose:
		print("Q7|", variant, "|units=", total, "|progress per frame=", progress.map(func(x): return snappedf(x, 0.01)))
		print("Q7|", variant, "|slice ms per frame=", slice_ms.map(func(x): return snappedf(x, 0.1)))
	r["frames_total"] = fe - f0 + 1
	r["total_wall"] = total_ms
	r["worst_slice"] = m.worst(slice_ms)
	r["worst_interval"] = m.worst_interval_ms(f0, fe + 1)
	r["frames_longest_without_progress"] = longest
	r["ok_monotonic"] = 1 if mono else 0
	r["ok_all_queryable"] = 1 if all_q else 0
	# unload: every cell in one call each, the architecture's rule
	var un := []
	for i in st.insts.size():
		var t := Time.get_ticks_usec()
		var c: String = cells[i] if i < cells.size() else ""
		for b in st.bodies.get(c, []):
			PhysicsServer3D.body_set_collision_layer(b, 0)
			PhysicsServer3D.free_rid(b)
		if i < st.regions.size():
			NavigationServer3D.free_rid(st.regions[i])
		m.place_root.remove_child(st.insts[i])
		(st.insts[i] as Node).free()
		un.append((Time.get_ticks_usec() - t) / 1000.0)
	r["unload_cell_worst"] = m.worst(un)
	PhysicsServer3D.free_rid(st.scratch)
	st.clear()
	await m.process_frame
	await m.process_frame
	return r

# Reference: the whole place loaded with ResourceLoader.load and built in one frame.
func _all_sync() -> float:
	var cells := _cells()
	await m.wait_uncached(cells.map(func(c): return D + c + "/cell.scn"))
	var t := Time.get_ticks_usec()
	var bodies := []
	var insts := []
	var regs := []
	for cell in cells:
		var xf := Transform3D(Basis(), m.cell_origin(cell))
		var sh := ResourceLoader.load(D + cell + "/collision.res") as Shape3D
		var b := PhysicsServer3D.body_create()
		PhysicsServer3D.body_add_shape(b, sh.get_rid())
		PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
		PhysicsServer3D.body_set_space(b, m.space)
		bodies.append(b)
		var inst := (ResourceLoader.load(D + cell + "/cell.scn") as PackedScene).instantiate() as Node3D
		inst.position = xf.origin
		m.place_root.add_child(inst)
		insts.append(inst)
		var reg := NavigationServer3D.region_create()
		NavigationServer3D.region_set_transform(reg, xf)
		NavigationServer3D.region_set_navigation_mesh(reg, load(D + cell + "/nav.res"))
		NavigationServer3D.region_set_map(reg, m.nav_map)
		regs.append(reg)
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	await m.process_frame
	for b in bodies:
		PhysicsServer3D.free_rid(b)
	for i in insts:
		m.place_root.remove_child(i)
		i.free()
	for r in regs:
		NavigationServer3D.free_rid(r)
	await m.process_frame
	await m.process_frame
	return ms

# PROTOTYPE - NOT FOR PRODUCTION
# Creature cost spike: runs the suites (walk, seam, probe, nav, think, shots) from _process on
# the main thread and prints PASS/FAIL lines, numbers and SUMMARY lines.
extends Node3D

const Level = preload("res://level.gd")
const Mover = preload("res://mover.gd")

const ROUNDS := 5
const PROBE := 0.1            # ground_probe_step
const CSTEP := 0.4            # creature_step
const CELL_SIZE := 0.125      # navigation cell size and height (ADR-0001 Decision 15)

var args := {}
var lv: Level
var space: RID
var st: PhysicsDirectSpaceState3D
var rq := PhysicsRayQueryParameters3D.new()
var maps := {}                # class name -> map RID
var classes := [
	{"name": "r0.375", "radius": 0.375, "height": 1.75},
	{"name": "r1.0", "radius": 1.0, "height": 2.0},
]
# baked only for the seam test: the party's 0.4 m, which is not a whole number of 0.125 cells
var off_grid_class := {"name": "r0.4", "radius": 0.4, "height": 1.8}
var fails := 0
var passes := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	process_priority = -1000
	run.call_deferred()


func say(s: String) -> void:
	print(s)


func check(name: String, ok: bool, detail := "") -> void:
	if ok:
		passes += 1
	else:
		fails += 1
	say("%s|%s|%s" % ["PASS" if ok else "FAIL", name, detail])


func summary(key: String, val: String) -> void:
	say("SUMMARY|%s|%s" % [key, val])


static func med_worst(a: Array) -> Array:
	if a.is_empty():
		return [0.0, 0.0]
	var s := a.duplicate()
	s.sort()
	return [float(s[s.size() / 2]), float(s[s.size() - 1])]


static func fmt(a: Array, unit := "us") -> String:
	var mw := med_worst(a)
	if unit == "ms":
		return "median %.3f ms, worst %.3f ms" % [mw[0] / 1000.0, mw[1] / 1000.0]
	return "median %.1f us, worst %.1f us" % [mw[0], mw[1]]


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func run() -> void:
	await frames(1)
	var suite: String = args.get("suite", "all")
	say("ENGINE|godot=%s|physics=%s|edge_removal_queries=%s|separate_thread=%s|map_async=%s|backface=%s" % [
		Engine.get_version_info()["string"], ProjectSettings.get_setting("physics/3d/physics_engine"),
		ProjectSettings.get_setting("physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal"),
		ProjectSettings.get_setting("physics/3d/run_on_separate_thread"),
		ProjectSettings.get_setting("navigation/world/map_use_async_iterations"), args.get("backface", "1")])
	space = get_viewport().find_world_3d().space
	st = PhysicsServer3D.space_get_direct_state(space)
	rq.collision_mask = 1
	lv = Level.new()
	lv.backface = args.get("backface", "1") == "1"
	_winding_test()
	lv.build_geometry()
	lv.build_bodies(space)
	st = PhysicsServer3D.space_get_direct_state(space)
	summary("level", "%d triangles (ground %d, features %d, parts %d); %d cell chunk bodies + 2 part bodies; backface_collision=%s" % [
		lv.tri_count, lv.ground_tris, lv.feature_tris, lv.part_tris, lv.chunk_count, lv.backface])
	check("level queryable in the adding call", _ray_down(Vector3(10, 0, 10)) != null)
	if suite in ["all", "walk"]:
		suite_walk()
	if suite in ["all", "walk", "seam"]:
		suite_seam()
	if suite in ["all", "probe"]:
		suite_probe()
	if suite in ["all", "nav", "think"]:
		await suite_nav()
	if suite in ["all", "think"]:
		suite_think()
	if suite in ["all", "shots"]:
		suite_shots()
	for b in lv.bodies:
		PhysicsServer3D.free_rid(b)
	for r in all_regions.duplicate():
		free_region(r)
	for k in maps:
		NavigationServer3D.free_rid(maps[k])
	say("TOTAL|pass=%d|fail=%d" % [passes, fails])
	get_tree().quit()


func _winding_test() -> void:
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = false
	# (b-a)x(c-a) points down for this triangle
	s.set_faces(PackedVector3Array([Vector3(500, 0, 500), Vector3(501, 0, 500), Vector3(500, 0, 501)]))
	var b := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(b, s.get_rid())
	PhysicsServer3D.body_set_space(b, space)
	var hit := _ray_down(Vector3(500.3, 0, 500.3)) != null
	lv.front_sign = -1.0 if hit else 1.0
	PhysicsServer3D.free_rid(b)
	say("WINDING|ray from above hits a down-normal triangle=%s|front_sign=%s" % [hit, lv.front_sign])


func _ray_down(p: Vector3, top := 50.0, bottom := -50.0):
	rq.from = Vector3(p.x, top, p.z)
	rq.to = Vector3(p.x, bottom, p.z)
	var r := st.intersect_ray(rq)
	return null if r.is_empty() else r


# ======================================================================== Q1, Q2: the party walk
func path_segments() -> Array:
	var w := [
		[Vector2(40, 8), "open"], [Vector2(152, 8), "open"], [Vector2(152, 36), "open"],
		[Vector2(64, 36), "open"], [Vector2(64, 64), "open"], [Vector2(73, 73), "open"],
		[Vector2(73, 76.5), "open"], [Vector2(97, 76.5), "open"], [Vector2(97, 79.5), "open"],
		[Vector2(73, 79.5), "open"], [Vector2(73, 82.5), "open"], [Vector2(80, 82.5), "ramp45"],
		[Vector2(73, 82.5), "open"], [Vector2(73, 88.5), "open"], [Vector2(86, 88.5), "open"],
		[Vector2(86, 91.5), "open"], [Vector2(73, 91.5), "open"], [Vector2(73, 94.5), "open"],
		[Vector2(80, 94.5), "stairs05"], [Vector2(73, 94.5), "open"], [Vector2(73, 100), "open"],
		[Vector2(106, 100), "open"], [Vector2(114, 100), "open"], [Vector2(114, 110), "open"],
		[Vector2(99, 110), "door"], [Vector2(116, 116), "open"], [Vector2(136, 136), "open"],
		[Vector2(150, 136), "open"],
	]
	return w


func suite_walk() -> void:
	var segs := path_segments()
	var total := 0.0
	for i in range(1, segs.size()):
		total += (segs[i][0] as Vector2).distance_to(segs[i - 1][0])
	summary("walk path", "%.0f m, %d segments, 3 blocked (45 deg ramp, 0.5 m stairs, closed door)" % [total, segs.size() - 1])
	# slopes where the path crosses seams
	var cross := []
	for p in [Vector2(64, 8), Vector2(128, 8), Vector2(128, 36), Vector2(64, 36)]:
		cross.append("(%d,%d) %.1f deg" % [p.x, p.y, Level.slope_deg(p.x, p.y)])
	say("WALK|seam crossings on slopes: " + ", ".join(cross))
	var cyl := CylinderShape3D.new(); cyl.radius = 0.4; cyl.height = 1.8
	var cap := CapsuleShape3D.new(); cap.radius = 0.4; cap.height = 1.8
	var bf := "on" if lv.backface else "off"
	_query_costs(cyl, cap)
	for shape_name in ["cylinder", "capsule"]:
		for mode in ["pieces", "whole"]:
			for step in [0.02, 0.08, 0.5]:
				var shp: Shape3D = cyl if shape_name == "cylinder" else cap
				var r := walk(shp, step, mode)
				var line := "%s %s step %.2f backface %s" % [shape_name, mode, step, bf]
				say("WALK|%s|moves=%d|snags=%d|stuck=%d|inside=%d|below_surface=%d|no_ground=%d|climbs=%s|door_passed=%s|start_overlap=%d|steep_block=%d|steep_down=%d|wall_contacts=%d|floor_contacts=%d|empty_rest=%d|queries/move %s|cost %s" % [
					line, r.moves, r.snags, r.stuck, r.inside, r.below, r.no_ground, r.climbs, r.door, r.start_overlap,
					r.steep_block, r.steep_down, r.wall, r.floor, r.empty_rest, r.qstat, fmt(r.times)])
				if r.inside_at.size() > 0:
					say("WALK|%s|first inside-geometry at: %s" % [line, r.inside_at])
				if r.snag_at.size() > 0:
					say("WALK|%s|first snags at: %s" % [line, r.snag_at])
				var ok: bool = r.snags == 0 and r.stuck == 0 and r.inside == 0 and r.below == 0 and r.no_ground == 0 and r.climbs == "none" and not r.door
				check("walk " + line, ok)
				summary("walk " + line, "snags %d, stuck %d, tunnels %d, falls %d, climbs %s, door passed %s; queries/move %s; one move %s" % [
					r.snags, r.stuck, r.inside + r.below, r.no_ground, r.climbs, r.door, r.qstat, fmt(r.times)])
				if shape_name == "cylinder" and mode == "pieces" and step == 0.08:
					_report_contacts(r.contacts)


## Cost of each kind of query the mover makes, on this level, by whether it touches anything.
func _query_costs(cyl: Shape3D, cap: Shape3D) -> void:
	for sn in ["cylinder", "capsule"]:
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = cyl if sn == "cylinder" else cap
		q.collision_mask = 1
		var cases := {
			"cast_motion lifted over rolling ground, touches nothing": [Vector3(30, 0, 30), Vector3(0.08, 0, 0), 0.0, "cast"],
			"cast_motion into the wall (hit)": [Vector3(99.3, 0, 90), Vector3(0.5, 0, 0), 0.0, "cast"],
			"cast_motion along the ground at 1 cm (contact all the way)": [Vector3(30, 0, 30), Vector3(0.08, 0, 0), -0.39, "cast"],
			"get_rest_info at the wall, margin 0.02": [Vector3(99.595, 0, 90), Vector3.ZERO, 0.0, "rest"],
			"intersect_shape start check, lifted, nothing near": [Vector3(30, 0, 30), Vector3.ZERO, 0.0, "overlap"],
		}
		for cn in cases:
			var cdef: Array = cases[cn]
			var p: Vector3 = cdef[0]
			var gy: float = _ray_down(p).position.y
			var centre := Vector3(p.x, gy + 0.401 + float(cdef[2]) + 0.9, p.z)
			q.transform = Transform3D(Basis(), centre)
			q.motion = cdef[1]
			q.margin = 0.02 if cdef[3] == "rest" else 0.0
			var per := []
			var answer = null
			match cdef[3]:
				"cast": answer = st.cast_motion(q)
				"rest": answer = not st.get_rest_info(q).is_empty()
				"overlap": answer = st.intersect_shape(q, 1).size()
			for r in ROUNDS:
				var t0 := Time.get_ticks_usec()
				for i in 1000:
					match cdef[3]:
						"cast": st.cast_motion(q)
						"rest": st.get_rest_info(q)
						"overlap": st.intersect_shape(q, 1)
				per.append(float(Time.get_ticks_usec() - t0) / 1000.0)
			var mw := med_worst(per)
			say("QCOST|%s|%s|answer %s|median %.2f us, worst round %.2f us" % [sn, cn, answer, mw[0], mw[1]])
			summary("query cost %s: %s" % [sn, cn], "%.2f us" % mw[0])


func walk(shape: Shape3D, step: float, mode: String) -> Dictionary:
	var m := Mover.new(st, shape, 1.8, mode)
	m.record = true
	var segs := path_segments()
	var p0: Vector2 = segs[0][0]
	var feet := Vector3(p0.x, _ray_down(Vector3(p0.x, 0, p0.y)).position.y, p0.y)
	var times := []
	var qs := []
	var res := {"moves": 0, "snags": 0, "stuck": 0, "inside": 0, "below": 0, "climbs": "none", "door": false, "snag_at": [], "inside_at": []}
	var climbs := []
	var thin := CylinderShape3D.new(); thin.radius = 0.35; thin.height = 1.0
	var tq := PhysicsShapeQueryParameters3D.new(); tq.shape = thin; tq.collision_mask = 1
	for i in range(1, segs.size()):
		var target: Vector2 = segs[i][0]
		var kind: String = segs[i][1]
		var seg_len := Vector2(feet.x, feet.z).distance_to(target)
		var spent := 0.0
		var max_y := -INF
		var min_x := INF
		while true:
			var d := target - Vector2(feet.x, feet.z)
			var dist := d.length()
			if kind == "open" and dist < 0.01:
				break
			if kind != "open" and spent >= seg_len + 1.0:
				break
			if kind == "open" and spent > seg_len * 1.5 + 2.0:
				res.stuck += 1
				var g = _ray_down(Vector3(target.x, 0, target.y))
				feet = Vector3(target.x, g.position.y, target.y)
				break
			var intended := minf(step, dist) if kind == "open" else step
			var dir := d.normalized()
			var motion := Vector3(dir.x, 0, dir.y) * intended
			var t0 := Time.get_ticks_usec()
			var nf := m.move(feet, motion)
			times.append(Time.get_ticks_usec() - t0)
			qs.append(m.n_queries)
			res.moves += 1
			var prog := Vector2(nf.x - feet.x, nf.z - feet.z).length()
			if kind == "open" and prog < 0.9 * intended:
				res.snags += 1
				if res.snag_at.size() < 8:
					res.snag_at.append("(%.2f,%.2f,%.2f) %.3f/%.3f" % [feet.x, feet.y, feet.z, prog, intended])
			feet = nf
			spent += intended
			# untimed checks: inside geometry, below the surface
			tq.transform = Transform3D(Basis(), feet + Vector3(0, 0.45 + 0.5, 0))
			if not st.intersect_shape(tq, 1).is_empty():
				res.inside += 1
				if res.inside_at.size() < 6:
					res.inside_at.append("(%.2f,%.2f,%.2f) %s" % [feet.x, feet.y, feet.z, kind])
			var top = _ray_down(feet, feet.y + 30.0, feet.y - 0.05)
			if top != null and top.position.y > feet.y + 0.1:
				res.below += 1
			max_y = maxf(max_y, feet.y)
			min_x = minf(min_x, feet.x)
		if kind == "ramp45" or kind == "stairs05":
			if max_y > 0.05:
				climbs.append("%s to %.2f m" % [kind, max_y])
		if kind == "door" and min_x < 100.6:
			res.door = true
	if climbs.size() > 0:
		res.climbs = "; ".join(climbs)
	res.times = times
	var qm := med_worst(qs)
	res.qstat = "median %d, max %d" % [qm[0], qm[1]]
	res.no_ground = m.no_ground
	res.start_overlap = m.start_overlap
	res.steep_block = m.steep_block
	res.steep_down = m.steep_down
	res.wall = m.wall_contacts
	res.floor = m.floor_contacts
	res.empty_rest = m.empty_rest
	res.contacts = m.contacts
	return res


func _report_contacts(contacts: Array) -> void:
	var near_seam := 0
	var kinds := {}
	for c in contacts:
		var p: Vector3 = c[0]
		var n: Vector3 = c[1]
		var ds := minf(minf(absf(p.x - 64), absf(p.x - 128)), minf(absf(p.z - 64), absf(p.z - 128)))
		if ds < 0.5:
			near_seam += 1
		var k := "(%.2f,%.2f,%.2f)" % [n.x, n.y, n.z]
		kinds[k] = kinds.get(k, 0) + 1
	say("WALK|contact normals met by the cylinder sweep (pieces, 0.08): %d contacts, %d within 0.5 m of a seam; by normal: %s" % [contacts.size(), near_seam, kinds])


# ======================================================================== Q1: normals at seams
func suite_seam() -> void:
	var cyl := CylinderShape3D.new(); cyl.radius = 0.4; cyl.height = 1.8
	var cap := CapsuleShape3D.new(); cap.radius = 0.4; cap.height = 1.8
	var sets := {"T-junction seams x=64,128": [], "matching seams z=64,128": [], "control (cell interiors)": []}
	for z_i in range(0, 76):
		var z := 2.0 + z_i * 0.8
		if z > 62.0:
			z += 66.0
		if z > 190.0:
			break
		sets["T-junction seams x=64,128"].append(Vector2(64, z))
		sets["T-junction seams x=64,128"].append(Vector2(128, z))
		sets["matching seams z=64,128"].append(Vector2(z, 64))
		sets["matching seams z=64,128"].append(Vector2(z, 128))
		sets["control (cell interiors)"].append(Vector2(32.3 + fmod(z * 1.7, 20.0), z))
	for set_name in sets:
		var pts: Array = sets[set_name]
		var ray_miss := 0
		var ray_dev := []
		var ray_y_err := 0.0
		var dev := {"cylinder": [], "capsule": []}
		var false_stop := {"cylinder": 0, "capsule": 0}
		for p in pts:
			var seam_n := Vector2(1, 0) if p.x == 64.0 or p.x == 128.0 else Vector2(0, 1)
			var nl := Level.facet_normal(p.x - seam_n.x * 0.01, p.y - seam_n.y * 0.01)
			var nr := Level.facet_normal(p.x + seam_n.x * 0.01, p.y + seam_n.y * 0.01)
			var hit = _ray_down(Vector3(p.x, 0, p.y))
			if hit == null:
				ray_miss += 1
				continue
			var n: Vector3 = hit.normal
			ray_dev.append(minf(rad_to_deg(n.angle_to(nl)), rad_to_deg(n.angle_to(nr))))
			ray_y_err = maxf(ray_y_err, absf(hit.position.y - Level.hf(p.x, p.y)))
			for sn in ["cylinder", "capsule"]:
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = cyl if sn == "cylinder" else cap
				q.collision_mask = 1
				var c := Vector3(p.x, hit.position.y + 0.9 + 1.0, p.y)
				q.transform = Transform3D(Basis(), c)
				q.motion = Vector3(0, -2.0, 0)
				var r := st.cast_motion(q)
				q.transform = Transform3D(Basis(), c + q.motion * r[0])
				q.motion = Vector3.ZERO
				q.margin = 0.02
				var info := st.get_rest_info(q)
				if info.is_empty():
					false_stop[sn] += 1
					continue
				var cn: Vector3 = info.normal
				# compare with the facet normal at the contact point and its neighbours
				var cp: Vector3 = info.point
				var best := 180.0
				for o in [Vector2.ZERO, Vector2(0.05, 0), Vector2(-0.05, 0), Vector2(0, 0.05), Vector2(0, -0.05)]:
					best = minf(best, rad_to_deg(cn.angle_to(Level.facet_normal(cp.x + o.x, cp.z + o.y))))
				dev[sn].append(best)
			# a horizontal slide across the seam, following the surface, 1 cm clearance
		var rd := med_worst(ray_dev)
		var cd := med_worst(dev["cylinder"])
		var pd := med_worst(dev["capsule"])
		var over1 := func(a: Array) -> int:
			var k := 0
			for x in a:
				if x > 1.0:
					k += 1
			return k
		say("SEAM|%s|points=%d|ray misses=%d|ray normal off its facet: median %.2f deg, worst %.2f deg|ray height off the smooth field (facet approximation, not an error) worst %.4f m|cylinder drop normal off facet: median %.2f, worst %.2f deg, %d over 1 deg, %d empty|capsule: median %.2f, worst %.2f deg, %d over 1 deg, %d empty" % [
			set_name, pts.size(), ray_miss, rd[0], rd[1], ray_y_err, cd[0], cd[1], over1.call(dev["cylinder"]), false_stop["cylinder"],
			pd[0], pd[1], over1.call(dev["capsule"]), false_stop["capsule"]])
		summary("seam normals " + set_name, "ray misses %d of %d; ray normal worst %.2f deg off; cylinder rest normal worst %.2f deg off (%d over 1 deg); capsule worst %.2f deg (%d over 1 deg)" % [
			ray_miss, pts.size(), rd[1], cd[1], over1.call(dev["cylinder"]), pd[1], over1.call(dev["capsule"])])
		check("rays never fall through " + set_name, ray_miss == 0)
	# rays exactly on T-junction vertices and between
	var miss := 0
	var cnt := 0
	for k in range(1, 80):
		for x in [64.0, 128.0]:
			for z in [Level.gcoord(0, k % 40, 40), Level.gcoord(128, k % 40, 40)]:
				cnt += 1
				if _ray_down(Vector3(x, 0, z)) == null:
					miss += 1
	check("rays exactly on seam vertices hit", miss == 0, "%d of %d missed" % [miss, cnt])
	# horizontal slides at small clearance across T-junction seams on the flat-topped stair landing
	# are not possible (no seam there); slides across sloped seams are covered by the walk.


# ======================================================================== Q3: creature ground probes
func suite_probe() -> void:
	var dts := {"60 fps": 1.0 / 60.0, "long frame 0.1 s": 0.1}
	var speeds := {"walk 3 m/s (plodder)": 3.0, "6 m/s (darter, fastest named)": 6.0, "12 m/s (creature_speed_max)": 12.0}
	# per-ray cost alone, for the cap
	var ray_cost := []
	for r in ROUNDS:
		var t0 := Time.get_ticks_usec()
		for i in 2000:
			var x := 4.0 + fmod(i * 7.31, 56.0)
			var z := 4.0 + fmod(i * 3.17, 56.0)
			rq.from = Vector3(x, Level.hf(x, z) + 0.4, z)
			rq.to = Vector3(x, Level.hf(x, z) - 0.4, z)
			st.intersect_ray(rq)
		ray_cost.append(float(Time.get_ticks_usec() - t0) / 2000.0)
	var rc := med_worst(ray_cost)
	say("PROBE|one ground ray (0.8 m, from GDScript, incl. loop): median %.2f us, worst round %.2f us" % [rc[0], rc[1]])
	summary("one ray", "%.2f us (median of 5 rounds of 2000)" % rc[0])
	var piece_cost_24 := 0.0
	for nrays in [1, 2]:
		for n in [12, 24, 48]:
			for dn in dts:
				for sn in speeds:
					var r := probe_run(n, speeds[sn], dts[dn], nrays, 0)
					say("PROBE|rays per piece %d|creatures %d|%s|%s|rays/frame %d|frame %s" % [nrays, n, sn, dn, r.rays, fmt(r.times, "ms")])
					if nrays == 1:
						summary("probes %d creatures, %s, %s" % [n, sn, dn], "%d rays a frame, %s" % [r.rays, fmt(r.times, "ms")])
					if nrays == 1 and n == 24 and dn == "long frame 0.1 s" and speeds[sn] == 12.0:
						piece_cost_24 = med_worst(r.times)[0] / r.rays
	# cap: pieces per creature per frame keeping 24 creatures under 0.5 ms
	for n in [12, 24, 48]:
		var cap := int(floor(500.0 / (piece_cost_24 * n)))
		var r := probe_run(n, 12.0, 0.1, 1, cap)
		var mw := med_worst(r.times)
		say("PROBE|cap %d pieces per creature (%.1f m a frame)|creatures %d|12 m/s, 0.1 s|rays/frame %d|frame %s|creatures cut short a frame %d" % [cap, cap * PROBE, n, r.rays, fmt(r.times, "ms"), r.cut])
		summary("probe cap for %d creatures" % n, "%d pieces (%.1f m) per creature per frame; at 12 m/s in a 0.1 s frame: %d rays, %s" % [cap, cap * PROBE, r.rays, fmt(r.times, "ms")])
		check("capped probes for %d creatures under 0.5 ms (median)" % n, mw[0] < 500.0, "%.3f ms" % (mw[0] / 1000.0))


func probe_run(n: int, speed: float, dt: float, nrays: int, cap: int) -> Dictionary:
	var pos := []
	var dir := []
	for i in n:
		var row := 0 if i % 2 == 0 else 2
		var x := 6.0 + fmod(i * 13.7, 180.0)
		var z := row * 64.0 + 6.0 + fmod(i * 5.3, 52.0)
		pos.append(Vector3(x, Level.hf(x, z), z))
		var a := i * 2.39996
		dir.append(Vector3(cos(a), 0, sin(a)))
	var times := []
	var rays := 0
	var cut := 0
	for rnd in ROUNDS:
		for f in 40:
			rays = 0
			cut = 0
			var t0 := Time.get_ticks_usec()
			for i in n:
				var L := speed * dt
				var k := ceili(L / PROBE - 1e-6)
				var piece: Vector3 = dir[i] * (L / k)
				if cap > 0 and k > cap:
					k = cap
					cut += 1
				var p: Vector3 = pos[i]
				for s in k:
					var np := p + piece
					if np.x < 3 or np.x > 189 or np.z < 3 or np.z > 189:
						dir[i] = -dir[i]
						piece = -piece
						np = p + piece
					if nrays == 1:
						rq.from = Vector3(np.x, p.y + CSTEP, np.z)
						rq.to = Vector3(np.x, p.y - CSTEP, np.z)
						var hit := st.intersect_ray(rq)
						rays += 1
						if hit.is_empty():
							break
						np.y = hit.position.y
					else:
						rq.from = Vector3(np.x, p.y + 0.01, np.z)
						rq.to = Vector3(np.x, p.y - CSTEP, np.z)
						var down := st.intersect_ray(rq)
						rq.from = Vector3(np.x, p.y + CSTEP, np.z)
						rq.to = Vector3(np.x, p.y, np.z)
						var up := st.intersect_ray(rq)
						rays += 2
						if not up.is_empty():
							np.y = up.position.y
						elif not down.is_empty():
							np.y = down.position.y
						else:
							break
					p = np
				pos[i] = p
			times.append(Time.get_ticks_usec() - t0)
	return {"times": times, "rays": rays, "cut": cut}


# ======================================================================== Q5, Q6: navigation
func bake_cell(i: int, j: int, cls: Dictionary) -> NavigationMesh:
	var r: float = cls.radius
	var border: float = r + CELL_SIZE
	var src := NavigationMeshSourceGeometryData3D.new()
	src.add_faces(lv.nav_faces(i, j), Transform3D())
	var nm := NavigationMesh.new()
	nm.cell_size = CELL_SIZE
	nm.cell_height = CELL_SIZE
	nm.agent_radius = r
	nm.agent_height = cls.height
	nm.agent_max_climb = 0.375
	nm.agent_max_slope = 40.0
	nm.border_size = border
	nm.filter_baking_aabb = AABB(Vector3(i * 64.0 - border, -20, j * 64.0 - border), Vector3(64 + 2 * border, 40, 64 + 2 * border))
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	return nm


func make_map(edge_conn: bool) -> RID:
	var m := NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(m, CELL_SIZE)
	NavigationServer3D.map_set_cell_height(m, CELL_SIZE)
	NavigationServer3D.map_set_use_async_iterations(m, false)
	NavigationServer3D.map_set_use_edge_connections(m, edge_conn)
	NavigationServer3D.map_set_active(m, true)
	return m


var all_regions := []


func free_region(r: RID) -> void:
	all_regions.erase(r)
	NavigationServer3D.free_rid(r)


func add_region(m: RID, nm: NavigationMesh) -> RID:
	var reg := NavigationServer3D.region_create()
	all_regions.append(reg)
	NavigationServer3D.region_set_use_async_iterations(reg, false)
	NavigationServer3D.region_set_map(reg, m)
	NavigationServer3D.region_set_transform(reg, Transform3D())
	NavigationServer3D.region_set_navigation_mesh(reg, nm)
	return reg


func wait_sync(m: RID, before: int, limit := 30) -> int:
	for f in range(1, limit + 1):
		await get_tree().process_frame
		if NavigationServer3D.map_get_iteration_id(m) > before:
			return f
	return -1


var meshes := {}   # "class|i,j" -> NavigationMesh
var qp := NavigationPathQueryParameters3D.new()
var qr := NavigationPathQueryResult3D.new()


func path(m: RID, a: Vector3, b: Vector3, post := NavigationPathQueryParameters3D.PATH_POSTPROCESSING_CORRIDORFUNNEL, simplify := false, meta := 0) -> PackedVector3Array:
	qp.map = m
	qp.start_position = a
	qp.target_position = b
	qp.path_postprocessing = post
	qp.simplify_path = simplify
	qp.metadata_flags = meta
	NavigationServer3D.query_path(qp, qr)
	return qr.path


func gp(x: float, z: float) -> Vector3:
	return Vector3(x, Level.hf(x, z), z)


func suite_nav() -> void:
	say("NAV|map has no agent radius in 4.7.2: map_* methods offer cell size and height, edge connection margin, use_edge_connections, link radius, up, async iterations, merge rasterizer scale; the radius is NavigationMesh.agent_radius at bake time")
	say("NAV|default edge connection margin %s, use_edge_connections %s" % [ProjectSettings.get_setting("navigation/3d/default_edge_connection_margin"), ProjectSettings.get_setting("navigation/3d/use_edge_connections")])
	var mem0 := OS.get_static_memory_usage()
	for cls in classes:
		var bt := []
		var polys := 0
		var verts := 0
		var bytes := 0
		for i in 3:
			for j in 3:
				var t0 := Time.get_ticks_usec()
				var nm := bake_cell(i, j, cls)
				bt.append(Time.get_ticks_usec() - t0)
				meshes["%s|%d,%d" % [cls.name, i, j]] = nm
				polys += nm.get_polygon_count()
				verts += nm.get_vertices().size()
				var path_s := "user://nav_%s_%d_%d.res" % [cls.name, i, j]
				ResourceSaver.save(nm, path_s, ResourceSaver.FLAG_COMPRESS)
				var fa := FileAccess.open(path_s, FileAccess.READ)
				bytes += fa.get_length()
				fa.close()
		say("NAV|class %s|bake per cell %s|polygons per cell %d|vertices per cell %d|saved .res (compressed) per cell %.1f KB" % [cls.name, fmt(bt, "ms"), polys / 9, verts / 9, bytes / 9.0 / 1024.0])
		summary("nav bake class " + cls.name, "per cell %s; %d polygons, %d vertices, %.1f KB saved" % [fmt(bt, "ms"), polys / 9, verts / 9, bytes / 9.0 / 1024.0])
	var mem1 := OS.get_static_memory_usage()
	for i in 3:
		for j in 3:
			meshes["r0.4|%d,%d" % [i, j]] = bake_cell(i, j, off_grid_class)
	say("NAV|static memory held by 18 baked meshes (both classes, 9 cells): %.2f MB (%.1f KB per cell per class)" % [(mem1 - mem0) / 1048576.0, (mem1 - mem0) / 18.0 / 1024.0])
	# do the cells join? one map per class and edge-connection setting
	for cname in ["r0.375", "r0.4", "r1.0"]:
		for ec in [false, true]:
			await _seam_test(cname, ec)
	for k in meshes.keys():
		if k.begins_with("r0.4|"):
			meshes.erase(k)
	await _class_maps()


func _seam_test(cname: String, ec: bool) -> void:
	if true:
		var info0 := [NavigationServer3D.get_process_info(NavigationServer3D.INFO_EDGE_MERGE_COUNT), NavigationServer3D.get_process_info(NavigationServer3D.INFO_EDGE_CONNECTION_COUNT), NavigationServer3D.get_process_info(NavigationServer3D.INFO_EDGE_FREE_COUNT)]
		var m := make_map(ec)
		var regs := []
		var it := NavigationServer3D.map_get_iteration_id(m)
		for i in 3:
			for j in 3:
				regs.append(add_region(m, meshes["%s|%d,%d" % [cname, i, j]]))
		var fr: int = await wait_sync(m, it)
		var info := [NavigationServer3D.get_process_info(NavigationServer3D.INFO_EDGE_MERGE_COUNT), NavigationServer3D.get_process_info(NavigationServer3D.INFO_EDGE_CONNECTION_COUNT), NavigationServer3D.get_process_info(NavigationServer3D.INFO_EDGE_FREE_COUNT)]
		var ends := []
		var ok := 0
		var pairs := [[gp(20, 20), gp(170, 20)], [gp(20, 20), gp(20, 170)], [gp(20, 20), gp(170, 170)], [gp(60, 30), gp(70, 30)]]
		for pr in pairs:
			var p := path(m, pr[0], pr[1])
			var end: Vector3 = p[p.size() - 1] if p.size() > 0 else Vector3.INF
			var reach := end.distance_to(pr[1])
			ends.append("%.2f" % reach)
			if reach < 0.5:
				ok += 1
		say("NAV|class %s|edge connections %s|synced after %d frames|edges merged %d, connected %d, free %d (server totals)|paths across seams reaching the target %d of %d (end distance m: %s)" % [cname, ec, fr, info[0], info[1], info[2], ok, pairs.size(), ", ".join(ends)])
		summary("nav seams, class %s, edge connections %s" % [cname, ec], "%d of %d cross-cell paths reach the target; merged edges %d, edge connections %d, free edges %d" % [ok, pairs.size(), info[0], info[1], info[2]])
		if cname == "r0.4":
			check("class r0.4 (off the 0.125 grid) does NOT join on its own, edge connections %s" % ec, ok < pairs.size(), "%d of %d" % [ok, pairs.size()])
		else:
			check("paths cross cells, class %s, edge connections %s" % [cname, ec], ok == pairs.size())
		for reg in regs:
			free_region(reg)
		NavigationServer3D.free_rid(m)
		await frames(2)


func _class_maps() -> void:
	for cls in classes:
		var m := make_map(true)
		var it := NavigationServer3D.map_get_iteration_id(m)
		for i in 3:
			for j in 3:
				add_region(m, meshes["%s|%d,%d" % [cls.name, i, j]])
		var fr: int = await wait_sync(m, it)
		maps[cls.name] = m
		say("NAV|map %s ready after %d frames" % [cls.name, fr])
	var gap_small := path(maps["r0.375"], Vector3(96, 0, 100), Vector3(104, 0, 100))
	var gap_large := path(maps["r1.0"], Vector3(96, 0, 100), Vector3(104, 0, 100))
	say("NAV|through the 1.0 m wall gap: r0.375 path length %.1f m (%d points), r1.0 %.1f m (%d points)" % [_plen(gap_small), gap_small.size(), _plen(gap_large), gap_large.size()])
	await nav_costs()
	await nav_ready()


func _plen(p: PackedVector3Array) -> float:
	var s := 0.0
	for i in range(1, p.size()):
		s += p[i].distance_to(p[i - 1])
	return s


func nav_costs() -> void:
	var m: RID = maps["r0.375"]
	var dist_pairs := {}
	for d in [10.0, 60.0, 150.0]:
		var prs := []
		for k in 10:
			var z := 8.0 + k * 4.5
			var x0: float = 60.0 - d * 0.5 if d < 100 else 20.0
			if d == 10.0:
				x0 = 59.0 + k
			prs.append([gp(x0, z), gp(x0 + d, z)])
		dist_pairs[d] = prs
	var variants := {
		"query_path corridorfunnel, metadata none": [NavigationPathQueryParameters3D.PATH_POSTPROCESSING_CORRIDORFUNNEL, false, 0],
		"query_path corridorfunnel, metadata all (default flags 7)": [NavigationPathQueryParameters3D.PATH_POSTPROCESSING_CORRIDORFUNNEL, false, 7],
		"query_path corridorfunnel + simplify_path": [NavigationPathQueryParameters3D.PATH_POSTPROCESSING_CORRIDORFUNNEL, true, 0],
		"query_path edgecentered": [NavigationPathQueryParameters3D.PATH_POSTPROCESSING_EDGECENTERED, false, 0],
		"query_path none": [NavigationPathQueryParameters3D.PATH_POSTPROCESSING_NONE, false, 0],
	}
	for d in dist_pairs:
		for vn in variants:
			var v: Array = variants[vn]
			var times := []
			var pts := 0
			var plen := 0.0
			var reached := 0
			for r in ROUNDS:
				for pr in dist_pairs[d]:
					var t0 := Time.get_ticks_usec()
					var p := path(m, pr[0], pr[1], v[0], v[1], v[2])
					times.append(Time.get_ticks_usec() - t0)
					pts = p.size()
					plen = _plen(p)
					if p.size() > 0 and p[p.size() - 1].distance_to(pr[1]) < 0.5:
						reached += 1
			say("NAVCOST|%d m|%s|%s|last path %d points, %.1f m|reached target %d of %d" % [d, vn, fmt(times), pts, plen, reached, times.size()])
			if vn.begins_with("query_path corridorfunnel, metadata none"):
				summary("path %d m (query_path, funnel, no metadata)" % d, fmt(times))
		var times2 := []
		for r in ROUNDS:
			for pr in dist_pairs[d]:
				var t0 := Time.get_ticks_usec()
				NavigationServer3D.map_get_path(m, pr[0], pr[1], true)
				times2.append(Time.get_ticks_usec() - t0)
		say("NAVCOST|%d m|map_get_path optimize=true|%s" % [d, fmt(times2)])
	# where does a short query's time go? closest point on the map, and a path on a one-cell map
	var tc := []
	for r in ROUNDS:
		for k in 50:
			var t0 := Time.get_ticks_usec()
			NavigationServer3D.map_get_closest_point(m, gp(20.0 + k, 30.0))
			tc.append(Time.get_ticks_usec() - t0)
	say("NAVCOST|map_get_closest_point on the 9-cell map|%s" % fmt(tc))
	var m1 := make_map(true)
	var it1 := NavigationServer3D.map_get_iteration_id(m1)
	add_region(m1, meshes["r0.375|0,0"])
	await wait_sync(m1, it1)
	var t1 := []
	for r in ROUNDS:
		for k in 50:
			var t0 := Time.get_ticks_usec()
			path(m1, gp(20.0 + k * 0.5, 20.0), gp(30.0 + k * 0.5, 20.0))
			t1.append(Time.get_ticks_usec() - t0)
	say("NAVCOST|10 m path on a one-cell map (250 polygons)|%s" % fmt(t1))
	summary("10 m path, one-cell map against 9-cell map", "%s (9-cell: see path 10 m row)" % fmt(t1))
	NavigationServer3D.free_rid(m1)
	# 24 path queries in one frame (creatures to the party, 5 to 25 m, across cells)
	var ft := []
	for r in ROUNDS:
		for f in 20:
			var t0 := Time.get_ticks_usec()
			for c in 24:
				var a := gp(40.0 + fmod(c * 9.7, 50.0), 10.0 + fmod(c * 4.1 + f, 40.0))
				var b := gp(64.0 + fmod(c * 1.3, 8.0), 30.0)
				path(m, a, b)
			ft.append(Time.get_ticks_usec() - t0)
	say("NAVCOST|24 path queries in one frame (5 to 25 m)|%s" % fmt(ft, "ms"))
	summary("24 path queries in one frame", fmt(ft, "ms"))
	await frames(1)


func nav_ready() -> void:
	# (a) fresh map and region made in this call
	var m := make_map(true)
	var reg := add_region(m, meshes["r0.375|0,0"])
	var p := path(m, gp(10, 10), gp(50, 50))
	say("NAVREADY|fresh map, region added in this call, query in the same call: %d points (empty=%s)" % [p.size(), p.is_empty()])
	check("fresh map not ready in the adding call (empty path)", p.is_empty())
	var fr := -1
	for f in range(1, 20):
		await get_tree().process_frame
		if path(m, gp(10, 10), gp(50, 50)).size() > 0:
			fr = f
			break
	say("NAVREADY|fresh map answers after %d frame(s) (async off, fixed-fps 60)" % fr)
	free_region(reg)
	NavigationServer3D.free_rid(m)
	# (b) map ready with 8 cells; cell (2,0) added in a call and queried into at once
	var m2 := make_map(true)
	var it := NavigationServer3D.map_get_iteration_id(m2)
	var regs := []
	for i in 3:
		for j in 3:
			if not (i == 2 and j == 0):
				regs.append(add_region(m2, meshes["r0.375|%d,%d" % [i, j]]))
	await wait_sync(m2, it)
	var target := gp(160, 20)
	regs.append(add_region(m2, meshes["r0.375|2,0"]))
	var p2 := path(m2, gp(100, 20), target)
	var end: Vector3 = p2[p2.size() - 1] if p2.size() > 0 else Vector3.INF
	say("NAVREADY|ready map, neighbour cell added in this call, query into it: %d points, ends at (%.2f, %.2f), %.2f m short of the target" % [p2.size(), end.x, end.z, end.distance_to(target)])
	check("query in the adding call returns the old map (path stops at the border)", p2.size() > 0 and absf(end.x - 128.0) < 1.0)
	var fr2 := -1
	for f in range(1, 20):
		await get_tree().process_frame
		var pp := path(m2, gp(100, 20), target)
		if pp.size() > 0 and pp[pp.size() - 1].distance_to(target) < 0.5:
			fr2 = f
			break
	say("NAVREADY|the added cell answers after %d frame(s)" % fr2)
	summary("navigation readiness", "fresh map: empty path in the adding call, answers after %d frame; added cell: old path ending at the border (x=%.2f) in the adding call, answers after %d frame" % [fr, end.x, fr2])
	for r in regs:
		free_region(r)
	NavigationServer3D.free_rid(m2)


# ======================================================================== Q4: thinking
var party_feet := Vector3.ZERO
var bodies_reg := []     # registry stand-in: [centre, radius]


func think_one(c: Dictionary, sight_rays: int) -> int:
	var q := 0
	# sight: eye point to the party's view point (rule 6), one ray (or one per hero, variant)
	var eye: Vector3 = c.feet + Vector3(0, c.height * 0.85, 0)
	for k in sight_rays:
		rq.from = eye
		rq.to = party_feet + Vector3(0.3 * k - 0.45 * float(sight_rays > 1), 1.6, 0)
		st.intersect_ray(rq)
		q += 1
	# nearness and slots: the registry, game arithmetic (no engine query)
	var near := 0
	for b in bodies_reg:
		var d: float = Vector2(b[0].x - c.feet.x, b[0].z - c.feet.z).length() - b[1] - c.radius
		if d < 1.2:
			near += 1
	# one path query (rule 23)
	path(maps[c.cls], c.feet, party_feet)
	q += 1
	return q


func suite_think() -> void:
	party_feet = gp(100, 30)
	var cs := []
	for i in 96:
		var a := i * 2.39996
		var rr := 5.0 + fmod(i * 3.7, 20.0)
		var x := 100.0 + cos(a) * rr
		var z := 30.0 + sin(a) * rr
		var big := i % 3 == 0
		cs.append({"feet": gp(x, z), "height": 2.0 if big else 1.6, "radius": 0.6 if big else 0.35, "cls": "r1.0" if big else "r0.375"})
		bodies_reg.append([gp(x, z), 0.6 if big else 0.35])
	# one by one
	var t_ray := []; var t_ray4 := []; var t_reg := []; var t_path := []; var t_think := []; var t_think4 := []
	for r in ROUNDS:
		for i in 48:
			var c: Dictionary = cs[i]
			var eye: Vector3 = c.feet + Vector3(0, c.height * 0.85, 0)
			var t0 := Time.get_ticks_usec()
			rq.from = eye; rq.to = party_feet + Vector3(0, 1.6, 0)
			st.intersect_ray(rq)
			t_ray.append(Time.get_ticks_usec() - t0)
			t0 = Time.get_ticks_usec()
			for k in 4:
				rq.from = eye; rq.to = party_feet + Vector3(0.3 * k - 0.45, 1.6, 0)
				st.intersect_ray(rq)
			t_ray4.append(Time.get_ticks_usec() - t0)
			t0 = Time.get_ticks_usec()
			var near := 0
			for b in bodies_reg.slice(0, 48):
				var d: float = Vector2(b[0].x - c.feet.x, b[0].z - c.feet.z).length() - b[1] - c.radius
				if d < 1.2:
					near += 1
			t_reg.append(Time.get_ticks_usec() - t0)
			t0 = Time.get_ticks_usec()
			path(maps[c.cls], c.feet, party_feet)
			t_path.append(Time.get_ticks_usec() - t0)
			t0 = Time.get_ticks_usec()
			think_one(c, 1)
			t_think.append(Time.get_ticks_usec() - t0)
			t0 = Time.get_ticks_usec()
			think_one(c, 4)
			t_think4.append(Time.get_ticks_usec() - t0)
	say("THINK|sight ray (1)|%s" % fmt(t_ray))
	say("THINK|sight rays to four heroes (4)|%s" % fmt(t_ray4))
	say("THINK|registry nearness scan over 48 bodies (GDScript, no engine query)|%s" % fmt(t_reg))
	say("THINK|path query to the party (5 to 25 m)|%s" % fmt(t_path))
	say("THINK|one think: 1 sight ray + registry scan + 1 path|%s" % fmt(t_think))
	say("THINK|one think with 4 sight rays|%s" % fmt(t_think4))
	var ray_med: float = med_worst(t_ray)[0]
	summary("one think (1 ray + registry over 48 + 1 path)", "%s; = %.0f rays; the path alone %s" % [fmt(t_think), med_worst(t_think)[0] / maxf(ray_med, 0.01), fmt(t_path)])
	# N thinking in one frame (registry trimmed to N bodies)
	var all_reg := bodies_reg.duplicate()
	var per_think := {}
	for n in [8, 16, 24, 48, 96]:
		bodies_reg = all_reg.slice(0, n)
		var ft := []
		for r in ROUNDS:
			for f in 20:
				var t0 := Time.get_ticks_usec()
				for i in n:
					think_one(cs[i], 1)
				ft.append(Time.get_ticks_usec() - t0)
		var mw := med_worst(ft)
		per_think[n] = mw[0] / n
		say("THINK|%d creatures thinking in one frame|%s" % [n, fmt(ft, "ms")])
		summary("%d thinks in one frame" % n, fmt(ft, "ms"))
		# spread over think_interval 0.2 s at 60 fps = 12 frames
		var k := ceili(n / 12.0)
		var ft2 := []
		for r in ROUNDS:
			for f in 24:
				var t0 := Time.get_ticks_usec()
				for i in k:
					think_one(cs[(f * k + i) % n], 1)
				ft2.append(Time.get_ticks_usec() - t0)
		say("THINK|%d creatures spread over 12 frames (think_interval 0.2 s at 60 fps): %d a frame|%s" % [n, k, fmt(ft2, "ms")])
		summary("%d creatures spread over 12 frames (%d a frame)" % [n, k], fmt(ft2, "ms"))
	bodies_reg = all_reg.slice(0, 24)
	var pt: float = per_think[24]
	say("THINK|per think at 24 awake: %.1f us -> %d thinks fit in 1 ms, %d in 2 ms (this machine only)" % [pt, int(1000.0 / pt), int(2000.0 / pt)])
	summary("thinks that fit in one frame here", "%d in 1 ms, %d in 2 ms (%.1f us a think; reference machine must re-measure)" % [int(1000.0 / pt), int(2000.0 / pt), pt])


# ======================================================================== Q7: shots
func suite_shots() -> void:
	var sph := SphereShape3D.new(); sph.radius = 0.15
	var sq := PhysicsShapeQueryParameters3D.new(); sq.shape = sph; sq.collision_mask = 1
	for n in [20, 64]:
		for spd in [22.0, 80.0]:
			for dt in [1.0 / 60.0, 0.1]:
				var tr := []; var ts := []
				var hits := 0
				for r in ROUNDS:
					for f in 30:
						var t0 := Time.get_ticks_usec()
						for s in n:
							var a: float = s * 0.7 + f * 0.05
							var from := Vector3(104.0 + 3.0 * cos(a), 1.2 + 0.03 * (s % 10), 100.0 + 9.0 * sin(a))
							var d := Vector3(-1.0, -0.05, 0.2 * sin(a * 3.0)).normalized()
							rq.from = from
							rq.to = from + d * spd * dt
							if not st.intersect_ray(rq).is_empty():
								hits += 1
						tr.append(Time.get_ticks_usec() - t0)
						t0 = Time.get_ticks_usec()
						for s in n:
							var a: float = s * 0.7 + f * 0.05
							var from := Vector3(104.0 + 3.0 * cos(a), 1.2 + 0.03 * (s % 10), 100.0 + 9.0 * sin(a))
							var d := Vector3(-1.0, -0.05, 0.2 * sin(a * 3.0)).normalized()
							sq.transform = Transform3D(Basis(), from)
							sq.motion = d * spd * dt
							st.cast_motion(sq)
						ts.append(Time.get_ticks_usec() - t0)
				var label := "%d shots, %.0f m/s, %s" % [n, spd, "60 fps" if dt < 0.05 else "0.1 s frame"]
				say("SHOTS|%s|rays: %s|sphere r0.15 casts: %s|ray hits %.0f%%" % [label, fmt(tr, "ms"), fmt(ts, "ms"), 100.0 * hits / (ROUNDS * 30 * n)])
				if n == 20:
					summary("shots " + label, "rays %s; sphere casts %s" % [fmt(tr, "ms"), fmt(ts, "ms")])

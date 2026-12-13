# PROTOTYPE - NOT FOR PRODUCTION
# ADR-0010 probes. Run: timeout 300 godot --headless --fixed-fps 60 --path . -- --suite=<name>
extends Node3D

const Geom := preload("res://geom.gd")
const Mover := preload("res://mover.gd")
const DTS := [1.0 / 240.0, 1.0 / 144.0, 1.0 / 60.0, 1.0 / 30.0, 0.1, 0.2]

var suite := "move"
var frame := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--suite="):
			suite = a.substr(8)
	print("ENGINE|", ProjectSettings.get_setting("physics/3d/physics_engine"), "|edge_removal=",
		ProjectSettings.get_setting("physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal"),
		"|face_index=", ProjectSettings.get_setting("physics/jolt_physics_3d/queries/enable_ray_cast_face_index"))


func _process(_d: float) -> void:
	frame += 1
	if frame != 2:
		return
	match suite:
		"move": suite_move()
		"nav": await suite_nav()
		"shots": suite_shots()
		"faceidx": suite_faceidx()
		"creatures": suite_creatures()
		"grid": suite_grid()
		"nav9": await suite_nav9()
		"water": suite_water()
	get_tree().quit()


# ------------------------------------------------------------------ movement scenarios
func new_space() -> RID:
	return PhysicsServer3D.space_create()   # never activated: queries still answer (world-query spike Q9)


func scen(name: String, dt: float) -> Dictionary:
	var sp := new_space()
	var g := Geom.new()
	var d := {"space": sp, "geom": g, "parts": {}, "start": Vector3.ZERO, "vel": Vector3(5, 0, 0), "time": 3.0, "script": Callable()}
	var fl := func(x0: float, z0: float, x1: float, z1: float, y := 0.0) -> void:
		g.add_mesh(sp, Geom.floor_faces(x0, z0, x1, z1, y))
	match name:
		"stairs5", "stairs9":
			fl.call(-5, -3, 20, 3)
			for k in range(1, 6):
				g.add_mesh(sp, Geom.box_faces(Vector3(2 + 0.6 * (k - 1), 0, -3), Vector3(2 + 0.6 * k, 0.4 * k, 3)))
			g.add_mesh(sp, Geom.box_faces(Vector3(5, 0, -3), Vector3(9, 2.0, 3)))
			for j in range(1, 5):
				g.add_mesh(sp, Geom.box_faces(Vector3(9 + 0.6 * (j - 1), 0, -3), Vector3(9 + 0.6 * j, 2.0 - 0.4 * j, 3)))
			d["vel"] = Vector3(7 if name == "stairs5" else 9, 0, 0)
			d["time"] = 2.0
		"ramp40":
			fl.call(-5, -3, 20, 3)
			g.add_mesh(sp, Geom.ramp_faces(2, 6, -3, 3, 0, 40.0))
			var top := 4.0 * tan(deg_to_rad(40.0))
			g.add_mesh(sp, Geom.box_faces(Vector3(6, 0, -3), Vector3(14, top, 3)))
			d["time"] = 2.0
		"ramp45":
			fl.call(-5, -3, 20, 3)
			g.add_mesh(sp, Geom.ramp_faces(2, 6, -3, 3, 0, 45.0))
			d["time"] = 2.0
		"slide50":
			fl.call(-5, -3, 20, 3)
			g.add_mesh(sp, Geom.box_faces(Vector3(-4, 0, -3), Vector3(0, 2.0, 3)))
			var run := 2.0 / tan(deg_to_rad(50.0))
			var w := Geom.ramp_faces(0, run, -3, 3, 0, 50.0)
			g.add_mesh(sp, w, Transform3D(Basis(Vector3.UP, PI), Vector3(run, 0, 0)))
			d["start"] = Vector3(-1, 2, 0)
			d["vel"] = Vector3(2, 0, 0)
			d["time"] = 2.0
		"wall30":
			fl.call(-5, -10, 20, 10)
			g.add_mesh(sp, Geom.box_faces(Vector3(5, 0, -10), Vector3(5.5, 3, 10)))
			d["vel"] = Vector3(1, 0, 0.577350269).normalized() * 5.0
			d["time"] = 2.0
		"corner":
			fl.call(-5, -10, 20, 10)
			g.add_mesh(sp, Geom.box_faces(Vector3(5, 0, -10), Vector3(5.5, 3, 2.5)))
			g.add_mesh(sp, Geom.box_faces(Vector3(-5, 0, 2), Vector3(5.5, 3, 2.5)))
			d["vel"] = Vector3(1, 0, 0.6).normalized() * 5.0
			d["time"] = 3.0
		"tunnel":
			fl.call(-5, -3, 30, 3)
			g.add_mesh(sp, Geom.box_faces(Vector3(5, 0, -3), Vector3(5.05, 3, 3)))
			d["vel"] = Vector3(17, 0, 0)
			d["time"] = 1.0
		"ledge5":
			fl.call(-5, -3, 20, 3)
			g.add_mesh(sp, Geom.box_faces(Vector3(-5, 0, -3), Vector3(0, 5, 3)))
			d["start"] = Vector3(-1, 5, 0)
			d["time"] = 2.0
		"ledge_far":
			fl.call(-5, -3, 40, 3)
			g.add_mesh(sp, Geom.box_faces(Vector3(-5, 0, -3), Vector3(0, 20, 3)))
			d["start"] = Vector3(-1, 20, 0)
			d["time"] = 3.0
		"seams":
			# four chunk bodies: cells x<20 and x>=20, each cut at z=0; walk across both seams
			fl.call(-5, -10, 20, 0); fl.call(-5, 0, 20, 10); fl.call(20, -10, 45, 0); fl.call(20, 0, 45, 10)
			d["start"] = Vector3(0, 0, 0)
			d["vel"] = Vector3(5, 0, 0)
			d["time"] = 7.0
		"seams_diag":
			fl.call(-5, -10, 20, 0); fl.call(-5, 0, 20, 10); fl.call(20, -10, 45, 0); fl.call(20, 0, 45, 10)
			d["start"] = Vector3(14, 0, -6)
			d["vel"] = Vector3(1, 0, 1).normalized() * 5.0
			d["time"] = 2.0
		"seams_along":
			fl.call(-5, -10, 20, 0); fl.call(-5, 0, 20, 10); fl.call(20, -10, 45, 0); fl.call(20, 0, 45, 10)
			d["start"] = Vector3(20, 0, -8)
			d["vel"] = Vector3(0, 0, 5)
			d["time"] = 3.0
		"gap03", "gap05", "gap10":
			var w := {"gap03": 0.3, "gap05": 0.5, "gap10": 1.0}[name] as float
			fl.call(-5, -3, 5, 3)
			fl.call(5 + w, -3, 20, 3)
			fl.call(-5, -3, 20, 3, -3.0)
			d["time"] = 2.0
		"lift", "lift_roof":
			fl.call(-5, -5, 5, 5)
			var p := g.add_mesh(sp, Geom.box_faces(Vector3(-1, 0, -1), Vector3(1, 0.2, 1)), Transform3D(), Geom.LAYER_PART)
			d["parts"][p.get_id()] = [Transform3D(), Transform3D()]
			d["part"] = p
			d["start"] = Vector3(0, 0.2, 0)
			d["vel"] = Vector3.ZERO
			d["time"] = 3.0
			if name == "lift_roof":
				g.add_mesh(sp, Geom.box_faces(Vector3(-3, 4.0, -3), Vector3(3, 4.5, 3)))
			d["script"] = func(t: float) -> Transform3D:
				var y := 0.0
				if t < 1.0: y = 6.0 * t
				elif t < 1.5: y = 6.0
				else: y = maxf(0.0, 6.0 - 6.0 * (t - 1.5))
				return Transform3D(Basis(), Vector3(0, y, 0))
		"slider":
			fl.call(-5, -5, 15, 5)
			var p := g.add_mesh(sp, Geom.box_faces(Vector3(-1, 0, -1), Vector3(1, 0.2, 1)), Transform3D(), Geom.LAYER_PART)
			d["parts"][p.get_id()] = [Transform3D(), Transform3D()]
			d["part"] = p
			d["start"] = Vector3(0.3, 0.2, 0)
			d["vel"] = Vector3.ZERO
			d["time"] = 2.0
			d["script"] = func(t: float) -> Transform3D:
				return Transform3D(Basis(), Vector3(6.0 * minf(t, 1.0), 0, 0))
		"turner":
			fl.call(-5, -5, 5, 5)
			var p := g.add_mesh(sp, Geom.box_faces(Vector3(-1.2, 0, -1.2), Vector3(1.2, 0.2, 1.2)), Transform3D(), Geom.LAYER_PART)
			d["parts"][p.get_id()] = [Transform3D(), Transform3D()]
			d["part"] = p
			d["start"] = Vector3(0.6, 0.2, 0)
			d["vel"] = Vector3.ZERO
			d["time"] = 1.0
			d["script"] = func(t: float) -> Transform3D:
				return Transform3D(Basis(Vector3.UP, PI * 0.5 * minf(t, 1.0)), Vector3.ZERO)
		"pusher":
			fl.call(-5, -5, 5, 5)
			g.add_mesh(sp, Geom.box_faces(Vector3(1.0, 0, -3), Vector3(1.5, 3, 3)))
			var p := g.add_mesh(sp, Geom.box_faces(Vector3(-2, 0.05, -1), Vector3(-0.5, 2.5, 1)), Transform3D(), Geom.LAYER_PART)
			d["parts"][p.get_id()] = [Transform3D(), Transform3D()]
			d["part"] = p
			d["start"] = Vector3(0, 0, 0)
			d["vel"] = Vector3.ZERO
			d["time"] = 2.0
			d["script"] = func(t: float) -> Transform3D:
				return Transform3D(Basis(), Vector3(2.0 * t, 0, 0))
		"water_wade", "water_wade03", "water_edge", "water_fall", "water_skirt", "bridge_low", "bridge_high", "bridge_high_wade", "ferry":
			# shore y=0 for x<0; bed shelving 0.25 m per m from x=0; water surface y=0. deep_water: top faces
			# at the surface from the line where depth passes wade_depth; the edge: a layer 3 wall (water_skirt:
			# instead a skirt from the surface down to the bed, layer 1, the rejected first shape).
			var wd := 0.3 if name == "water_wade03" else 0.5
			var xe := wd / 0.25
			fl.call(-10, -6, 0, 6)
			var bed := PackedVector3Array()
			Geom.quad(bed, Vector3(0, 0, -6), Vector3(12, -3, -6), Vector3(12, -3, 6), Vector3(0, 0, 6))
			g.add_mesh(sp, bed)
			var deep := PackedVector3Array()
			Geom.quad(deep, Vector3(xe, 0, -6), Vector3(xe, 0, 6), Vector3(12, 0, 6), Vector3(12, 0, -6))
			if name == "water_skirt":
				Geom.quad(deep, Vector3(xe, -wd, -6), Vector3(xe, -wd, 6), Vector3(xe, 0, 6), Vector3(xe, 0, -6))
			var drid := g.add_mesh(sp, deep)
			# the edge: a wall on layer 3 (bodies only, not MASK_WORLD) from the bed up to 2 m above the surface,
			# cut to 0.01 m under a baked deck's lowest face where the deck spans the edge line (z -1..1)
			var deck_bottom := {"bridge_low": 0.3, "bridge_high": 1.6, "bridge_high_wade": 1.6}.get(name, -1.0) as float
			if name != "water_skirt":
				var edge := PackedVector3Array()
				var cut := minf(2.0, deck_bottom - 0.01) if deck_bottom > 0.0 else 2.0
				var seam_z := 1.0
				for a in OS.get_cmdline_user_args():
					if a.begins_with("--seam="):
						seam_z = float(a.substr(7))
				if OS.get_cmdline_user_args().has("--one-quad") and deck_bottom < 0.0:
					Geom.quad(edge, Vector3(xe, -wd, -6), Vector3(xe, -wd, 6), Vector3(xe, 2.0, 6), Vector3(xe, 2.0, -6))
				else:
					Geom.quad(edge, Vector3(xe, -wd, -6), Vector3(xe, -wd, -seam_z), Vector3(xe, 2.0, -seam_z), Vector3(xe, 2.0, -6))
					Geom.quad(edge, Vector3(xe, -wd, -seam_z), Vector3(xe, -wd, seam_z), Vector3(xe, cut, seam_z), Vector3(xe, cut, -seam_z))
					Geom.quad(edge, Vector3(xe, -wd, seam_z), Vector3(xe, -wd, 6), Vector3(xe, 2.0, 6), Vector3(xe, 2.0, seam_z))
				g.add_mesh(sp, edge, Transform3D(), 4)
			if deck_bottom > 0.0:
				g.add_mesh(sp, Geom.box_faces(Vector3(-2, deck_bottom, -1), Vector3(8, deck_bottom + 0.2, 1)))
			d["deep"] = {drid.get_id(): true}
			d["start"] = Vector3(-3, 0, 0)
			d["vel"] = Vector3(3, 0, 0)
			d["time"] = 4.0
			if name == "water_edge":
				d["start"] = Vector3(1.0, -0.25, -4)
				d["vel"] = Vector3(0.5, 0, 1).normalized() * 3.0
				d["time"] = 3.0
			if name == "bridge_low" or name == "bridge_high":
				d["start"] = Vector3(-1.5, deck_bottom + 0.2, 0)
				d["time"] = 2.0   # 6 m along the deck, across the edge line at x = 2
			if name == "bridge_high_wade":
				d["start"] = Vector3(1.0, -0.25, 0)   # wading under the deck (deck bottom 1.6 m, wall cut at 1.59 m)
			if name == "ferry":
				# a part (layer 2) carrying the body from x = -1 to x = 5 across the edge line at deck height
				var p := g.add_mesh(sp, Geom.box_faces(Vector3(-1, 0.3, -1), Vector3(1, 0.5, 1)), Transform3D(), Geom.LAYER_PART)
				d["parts"][p.get_id()] = [Transform3D(), Transform3D()]
				d["part"] = p
				d["start"] = Vector3(0, 0.5, 0)
				d["vel"] = Vector3.ZERO
				d["time"] = 3.0
				d["script"] = func(t: float) -> Transform3D:
					return Transform3D(Basis(), Vector3(3.0 * minf(t, 2.0), 0, 0))
			if name == "water_fall":
				g.add_mesh(sp, Geom.box_faces(Vector3(4, 0, -1), Vector3(6, 5, 1)))
				d["start"] = Vector3(5, 5, 0)
				d["time"] = 2.0
	return d


func run_scen(name: String, dt: float) -> Dictionary:
	var d := scen(name, dt)
	var sp: RID = d["space"]
	var m := Mover.new(PhysicsServer3D.space_get_direct_state(sp))
	m.feet = d["start"]
	m.parts = d["parts"]
	m.deep = d.get("deep", {})
	m.last_ground = m.feet
	m.walk(0.0, Vector3.ZERO)   # place_at's ground probe: sets the ground and the part underfoot
	var steps := int(round(float(d["time"]) / dt))
	var t := 0.0
	var max_q := 0
	var tot_q := 0
	var usec := 0
	var worst_us := 0
	var max_part_overlap := 0.0
	var static_overlap_frames := 0
	var lift_err := 0.0
	var part_xform := Transform3D()
	var frozen := false
	var landed := []
	for i in steps:
		t += dt
		if d.has("part"):
			var p: RID = d["part"]
			var old: Transform3D = part_xform
			var nw: Transform3D = old if frozen else (d["script"] as Callable).call(t)
			PhysicsServer3D.body_set_state(p, PhysicsServer3D.BODY_STATE_TRANSFORM, nw)
			m.parts[p.get_id()] = [old, nw]
			part_xform = nw
		m.queries = 0
		var ev_before: int = m.events.size()
		var t0 := Time.get_ticks_usec()
		m.step(dt, d["vel"])
		var us := Time.get_ticks_usec() - t0
		usec += us
		worst_us = maxi(worst_us, us)
		max_q = maxi(max_q, m.queries)
		tot_q += m.queries
		# owner's settle: a part blocked by the party goes back to its frame-start transform and stops
		for k in range(ev_before, m.events.size()):
			if m.events[k][0] == "blocked" and d.has("part") and not frozen:
				var p: RID = d["part"]
				var back: Transform3D = m.parts[p.get_id()][0]
				PhysicsServer3D.body_set_state(p, PhysicsServer3D.BODY_STATE_TRANSFORM, back)
				part_xform = back
				frozen = true
		# checks: the unlifted body (shrunk 2 mm) must not overlap a cell; record part overlap
		var chk := PhysicsShapeQueryParameters3D.new()
		var cyl := CylinderShape3D.new(); cyl.radius = 0.398; cyl.height = 1.796
		chk.shape = cyl
		chk.transform = Transform3D(Basis(), m.feet + Vector3(0, 0.003 + 0.898, 0))
		if m.state != Mover.S.SLIDE and not name.begins_with("ramp"):
			for h in PhysicsServer3D.space_get_direct_state(sp).intersect_shape(chk, 8):
				if (h["rid"] as RID).get_id() in m.parts:
					max_part_overlap = maxf(max_part_overlap, 1.0)
				else:
					static_overlap_frames += 1
		if d.has("part") and name in ["lift", "slider", "turner"] and m.state != Mover.S.AIR:
			var top := part_xform.origin.y + 0.2
			lift_err = maxf(lift_err, absf(m.feet.y - top))
	for e in m.events:
		if e[0] == "landed":
			landed.append("h=%.4f v=%.3f" % [e[1], e[2]])
	var evn := {}
	for e in m.events:
		evn[e[0]] = evn.get(e[0], 0) + 1
	(d["geom"] as Geom).free_all()
	PhysicsServer3D.free_rid(sp)
	return {"end": m.feet, "state": m.state, "events": evn, "landed": landed, "blocked_pieces": m.blocked_pieces,
		"q_max": max_q, "q_mean": float(tot_q) / steps, "us_mean": float(usec) / steps, "us_worst": worst_us,
		"static_overlap_frames": static_overlap_frames, "part_overlap": max_part_overlap, "lift_err": lift_err,
		"overlap_static_starts": m.overlap_static}


func suite_water() -> void:
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--names="):
			only = a.substr(8)
	var names := ["water_wade", "water_wade03", "water_edge", "water_fall"] if only == "" else Array(only.split(","))
	for n in names:
		var ends := []
		for dt in DTS:
			var r := run_scen(n, dt)
			ends.append(r["end"])
			print("WATER|%s|dt=%.4f|end=(%.4f,%.4f,%.4f)|state=%d|events=%s|landed=%s|blocked_pieces=%d|q_max=%d|us_mean=%.1f" % [
				n, dt, r["end"].x, r["end"].y, r["end"].z, r["state"], str(r["events"]), str(r["landed"]), r["blocked_pieces"], r["q_max"], r["us_mean"]])
		var spread := 0.0
		for e in ends:
			for e2 in ends:
				spread = maxf(spread, (e as Vector3).distance_to(e2))
		print("SPREAD|%s|%.4f m" % [n, spread])


func suite_nav9() -> void:
	# the navigation window: 3 x 3 cells of the same pillared mesh as suite_nav, at both radii
	var tree := get_tree()
	for radius in [0.375, 1.0]:
		var nm := bake_cell(radius, 1.75 if radius < 0.5 else 3.0, true)
		var map := NavigationServer3D.map_create()
		NavigationServer3D.map_set_cell_size(map, 0.125)
		NavigationServer3D.map_set_cell_height(map, 0.125)
		NavigationServer3D.map_set_use_async_iterations(map, false)
		NavigationServer3D.map_set_active(map, true)
		var regs := []
		for cx in 3:
			for cz in 3:
				var r := NavigationServer3D.region_create()
				NavigationServer3D.region_set_use_async_iterations(r, false)
				NavigationServer3D.region_set_transform(r, Transform3D(Basis(), Vector3(cx * 64, 0, cz * 64)))
				NavigationServer3D.region_set_navigation_mesh(r, nm)
				NavigationServer3D.region_set_map(r, map)
				regs.append(r)
		for k in 3:
			await tree.physics_frame
		var qp := NavigationPathQueryParameters3D.new()
		qp.map = map
		var qr := NavigationPathQueryResult3D.new()
		var cases := {"10m": [Vector3(66, 0, 66), Vector3(73, 0, 73)], "60m_cross_seam": [Vector3(104, 0, 66), Vector3(159, 0, 84)],
			"120m_corner": [Vector3(2, 0, 2), Vector3(185, 0, 100)], "goal_in_pillar": [Vector3(66, 0, 66), Vector3(70, 0, 69.5)]}
		for c in cases:
			qp.start_position = cases[c][0]
			qp.target_position = cases[c][1]
			var times := []
			for k in 25:
				var s0 := Time.get_ticks_usec()
				NavigationServer3D.query_path(qp, qr)
				times.append(Time.get_ticks_usec() - s0)
			times.sort()
			var endp: Vector3 = qr.path[qr.path.size() - 1] if qr.path.size() > 0 else Vector3.INF
			print("NAV9|r=%.3f|polys_per_cell=%d|%s|points=%d|end_to_goal=%.2f|us_median=%d|us_worst=%d" % [radius, nm.get_polygon_count(), c, qr.path.size(), endp.distance_to(cases[c][1]), times[12], times[24]])
		var tc := []
		for k in 25:
			var s1 := Time.get_ticks_usec()
			NavigationServer3D.map_get_closest_point(map, Vector3(100, 0, 100))
			tc.append(Time.get_ticks_usec() - s1)
		tc.sort()
		print("NAV9CLOSEST|r=%.3f|us_median=%d" % [radius, tc[12]])
		var base_us := []
		for k in 3:
			var sb := Time.get_ticks_usec()
			await tree.physics_frame
			base_us.append(Time.get_ticks_usec() - sb)
		print("NAV9TICK|r=%.3f|wall time of a physics tick with no change: %s us" % [radius, str(base_us)])
		# the window moving one cell: 3 regions off, 3 on; cost of the calls and ticks until answered
		var extra := []
		var s2 := Time.get_ticks_usec()
		for cz in 3:
			NavigationServer3D.region_set_map(regs[cz], RID())
			var r := NavigationServer3D.region_create()
			NavigationServer3D.region_set_use_async_iterations(r, false)
			NavigationServer3D.region_set_transform(r, Transform3D(Basis(), Vector3(3 * 64, 0, cz * 64)))
			NavigationServer3D.region_set_navigation_mesh(r, nm)
			NavigationServer3D.region_set_map(r, map)
			extra.append(r)
		var call_us := Time.get_ticks_usec() - s2
		var id0 := NavigationServer3D.map_get_iteration_id(map)
		var ticks := 0
		var tick_us := 0
		while NavigationServer3D.map_get_iteration_id(map) == id0 and ticks < 10:
			var s3 := Time.get_ticks_usec()
			await tree.physics_frame
			tick_us = Time.get_ticks_usec() - s3
			ticks += 1
		print("NAV9MOVE|r=%.3f|6 region_set_map calls %d us|answered after %d physics ticks|last tick wall time %d us" % [radius, call_us, ticks, tick_us])
		for r in regs + extra:
			NavigationServer3D.free_rid(r)
		NavigationServer3D.free_rid(map)


func suite_move() -> void:
	var names := ["lift_roof"] if OS.get_cmdline_user_args().has("--only-roof") else ["stairs5", "stairs9", "ramp40", "ramp45", "slide50", "wall30", "corner", "tunnel", "ledge5", "ledge_far",
		"seams", "seams_diag", "seams_along", "gap03", "gap05", "gap10", "lift", "lift_roof", "slider", "turner", "pusher"]
	for n in names:
		var ends := []
		for dt in DTS:
			var r := run_scen(n, dt)
			ends.append(r["end"])
			print("MOVE|%s|dt=%.4f|end=(%.4f,%.4f,%.4f)|state=%d|events=%s|landed=%s|blocked_pieces=%d|q_mean=%.1f|q_max=%d|us_mean=%.1f|us_worst=%d|static_overlap=%d|part_overlap=%.0f|lift_err=%.5f|start_overlaps=%d" % [
				n, dt, r["end"].x, r["end"].y, r["end"].z, r["state"], str(r["events"]), str(r["landed"]), r["blocked_pieces"],
				r["q_mean"], r["q_max"], r["us_mean"], r["us_worst"], r["static_overlap_frames"], r["part_overlap"], r["lift_err"], r["overlap_static_starts"]])
		var spread := 0.0
		for e in ends:
			for e2 in ends:
				spread = maxf(spread, (e as Vector3).distance_to(e2))
		print("SPREAD|%s|max end distance across step lengths=%.4f m" % [n, spread])


# ------------------------------------------------------------------ navigation
func bake_cell(radius: float, height: float, pillars: bool) -> NavigationMesh:
	var nm := NavigationMesh.new()
	nm.cell_size = 0.125
	nm.cell_height = 0.125
	nm.agent_radius = radius
	nm.agent_height = height
	nm.agent_max_climb = 0.375
	nm.agent_max_slope = 40.0
	var border := radius + 0.125
	nm.border_size = border
	nm.filter_baking_aabb = AABB(Vector3(-border, -5, -border), Vector3(64 + 2 * border, 10, 64 + 2 * border))
	var src := NavigationMeshSourceGeometryData3D.new()
	var f := Geom.floor_faces(-16, -16, 80, 80, 0.0, 4.0)
	if pillars:
		# pillars wholly inside the cell, so every cell's mesh is the same and its border is open
		for i in 6:
			for k in 6:
				f.append_array(Geom.box_faces(Vector3(5 + i * 10, 0, 5 + k * 10), Vector3(7 + i * 10, 3, 6 + k * 10)))
	src.add_faces(f, Transform3D())
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	return nm


func suite_nav() -> void:
	var tree := get_tree()
	for radius in [0.375, 1.0]:
		var t0 := Time.get_ticks_usec()
		var nm := bake_cell(radius, 1.75 if radius < 0.5 else 3.0, true)
		print("NAVBAKE|r=%.3f|ms=%.1f|polys=%d|verts=%d" % [radius, (Time.get_ticks_usec() - t0) / 1000.0, nm.get_polygon_count(), nm.get_vertices().size()])
		var map := NavigationServer3D.map_create()
		NavigationServer3D.map_set_cell_size(map, 0.125)
		NavigationServer3D.map_set_cell_height(map, 0.125)
		NavigationServer3D.map_set_use_async_iterations(map, false)
		NavigationServer3D.map_set_active(map, true)
		# the gorge's size: 156 cells of 64 m (12 x 13)
		var regions := []
		var ids := []
		for cx in 12:
			for cz in 13:
				var r := NavigationServer3D.region_create()
				NavigationServer3D.region_set_use_async_iterations(r, false)
				NavigationServer3D.region_set_transform(r, Transform3D(Basis(), Vector3(cx * 64, 0, cz * 64)))
				NavigationServer3D.region_set_navigation_mesh(r, nm)
				NavigationServer3D.region_set_map(r, map)
				regions.append(r)
		var id0 := NavigationServer3D.map_get_iteration_id(map)
		var qp := NavigationPathQueryParameters3D.new()
		qp.map = map
		var qr := NavigationPathQueryResult3D.new()
		qp.start_position = Vector3(2, 0, 2)
		qp.target_position = Vector3(60, 0, 62)
		NavigationServer3D.query_path(qp, qr)
		print("NAVREADY|r=%.3f|same call: iteration %d, path points %d" % [radius, id0, qr.path.size()])
		var frames := 0
		while NavigationServer3D.map_get_iteration_id(map) == id0 and frames < 10:
			await tree.physics_frame
			frames += 1
		print("NAVREADY|r=%.3f|iteration moved after %d physics frames (to %d)" % [radius, frames, NavigationServer3D.map_get_iteration_id(map)])
		# paths: 10, 60 m inside, 150 m and 600 m across seams; unreachable (inside a pillar); off-mesh target
		var cases := {
			"10m": [Vector3(2, 0, 2), Vector3(9, 0, 9)],
			"60m_cross_seam": [Vector3(40, 0, 2), Vector3(95, 0, 20)],
			"150m": [Vector3(2, 0, 2), Vector3(140, 0, 50)],
			"600m": [Vector3(2, 0, 2), Vector3(600, 0, 300)],
			"goal_in_pillar": [Vector3(2, 0, 2), Vector3(6, 0, 5.5)],
			"goal_off_map": [Vector3(2, 0, 2), Vector3(2000, 0, 2000)],
			"goal_on_roof": [Vector3(2, 0, 2), Vector3(6, 3, 5.5)],
		}
		for c in cases:
			var a: Vector3 = cases[c][0]
			var b: Vector3 = cases[c][1]
			qp.start_position = a
			qp.target_position = b
			qp.metadata_flags = NavigationPathQueryParameters3D.PATH_METADATA_INCLUDE_RIDS
			var times := []
			for k in 25:
				var s := Time.get_ticks_usec()
				NavigationServer3D.query_path(qp, qr)
				times.append(Time.get_ticks_usec() - s)
			times.sort()
			var endp: Vector3 = qr.path[qr.path.size() - 1] if qr.path.size() > 0 else Vector3.INF
			var rids := {}
			for rr in qr.path_rids:
				rids[rr] = true
			print("NAVPATH|r=%.3f|%s|points=%d|end=(%.2f,%.2f,%.2f)|end_to_goal=%.2f|length=%.1f|regions=%d|us_median=%d|us_worst=%d" % [
				radius, c, qr.path.size(), endp.x, endp.y, endp.z, endp.distance_to(b) if qr.path.size() > 0 else -1.0, qr.path_length, rids.size(), times[12], times[24]])
		# the same queries limited to the 3 x 3 cells around the start (included_regions)
		for c in ["10m", "60m_cross_seam"]:
			var a: Vector3 = cases[c][0]
			var b: Vector3 = cases[c][1]
			var inc: Array[RID] = []
			var scx := int(a.x / 64.0); var scz := int(a.z / 64.0)
			for cx in range(maxi(0, scx - 1), mini(12, scx + 2)):
				for cz in range(maxi(0, scz - 1), mini(13, scz + 2)):
					inc.append(regions[cx * 13 + cz])
			qp.included_regions = inc
			qp.start_position = a
			qp.target_position = b
			var times := []
			for k in 25:
				var s := Time.get_ticks_usec()
				NavigationServer3D.query_path(qp, qr)
				times.append(Time.get_ticks_usec() - s)
			times.sort()
			var endp: Vector3 = qr.path[qr.path.size() - 1] if qr.path.size() > 0 else Vector3.INF
			print("NAVINCL|r=%.3f|%s with %d included regions|points=%d|end_to_goal=%.2f|us_median=%d|us_worst=%d" % [radius, c, inc.size(), qr.path.size(), endp.distance_to(b), times[12], times[24]])
		qp.included_regions = []
		# a 5 x 5 map (25 cells) for scaling
		var map5 := NavigationServer3D.map_create()
		NavigationServer3D.map_set_cell_size(map5, 0.125)
		NavigationServer3D.map_set_cell_height(map5, 0.125)
		NavigationServer3D.map_set_use_async_iterations(map5, false)
		NavigationServer3D.map_set_active(map5, true)
		var r5 := []
		for cx in 5:
			for cz in 5:
				var r := NavigationServer3D.region_create()
				NavigationServer3D.region_set_use_async_iterations(r, false)
				NavigationServer3D.region_set_transform(r, Transform3D(Basis(), Vector3(cx * 64, 0, cz * 64)))
				NavigationServer3D.region_set_navigation_mesh(r, nm)
				NavigationServer3D.region_set_map(r, map5)
				r5.append(r)
		await tree.physics_frame
		await tree.physics_frame
		await tree.physics_frame
		qp.map = map5
		for c in ["10m", "60m_cross_seam", "150m"]:
			qp.start_position = cases[c][0]
			qp.target_position = cases[c][1]
			var times := []
			for k in 25:
				var s := Time.get_ticks_usec()
				NavigationServer3D.query_path(qp, qr)
				times.append(Time.get_ticks_usec() - s)
			times.sort()
			print("NAV25|r=%.3f|%s|points=%d|us_median=%d" % [radius, c, qr.path.size(), times[12]])
		qp.map = map
		for r in r5:
			NavigationServer3D.free_rid(r)
		NavigationServer3D.free_rid(map5)
		# one-cell map for comparison
		var map1 := NavigationServer3D.map_create()
		NavigationServer3D.map_set_cell_size(map1, 0.125)
		NavigationServer3D.map_set_cell_height(map1, 0.125)
		NavigationServer3D.map_set_use_async_iterations(map1, false)
		NavigationServer3D.map_set_active(map1, true)
		var r1 := NavigationServer3D.region_create()
		NavigationServer3D.region_set_use_async_iterations(r1, false)
		NavigationServer3D.region_set_navigation_mesh(r1, nm)
		NavigationServer3D.region_set_map(r1, map1)
		await tree.physics_frame
		await tree.physics_frame
		qp.map = map1
		qp.start_position = Vector3(2, 0, 2)
		qp.target_position = Vector3(9, 0, 9)
		var t1 := []
		for k in 25:
			var s := Time.get_ticks_usec()
			NavigationServer3D.query_path(qp, qr)
			t1.append(Time.get_ticks_usec() - s)
		t1.sort()
		print("NAVPATH|r=%.3f|10m one-cell map|us_median=%d" % [radius, t1[12]])
		# closest point cost on the big map
		var tc := []
		for k in 25:
			var s := Time.get_ticks_usec()
			NavigationServer3D.map_get_closest_point(map, Vector3(300, 0, 300))
			tc.append(Time.get_ticks_usec() - s)
		tc.sort()
		print("NAVCLOSEST|r=%.3f|156 cells|us_median=%d" % [radius, tc[12]])
		# a region removed: same call?
		NavigationServer3D.region_set_map(regions[1], RID())
		qp.map = map
		qp.start_position = Vector3(2, 0, 2)
		qp.target_position = Vector3(30, 0, 100)
		NavigationServer3D.query_path(qp, qr)
		print("NAVREMOVE|r=%.3f|same call after removing the cell on the path: points=%d regions=%d" % [radius, qr.path.size(), qr.path_rids.size()])
		await tree.physics_frame
		await tree.physics_frame
		NavigationServer3D.query_path(qp, qr)
		var endp2: Vector3 = qr.path[qr.path.size() - 1] if qr.path.size() > 0 else Vector3.INF
		print("NAVREMOVE|r=%.3f|two frames later: points=%d end=(%.1f,%.1f,%.1f) length=%.1f" % [radius, qr.path.size(), endp2.x, endp2.y, endp2.z, qr.path_length])
		for r in regions:
			NavigationServer3D.free_rid(r)
		NavigationServer3D.free_rid(r1)
		NavigationServer3D.free_rid(map)
		NavigationServer3D.free_rid(map1)


# ------------------------------------------------------------------ shots and rays
func suite_shots() -> void:
	var sp := new_space()
	var g := Geom.new()
	g.add_mesh(sp, Geom.floor_faces(-50, -50, 50, 50, 0.0, 1.0))
	g.add_mesh(sp, Geom.box_faces(Vector3(20, 0, -50), Vector3(20.5, 5, 50)))
	var door := g.add_mesh(sp, Geom.box_faces(Vector3(10, 0, -1), Vector3(10.2, 2.5, 1)), Transform3D(), Geom.LAYER_PART)
	var st := PhysicsServer3D.space_get_direct_state(sp)
	var rq := PhysicsRayQueryParameters3D.new()
	# one engine ray against cells and parts; the kind from the RID
	rq.from = Vector3(0, 1, 0); rq.to = Vector3(30, 1, 0); rq.collision_mask = 3
	var h := st.intersect_ray(rq)
	print("SHOT|ray to door: kind=%s at x=%.3f" % ["PART" if h["rid"] == door else "STATIC", h["position"].x])
	rq.collision_mask = 1
	h = st.intersect_ray(rq)
	print("SHOT|mask 1 only (cells): hit x=%.3f" % h["position"].x)
	# ray starting inside the closed part box (backface on) and ending inside
	rq.collision_mask = 3
	for hfi in [false, true]:
		rq.hit_from_inside = hfi
		rq.from = Vector3(10.1, 1, 0); rq.to = Vector3(0, 1, 0)
		h = st.intersect_ray(rq)
		print("RAYINSIDE|hit_from_inside=%s|start inside part: %s" % [hfi, "miss" if h.is_empty() else "hit at x=%.3f normal %s" % [h["position"].x, h["normal"]]])
		rq.from = Vector3(0, 1, 0.3); rq.to = Vector3(10.1, 1, 0.3)
		h = st.intersect_ray(rq)
		print("RAYINSIDE|hit_from_inside=%s|end inside part: %s" % [hfi, "miss" if h.is_empty() else "hit at x=%.3f" % h["position"].x])
		rq.from = Vector3(0, 0.0, 3); rq.to = Vector3(5, 1, 3)
		h = st.intersect_ray(rq)
		print("RAYINSIDE|hit_from_inside=%s|start exactly on the floor: %s" % [hfi, "miss" if h.is_empty() else "hit at (%.3f,%.3f)" % [h["position"].x, h["position"].y]])
	rq.hit_from_inside = false
	# 64 shots a frame: a ray per shot per step, plus our cylinder test against 24 bodies
	var bodies := []
	for i in 24:
		bodies.append([Vector3(-30 + (i % 6) * 8, 0, -20 + (i / 6) * 8), 0.5, 1.8])
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	var shots := []
	for i in 64:
		shots.append([Vector3(rng.randf_range(-40, 15), 1.2, rng.randf_range(-40, 40)), Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized() * 80.0])
	var times := []
	for round_i in 7:
		var s := Time.get_ticks_usec()
		var hits := 0
		for sh in shots:
			var a: Vector3 = sh[0]
			var b: Vector3 = a + (sh[1] as Vector3) * 0.1
			rq.from = a; rq.to = b
			var wh := st.intersect_ray(rq)
			var tw := 1.0
			if not wh.is_empty():
				tw = a.distance_to(wh["position"]) / a.distance_to(b)
			var best := tw
			for bd in bodies:
				var tb := seg_cylinder(a, b, bd[0], bd[1], bd[2])
				if tb < best:
					best = tb
			if best < 1.0:
				hits += 1
		times.append(Time.get_ticks_usec() - s)
	times.sort()
	print("SHOTCOST|64 shots, 80 m/s, 0.1 s step, one ray + 24 cylinders each|us_median=%d|us_worst=%d" % [times[3], times[6]])
	# ray cost alone (wall rays for sound)
	var tr := []
	for k in 5:
		var s := Time.get_ticks_usec()
		for i in 1000:
			rq.from = Vector3(-40, 1.6, -40 + i * 0.08); rq.to = Vector3(15, 1.2, 30 - i * 0.05)
			st.intersect_ray(rq)
		tr.append((Time.get_ticks_usec() - s) / 1000.0)
	tr.sort()
	print("RAYCOST|55 m ray, loop included|us_median=%.2f" % tr[2])
	g.free_all()
	PhysicsServer3D.free_rid(sp)


## Segment a..b against an upright cylinder (feet, radius, height); fraction of the first touch, or 2.
static func seg_cylinder(a: Vector3, b: Vector3, feet: Vector3, r: float, hgt: float) -> float:
	var d := b - a
	var ax := a.x - feet.x; var az := a.z - feet.z
	var qa := d.x * d.x + d.z * d.z
	var qb := 2.0 * (ax * d.x + az * d.z)
	var qc := ax * ax + az * az - r * r
	var t := 0.0
	if qc > 0.0:
		if qa < 1e-12:
			return 2.0
		var disc := qb * qb - 4.0 * qa * qc
		if disc < 0.0:
			return 2.0
		t = (-qb - sqrt(disc)) / (2.0 * qa)
		if t < 0.0 or t > 1.0:
			return 2.0
	var y := a.y + d.y * t
	if y < feet.y or y > feet.y + hgt:
		return 2.0   # caps not tested in this probe
	return t


# ------------------------------------------------------------------ face index
func suite_faceidx() -> void:
	var sp := new_space()
	var g := Geom.new()
	var m0 := OS.get_static_memory_usage()
	# 100,352 triangles in 40 chunks of 2,508, like the gorge's largest share
	var t0 := Time.get_ticks_usec()
	for c in 40:
		var x0 := (c % 8) * 40.0; var z0 := (c / 8) * 40.0
		var f := PackedVector3Array()
		var n := 28
		for i in n:
			for k in n - 6 if false else 45:
				pass
		f = Geom.floor_faces(x0, z0, x0 + 40, z0 + 40, 0.0, 40.0 / 35.0)
		g.add_mesh(sp, f)
	var build_ms := (Time.get_ticks_usec() - t0) / 1000.0
	var m1 := OS.get_static_memory_usage()
	var st := PhysicsServer3D.space_get_direct_state(sp)
	var rq := PhysicsRayQueryParameters3D.new()
	var tr := []
	var good := 0
	for k in 5:
		var s := Time.get_ticks_usec()
		for i in 1000:
			rq.from = Vector3(1 + i * 0.3, 5, 1 + i * 0.19); rq.to = Vector3(1 + i * 0.3, -5, 1 + i * 0.19)
			var h := st.intersect_ray(rq)
			if not h.is_empty() and h["face_index"] >= 0:
				good += 1
		tr.append((Time.get_ticks_usec() - s) / 1000.0)
	tr.sort()
	print("FACEIDX|setting=%s|tris=%d|build_ms=%.1f|static_mem_delta_kb=%d|ray_us_median=%.2f|rays_with_index=%d/5000" % [
		ProjectSettings.get_setting("physics/jolt_physics_3d/queries/enable_ray_cast_face_index"), 40 * 35 * 35 * 2, build_ms, (m1 - m0) / 1024, tr[2], good])
	g.free_all()
	PhysicsServer3D.free_rid(sp)


# ------------------------------------------------------------------ creatures in the registry
func suite_creatures() -> void:
	# 24 creatures and the party as cylinders; each creature's move this frame clipped against every
	# other body near it by our own arithmetic (circle sweep), then the party's.
	var rng := RandomNumberGenerator.new(); rng.seed = 3
	var pos := []
	var rad := []
	for i in 25:
		pos.append(Vector3(rng.randf_range(-6, 6), 0, rng.randf_range(-6, 6)))
		rad.append(0.4 if i == 0 else rng.randf_range(0.3, 1.0))
	var times := []
	var stops := 0
	for round_i in 9:
		var s := Time.get_ticks_usec()
		for i in range(1, 25):
			var a: Vector3 = pos[i]
			var mv := (Vector3(pos[0]) - a).normalized() * 0.2   # 12 m/s in a long frame: 1.2 m; at 60 fps 0.2
			var best := 1.0
			for j in 25:
				if j == i:
					continue
				var b: Vector3 = pos[j]
				var rr: float = rad[i] + rad[j]
				var ax := a.x - b.x; var az := a.z - b.z
				var qa := mv.x * mv.x + mv.z * mv.z
				var qb := 2.0 * (ax * mv.x + az * mv.z)
				var qc := ax * ax + az * az - rr * rr
				if qc <= 0.0:
					if qb < 0.0: best = 0.0   # already touching and moving in: stop
					continue
				var disc := qb * qb - 4.0 * qa * qc
				if disc < 0.0:
					continue
				var t := (-qb - sqrt(disc)) / (2.0 * qa)
				if t >= 0.0 and t < best:
					best = t
			if best < 1.0:
				stops += 1
			pos[i] = a + mv * best
		times.append(Time.get_ticks_usec() - s)
	times.sort()
	print("CREATURES|24 creatures each clipped against 24 bodies (all pairs, no grid)|us_median=%d|us_worst=%d|stopped=%d" % [times[4], times[8], stops])


# ------------------------------------------------------------------ grid version (registry broadphase)
const GRID := 4.0

static func grid_key(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / GRID), floori(z / GRID))


func suite_grid() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	var bodies := []
	for i in 24:
		bodies.append([Vector3(-30 + (i % 6) * 8, 0, -20 + (i / 6) * 8), 0.5, 1.8])
	var grid := {}
	for bi in bodies.size():
		var b: Array = bodies[bi]
		var f: Vector3 = b[0]
		var r: float = b[1]
		for gx in range(floori((f.x - r) / GRID), floori((f.x + r) / GRID) + 1):
			for gz in range(floori((f.z - r) / GRID), floori((f.z + r) / GRID) + 1):
				var k := Vector2i(gx, gz)
				if not grid.has(k): grid[k] = PackedInt32Array()
				(grid[k] as PackedInt32Array).append(bi)
	var sp := new_space()
	var g := Geom.new()
	g.add_mesh(sp, Geom.floor_faces(-50, -50, 50, 50, 0.0, 1.0))
	var st := PhysicsServer3D.space_get_direct_state(sp)
	var rq := PhysicsRayQueryParameters3D.new()
	for step_len in [1.0 / 60.0, 0.1]:
		var shots := []
		for i in 64:
			shots.append([Vector3(rng.randf_range(-40, 15), 1.2, rng.randf_range(-40, 40)), Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized() * 80.0])
		var times := []
		var tests := 0
		for round_i in 7:
			var s := Time.get_ticks_usec()
			tests = 0
			for sh in shots:
				var a: Vector3 = sh[0]
				var b: Vector3 = a + (sh[1] as Vector3) * step_len
				rq.from = a; rq.to = b
				var wh := st.intersect_ray(rq)
				var best := 1.0
				if not wh.is_empty():
					best = a.distance_to(wh["position"]) / a.distance_to(b)
				var seen := {}
				var k0 := grid_key(minf(a.x, b.x), minf(a.z, b.z)); var k1 := grid_key(maxf(a.x, b.x), maxf(a.z, b.z))
				for gx in range(k0.x, k1.x + 1):
					for gz in range(k0.y, k1.y + 1):
						var k := Vector2i(gx, gz)
						if not grid.has(k): continue
						for bi in grid[k]:
							if seen.has(bi): continue
							seen[bi] = true
							tests += 1
							var bd: Array = bodies[bi]
							var tb := seg_cylinder(a, b, bd[0], bd[1], bd[2])
							if tb < best: best = tb
			times.append(Time.get_ticks_usec() - s)
		times.sort()
		print("SHOTGRID|64 shots, 80 m/s, step %.4f s, ray + grid of %.0f m|us_median=%d|us_worst=%d|cylinder tests=%d" % [step_len, GRID, times[3], times[6], tests])
	g.free_all()
	PhysicsServer3D.free_rid(sp)

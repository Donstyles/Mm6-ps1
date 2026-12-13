# PROTOTYPE - NOT FOR PRODUCTION
# Probe P5b of ADR-0010: paths on the whole 156-cell map limited to the 3 x 3 cells round the
# creature's cell (included_regions), at 512 and 584 polygons a cell.
# Run: timeout 300 godot --headless --fixed-fps 60 --path . -s res://inc9.gd
extends SceneTree
const Main := preload("res://main.gd")

func _initialize() -> void:
	run()

func run() -> void:
	await physics_frame
	var m := Main.new()
	for radius in [0.375, 1.0]:
		var nm: NavigationMesh = m.bake_cell(radius, 1.75 if radius < 0.5 else 3.0, true)
		var map := NavigationServer3D.map_create()
		NavigationServer3D.map_set_cell_size(map, 0.125)
		NavigationServer3D.map_set_cell_height(map, 0.125)
		NavigationServer3D.map_set_use_async_iterations(map, false)
		NavigationServer3D.map_set_active(map, true)
		var regs := []
		for cx in 12:
			for cz in 13:
				var r := NavigationServer3D.region_create()
				NavigationServer3D.region_set_use_async_iterations(r, false)
				NavigationServer3D.region_set_transform(r, Transform3D(Basis(), Vector3(cx * 64, 0, cz * 64)))
				NavigationServer3D.region_set_navigation_mesh(r, nm)
				NavigationServer3D.region_set_map(r, map)
				regs.append(r)
		for k in 3:
			await physics_frame
		var qp := NavigationPathQueryParameters3D.new()
		qp.map = map
		var qr := NavigationPathQueryResult3D.new()
		var o := Vector3(5 * 64, 0, 5 * 64)   # the creature's cell (5, 5), an inner cell
		var inc: Array[RID] = []
		for cx in range(4, 7):
			for cz in range(4, 7):
				inc.append(regs[cx * 13 + cz])
		var cases := {"10m": [o + Vector3(2, 0, 2), o + Vector3(9, 0, 9)], "60m_cross_seam": [o + Vector3(40, 0, 2), o + Vector3(95, 0, 20)],
			"120m_in_window": [o + Vector3(-60, 0, -60), o + Vector3(100, 0, 40)], "goal_outside_window": [o + Vector3(2, 0, 2), o + Vector3(300, 0, 2)]}
		for mode in ["included_9", "whole_map"]:
			qp.included_regions = inc if mode == "included_9" else ([] as Array[RID])
			for c in cases:
				qp.start_position = cases[c][0]
				qp.target_position = cases[c][1]
				var times := []
				for k in 25:
					var s := Time.get_ticks_usec()
					NavigationServer3D.query_path(qp, qr)
					times.append(Time.get_ticks_usec() - s)
				times.sort()
				var endp: Vector3 = qr.path[qr.path.size() - 1] if qr.path.size() > 0 else Vector3.INF
				print("P5b|r=%.3f|%s|%s|points=%d|end_to_goal=%.2f|us_median=%d|us_worst=%d" % [radius, mode, c, qr.path.size(), endp.distance_to(cases[c][1]) if qr.path.size() > 0 else -1.0, times[12], times[24]])
		for r in regs:
			NavigationServer3D.free_rid(r)
		NavigationServer3D.free_rid(map)
	quit()

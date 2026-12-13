# PROTOTYPE - NOT FOR PRODUCTION
# Probe P11 of ADR-0010: with included_regions = the 3 x 3 cells round the creature's cell and a goal
# outside them, what does query_path return (end point, regions used) and at what cost?
# Run: timeout 300 godot --headless --fixed-fps 60 --path . -s res://leg.gd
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
		var inc: Array[RID] = []
		var incset := {}
		for cx in range(4, 7):
			for cz in range(4, 7):
				inc.append(regs[cx * 13 + cz]); incset[regs[cx * 13 + cz]] = true
		var lo := Vector3(4 * 64, 0, 4 * 64)
		var hi := Vector3(7 * 64, 0, 7 * 64)
		var qp := NavigationPathQueryParameters3D.new()
		qp.map = map
		qp.included_regions = inc
		qp.metadata_flags = NavigationPathQueryParameters3D.PATH_METADATA_INCLUDE_RIDS
		var qr := NavigationPathQueryResult3D.new()
		var s0 := Vector3(5 * 64 + 2, 0, 5 * 64 + 2)
		var goals := {"two_cells_east": Vector3(7 * 64 + 60, 0, 5 * 64 + 2), "two_cells_diag": Vector3(7 * 64 + 60, 0, 7 * 64 + 60),
			"far_west_600m": Vector3(-300, 0, 5 * 64 + 30), "inside_window": Vector3(6 * 64 + 30, 0, 5 * 64 + 10)}
		for gname in goals:
			var goal: Vector3 = goals[gname]
			qp.start_position = s0
			qp.target_position = goal
			var times := []
			for k in 25:
				var s := Time.get_ticks_usec()
				NavigationServer3D.query_path(qp, qr)
				times.append(Time.get_ticks_usec() - s)
			times.sort()
			var endp: Vector3 = qr.path[qr.path.size() - 1] if qr.path.size() > 0 else Vector3.INF
			var clamped := Vector3(clampf(goal.x, lo.x, hi.x), 0, clampf(goal.z, lo.z, hi.z))
			var outside := 0
			for rr in qr.path_rids:
				if rr.is_valid() and not incset.has(rr):
					outside += 1
			print("P11|r=%.3f|%s|points=%d|end=(%.2f,%.2f)|end_to_goal=%.2f|window_box_nearest_to_goal=(%.2f,%.2f)|end_to_that=%.2f|start_to_goal=%.2f|rids_outside_window=%d|us_median=%d|us_worst=%d" % [
				radius, gname, qr.path.size(), endp.x, endp.z, endp.distance_to(goal), clamped.x, clamped.z, endp.distance_to(clamped), s0.distance_to(goal), outside, times[12], times[24]])
		for r in regs:
			NavigationServer3D.free_rid(r)
		NavigationServer3D.free_rid(map)
	quit()

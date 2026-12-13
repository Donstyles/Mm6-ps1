# PROTOTYPE - NOT FOR PRODUCTION
# Probe P9 of ADR-0010: what a navigation window move costs on the main thread, by method.
# Run: timeout 300 godot --headless --fixed-fps 60 --path . -s res://winmove.gd
extends SceneTree
const Main := preload("res://main.gd")

func make_map(async_on: bool) -> RID:
	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(map, 0.125)
	NavigationServer3D.map_set_cell_height(map, 0.125)
	NavigationServer3D.map_set_use_async_iterations(map, async_on)
	NavigationServer3D.map_set_active(map, true)
	return map

func region(nm: NavigationMesh, cx: int, cz: int, map: RID) -> RID:
	var r := NavigationServer3D.region_create()
	NavigationServer3D.region_set_use_async_iterations(r, false)
	NavigationServer3D.region_set_transform(r, Transform3D(Basis(), Vector3(cx * 64, 0, cz * 64)))
	NavigationServer3D.region_set_navigation_mesh(r, nm)
	NavigationServer3D.region_set_map(r, map)
	return r

func tick_until(map: RID, id0: int) -> Array:
	var ticks := 0
	var worst := 0
	while NavigationServer3D.map_get_iteration_id(map) == id0 and ticks < 300:
		var s := Time.get_ticks_usec()
		await physics_frame
		worst = maxi(worst, Time.get_ticks_usec() - s)
		ticks += 1
	return [ticks, worst]

func _initialize() -> void:
	run()

func run() -> void:
	await physics_frame
	var m := Main.new()
	var nm: NavigationMesh = m.bake_cell(0.375, 1.75, true)
	for method in ["reuse_regions_set_map", "async_new_regions", "async_reuse"]:
		var map := make_map(method.begins_with("async"))
		var regs := []
		for cx in 4:
			for cz in 3:
				var r := region(nm, cx, cz, map if cx < 3 else RID())
				regs.append(r)
		for k in 4:
			await physics_frame
		if method == "set_enabled":
			# all 12 on the map, the fourth column disabled
			for cz in 3:
				NavigationServer3D.region_set_map(regs[9 + cz], map)
				NavigationServer3D.region_set_enabled(regs[9 + cz], false)
			for k in 4:
				await physics_frame
		var id0 := NavigationServer3D.map_get_iteration_id(map)
		var s := Time.get_ticks_usec()
		for cz in 3:
			match method:
				"new_regions", "async_new_regions":
					NavigationServer3D.region_set_map(regs[cz], RID())
					regs.append(region(nm, 3, cz, map))
				"reuse_regions_set_map", "async_reuse":
					NavigationServer3D.region_set_map(regs[cz], RID())
					NavigationServer3D.region_set_map(regs[9 + cz], map)
				"set_enabled":
					NavigationServer3D.region_set_enabled(regs[cz], false)
					NavigationServer3D.region_set_enabled(regs[9 + cz], true)
		var call_us := Time.get_ticks_usec() - s
		var r: Array = await tick_until(map, id0)
		print("P9|%s|calls %d us|answered after %d ticks|worst tick wall time %d us" % [method, call_us, r[0], r[1]])
		for rr in regs:
			NavigationServer3D.free_rid(rr)
		NavigationServer3D.free_rid(map)
		for k in 2:
			await physics_frame
	quit()

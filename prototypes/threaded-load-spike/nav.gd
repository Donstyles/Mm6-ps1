# PROTOTYPE - NOT FOR PRODUCTION
# Q6: when does a navigation region added in _process answer path queries?
extends RefCounted

const D := "res://data/"
const REPS := 5
const MAX_FRAMES := 30
var m
var nm_a: NavigationMesh
var nm_b: NavigationMesh
var xa := Transform3D(Basis(), Vector3(0, 0, 0))     # cell c_0_0
var xb := Transform3D(Basis(), Vector3(32, 0, 0))    # cell c_1_0, shares the edge x = 32

func run(main) -> void:
	m = main
	if main.args.has("tps"):
		Engine.physics_ticks_per_second = int(main.args["tps"])
	print("Q6|tps=", Engine.physics_ticks_per_second, "|max_fps=", Engine.max_fps)
	nm_a = load(D + "c_0_0/nav.res")
	nm_b = load(D + "c_1_0/nav.res")
	await _empty_map()
	for case in ["node_world_map", "node_own_map", "server_world_map", "server_own_map",
			"server_own_map_force_update", "server_own_map_query_path", "server_own_map_sync",
			"server_own_map_sync_force_update"]:
		var firsts := []
		for rep in REPS:
			firsts.append(await _one_region(case, rep == 0))
		print("Q6|", case, "|first frame a path inside the cell is answered (0 = same call)=", firsts)
	var cross := []
	for rep in REPS:
		cross.append(await _two_cells_same_call(rep == 0))
	print("Q6|two_cells_added_same_call|first frame a path crosses the border=", cross)
	var late := []
	for rep in REPS:
		late.append(await _second_cell_later(rep == 0))
	print("Q6|second_cell_added_to_ready_map|first frame the path crosses=", late)
	var rem := []
	for rep in REPS:
		rem.append(await _removal(rep == 0))
	print("Q6|region_freed|first frame the path no longer crosses=", rem)

func _new_map() -> RID:
	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(map, 0.25)
	NavigationServer3D.map_set_cell_height(map, 0.25)
	NavigationServer3D.map_set_active(map, true)
	return map

static func _h(x: float, z: float) -> float:
	return 0.3 * sin(x * 0.37) + 0.25 * cos(z * 0.29)

static func _p(x: float, z: float) -> Vector3:
	return Vector3(x, _h(x, z), z)

func _path(map: RID, a: Vector3, b: Vector3, use_query: bool) -> PackedVector3Array:
	if use_query:
		var q := NavigationPathQueryParameters3D.new()
		q.map = map
		q.start_position = a
		q.target_position = b
		var res := NavigationPathQueryResult3D.new()
		NavigationServer3D.query_path(q, res)
		return res.path
	return NavigationServer3D.map_get_path(map, a, b, true)

static func _desc(path: PackedVector3Array) -> String:
	if path.is_empty():
		return "empty"
	return "n=%d end=(%.1f,%.1f)" % [path.size(), path[path.size() - 1].x, path[path.size() - 1].z]

func _empty_map() -> void:
	var map := _new_map()
	print("Q6|BEGIN empty map query")
	var p := NavigationServer3D.map_get_path(map, _p(3, 16), _p(29, 16), true)
	print("Q6|empty active map, same call: ", _desc(p), "|iteration=", NavigationServer3D.map_get_iteration_id(map))
	await m.process_frame
	await m.process_frame
	p = NavigationServer3D.map_get_path(map, _p(3, 16), _p(29, 16), true)
	print("Q6|empty active map, 2 frames later: ", _desc(p), "|iteration=", NavigationServer3D.map_get_iteration_id(map))
	print("Q6|END empty map query")
	NavigationServer3D.free_rid(map)

# One cell's region; path from one corner area to the other, inside the cell.
func _one_region(case: String, verbose: bool) -> int:
	var map := RID()
	var node: NavigationRegion3D = null
	var region := RID()
	var use_query := case.ends_with("query_path")
	if case == "node_world_map" or case == "server_world_map":
		map = m.nav_map
	else:
		map = _new_map()
		if case.contains("_sync"):
			NavigationServer3D.map_set_use_async_iterations(map, false)
		# let a fresh map pass its first sync, as a real place's map would have before its cells
		for i in 4:
			await m.process_frame
	var a := _p(3, 3)
	var b := _p(29, 29)
	var trace: Array[String] = []
	var it0 := NavigationServer3D.map_get_iteration_id(map)
	if case.begins_with("node"):
		node = NavigationRegion3D.new()
		node.navigation_mesh = nm_a
		if case == "node_own_map":
			node.set_navigation_map(map)
		m.place_root.add_child(node)
	else:
		region = NavigationServer3D.region_create()
		if case.contains("_sync"):
			NavigationServer3D.region_set_use_async_iterations(region, false)
		NavigationServer3D.region_set_transform(region, xa)
		NavigationServer3D.region_set_navigation_mesh(region, nm_a)
		NavigationServer3D.region_set_map(region, map)
		if case.ends_with("force_update"):
			var t := Time.get_ticks_usec()
			NavigationServer3D.map_force_update(map)
			trace.append("force_update_ms=%.3f" % ((Time.get_ticks_usec() - t) / 1000.0))
	var first := -1
	var f0: int = m.frame
	for i in MAX_FRAMES:
		var path := _path(map, a, b, use_query)
		var ok := not path.is_empty() and path[path.size() - 1].distance_to(b) < 1.0
		if verbose:
			trace.append("f%d:%s:it%d" % [m.frame - f0, _desc(path), NavigationServer3D.map_get_iteration_id(map) - it0])
		if ok:
			first = m.frame - f0
			break
		await m.process_frame
	if verbose:
		print("Q6|", case, "|trace=", trace)
	if node:
		m.place_root.remove_child(node)
		node.free()
	if region.is_valid():
		NavigationServer3D.free_rid(region)
	if map != m.nav_map:
		NavigationServer3D.free_rid(map)
	await m.process_frame
	await m.process_frame
	await m.process_frame
	await m.process_frame
	return first

func _two_cells_same_call(verbose: bool) -> int:
	var map := _new_map()
	for i in 4:
		await m.process_frame
	var ra := _region(map, nm_a, xa)
	var rb := _region(map, nm_b, xb)
	var r := await _watch_cross(map, "two_cells_same_call", verbose)
	NavigationServer3D.free_rid(ra)
	NavigationServer3D.free_rid(rb)
	NavigationServer3D.free_rid(map)
	return r

func _second_cell_later(verbose: bool) -> int:
	var map := _new_map()
	var ra := _region(map, nm_a, xa)
	for i in 8:
		await m.process_frame
	var rb := _region(map, nm_b, xb)
	var r := await _watch_cross(map, "second_cell_later", verbose)
	NavigationServer3D.free_rid(ra)
	NavigationServer3D.free_rid(rb)
	NavigationServer3D.free_rid(map)
	return r

func _removal(verbose: bool) -> int:
	var map := _new_map()
	var ra := _region(map, nm_a, xa)
	var rb := _region(map, nm_b, xb)
	for i in 8:
		await m.process_frame
	var a := _p(5, 16)
	var b := _p(59, 16)
	var trace: Array[String] = []
	NavigationServer3D.free_rid(rb)
	var f0: int = m.frame
	var first := -1
	for i in MAX_FRAMES:
		var path := NavigationServer3D.map_get_path(map, a, b, true)
		if verbose:
			trace.append("f%d:%s" % [m.frame - f0, _desc(path)])
		if path.is_empty() or path[path.size() - 1].x <= 32.01:
			first = m.frame - f0
			break
		await m.process_frame
	if verbose:
		print("Q6|region_freed|trace=", trace)
	NavigationServer3D.free_rid(ra)
	NavigationServer3D.free_rid(map)
	await m.process_frame
	return first

func _region(map: RID, nm: NavigationMesh, xf: Transform3D) -> RID:
	var r := NavigationServer3D.region_create()
	NavigationServer3D.region_set_transform(r, xf)
	NavigationServer3D.region_set_navigation_mesh(r, nm)
	NavigationServer3D.region_set_map(r, map)
	return r

# A path from cell A to a point deep in cell B: first frame its end is in B, near the target.
func _watch_cross(map: RID, label: String, verbose: bool) -> int:
	var a := _p(5, 16)
	var b := _p(59, 16)
	var trace: Array[String] = []
	var f0: int = m.frame
	var first := -1
	for i in MAX_FRAMES:
		var path := NavigationServer3D.map_get_path(map, a, b, true)
		if verbose:
			trace.append("f%d:%s" % [m.frame - f0, _desc(path)])
		if not path.is_empty() and path[path.size() - 1].distance_to(b) < 1.0:
			first = m.frame - f0
			break
		await m.process_frame
	if verbose:
		print("Q6|", label, "|trace=", trace)
	return first

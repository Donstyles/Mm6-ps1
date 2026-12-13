# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P1: swap a whole place under PlaceRoot in one frame; what a query sees in that frame.
const L = preload("res://lib.gd")
var place_root: Node3D
var bodies: Array[RID] = []
var regions: Array[RID] = []

func _initialize() -> void:
	run()

func build_place(tag: String, y: float, space: RID, map: RID) -> Node3D:
	var place := Node3D.new(); place.name = "Place_" + tag
	var cells := Node3D.new(); cells.name = "Cells"; place.add_child(cells)
	var mi := MeshInstance3D.new(); mi.mesh = BoxMesh.new(); cells.add_child(mi)
	var light := OmniLight3D.new(); place.add_child(light)
	var shape := L.floor_shape(y, 64.0)
	place.set_meta("shape", shape)
	bodies.append(L.server_body(shape, space))
	regions.append(L.server_region(L.nav_mesh(y, 0.0, 64.0), map))
	place_root.add_child(place)
	return place

func tear_down(place: Node3D) -> void:
	for b in bodies:
		PhysicsServer3D.body_set_collision_layer(b, 0)
		PhysicsServer3D.free_rid(b)
	for r in regions:
		NavigationServer3D.free_rid(r)
	bodies.clear(); regions.clear()
	place_root.remove_child(place)
	place.free()

func path_end(map: RID) -> String:
	var p := NavigationServer3D.map_get_path(map, Vector3(5, 0, 5), Vector3(50, 0, 50), true)
	if p.is_empty():
		return "empty"
	return "end y=%.2f n=%d" % [p[p.size() - 1].y, p.size()]

func run() -> void:
	await process_frame
	place_root = Node3D.new(); place_root.name = "PlaceRoot"; root.add_child(place_root)
	var world := root.find_world_3d()
	var space := world.space
	var map := world.navigation_map
	NavigationServer3D.map_set_use_async_iterations(map, false)
	var a := build_place("A", 0.0, space, map)
	print("P1|A built same call: ray ", L.ray_y(space, 10, 10), " nav ", path_end(map), " iter ", NavigationServer3D.map_get_iteration_id(map))
	await physics_frame
	await process_frame
	print("P1|A next frame: ray ", L.ray_y(space, 10, 10), " nav ", path_end(map), " iter ", NavigationServer3D.map_get_iteration_id(map))
	# --- the swap, all in this one call ---
	var t0 := Time.get_ticks_usec()
	print("P1|swap: before ray ", L.ray_y(space, 10, 10), " nodes ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	tear_down(a)
	print("P1|swap: after free, before add: ray ", L.ray_y(space, 10, 10), " nav ", path_end(map), " regions on map ", NavigationServer3D.map_get_regions(map).size(), " place_root children ", place_root.get_child_count())
	var b := build_place("B", 5.0, space, map)
	var t1 := Time.get_ticks_usec()
	print("P1|swap: after add: ray ", L.ray_y(space, 10, 10), " nav ", path_end(map), " regions ", NavigationServer3D.map_get_regions(map).size(), " children ", place_root.get_child_count(), " us ", t1 - t0)
	var iter0 := NavigationServer3D.map_get_iteration_id(map)
	for i in 4:
		await physics_frame
		await process_frame
		print("P1|frame +%d: ray %s nav %s iter %d (recorded %d)" % [i + 1, L.ray_y(space, 10, 10), path_end(map), NavigationServer3D.map_get_iteration_id(map), iter0])
	tear_down(b)
	place_root.free()
	quit()

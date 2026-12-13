# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P2: queue_free against free for a whole place (node body, server body, node nav region,
# server nav region, lights). P3 (leak) is the server RIDs never freed by hand.
const L = preload("res://lib.gd")
var place_root: Node3D
var held: Array = []
var hold_outside := false

func _initialize() -> void:
	run()

func make_place(space: RID, map: RID) -> Dictionary:
	var place := Node3D.new(); place.name = "Place"
	var sb := StaticBody3D.new(); var cs := CollisionShape3D.new()
	cs.shape = L.floor_shape(1.0, 32.0); sb.add_child(cs); place.add_child(sb)
	var nr := NavigationRegion3D.new(); nr.navigation_mesh = L.nav_mesh(1.0, 0.0, 32.0); place.add_child(nr)
	var omni := OmniLight3D.new(); place.add_child(omni)
	var sun := DirectionalLight3D.new(); place.add_child(sun)
	var shape := L.floor_shape(2.0, 32.0)
	if hold_outside: held.append(shape)
	else: place.set_meta("shape", shape)
	var body := L.server_body(shape, space, Transform3D(Basis(), Vector3(32, 0, 0)))
	var region := L.server_region(L.nav_mesh(2.0, 32.0, 32.0), map)
	place_root.add_child(place)
	return {"place": place, "body": body, "region": region, "omni": omni, "nr": nr}

func state(tag: String, space: RID, map: RID, d: Dictionary) -> void:
	print("P2|%s node-body %s server-body %s | regions on map %d | nodes %d | light valid %s | server body space valid %s | region map valid %s | path node-half %s server-half %s" % [
		tag, L.ray_y(space, 10, 10), L.ray_y(space, 40, 10),
		NavigationServer3D.map_get_regions(map).size(), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		is_instance_valid(d.omni), PhysicsServer3D.body_get_space(d.body).is_valid(),
		NavigationServer3D.region_get_map(d.region).is_valid(),
		NavigationServer3D.map_get_path(map, Vector3(2, 1, 2), Vector3(30, 1, 30), true).size(),
		NavigationServer3D.map_get_path(map, Vector3(34, 2, 2), Vector3(62, 2, 30), true).size()])

func run() -> void:
	await process_frame
	place_root = Node3D.new(); root.add_child(place_root)
	var world := root.find_world_3d()
	var space := world.space; var map := world.navigation_map
	NavigationServer3D.map_set_use_async_iterations(map, false)
	hold_outside = OS.get_cmdline_user_args().has("--hold")
	print("P2|shape held outside the place: ", hold_outside)
	for mode in ["queue_free", "free"]:
		var d := make_place(space, map)
		await physics_frame; await process_frame
		state(mode + " built+1", space, map, d)
		if mode == "queue_free":
			d.place.queue_free()
		else:
			place_root.remove_child(d.place)
			d.place.free()
		state(mode + " same call", space, map, d)
		await physics_frame; await process_frame
		state(mode + " +1 frame", space, map, d)
		await physics_frame; await process_frame
		state(mode + " +2 frames", space, map, d)
		# P3: the server body and region were never freed by hand: still in the world
		print("P3|%s leak check: server body ray %s, region listed %s" % [mode, L.ray_y(space, 40, 10), NavigationServer3D.map_get_regions(map).has(d.region)])
		PhysicsServer3D.free_rid(d.body); NavigationServer3D.free_rid(d.region)
		await physics_frame; await process_frame
		print("P3|%s after free_rid: server body ray %s, regions on map %d, body space valid %s" % [mode, L.ray_y(space, 40, 10), NavigationServer3D.map_get_regions(map).size(), PhysicsServer3D.body_get_space(d.body).is_valid()])
	# P3b: leave one server body and region unfreed at exit, to see what the engine says
	if OS.get_cmdline_user_args().has("--leak"):
		leak_at_exit(space, map)
		if OS.get_cmdline_user_args().has("--drop-shape"):
			held.clear()
			print("P3b|shape reference dropped before quit")
	place_root.free()
	quit()

func leak_at_exit(space: RID, map: RID) -> void:
	var shape := L.floor_shape(3.0, 8.0)
	var args := OS.get_cmdline_user_args()
	if not args.has("--no-body"):
		var leaked_body := L.server_body(shape, space)
		print("P3b|body left unfreed at exit ", leaked_body.get_id())
	if not args.has("--no-region"):
		var leaked_region := L.server_region(L.nav_mesh(3.0, 100.0, 8.0), map)
		print("P3b|region left unfreed at exit ", leaked_region.get_id())
	held.append(shape)

# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P5: a harness that loads one place with fakes around it and steps a frame loop by hand.
const L = preload("res://lib.gd")
const PLACE := "res://data/place_a"
const CELLS := ["0_0", "1_0"]
enum St { WORKING, PROGRESSED, DONE, FAILED }

class Files:
	func request(_p: String) -> void: pass
	func status(_p: String) -> int: return 0   # 0 pending, 1 loaded, 2 failed
	func take(_p: String) -> Resource: return null
class ThreadedFiles extends Files:
	func request(p: String) -> void: ResourceLoader.load_threaded_request(p, "", false)
	func status(p: String) -> int:
		var s := ResourceLoader.load_threaded_get_status(p)
		if s == ResourceLoader.THREAD_LOAD_LOADED: return 1
		if s == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return 0
		return 2
	func take(p: String) -> Resource: return ResourceLoader.load_threaded_get(p)
class SyncFiles extends Files:
	var got := {}
	func request(p: String) -> void: got[p] = ResourceLoader.load(p)
	func status(p: String) -> int: return 1 if got.get(p) != null else 2
	func take(p: String) -> Resource: var r: Resource = got[p]; got.erase(p); return r

class PlaceTask:
	var files: Files; var space: RID; var map: RID; var cells_node: Node3D
	var pending: Array[String] = []; var ready_paths := {}; var steps: Array = []
	var bodies: Array[RID] = []; var regions: Array[RID] = []; var shapes: Array = []; var scratch: RID
	var nodes: Array[Node] = []; var iter_at_add := -1; var slices := 0
	func begin() -> void:
		scratch = PhysicsServer3D.space_create()
		for c in CELLS:
			var d: String = PLACE + "/" + c
			for p in [d + "/collision_0.res", d + "/collision_1.res", d + "/cell.scn", d + "/nav_small.res"]:
				files.request(p); pending.append(p)
			steps.append(["chunk", d + "/collision_0.res"]); steps.append(["chunk", d + "/collision_1.res"])
			steps.append(["move", c]); steps.append(["scene", d + "/cell.scn"]); steps.append(["nav", d + "/nav_small.res"])
	func run_slice() -> int:
		slices += 1
		for p in pending.duplicate():
			var s := files.status(p)
			if s == 2: return St.FAILED
			if s == 1: pending.erase(p); ready_paths[p] = true
		if steps.is_empty():
			if NavigationServer3D.map_get_iteration_id(map) > iter_at_add:
				PhysicsServer3D.free_rid(scratch); scratch = RID()
				return St.DONE
			return St.WORKING
		var st: Array = steps[0]
		if st[0] in ["chunk", "scene", "nav"] and not ready_paths.has(st[1]):
			return St.WORKING
		steps.pop_front()
		match st[0]:
			"chunk":
				var sh: Resource = files.take(st[1]); shapes.append(sh)
				bodies.append(L.server_body(sh, scratch))
			"move":
				for b in bodies: PhysicsServer3D.body_set_space(b, space)
			"scene":
				var ps: PackedScene = files.take(st[1]); var n := ps.instantiate(); cells_node.add_child(n); nodes.append(n)
			"nav":
				var nm: NavigationMesh = files.take(st[1])
				regions.append(L.server_region(nm, map))
				iter_at_add = NavigationServer3D.map_get_iteration_id(map)
		return St.PROGRESSED
	func abandon() -> void:
		# collect every outstanding request (there is no cancel), then free what was made
		for p in pending: 
			while files.status(p) == 0: OS.delay_usec(100)
			files.take(p)
		for p in ready_paths.keys():
			if files is ThreadedFiles and ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_LOADED:
				files.take(p)
		pending.clear()
		for b in bodies: PhysicsServer3D.free_rid(b)
		for r in regions: NavigationServer3D.free_rid(r)
		if scratch.is_valid(): PhysicsServer3D.free_rid(scratch)
		for n in nodes: n.get_parent().remove_child(n); n.free()
		bodies.clear(); regions.clear(); nodes.clear(); shapes.clear()

class MiniLoop:
	var task: PlaceTask; var frames := 0; var last := -1
	func run_frames(n: int) -> void:
		for i in n:
			frames += 1
			if last != St.DONE and last != St.FAILED: last = task.run_slice()

func _initialize() -> void:
	run()

func make_task(files: Files, cells_node: Node3D) -> PlaceTask:
	var t := PlaceTask.new(); t.files = files
	var w := root.find_world_3d(); t.space = w.space; t.map = NavigationServer3D.map_create()
	NavigationServer3D.map_set_use_async_iterations(t.map, false); NavigationServer3D.map_set_active(t.map, true)
	t.cells_node = cells_node
	return t

func run() -> void:
	await process_frame
	var cells := Node3D.new(); root.add_child(cells)
	var space := root.find_world_3d().space
	# A: threaded files, stepped by hand inside one engine frame
	for files_kind in ["threaded", "sync"]:
		var files: Files = ThreadedFiles.new() if files_kind == "threaded" else SyncFiles.new()
		var t := make_task(files, cells); var loop := MiniLoop.new(); loop.task = t
		t.begin()
		var t0 := Time.get_ticks_usec()
		var first_all_loaded := -1
		while loop.frames < 400 and loop.last != St.DONE and loop.last != St.FAILED:
			loop.run_frames(1)
			if first_all_loaded < 0 and t.pending.is_empty(): first_all_loaded = loop.frames
		print("P5|%s stepped, no engine frame: stepped frames %d, files all in at stepped frame %d, last %d, steps left %d, iter %d (at add %d), wall %d us, ray %s" % [files_kind, loop.frames, first_all_loaded, loop.last, t.steps.size(), NavigationServer3D.map_get_iteration_id(t.map), t.iter_at_add, Time.get_ticks_usec() - t0, L.ray_y(space, 10, 10)])
		var waited := 0
		while loop.last != St.DONE and waited < 10:
			await physics_frame; await process_frame; waited += 1
			loop.run_frames(1)
		print("P5|%s then awaited engine frames: %d, last %d, iter %d" % [files_kind, waited, loop.last, NavigationServer3D.map_get_iteration_id(t.map)])
		print("P5|%s path across both cells: %d points" % [files_kind, NavigationServer3D.map_get_path(t.map, Vector3(5, 0, 5), Vector3(120, 0, 60), true).size()])
		t.abandon(); NavigationServer3D.free_rid(t.map)
		print("P5|%s after teardown: ray %s, cells children %d" % [files_kind, L.ray_y(space, 10, 10), cells.get_child_count()])
	# B: threaded files, one slice per engine frame (as App runs it)
	var tb := make_task(ThreadedFiles.new(), cells); var lb := MiniLoop.new(); lb.task = tb; tb.begin()
	var fr := 0
	while lb.last != St.DONE and fr < 200:
		lb.run_frames(1); fr += 1
		if lb.last != St.DONE: await process_frame
	print("P5|threaded, one slice per engine frame: %d frames, slices %d, last %d" % [fr, tb.slices, lb.last])
	tb.abandon(); NavigationServer3D.free_rid(tb.map)
	# C: abandon after the first slice (requests in flight): is anything left cached?
	var tc := make_task(ThreadedFiles.new(), cells); tc.begin(); tc.run_slice()
	tc.abandon()
	var cached := 0
	for c in CELLS:
		for f in ["collision_0.res", "collision_1.res", "cell.scn", "nav_small.res"]:
			if ResourceLoader.has_cached(PLACE + "/" + c + "/" + f): cached += 1; print("P5|  cached: ", c, "/", f, " status ", ResourceLoader.load_threaded_get_status(PLACE + "/" + c + "/" + f))
	print("P5|abandon after first slice: files still cached %d of 8, ray %s" % [cached, L.ray_y(space, 10, 10)])
	NavigationServer3D.free_rid(tc.map)
	tc = null
	await process_frame
	cached = 0
	for c in CELLS:
		for f in ["collision_0.res", "collision_1.res", "cell.scn", "nav_small.res"]:
			if ResourceLoader.has_cached(PLACE + "/" + c + "/" + f): cached += 1
	print("P5|after dropping the task object and one frame: cached %d of 8" % cached)
	cells.free()
	quit()

# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P9: the cost of the frame after a 1 s hitch when max_physics_steps_per_frame is 60 (60 ticks/s),
# with the world as it will be: a few hundred static trimesh bodies made through PhysicsServer3D,
# a navigation map with regions, no simulated body and no _physics_process of ours (a tick counter
# below is the probe's only one, and is empty). Args: <max_steps> <bodies> <tris_per_body> <regions> <hitches>
var args: PackedStringArray
var steps := 60
var n_bodies := 300
var tris := 600
var n_regions := 60
var n_hitches := 25
var frame := 0
var rids: Array[RID] = []
var shapes: Array[RID] = []
var nav_map: RID
var nav_regions: Array[RID] = []
var ticks := 0
var hitch_frames: Array[int] = []
var t_end_prev := 0
var rows: Array = []      # [interval_us, ticks]
var base_rows: Array = []
var ticks_at_end := 0
class TickCounter extends Node:
	var owner_tree: SceneTree
	func _physics_process(_d: float) -> void:
		owner_tree.set("ticks", int(owner_tree.get("ticks")) + 1)
class Driver extends Node:
	var t: SceneTree
	func _process(d: float) -> void: t.call("on_process", d)
func make_trimesh(ox: float, oz: float) -> PackedVector3Array:
	var f := PackedVector3Array()
	var side := int(sqrt(tris / 2.0))
	for i in side:
		for j in side:
			var a := Vector3(ox + i, sin(i * 0.3) * 0.2, oz + j); var b := a + Vector3(1, 0, 0); var c := a + Vector3(0, 0, 1); var d := a + Vector3(1, 0, 1)
			f.append_array([a, b, c, b, d, c])
	return f
func _initialize() -> void:
	args = OS.get_cmdline_user_args()
	if args.size() >= 5:
		steps = int(args[0]); n_bodies = int(args[1]); tris = int(args[2]); n_regions = int(args[3]); n_hitches = int(args[4])
	Engine.physics_ticks_per_second = 60
	Engine.max_physics_steps_per_frame = steps
	Engine.physics_jitter_fix = 0.0
	var space := root.find_world_3d().space
	var total_tris := 0
	for k in n_bodies:
		var sh := PhysicsServer3D.concave_polygon_shape_create()
		var faces := make_trimesh((k % 20) * 20.0, (k / 20) * 20.0)
		total_tris += faces.size() / 3
		PhysicsServer3D.shape_set_data(sh, {"faces": faces, "backface_collision": true})
		var b := PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
		PhysicsServer3D.body_add_shape(b, sh)
		PhysicsServer3D.body_set_space(b, space)
		rids.append(b); shapes.append(sh)
	nav_map = root.find_world_3d().navigation_map
	for r in n_regions:
		var nm := NavigationMesh.new()
		var verts := PackedVector3Array()
		var ox := (r % 10) * 20.0; var oz := (r / 10) * 20.0
		for i in 11:
			for j in 11: verts.append(Vector3(ox + i * 2, 0, oz + j * 2))
		nm.vertices = verts
		for i in 10:
			for j in 10:
				var a := i * 11 + j
				nm.add_polygon(PackedInt32Array([a, a + 1, a + 12, a + 11]))
		var reg := NavigationServer3D.region_create()
		NavigationServer3D.region_set_map(reg, nav_map)
		NavigationServer3D.region_set_navigation_mesh(reg, nm)
		nav_regions.append(reg)
	var tc := TickCounter.new(); tc.owner_tree = self; root.add_child(tc)
	var drv := Driver.new(); drv.t = self; root.add_child(drv)
	print("engine %s; world: %d static trimesh bodies, %d triangles, %d nav regions; max_physics_steps_per_frame %d; physics thread %s" % [ProjectSettings.get_setting("physics/3d/physics_engine"), n_bodies, total_tris, n_regions, steps, ProjectSettings.get_setting("physics/3d/run_on_separate_thread")])
func on_process(d: float) -> void:
	var now := Time.get_ticks_usec()
	frame += 1
	if t_end_prev > 0 and frame > 30:
		var row := [now - t_end_prev, ticks - ticks_at_end, d]
		if hitch_frames.has(frame - 1): rows.append(row)
		elif frame % 7 == 3: base_rows.append(row)
	if frame > 30 and frame % 5 == 0 and hitch_frames.size() < n_hitches:
		hitch_frames.append(frame)
		OS.delay_msec(1000)
	ticks_at_end = ticks
	t_end_prev = Time.get_ticks_usec()
	if hitch_frames.size() >= n_hitches and frame > hitch_frames[-1] + 3:
		report(); quit()
func stats(r: Array) -> String:
	var v: Array = r.map(func(x: Array) -> float: return x[0] / 1000.0)
	v.sort()
	var tk: Array = r.map(func(x: Array) -> int: return x[1])
	var dl: Array = r.map(func(x: Array) -> String: return "%.3f" % x[2])
	return "n=%d median %.2f ms, worst %.2f ms, best %.2f ms; ticks: %s; delta given: %s" % [v.size(), v[v.size() / 2], v[-1], v[0], str(tk.slice(0, 5)), str(dl.slice(0, 5))]
func report() -> void:
	print("gap after a 1 s hitch (end of hitch frame's _process to next _process): ", stats(rows))
	print("gap between ordinary frames: ", stats(base_rows))

# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	await process_frame
	var vp := SubViewport.new()
	vp.size = Vector2i(960, 540)
	root.add_child(vp)
	var root3 := Node3D.new()
	vp.add_child(root3)
	# The party view node, made and set up before it enters the tree.
	var pv := Node3D.new()
	pv.name = "PartyView"
	var cam := Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.fov = 60.0
	cam.near = 0.1
	pv.add_child(cam)
	cam.transform = Transform3D(Basis.from_euler(Vector3(0.0, 0.0, 0.0)), Vector3(0, 1.6, 0))
	print("before tree: current=", cam.current)
	root3.add_child(pv)
	print("in tree: current=", cam.current, " vp cam is ours=", vp.get_camera_3d() == cam)
	print("keep_aspect=", cam.keep_aspect, " fov=", cam.fov, " near=", cam.near, " far=", cam.far, " doppler=", cam.doppler_tracking, " proj=", cam.projection)
	# AC-21: a point 30 deg above the view line projects onto the top edge.
	var p_up := Vector3(0, 1.6 + tan(deg_to_rad(30.0)) * 10.0, -10.0)
	print("30 deg up projects to ", cam.unproject_position(p_up))
	var p_side := Vector3(10.0 * tan(deg_to_rad(30.0)) * 960.0 / 540.0, 1.6, -10.0)
	print("half-width at aspect: ", cam.unproject_position(p_side))
	# yaw/pitch convention
	for yaw_deg: float in [0.0, 90.0]:
		for pitch_deg: float in [0.0, 30.0]:
			cam.transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(pitch_deg), deg_to_rad(yaw_deg), 0.0)), Vector3(0, 1.6, 0))
			var fwd := -cam.global_transform.basis.z
			var ray := cam.project_ray_normal(Vector2(480, 270))
			print("yaw ", yaw_deg, " pitch ", pitch_deg, " fwd=", fwd, " centre ray=", ray, " origin=", cam.project_ray_origin(Vector2(480,270)))
	# euler order default
	var b := Basis.from_euler(Vector3(deg_to_rad(30), deg_to_rad(90), 0))
	print("roll from YXZ euler: ", rad_to_deg(b.get_euler().z), " up.y=", b.y)
	# kick: 3 deg yaw added. how far does the centre move in units of height
	cam.transform = Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(3.0), 0)), Vector3(0, 1.6, 0))
	print("kick 3deg: straight-ahead point at ", cam.unproject_position(Vector3(0, 1.6, -10)), " (expect 270*tan3/tan30 = ", 270.0 * tan(deg_to_rad(3)) / tan(deg_to_rad(30)), " px off)")
	# near limits
	for n: float in [0.1, 0.01, 0.001, 0.0, -1.0]:
		cam.near = n
		print("set near ", n, " -> ", cam.near)
	cam.near = 0.1
	for f: float in [50.0, 75.0, 0.0, 179.0, 180.0, 200.0]:
		cam.fov = f
		print("set fov ", f, " -> ", cam.fov)
	cam.fov = 60.0
	# cost: 10000 transform+fov sets
	var t0 := Time.get_ticks_usec()
	for i: int in 10000:
		cam.transform = Transform3D(Basis.from_euler(Vector3(0.01 * i, 0.02 * i, 0.0)), Vector3(0, 1.6, 0.001 * i))
		cam.fov = 60.0 + float(i % 3)
	var t1 := Time.get_ticks_usec()
	print("10000 writes us: ", t1 - t0, " -> per frame us ", float(t1 - t0) / 10000.0)
	# second camera: does it steal current?
	var cam2 := Camera3D.new()
	root3.add_child(cam2)
	print("after second camera added: ours current=", cam.current, " vp cam ours=", vp.get_camera_3d() == cam)
	cam2.queue_free()
	# reparent test: remove pv and re-add (place change does not do this; check)
	root3.remove_child(pv)
	print("removed: vp cam=", vp.get_camera_3d())
	root3.add_child(pv)
	print("re-added: current=", cam.current, " vp cam ours=", vp.get_camera_3d() == cam)
	quit()

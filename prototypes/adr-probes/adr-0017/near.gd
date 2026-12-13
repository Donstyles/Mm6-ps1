# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	await process_frame
	var vp := SubViewport.new()
	vp.size = Vector2i(960, 540)
	root.add_child(vp)
	var cam := Camera3D.new()
	cam.current = true
	print("current set before tree: ", cam.current)
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.fov = 60.0
	vp.add_child(cam)
	print("in tree current: ", cam.current)
	for n: float in [0.1, 0.05, 0.0]:
		cam.near = n
		var pr := cam.get_camera_projection()
		print("near ", n, " proj z col: ", pr.z, " w col: ", pr.w, " behind(0,0,-0.05)=", cam.is_position_behind(Vector3(0,0,-0.05)), " in frustum (0,0,-0.07)=", cam.is_position_in_frustum(Vector3(0,0,-0.07)))
	# 16-bit-ish depth estimate: world distance per depth step at 10 m and 100 m for 24-bit standard z
	for far: float in [200.0, 4000.0]:
		for d: float in [10.0, 100.0]:
			var n := 0.1
			# standard z: z_ndc = (f+n)/(f-n) - 2fn/((f-n)d); dz/dd = 2fn/((f-n) d^2); window depth = (ndc+1)/2
			var dwin := (far * n) / ((far - n) * d * d)
			var step := (1.0 / 16777216.0) / dwin
			print("far ", far, " d ", d, " m per 24-bit step (standard z, computed) ", step)
	quit()

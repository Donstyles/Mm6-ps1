# PROTOTYPE - NOT FOR PRODUCTION
# Probe P5 of ADR-0014: the figure's ground light from the ground ray's face. Headless, Jolt.
# Run: timeout 120 godot --headless --path . -s res://probe_face.gd [-- --off]
extends SceneTree

const N := 128          # 64 m cell at 0.5 m: 128 x 128 squares, 32768 triangles
const STEP := 0.5

func _initialize() -> void:
	await process_frame
	var m0 := Performance.get_monitor(Performance.MEMORY_STATIC)
	var faces := PackedVector3Array()
	for z in N:
		for x in N:
			var a := Vector3(x * STEP, sin(x * 0.3) * 0.2, z * STEP)
			var b := Vector3((x + 1) * STEP, sin((x + 1) * 0.3) * 0.2, z * STEP)
			var c := Vector3(x * STEP, sin(x * 0.3) * 0.2, (z + 1) * STEP)
			var d := Vector3((x + 1) * STEP, sin((x + 1) * 0.3) * 0.2, (z + 1) * STEP)
			faces.append_array([a, b, c, b, d, c])
	var shape := PhysicsServer3D.concave_polygon_shape_create()
	PhysicsServer3D.shape_set_data(shape, {"faces": faces, "backface_collision": true})
	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape)
	var space := get_root().get_world_3d().space
	PhysicsServer3D.body_set_space(body, space)
	# the bake's corner light: RGBA8 per corner (rgb baked light, a = s), 12 bytes a face
	var nf := faces.size() / 3
	var light := PackedByteArray()
	light.resize(nf * 12)
	for i in nf * 3:
		var p := faces[i]
		var s := 1.0 if p.x < 32.0 else 0.0
		var v := 0.14 + 0.28 * s
		light[i * 4] = int(v * 1.04 * 255.0)
		light[i * 4 + 1] = int(v * 255.0)
		light[i * 4 + 2] = int(v * 0.92 * 255.0)
		light[i * 4 + 3] = int(s * 255.0)
	for k in 3:
		await physics_frame
	var m1 := Performance.get_monitor(Performance.MEMORY_STATIC)
	print("setting enable_ray_cast_face_index: ", ProjectSettings.get_setting("physics/jolt_physics_3d/queries/enable_ray_cast_face_index"))
	print("static memory for the shape and light table: %.2f MB (table alone %.2f MB)" % [(m1 - m0) / 1048576.0, light.size() / 1048576.0])
	var ss := PhysicsServer3D.space_get_direct_state(space)
	var q := PhysicsRayQueryParameters3D.new()
	q.hit_back_faces = false
	# correctness: face index names the face holding the hit point
	var ok := 0
	var bad := 0
	var sample := {}
	for i in 1000:
		var x := fposmod(i * 7.13, 63.0) + 0.3
		var z := fposmod(i * 3.71, 63.0) + 0.3
		q.from = Vector3(x, 5, z)
		q.to = Vector3(x, -5, z)
		var r := ss.intersect_ray(q)
		if r.is_empty():
			bad += 1
			continue
		var fi: int = r.get("face_index", -2)
		if i == 0:
			sample = r
		if fi < 0:
			bad += 1
			continue
		var a := faces[fi * 3]
		var b := faces[fi * 3 + 1]
		var c := faces[fi * 3 + 2]
		var bc := Geometry3D.get_triangle_barycentric_coords(r.position, a, b, c)
		if bc.x >= -0.001 and bc.y >= -0.001 and bc.z >= -0.001:
			ok += 1
		else:
			bad += 1
	print("first result keys: ", sample.keys(), " face_index ", sample.get("face_index", "absent"))
	print("face index names the hit's face: %d of 1000 (bad or absent %d)" % [ok, bad])
	# cost: 24 rays and lookups a frame
	var t0 := Time.get_ticks_usec()
	var acc := Color()
	for k in 1000:
		for j in 24:
			var x := fposmod(k * 0.37 + j * 2.6, 63.0) + 0.3
			var z := fposmod(j * 2.61 + k * 0.011, 63.0) + 0.3
			q.from = Vector3(x, 5, z)
			q.to = Vector3(x, -5, z)
			var r := ss.intersect_ray(q)
	var t_ray := (Time.get_ticks_usec() - t0) / 1000.0
	t0 = Time.get_ticks_usec()
	for k in 1000:
		for j in 24:
			var x := fposmod(k * 0.37 + j * 2.6, 63.0) + 0.3
			var z := fposmod(j * 2.61 + k * 0.011, 63.0) + 0.3
			q.from = Vector3(x, 5, z)
			q.to = Vector3(x, -5, z)
			var r := ss.intersect_ray(q)
			var fi: int = r.face_index
			var bc := Geometry3D.get_triangle_barycentric_coords(r.position, faces[fi * 3], faces[fi * 3 + 1], faces[fi * 3 + 2])
			var o := fi * 12
			var col := Color(0, 0, 0, 0)
			for cc in 3:
				var w: float = bc[cc]
				col += Color(light[o + cc * 4] / 255.0, light[o + cc * 4 + 1] / 255.0, light[o + cc * 4 + 2] / 255.0, light[o + cc * 4 + 3] / 255.0) * w
			acc += col
	var t_both := (Time.get_ticks_usec() - t0) / 1000.0
	print("24 rays a frame: %.4f ms; with face lookup and corner light: %.4f ms (mean of 1000 frames)" % [t_ray / 1000.0, t_both / 1000.0])
	# the crossing: walk from s 1 to s 0 across x = 32 at 1.4 m/s, 60 frames a second
	var prev := -1.0
	var worst := 0.0
	var span0 := -1.0
	var span1 := -1.0
	var x := 31.0
	while x < 33.0:
		q.from = Vector3(x, 5, 10.2)
		q.to = Vector3(x, -5, 10.2)
		var r := ss.intersect_ray(q)
		var fi: int = r.face_index
		var bc := Geometry3D.get_triangle_barycentric_coords(r.position, faces[fi * 3], faces[fi * 3 + 1], faces[fi * 3 + 2])
		var g := 0.0
		for cc in 3:
			g += light[fi * 12 + cc * 4 + 1] / 255.0 * bc[cc]
		if prev >= 0.0:
			worst = maxf(worst, absf(g - prev))
		if g < 0.415 and span0 < 0.0:
			span0 = x
		if g <= 0.145 and span1 < 0.0:
			span1 = x
		prev = g
		x += 1.4 / 60.0
	print("crossing at 1.4 m/s: baked light 0.42 -> 0.14 over %.2f m (%.2f s); largest step a frame %.4f (of 0.28)" % [span1 - span0, (span1 - span0) / 1.4, worst])
	print("done")
	quit()

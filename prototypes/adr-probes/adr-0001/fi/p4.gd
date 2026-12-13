extends SceneTree
# PROTOTYPE - NOT FOR PRODUCTION
# face_index on a ConcavePolygonShape3D under Jolt, and the loader's order of calls.
# Run: godot --headless --fixed-fps 60 --path . -s p4.gd
var frame := 0

func _process(_d: float) -> bool:
	frame += 1
	if frame != 2:
		return frame > 3
	print("ENGINE|", ProjectSettings.get_setting("physics/3d/physics_engine"))
	# 64 triangles: an 8 x 4 grid of 1 m squares, two triangles each, in a known order.
	var faces := PackedVector3Array()
	for z in 4:
		for x in 8:
			var a := Vector3(x, 0, z); var b := Vector3(x + 1, 0, z)
			var c := Vector3(x + 1, 0, z + 1); var d := Vector3(x, 0, z + 1)
			faces.append_array([a, c, b, a, d, c])
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	shape.backface_collision = true
	ResourceSaver.save(shape, "user://p4.res", ResourceSaver.FLAG_COMPRESS)
	shape = ResourceLoader.load("user://p4.res", "", ResourceLoader.CACHE_MODE_IGNORE)
	var space := root.get_world_3d().space
	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	# Loader order as written in the record: transform before the body enters the space.
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis(), Vector3(10, 1, 0)))
	PhysicsServer3D.body_set_space(body, space)
	var ds := PhysicsServer3D.space_get_direct_state(space)
	var right := 0; var wrong := 0; var missing := 0; var first_wrong := ""
	var n := faces.size() / 3
	for i in n:
		var mid := (faces[i * 3] + faces[i * 3 + 1] + faces[i * 3 + 2]) / 3.0 + Vector3(10, 1, 0)
		for dir in [-1.0, 1.0]:
			var r := ds.intersect_ray(PhysicsRayQueryParameters3D.create(mid + Vector3(0, -dir * 2, 0), mid + Vector3(0, dir * 2, 0)))
			if r.is_empty():
				missing += 1
			elif int(r.get("face_index", -2)) == i:
				right += 1
			else:
				wrong += 1
				if first_wrong == "":
					first_wrong = "tri %d got %s" % [i, str(r.get("face_index"))]
	print("FACE_INDEX|triangles=", n, "|rays=", n * 2, "|right=", right, "|wrong=", wrong, "|missed=", missing, "|", first_wrong)
	print("ORDER_TRANSFORM_BEFORE_SPACE|hit_at_moved_place=", not ds.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(10.5, 3, 0.5), Vector3(10.5, -3, 0.5))).is_empty())
	PhysicsServer3D.free_rid(body)
	return false

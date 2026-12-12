# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Probe for ADR-0001 fourth form. Run: godot --headless --fixed-fps 60 -s p1.gd
var frame := 0

func _process(_delta: float) -> bool:
	frame += 1
	if frame != 2:
		return frame > 3
	print("ENGINE|", ProjectSettings.get_setting("physics/3d/physics_engine"))
	# (a) a part's collision saved as a shape resource, loaded, made a server static body.
	var shape := ConcavePolygonShape3D.new()
	var f := PackedVector3Array([Vector3(-1,0,-1), Vector3(1,0,-1), Vector3(1,0,1),
		Vector3(-1,0,-1), Vector3(1,0,1), Vector3(-1,0,1)])
	shape.set_faces(f)
	shape.set_meta("part_id", "probe/part/lift")
	var path := "user://probe_part_collision.res"
	print("SAVE|", ResourceSaver.save(shape, path, ResourceSaver.FLAG_COMPRESS))
	var loaded := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
	print("LOAD|faces=", loaded.get_faces().size(), "|meta=", loaded.get_meta("part_id", "none"))
	var space := root.get_world_3d().space
	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, loaded.get_rid())
	PhysicsServer3D.body_set_space(body, space)
	var ds := PhysicsServer3D.space_get_direct_state(space)
	var q := PhysicsRayQueryParameters3D.create(Vector3(0,5,0), Vector3(0,-5,0))
	var r := ds.intersect_ray(q)
	print("RAY_SAME_CALL|hit=", not r.is_empty(), "|rid_match=", (r.get("rid", RID()) == body), "|keys=", r.keys())
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis(), Vector3(0, 2, 0)))
	r = ds.intersect_ray(q)
	print("RAY_AFTER_MOVE|y=", r.get("position", Vector3.INF).y)
	# (b) CUSTOM0 as RGBA float: bytes per vertex.
	var base := _mesh_bytes(0)
	var rf := _mesh_bytes(Mesh.ARRAY_CUSTOM_RGBA_FLOAT)
	var rh := _mesh_bytes(Mesh.ARRAY_CUSTOM_RGBA_HALF)
	var r1 := _mesh_bytes(Mesh.ARRAY_CUSTOM_R_FLOAT)
	print("CUSTOM0_BYTES_PER_VERTEX|R_FLOAT=", r1 - base, "|RGBA_HALF=", rh - base, "|RGBA_FLOAT=", rf - base)
	PhysicsServer3D.free_rid(body)
	return false

func _mesh_bytes(custom: int) -> int:
	var n := 300
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array(); var nr := PackedVector3Array(); var c := PackedColorArray()
	for i in n:
		v.append(Vector3(i, 0, i % 7)); nr.append(Vector3.UP); c.append(Color(0.5, 0.5, 0.5, 1))
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = nr
	arrays[Mesh.ARRAY_COLOR] = c
	var fmt := 0
	if custom != 0:
		var cu := PackedFloat32Array()
		var per := 1 if custom == Mesh.ARRAY_CUSTOM_R_FLOAT else 4
		for i in n * per:
			cu.append(0.25)
		if custom == Mesh.ARRAY_CUSTOM_RGBA_HALF:
			var b := PackedByteArray(); b.resize(n * 8)
			arrays[Mesh.ARRAY_CUSTOM0] = b
		else:
			arrays[Mesh.ARRAY_CUSTOM0] = cu
		fmt = custom << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arrays, [], {}, fmt)
	var vb: PackedByteArray = RenderingServer.mesh_get_surface(m.get_rid(), 0)["vertex_data"]
	var ab: PackedByteArray = RenderingServer.mesh_get_surface(m.get_rid(), 0)["attribute_data"]
	return (vb.size() + ab.size()) / n

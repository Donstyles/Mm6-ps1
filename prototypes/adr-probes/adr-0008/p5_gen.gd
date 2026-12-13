# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P5 data: a 2 x 1 place of 64 m cells; per cell cell.scn (a mesh), 2 collision chunks, nav.res.
const L = preload("res://lib.gd")
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://data/place_a")
	for cx in 2:
		var dir := "res://data/place_a/%d_0" % cx
		DirAccess.make_dir_recursive_absolute(dir)
		var x0 := cx * 64.0
		var scene_root := Node3D.new(); scene_root.name = "cell_%d_0" % cx
		var mi := MeshInstance3D.new(); mi.name = "Mesh"
		var pm := PlaneMesh.new(); pm.size = Vector2(64, 64); pm.subdivide_width = 63; pm.subdivide_depth = 63
		mi.mesh = pm; mi.position = Vector3(x0 + 32, 0, 32)
		scene_root.add_child(mi); mi.owner = scene_root
		var ps := PackedScene.new(); ps.pack(scene_root); ResourceSaver.save(ps, dir + "/cell.scn"); scene_root.free()
		for k in 2:
			var s := ConcavePolygonShape3D.new()
			var faces := PackedVector3Array()
			var z0 := k * 32.0
			# a 32 x 64 strip as a grid of 1 m quads (4096 triangles)
			for i in 64:
				for j in 32:
					var a := Vector3(x0 + i, 0, z0 + j); var b := Vector3(x0 + i + 1, 0, z0 + j)
					var c := Vector3(x0 + i + 1, 0, z0 + j + 1); var d := Vector3(x0 + i, 0, z0 + j + 1)
					faces.append_array([a, b, c, a, c, d])
			s.set_faces(faces); s.backface_collision = true
			ResourceSaver.save(s, dir + "/collision_%d.res" % k)
		ResourceSaver.save(L.nav_mesh(0.0, x0, 64.0), dir + "/nav_small.res")
	print("P5GEN|done")
	quit()

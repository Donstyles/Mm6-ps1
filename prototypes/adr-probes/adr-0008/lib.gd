# PROTOTYPE - NOT FOR PRODUCTION
extends RefCounted
# helpers shared by the probes

static func floor_shape(y: float, size: float) -> ConcavePolygonShape3D:
	var s := ConcavePolygonShape3D.new()
	var a := Vector3(0, y, 0); var b := Vector3(size, y, 0)
	var c := Vector3(size, y, size); var d := Vector3(0, y, size)
	s.set_faces(PackedVector3Array([a, b, c, a, c, d]))
	s.backface_collision = true
	return s

static func server_body(shape: Shape3D, space: RID, xform := Transform3D.IDENTITY) -> RID:
	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, xform)
	PhysicsServer3D.body_set_space(body, space)
	return body

static func nav_mesh(y: float, x0: float, size: float) -> NavigationMesh:
	var nm := NavigationMesh.new()
	nm.cell_size = 0.25
	nm.cell_height = 0.25
	nm.vertices = PackedVector3Array([Vector3(x0, y, 0), Vector3(x0, y, size), Vector3(x0 + size, y, size), Vector3(x0 + size, y, 0)])
	nm.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	return nm

static func server_region(nm: NavigationMesh, map: RID) -> RID:
	var r := NavigationServer3D.region_create()
	NavigationServer3D.region_set_use_async_iterations(r, false)
	NavigationServer3D.region_set_navigation_mesh(r, nm)
	NavigationServer3D.region_set_map(r, map)
	return r

static func ray(space: RID, from: Vector3, to: Vector3) -> Dictionary:
	var st := PhysicsServer3D.space_get_direct_state(space)
	var q := PhysicsRayQueryParameters3D.create(from, to)
	return st.intersect_ray(q)

static func ray_y(space: RID, x: float, z: float) -> String:
	var h := ray(space, Vector3(x, 100, z), Vector3(x, -100, z))
	if h.is_empty():
		return "miss"
	return "y=%.2f" % h.position.y

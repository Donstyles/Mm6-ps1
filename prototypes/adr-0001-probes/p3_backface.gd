# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Backface probe: a floor quad facing up at y=0; ray and cylinder cast from below.
var frame := 0

func _process(_d: float) -> bool:
	frame += 1
	if frame != 2:
		return frame > 3
	for back in [false, true]:
		var shape := ConcavePolygonShape3D.new()
		shape.set_faces(PackedVector3Array([Vector3(-2,0,-2), Vector3(2,0,-2), Vector3(2,0,2),
			Vector3(-2,0,-2), Vector3(2,0,2), Vector3(-2,0,2)]))
		shape.backface_collision = back
		var space := root.get_world_3d().space
		var body := PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
		PhysicsServer3D.body_add_shape(body, shape.get_rid())
		PhysicsServer3D.body_set_space(body, space)
		var ds := PhysicsServer3D.space_get_direct_state(space)
		var up := ds.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0,-3,0), Vector3(0,3,0)))
		var down := ds.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0,3,0), Vector3(0,-3,0)))
		var cyl := CylinderShape3D.new(); cyl.radius = 0.4; cyl.height = 1.8
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = cyl
		q.transform = Transform3D(Basis(), Vector3(0, -2.0, 0))
		q.motion = Vector3(0, 3.0, 0)
		var frac := ds.cast_motion(q)
		var rest := {}
		if frac.size() == 2 and frac[1] < 1.0:
			q.transform = Transform3D(Basis(), Vector3(0, -2.0 + 3.0 * frac[0], 0))
			q.motion = Vector3.ZERO
			q.margin = 0.02
			rest = ds.get_rest_info(q)
		print("BACK|backface_collision=", back, "|ray_from_below_hit=", not up.is_empty(),
			"|normal=", up.get("normal", "-"), "|ray_from_above_hit=", not down.is_empty(),
			"|cyl_up_safe=", frac, "|rest_normal=", rest.get("normal", "-"))
		PhysicsServer3D.free_rid(body)
	return false

## Never retain a direct space state between survey passes.
class_name WardRays
extends RefCounted

static func cast(scene: Node3D, query: PhysicsRayQueryParameters3D) -> Dictionary:
	return scene.get_world_3d().direct_space_state.intersect_ray(query)

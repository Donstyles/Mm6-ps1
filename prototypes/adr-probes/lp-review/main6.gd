# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
var frames := 0
var body: StaticBody3D
func _init():
	print("engine physics:", ProjectSettings.get_setting("physics/3d/physics_engine"))
	var sb := SubViewport.new(); root.add_child(sb)
	body = StaticBody3D.new()
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(10,1,10); cs.shape = bs
	body.add_child(cs); sb.add_child(body)
	body.position = Vector3(0,-0.5,0)
	var q := PhysicsRayQueryParameters3D.create(Vector3(0,5,0), Vector3(0,-5,0))
	var r := body.get_world_3d().direct_space_state.intersect_ray(q)
	print("same frame as add (init): ", r.size() > 0)
func _process(d):
	frames += 1
	var q := PhysicsRayQueryParameters3D.create(Vector3(0,5,0), Vector3(0,-5,0))
	var r := body.get_world_3d().direct_space_state.intersect_ray(q)
	print("frame ", frames, " hit=", r.size() > 0)
	if frames == 3: quit(0)
	return false

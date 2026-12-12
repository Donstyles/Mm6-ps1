# PROTOTYPE - NOT FOR PRODUCTION
# The technical director check: backface_collision survives a compressed save, and no Key Interfaces name shadows a base member.
extends SceneTree
func _initialize() -> void:
	var s := ConcavePolygonShape3D.new()
	s.set_faces(PackedVector3Array([Vector3(0,0,0),Vector3(1,0,0),Vector3(0,0,1)]))
	s.backface_collision = true
	print("SAVE|", ResourceSaver.save(s, "user://b.res", ResourceSaver.FLAG_COMPRESS))
	var l := ResourceLoader.load("user://b.res", "", ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
	print("BACKFACE_AFTER_LOAD|", l.backface_collision)
	var names := ["build","anchor","line","knob","placements","notes","seed_for","room","opening","part","end_part","colour_at","name","layer","boxes","own_haze","haze_colour","room_a","room_b","centre","normal","axis_u","axis_v","half_u","half_v","door","single_room","box_rooms","column_origin","column_count","column_starts","column_boxes","from","direction","length","expected_hit","agent_radius","agent_height","agent_max_climb","agent_max_slope","cell_id","bounds","scene_path","collision_path","nav_paths","rooms","probe","id","kind","style","travels","rest_transform","start_room","shape_path","transform","data"]
	for cls in ["Object","RefCounted","Resource"]:
		var members := {}
		for m in ClassDB.class_get_method_list(cls, false): members[m.name] = "method"
		for p in ClassDB.class_get_property_list(cls, false): members[p.name] = "property"
		for s2 in ClassDB.class_get_signal_list(cls, false): members[s2.name] = "signal"
		for n in names:
			if members.has(n): print("SHADOW|", cls, "|", n, "|", members[n])
	print("bs:", 2.0/0.1, " ceil:", ceil(2.0/0.1), " 0.4/0.1=", 0.4/0.1, " 0.3/0.1=", 0.3/0.1, " 1.7/0.1=", 1.7/0.1)
	quit()

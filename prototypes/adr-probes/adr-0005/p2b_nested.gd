# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	await process_frame
	# sub-scene: SubRoot with child Inner (unique name)
	var sub := SubRoot.new(); sub.name = "SubRootNode"
	var inner := NestedPiece.new(); inner.name = "Inner"; sub.add_child(inner); inner.owner = sub; inner.unique_name_in_owner = true
	var sub_ps0 := PackedScene.new(); print("pack sub=", sub_ps0.pack(sub)); sub.free()
	print("save sub=", ResourceSaver.save(sub_ps0, "res://gen_sub.tscn"))
	var sub_ps: PackedScene = load("res://gen_sub.tscn")
	# outer scene: Root / Panel / Piece (unique), Root / Sub (instance of sub-scene)
	var r := SceneRootProbe.new(); r.name = "Root"
	var panel := Node.new(); panel.name = "Panel"; r.add_child(panel); panel.owner = r
	var piece := NestedPiece.new(); piece.name = "Piece"; panel.add_child(piece); piece.owner = r; piece.unique_name_in_owner = true
	var sub_inst := sub_ps.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE); sub_inst.name = "Sub"; r.add_child(sub_inst); sub_inst.owner = r
	var ps := PackedScene.new(); print("pack outer=", ps.pack(r)); r.free()
	NestedPiece.log_lines.clear()
	var made: SceneRootProbe = ps.instantiate()
	NestedPiece.log_lines.append("instantiated: Sub is %s, Sub/Inner is %s" % [made.get_node("Sub").get_class() + "/" + str(made.get_node("Sub").get_script().resource_path), made.get_node("Sub/Inner").get_script().resource_path])
	made.setup("svc")
	root.add_child(made)
	for l in NestedPiece.log_lines: print("  ", l)
	made.queue_free()
	await process_frame
	quit()

# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	await process_frame
	_a(); _b(); _c(); _d(); _e()
	print("P2 done")
	quit()
func _a() -> void:
	print("P2a Node with _init(p): NodeWithInit.new('x')")
	var n := NodeWithInit.new("x")
	print("  dep=", n.dep)
	n.free()
func _b() -> void:
	print("P2b packed scene whose root has _init(p): instantiate()")
	var n := NodeWithInit.new("y")
	var ps := PackedScene.new()
	print("  pack=", ps.pack(n))
	n.free()
	var inst = ps.instantiate()
	print("  instantiate ->", inst)
	if inst: inst.free()
func _c() -> void:
	print("P2c setup BEFORE add_child (code-built, with a child added in code):")
	NodeSetup.log_lines.clear()
	var n := NodeSetup.new()
	var c := Node.new(); c.name = "Child"; n.add_child(c)
	n.setup("dep")
	root.add_child(n)
	print("  ", NodeSetup.log_lines)
	n.queue_free()
func _d() -> void:
	print("P2d setup AFTER add_child:")
	NodeSetup.log_lines.clear()
	var n := NodeSetup.new()
	root.add_child(n)
	n.setup("dep")
	print("  ", NodeSetup.log_lines)
	n.queue_free()
func _e() -> void:
	print("P2e scene-built node: instantiate(), setup, add_child")
	NodeSetup.log_lines.clear()
	var n := NodeSetup.new()
	var c := Node.new(); c.name = "Child"; n.add_child(c); c.owner = n
	var ps := PackedScene.new(); ps.pack(n); n.free()
	NodeSetup.log_lines.clear()
	var inst: NodeSetup = ps.instantiate()
	inst.setup("dep")
	root.add_child(inst)
	print("  ", NodeSetup.log_lines)
	inst.queue_free()

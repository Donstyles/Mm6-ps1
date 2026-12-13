# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P7: at quit, a node that holds a server body and its shape: freed by hand in _exit_tree, or not.
const L = preload("res://lib.gd")
class Holder extends Node:
	var body: RID; var region: RID; var shape: Shape3D; var tidy := false
	func _exit_tree() -> void:
		if tidy:
			PhysicsServer3D.free_rid(body); NavigationServer3D.free_rid(region)
			print("P7|freed in _exit_tree")
func _initialize() -> void:
	run()
func run() -> void:
	await process_frame
	var h := Holder.new(); h.tidy = OS.get_cmdline_user_args().has("--tidy")
	var w := root.find_world_3d()
	h.shape = L.floor_shape(0.0, 8.0); h.body = L.server_body(h.shape, w.space)
	h.region = L.server_region(L.nav_mesh(0.0, 0.0, 8.0), w.navigation_map)
	root.add_child(h)
	await process_frame
	print("P7|quitting, tidy ", h.tidy)
	quit()

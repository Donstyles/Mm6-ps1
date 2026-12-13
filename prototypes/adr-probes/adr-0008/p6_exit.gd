# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P6: quit with threaded requests outstanding (in progress, and loaded but never collected).
func _initialize() -> void:
	run()
func run() -> void:
	await process_frame
	var paths := ["res://data/place_a/0_0/collision_0.res", "res://data/place_a/0_0/collision_1.res", "res://data/place_a/1_0/collision_0.res", "res://data/place_a/1_0/cell.scn"]
	for p in paths: ResourceLoader.load_threaded_request(p, "", false)
	var st := []
	for p in paths: st.append(ResourceLoader.load_threaded_get_status(p))
	print("P6|statuses at quit: ", st, " mode ", OS.get_cmdline_user_args())
	if OS.get_cmdline_user_args().has("--wait"):
		await process_frame; await process_frame
		st.clear()
		for p in paths: st.append(ResourceLoader.load_threaded_get_status(p))
		print("P6|statuses at quit after 2 frames: ", st)
	quit()

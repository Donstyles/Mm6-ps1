## Run without fixed FPS. A simulated clock can outrun the real audio mixer.
extends SceneTree

func _initialize() -> void:
	var tmp := OS.get_environment("WARD_TEST_DIR")
	if tmp.is_empty() or not OS.get_user_data_dir().begins_with(tmp+"/"):
		push_error("Use the temporary directory supplied by the chapter build.")
		quit(1)
		return
	await process_frame
	if change_scene_to_file("res://src/market/market.tscn")!=OK:
		quit(1)
		return
	await scene_changed
	for i: int in 10: await physics_frame
	var game := current_scene
	game._use()
	for i: int in 6: await physics_frame
	if not game.active or game.hearth==null or auto_accept_quit:
		quit(1)
		return
	var method := OS.get_cmdline_user_args()[0]
	if method=="menu":
		game._pause()
		game._choose(4)
		if game.panel!=game.Mode.SAVED or not LanternRite.new().resume():
			quit(1)
			return
		game._choose(1)
	else:
		root.close_requested.emit()
	if game.active:
		quit(1)
		return
	print("PASS standalone shutdown requested via ",method)
	print("COMPLETE leave")
	# Production must end this process. A stalled request fails the test.
	await create_timer(3.).timeout
	push_error("Standalone game did not quit")
	quit(1)

# PROTOTYPE - NOT FOR PRODUCTION
# Probe: does Window.min_size stop the game window going below 1280x720, with and without the
# root's content scale (canvas_items, 640x360 base)?
extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for mode in ["none", "canvas_items"]:
		if mode == "canvas_items":
			root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
			root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
			root.content_scale_size = Vector2i(640, 360)
		root.size = Vector2i(1920, 1080)
		for i in 4: await process_frame
		root.min_size = Vector2i(1280, 720)
		for i in 4: await process_frame
		root.size = Vector2i(1024, 768)
		for i in 6: await process_frame
		print("MIN|", mode, "|min_size=", root.min_size, "|asked 1024x768 -> size=", root.size,
			"|DisplayServer=", DisplayServer.window_get_size(), "|ds_min=", DisplayServer.window_get_min_size())
	quit()

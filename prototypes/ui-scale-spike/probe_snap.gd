# PROTOTYPE - NOT FOR PRODUCTION
# Probe: where does a Control at a fractional unit position land under engine scaling, with
# gui_snap_controls_to_pixels on and off, for the root content scale and a scaled CanvasLayer.
extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _find_x(im: Image, y: int) -> int:
	for x in range(0, 400):
		if im.get_pixel(x, y).r > 0.8 and im.get_pixel(x, y).g < 0.2:
			return x
	return -1

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	for i in 4: await process_frame
	var cl := CanvasLayer.new(); cl.layer = 10; root.add_child(cl)
	var rows := []
	var n2 := []
	for j in 5:
		var r := ColorRect.new(); r.color = Color.RED; r.position = Vector2(10.0 + j * 0.2, 5 + j * 10); r.size = Vector2(4, 4); cl.add_child(r); rows.append(r)
		var nd := Sprite2D.new()  # a Node2D for comparison
	for snap in [true, false]:
		for mode in ["root", "layer"]:
			root.gui_snap_controls_to_pixels = snap
			root.content_scale_factor = 3.0 if mode == "root" else 1.0
			cl.scale = Vector2.ONE * (3.0 if mode == "layer" else 1.0)
			for i in 3: await process_frame
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			var xs := []
			for j in 5:
				xs.append(_find_x(im, int((5 + j * 10) * 3 + 6)))
			print("SNAP|controls_snap=", snap, "|", mode, " x3|unit x 10.0,10.2,10.4,10.6,10.8 -> px ", xs, " (exact would be 30,30.6,31.2,31.8,32.4)")
	quit()

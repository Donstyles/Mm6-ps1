# PROTOTYPE - NOT FOR PRODUCTION
# Probe: first look at how 4.7.2 scales the root window's canvas and reports oversampling.
extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var win := root
	win.size = Vector2i(1920, 1080)
	for i in 4: await process_frame
	var cl := CanvasLayer.new(); cl.layer = 10; root.add_child(cl)
	var r := ColorRect.new(); r.color = Color.RED; r.position = Vector2(100, 100); r.size = Vector2(10, 10); cl.add_child(r)
	var r0 := ColorRect.new(); r0.color = Color.GREEN; r0.position = Vector2(200, 100); r0.size = Vector2(10, 10); root.add_child(r0)
	var lab := Label.new(); lab.text = "Hello"; lab.position = Vector2(300, 100); cl.add_child(lab)
	for mode in [[Window.CONTENT_SCALE_MODE_DISABLED, 1.0], [Window.CONTENT_SCALE_MODE_DISABLED, 1.5], [Window.CONTENT_SCALE_MODE_CANVAS_ITEMS, 1.5], [Window.CONTENT_SCALE_MODE_VIEWPORT, 1.5]]:
		win.content_scale_mode = mode[0]
		win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		win.content_scale_size = Vector2i(1920, 1080)
		win.content_scale_factor = mode[1]
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image()
		print("mode=", mode, " img=", im.get_size(), " win=", win.size, " vis=", root.get_visible_rect(), " ovs=", root.get_oversampling(), " stretchxf=", root.get_final_transform(), " r_global=", r.get_global_rect(), " find_red=", _find(im, Color.RED), " find_green=", _find(im, Color.GREEN))
	# per-layer scale
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; win.content_scale_factor = 1.0
	cl.scale = Vector2(1.5, 1.5)
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	print("layer scale 1.5: ovs=", root.get_oversampling(), " red=", _find(root.get_texture().get_image(), Color.RED))
	root.oversampling_override = 1.5
	for i in 3: await process_frame
	print("override: ovs=", root.get_oversampling())
	quit()

func _find(im: Image, c: Color) -> Rect2i:
	var mn := Vector2i(99999, 99999); var mx := Vector2i(-1, -1)
	for y in range(0, im.get_height(), 1):
		if y > 400: break
		for x in range(0, min(im.get_width(), 800)):
			var p := im.get_pixel(x, y)
			if absf(p.r - c.r) < 0.1 and absf(p.g - c.g) < 0.1 and absf(p.b - c.b) < 0.1:
				mn = Vector2i(mini(mn.x, x), mini(mn.y, y)); mx = Vector2i(maxi(mx.x, x), maxi(mx.y, y))
	return Rect2i(mn, mx - mn + Vector2i.ONE)

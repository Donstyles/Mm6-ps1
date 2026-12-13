# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Nine-slice with tiled middle via region larger than the texture and texture_repeat.
class Tiled extends Control:
	var tex: Texture2D
	func _draw() -> void:
		# draw a 4x4 checker texture (12 px cells? no: 2 px cells) scaled down by 0.5 and repeated
		var ts := tex.get_size()
		# region 3 texture widths wide in source pixels, drawn 1.5 texture widths wide => scale 0.5, tiled
		draw_texture_rect_region(tex, Rect2(0, 0, ts.x * 1.5, ts.y * 1.5), Rect2(0, 0, ts.x * 3, ts.y * 3))
class Moved extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0, 0))

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(400, 300)
	var bg := ColorRect.new(); bg.color = Color.BLACK; bg.size = Vector2(400, 300); root.add_child(bg)
	# texture: 24x24, left half white, right half black (so tiling shows as repeated stripes)
	var im := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	for y in 24:
		for x in 24:
			im.set_pixel(x, y, Color.WHITE if x < 12 else Color(0, 0, 0.5))
	im.generate_mipmaps()
	var t := Tiled.new()
	t.tex = ImageTexture.create_from_image(im)
	t.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.position = Vector2(10, 10); t.size = Vector2(36, 36)
	root.add_child(t)
	var m := Moved.new()
	m.position = Vector2(200, 100); m.size = Vector2(20, 20)
	m.offset_transform_enabled = true
	m.offset_transform_position = Vector2(0, -16)
	root.add_child(m)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	var row := ""
	for x in range(10, 46):
		var c := shot.get_pixel(x, 20)
		row += "W" if c.r > 0.7 else ("b" if c.b > 0.3 and c.r < 0.3 else "?")
	print("tiled row y=20 x 10..45: ", row)
	var found := -1
	for y in range(70, 130):
		if shot.get_pixel(210, y).r > 0.9 and shot.get_pixel(210, y).g < 0.1:
			found = y; break
	print("red square top drawn at y=", found, " (position 100, offset -16 => 84)")
	print("m.position ", m.position, " size ", m.size)
	quit()

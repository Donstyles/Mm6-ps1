# PROTOTYPE - NOT FOR PRODUCTION
# Probe: ink height of one reading line at native font sizes 24 to 30, against font size 10
# drawn under content_scale_factor 2.625 (the GDD's ui_scale at 1680x1050).
extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _label(f: Font, size: int, y: float) -> void:
	var l := Label.new(); l.text = "The Quiet Ferry, 0123 Rg"
	l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color.BLACK); l.position = Vector2(10, y); root.add_child(l)

func _height(im: Image, y0: int, y1: int) -> int:
	var top := -1; var bot := -1
	for y in range(y0, y1):
		for x in range(0, 700):
			if im.get_pixel(x, y).r < 0.5:
				if top < 0: top = y
				bot = y
				break
	return bot - top + 1

func _run() -> void:
	RenderingServer.set_default_clear_color(Color.WHITE)
	root.size = Vector2i(1680, 1050)
	var f := FontFile.new(); f.load_dynamic_font("/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf")
	for i in 7: _label(f, 24 + i, 10 + i * 60)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	for i in 7: print("SIZE|native font_size=", 24 + i, "|ink height px=", _height(im, 10 + i * 60, 10 + i * 60 + 55))
	for c in root.get_children(): c.queue_free()
	await process_frame
	root.content_scale_factor = 2.625
	_label(f, 10, 10)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	im = root.get_texture().get_image()
	print("SIZE|font_size 10 x content_scale 2.625 (26.25 px)|ink height px=", _height(im, 20, 90), "|oversampling=", root.get_oversampling())
	quit()

# PROTOTYPE - NOT FOR PRODUCTION
# UI scale spike: builds a 540-line world picture and an interface drawn over it, scales the
# interface by one of several ways, and measures text, borders, textures, pointer, layout,
# live rescale and the world's pixels. Run with -- --test <name> --way <way> --out <dir>.
extends Node

const READ_FONT := "/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf"
const HAND_FONT := "/usr/share/fonts/truetype/liberation/LiberationSerif-Italic.ttf"
const PX_PER_UNIT_ART := 12.0  # interface art is painted at 12 screen pixels to a unit (GDD)
const INK := Color(0.12, 0.08, 0.05)
const PARCH := Color(0.91, 0.85, 0.69)
const WINDOWS := [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1440),
	Vector2i(3840, 2160), Vector2i(1920, 1200), Vector2i(2560, 1080), Vector2i(1024, 768)]
const SCALES := [1.0, 1.1, 1.25, 1.5, 1.75, 2.0, 3.0]

var test := "crisp"
var way := "a1"
var out_dir := ""
var font_hinting := -1      # --hinting 0|1|2 (TextServer.Hinting), -1 keeps the default
var font_subpixel := -1     # --subpixel 0|1|2|3 (TextServer.SubpixelPositioning)
var font_read: Font
var font_hand: Font
var tex_plate: ImageTexture
var tex_portrait: ImageTexture
var tex_checker: ImageTexture
var world_sv: SubViewport
var world_layer: CanvasLayer
var world_rect: TextureRect
var world_container: SubViewportContainer
var ui_layer: CanvasLayer
var ui_root: Control
var k := 1.0          # px per unit the kit itself multiplies by (way d), else 1
var rounding := false # way d rounds edges to whole pixels
var cur_s := 1.0
var cur_win := Vector2i.ZERO
var meta := {}
var gui_log: Array = []
var fails := 0
var passes := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		match args[i]:
			"--test": test = args[i + 1]
			"--way": way = args[i + 1]
			"--out": out_dir = args[i + 1]
			"--hinting": font_hinting = int(args[i + 1])
			"--subpixel": font_subpixel = int(args[i + 1])
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir)
	_make_fonts()
	_make_textures()
	_build_world(way.ends_with("_container"))
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	ui_layer.name = "InterfaceLayer"
	add_child(ui_layer)
	ui_root = Control.new()
	ui_root.name = "UiRoot"
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(ui_root)
	print("ENGINE|", Engine.get_version_info().string, "|", RenderingServer.get_video_adapter_name(),
		"|way=", way, "|test=", test)
	await _frames(2)
	match test:
		"crisp", "crisp_gdd", "crisp_one": await _test_crisp()
		"pointer": await _test_pointer()
		"layout": await _test_layout()
		"live": await _test_live()
		"world": await _test_world()
		"shots": await _test_shots()
	print("TOTAL|", way, "|", test, "|pass=", passes, "|fail=", fails)
	get_tree().quit()


# ---------------------------------------------------------------- assets

func _make_fonts() -> void:
	var msdf := way.ends_with("msdf")
	font_read = _load_font(READ_FONT, msdf)
	font_hand = _load_font(HAND_FONT, msdf)


func _load_font(path: String, msdf: bool) -> Font:
	if not FileAccess.file_exists(path):
		print("WARN|font missing, using fallback|", path)
		return ThemeDB.fallback_font
	var f := FontFile.new()
	f.load_dynamic_font(path)
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	if font_hinting >= 0:
		f.hinting = font_hinting
	if font_subpixel >= 0:
		f.subpixel_positioning = font_subpixel
	print("FONT|", path.get_file(), "|hinting=", f.hinting, "|subpixel=", f.subpixel_positioning, "|msdf=", msdf)
	if msdf:
		f.multichannel_signed_distance_field = true
		f.msdf_size = 48
		f.msdf_pixel_range = 8
	return f


func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h & 0xffff) / 65535.0


func _make_textures() -> void:
	# Plate: 9 by 9 units at 12 px a unit; a 1-unit dark rim, a half-unit gold line, studs
	# in the corners, parchment with a faint grain. Nine-slice margin 4 units (48 px).
	var n := 108
	var im := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var c := PARCH.lerp(Color(0.85, 0.78, 0.6), _hash(x, y) * 0.25)
			var d := mini(mini(x, y), mini(n - 1 - x, n - 1 - y))
			if d < 12:
				c = Color(0.24, 0.16, 0.08)
			elif d >= 18 and d < 24:
				c = Color(0.72, 0.56, 0.22)
			for cc in [Vector2(30, 30), Vector2(n - 31, 30), Vector2(30, n - 31), Vector2(n - 31, n - 31)]:
				if Vector2(x, y).distance_to(cc) < 5.0:
					c = Color(0.35, 0.28, 0.2)
			im.set_pixel(x, y, c)
	im.generate_mipmaps()
	tex_plate = ImageTexture.create_from_image(im)
	# Portrait frame: 30 by 36 units at 12 px a unit; oak rim 3 units with studs every 2 units;
	# inside, a smooth gradient and a 6 by 6 unit patch of 1-px checker (the finest detail).
	var w := 360
	var h := 432
	var p := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var c := Color(0.55, 0.42, 0.3).lerp(Color(0.85, 0.7, 0.55), float(y) / h)
			var d := mini(mini(x, y), mini(w - 1 - x, h - 1 - y))
			if d < 36:
				c = Color(0.36, 0.23, 0.12).lerp(Color(0.45, 0.3, 0.16), _hash(x / 3, y) * 0.6)
				if d >= 12 and d < 24 and (((x if (y < 36 or y >= h - 36) else y) / 12) % 2 == 0):
					c = Color(0.8, 0.7, 0.4)
			elif x >= 120 and x < 192 and y >= 180 and y < 252:
				c = Color.WHITE if (x + y) % 2 == 0 else Color.BLACK
			p.set_pixel(x, y, c)
	p.generate_mipmaps()
	tex_portrait = ImageTexture.create_from_image(p)
	if out_dir != "":
		p.save_png(out_dir.path_join("src_portrait.png"))
	# Checker tile for the shimmer strip: 8 by 8 units at 12 px a unit, 1-px checker.
	var cimg := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			cimg.set_pixel(x, y, Color.WHITE if (x + y) % 2 == 0 else Color.BLACK)
	cimg.generate_mipmaps()
	tex_checker = ImageTexture.create_from_image(cimg)


# ---------------------------------------------------------------- world

func _build_world(in_container: bool) -> void:
	world_sv = SubViewport.new()
	world_sv.name = "WorldViewport"
	world_sv.msaa_3d = Viewport.MSAA_4X
	world_sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world_sv.size = Vector2i(960, 540)
	var root3 := Node3D.new()
	world_sv.add_child(root3)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2, 6)
	cam.rotation_degrees = Vector3(-12, 0, 0)
	root3.add_child(cam)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	root3.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.35, 0.45, 0.25)
	ground.material_override = gm
	root3.add_child(ground)
	for i in 7:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1, 1 + i * 0.3, 1)
		b.mesh = bm
		b.position = Vector3(-6 + i * 2, 0.5, -3 - i)
		b.rotation_degrees = Vector3(0, i * 17, 0)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color.from_hsv(i / 7.0, 0.6, 0.8)
		b.material_override = m
		root3.add_child(b)
	world_layer = CanvasLayer.new()
	world_layer.layer = 0
	world_layer.name = "WorldLayer"
	add_child(world_layer)
	if in_container:
		# The pitfall: a container that stretches the world viewport to its own size.
		world_container = SubViewportContainer.new()
		world_container.stretch = true
		world_container.set_anchors_preset(Control.PRESET_FULL_RECT)
		world_layer.add_child(world_container)
		world_container.add_child(world_sv)
	else:
		add_child(world_sv)
		world_rect = TextureRect.new()
		world_rect.texture = world_sv.get_texture()
		world_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		world_rect.stretch_mode = TextureRect.STRETCH_SCALE
		world_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		world_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		world_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		world_layer.add_child(world_rect)


func _size_world(win: Vector2i) -> void:
	# ADR-0002 Decision 8: 540 lines, as wide as the window's shape asks, set by code.
	if world_container == null:
		world_sv.size = Vector2i(roundi(540.0 * win.x / win.y), 540)


# ---------------------------------------------------------------- window and ways

func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _set_window(win: Vector2i) -> bool:
	var w := get_window()
	w.size = win
	for i in 30:
		await _frames(1)
		if w.size == win and Vector2i(get_viewport().get_texture().get_size()) == win:
			break
	cur_win = w.size
	_size_world(win)
	return w.size == win


func _reset_way() -> void:
	var w := get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	w.content_scale_size = Vector2i.ZERO
	w.content_scale_factor = 1.0
	ui_layer.scale = Vector2.ONE
	ui_root.scale = Vector2.ONE
	get_viewport().oversampling_override = 0.0
	get_viewport().snap_2d_transforms_to_pixel = false
	get_viewport().snap_2d_vertices_to_pixel = false
	k = 1.0
	rounding = false


## Sets the interface to s screen pixels a unit by this run's way. Returns the canvas size in
## the interface's own coordinates.
func _apply_way(s: float) -> Vector2:
	_reset_way()
	cur_s = s
	var w := get_window()
	var base := way.trim_suffix("_container").trim_suffix("_snap")
	if way.ends_with("_snap"):
		get_viewport().snap_2d_transforms_to_pixel = true
		get_viewport().snap_2d_vertices_to_pixel = true
	match base:
		"a1":
			w.content_scale_factor = s
		"a2":
			w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
			w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
			w.content_scale_size = Vector2i(640, 360)
			var gdd := minf(cur_win.x / 640.0, cur_win.y / 360.0)
			w.content_scale_factor = s / gdd
		"b", "b_msdf":
			ui_layer.scale = Vector2(s, s)
		"b_ovr":
			ui_layer.scale = Vector2(s, s)
			get_viewport().oversampling_override = s
		"c":
			ui_root.scale = Vector2(s, s)
		"c_ovr":
			ui_root.scale = Vector2(s, s)
			get_viewport().oversampling_override = s
		"d":
			k = s
			rounding = true
	var vis := get_viewport().get_visible_rect().size
	var canvas := vis
	if base in ["b", "b_msdf", "b_ovr"]:
		canvas = vis / s
	ui_root.position = Vector2.ZERO
	ui_root.size = canvas / (s if base in ["c", "c_ovr"] else 1.0)
	return ui_root.size


## A rect in units to the kit's own coordinates: units x k, edges rounded under way d.
func R(x: float, y: float, ww: float, hh: float) -> Rect2:
	if not rounding:
		return Rect2(x * k, y * k, ww * k, hh * k)
	var x0 := roundf(x * k)
	var y0 := roundf(y * k)
	return Rect2(x0, y0, roundf((x + ww) * k) - x0, roundf((y + hh) * k) - y0)


## A hairline (1 unit thick) rect: position rounded, thickness max(1, round(t x k)) (way d).
func RH(x: float, y: float, ww: float, hh: float) -> Rect2:
	if not rounding:
		return R(x, y, ww, hh)
	var r := Rect2(roundf(x * k), roundf(y * k), maxf(1.0, roundf(ww * k)), maxf(1.0, roundf(hh * k)))
	return r


func _font_px(body: float) -> int:
	return maxi(1, roundi(body * k)) if rounding else int(body)


func _clear_ui() -> void:
	for c in ui_root.get_children():
		ui_root.remove_child(c)
		c.queue_free()


func _rect(r: Rect2, c: Color, nm := "") -> ColorRect:
	var cr := ColorRect.new()
	cr.position = r.position
	cr.size = r.size
	cr.color = c
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if nm != "":
		cr.name = nm
	ui_root.add_child(cr)
	return cr


func _label(text: String, f: Font, body: float, at: Vector2, nm: String) -> Label:
	var l := Label.new()
	l.name = nm
	l.text = text
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", _font_px(body))
	l.add_theme_color_override("font_color", INK)
	var r := R(at.x, at.y, 1, 1)
	l.position = r.position
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(l)
	return l


func _plate(r_units: Rect2, nm: String) -> Control:
	var p := Plate.new()
	p.name = nm
	p.tex = tex_plate
	p.src_margin = 48.0
	var r := R(r_units.position.x, r_units.position.y, r_units.size.x, r_units.size.y)
	p.position = r.position
	p.size = r.size
	p.margin = (roundf(4.0 * k) if rounding else 4.0 * k)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(p)
	return p


func _texrect(t: Texture2D, r: Rect2, filt: int, nm: String) -> TextureRect:
	var tr := TextureRect.new()
	tr.name = nm
	tr.texture = t
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.texture_filter = filt
	tr.position = r.position
	tr.size = r.size
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(tr)
	return tr


## The test corner: a nine-slice plate, two text faces, rows of 1-unit lines, two portrait
## frames (with and without mipmaps) and a shimmer strip. Positions are in units.
func _build_corner() -> void:
	_clear_ui()
	_plate(Rect2(4, 4, 168, 88), "plate")
	_label("The Quiet Ferry, 0123 Rg", font_read, 10, Vector2(12, 12), "read")
	_label("Brannoc's Hand", font_hand, 17, Vector2(12, 24), "hand")
	for i in 12:
		_rect(R(12 + 3 * i, 48, 1, 12), INK)        # row A: edges rounded (d)
		_rect(RH(12 + 3 * i, 64, 1, 12), INK)       # row B: hairline rule (d)
	for i in 9:
		_rect(R(52 + 0, 48 + 3 * i, 30, 1), INK)    # horizontals, edges rounded (d)
		_rect(RH(88, 48 + 3 * i, 30, 1), INK)       # horizontals, hairline rule (d)
	_texrect(tex_portrait, R(176, 4, 30, 36), CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "port_mip")
	_texrect(tex_portrait, R(210, 4, 30, 36), CanvasItem.TEXTURE_FILTER_LINEAR, "port_nomip")
	# Shimmer strip: four checker tiles, each placed a quarter pixel further right.
	for j in 4:
		var x := 176.0 + j * 10.0 + (j * 0.25) / cur_s
		_texrect(tex_checker, R(x, 50, 8, 8), CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "chk_mip%d" % j)
		_texrect(tex_checker, R(x, 62, 8, 8), CanvasItem.TEXTURE_FILTER_LINEAR, "chk_nomip%d" % j)


## Where a unit rect lands in window pixels, by the way's arithmetic (not read back).
func _px(x: float, y: float, ww: float, hh: float) -> Array:
	var r := R(x, y, ww, hh)
	var s := 1.0 if rounding else cur_s
	return [r.position.x * s, r.position.y * s, r.size.x * s, r.size.y * s]


# ---------------------------------------------------------------- Q2: crisp text, borders

func _test_crisp() -> void:
	var rows := []
	var pairs := []
	if test == "crisp_gdd":
		# The GDD's own ui_scale (formula 1) on its example screens.
		pairs = [[Vector2i(1280, 720), 2.0], [Vector2i(1920, 1080), 3.0], [Vector2i(1680, 1050), 2.625],
			[Vector2i(2560, 1440), 4.0], [Vector2i(3840, 2160), 6.0], [Vector2i(1366, 768), 768 / 360.0]]
	elif test == "crisp_one":
		for sc in [1.1, 1.25, 1.5, 1.75, 2.0]:
			pairs.append([Vector2i(1920, 1080), sc])
	else:
		for win in WINDOWS:
			for sc in SCALES:
				pairs.append([win, sc])
	for pair in pairs:
		if true:
			var win: Vector2i = pair[0]
			var s: float = pair[1]
			var ok: bool = await _set_window(win)
			_apply_way(s)
			_build_corner()
			await _frames(3)
			var im := get_viewport().get_texture().get_image()
			var crop_px := Rect2i(0, 0, mini(ceili(244 * s) + 2, im.get_width()), mini(ceili(96 * s) + 2, im.get_height()))
			var crop := im.get_region(crop_px)
			var tag := "%s_%dx%d_s%s" % [way, win.x, win.y, str(s)]
			if out_dir != "":
				crop.save_png(out_dir.path_join(tag + ".png"))
			var lab: Label = ui_root.get_node("read")
			rows.append({"tag": tag, "way": way, "win": [win.x, win.y], "win_ok": ok,
				"img": [im.get_width(), im.get_height()], "s": s,
				"oversampling": get_viewport().get_oversampling(),
				"read_px": _px(12, 12, 110, 14), "hand_px": _px(12, 24, 150, 22),
				"rowA": [], "rowB": [], "hA": [], "hB": [],
				"port_mip": _px(176, 4, 30, 36), "port_nomip": _px(210, 4, 30, 36),
				"font_size_set": lab.get_theme_font_size("font_size")})
			for i in 12:
				rows[-1]["rowA"].append(_px(12 + 3 * i, 48, 1, 12))
				rows[-1]["rowB"].append(_px(12 + 3 * i, 64, 1, 12) if not rounding else
					[RH(12 + 3 * i, 64, 1, 12).position.x, RH(12 + 3 * i, 64, 1, 12).position.y, RH(12 + 3 * i, 64, 1, 12).size.x, RH(12 + 3 * i, 64, 1, 12).size.y])
			for i in 9:
				rows[-1]["hA"].append(_px(52, 48 + 3 * i, 30, 1))
				rows[-1]["hB"].append(_px(88, 48 + 3 * i, 30, 1) if not rounding else
					[RH(88, 48 + 3 * i, 30, 1).position.x, RH(88, 48 + 3 * i, 30, 1).position.y, RH(88, 48 + 3 * i, 30, 1).size.x, RH(88, 48 + 3 * i, 30, 1).size.y])
			var chk := []
			for j in 4:
				var x: float = 176.0 + j * 10.0 + (j * 0.25) / s
				chk.append([_px(x, 50, 8, 8), _px(x, 62, 8, 8)])
			rows[-1]["chk"] = chk
			print("CRISP|", tag, "|win_ok=", ok, "|ovs=", get_viewport().get_oversampling())
	if out_dir != "":
		var f := FileAccess.open(out_dir.path_join("crisp_%s.json" % way), FileAccess.WRITE)
		f.store_string(JSON.stringify(rows))


# ---------------------------------------------------------------- Q3: pointer

class Probe extends Control:
	var log_ref: Array
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			log_ref.append([name, e.position])


func _test_pointer() -> void:
	var cases := [[Vector2i(1920, 1080), 1.25], [Vector2i(1920, 1080), 1.1], [Vector2i(3840, 2160), 2.0],
		[Vector2i(2560, 1080), 1.75], [Vector2i(1280, 720), 2.0]]
	for cs in cases:
		await _set_window(cs[0])
		_apply_way(cs[1])
		_clear_ui()
		# Two targets one unit apart, then a pointer drawn by the game.
		var rects := {"T1": Rect2(300, 100, 40, 20), "T2": Rect2(341, 100, 40, 20)}
		for nm in rects:
			var pr := Probe.new()
			pr.name = nm
			pr.log_ref = gui_log
			var r: Rect2 = rects[nm]
			var rr := R(r.position.x, r.position.y, r.size.x, r.size.y)
			pr.position = rr.position
			pr.size = rr.size
			pr.mouse_filter = Control.MOUSE_FILTER_STOP
			ui_root.add_child(pr)
			var vis := ColorRect.new()
			vis.color = Color(0.3, 0.3, 0.8)
			vis.size = rr.size
			vis.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pr.add_child(vis)
		var ptr := ColorRect.new()
		ptr.color = Color(1, 0, 1)
		ptr.name = "Pointer"
		ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ptr.size = Vector2(3, 3) * (k if rounding else 1.0)
		ui_root.add_child(ptr)
		# The same pointer as a Node2D: not moved by gui_snap_controls_to_pixels.
		var ptr2 := Polygon2D.new()
		ptr2.color = Color(1, 0.5, 0)
		var q := 3.0 * (k if rounding else 1.0)
		ptr2.polygon = PackedVector2Array([Vector2.ZERO, Vector2(q, 0), Vector2(q, q), Vector2(0, q)])
		ui_root.add_child(ptr2)
		await _frames(2)
		var s: float = cs[1]
		var ok_hits := 0
		var n_hits := 0
		# Points in units near the shared border: x 340.0 is T1's right edge, 341.0 T2's left.
		var pts := [[339.6, 110.0, "T1"], [340.4, 110.0, ""], [340.6, 110.0, ""], [341.4, 110.0, "T2"],
			[300.3, 100.3, "T1"], [299.7, 110.0, ""], [380.7, 119.7, "T2"], [320.0, 120.3, ""]]
		for p in pts:
			# The window pixel the person would click: unit point x s, as the screen shows it.
			var wp := Vector2(p[0] * s, p[1] * s)
			wp = Vector2(floorf(wp.x) + 0.5, floorf(wp.y) + 0.5)  # a real pointer sits on a pixel
			var expected: String = p[2]
			# Under way d the target's edges were rounded: recompute the truth from its rect.
			if rounding:
				expected = ""
				for nm in rects:
					var r: Rect2 = rects[nm]
					var rr := R(r.position.x, r.position.y, r.size.x, r.size.y)
					if rr.has_point(wp):
						expected = nm
			else:
				expected = ""
				for nm in rects:
					var r: Rect2 = rects[nm]
					if Rect2(r.position * s, r.size * s).has_point(wp):
						expected = nm
			gui_log.clear()
			for pressed in [true, false]:
				var ev := InputEventMouseButton.new()
				ev.button_index = MOUSE_BUTTON_LEFT
				ev.pressed = pressed
				ev.position = wp
				ev.global_position = wp
				Input.parse_input_event(ev)  # the path the X11 display server's own events take
			Input.flush_buffered_events()
			await get_tree().process_frame
			await get_tree().process_frame
			var got: String = gui_log[0][0] if gui_log.size() > 0 else ""
			n_hits += 1
			if got == expected:
				ok_hits += 1
			else:
				print("POINTER|MISS|", way, "|s=", s, "|win=", cs[0], "|px=", wp, "|expected=", expected, "|got=", got)
		# Custom pointer: move the system pointer, place the drawn one at the interface's own
		# mouse position, read back where it was drawn.
		var ptr_err := 0.0
		var real_mouse := true
		var ptr2_err := 0.0
		var steps := []
		var prev2 := Vector2(-1, -1)
		for target in [Vector2(501, 333), Vector2(502, 333), Vector2(503, 333), Vector2(777, 401), Vector2(1003, 611)]:
			# Move the X pointer itself, in window pixels, then read where X says it is.
			DisplayServer.warp_mouse(Vector2i(target))
			await _frames(3)
			var sys := Vector2(DisplayServer.mouse_get_position() - DisplayServer.window_get_position())
			var mp := get_viewport().get_mouse_position()  # canvas coords of the root viewport
			var local := ui_root.get_local_mouse_position()
			ptr.position = local.floor() if rounding else local
			ptr2.position = ptr.position
			ptr.visible = true
			ptr2.visible = false
			await _frames(2)
			var im := get_viewport().get_texture().get_image()
			var found := _find_color(im, Color(1, 0, 1), Rect2i(Vector2i(sys) - Vector2i(24, 24), Vector2i(48, 48)))
			var e: Vector2 = Vector2(found.position) - sys
			ptr.visible = false
			ptr2.visible = true
			await _frames(2)
			var im2 := get_viewport().get_texture().get_image()
			var found2 := _find_color(im2, Color(1, 0.5, 0), Rect2i(Vector2i(sys) - Vector2i(24, 24), Vector2i(48, 48)))
			var e2: Vector2 = Vector2(found2.position) - sys
			ptr2_err = maxf(ptr2_err, e2.length())
			if prev2.x >= 0 and target.y == 333:
				steps.append(found2.position.x - prev2.x)
			prev2 = Vector2(found2.position)
			print("POINTER|draw2|", way, "|s=", s, "|system=", sys, "|node2d_drawn_at=", found2.position, "|err_px=", e2)
			if sys.distance_to(target) > 0.5:
				print("POINTER|note|system pointer at ", sys, " after warp to ", target)
			real_mouse = real_mouse and found.position.x >= 0
			ptr_err = maxf(ptr_err, e.length())
			print("POINTER|draw|", way, "|s=", s, "|system=", target, "|vp_mouse=", mp, "|local=", local, "|drawn_at=", found.position, "|err_px=", e)
		print("POINTER|", way, "|win=", cs[0], "|s=", s, "|hits_ok=", ok_hits, "/", n_hits, "|pointer_max_err_px=", ptr_err, "|pointer_found=", real_mouse, "|node2d_pointer_max_err_px=", ptr2_err, "|node2d_steps_for_1px_moves=", steps)
		_check(ok_hits == n_hits, "pointer hits %s s=%s" % [cs[0], s])
		_check(ptr_err < 0.5, "Control pointer drawn exactly under system cursor %s s=%s" % [cs[0], s])
		_check(ptr2_err < 0.5, "Node2D pointer drawn exactly under system cursor %s s=%s" % [cs[0], s])


func _find_color(im: Image, c: Color, area: Rect2i) -> Rect2i:
	var mn := Vector2i(1 << 20, 1 << 20)
	var mx := Vector2i(-1, -1)
	var a := area.intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	for y in range(a.position.y, a.end.y):
		for x in range(a.position.x, a.end.x):
			var p := im.get_pixel(x, y)
			if absf(p.r - c.r) < 0.12 and absf(p.g - c.g) < 0.12 and absf(p.b - c.b) < 0.12:
				mn = Vector2i(mini(mn.x, x), mini(mn.y, y))
				mx = Vector2i(maxi(mx.x, x), maxi(mx.y, y))
	if mx.x < 0:
		return Rect2i(-1, -1, 0, 0)
	return Rect2i(mn, mx - mn + Vector2i.ONE)


func _check(ok: bool, what: String) -> void:
	if ok:
		passes += 1
	else:
		fails += 1
	print(("PASS|" if ok else "FAIL|"), way, "|", what)


# ---------------------------------------------------------------- Q4: layout

## The HUD-like layout of design/ux/hud.md on the GDD's ui_scale (formula 1): four plates
## 74 x 76 along the foot of the edge frame, a 72-square map top right, a messages panel top
## left with Standard reading text (body 10). Positions follow formulas 2 and 3.
func _build_hud(ui: float, canvas_u: Vector2) -> Dictionary:
	_clear_ui()
	var edge_w := minf(canvas_u.x, canvas_u.y * 16.0 / 9.0)
	var edge_x := (canvas_u.x - edge_w) / 2.0
	var m := 8.0
	var out := {}
	var cols := [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1), Color(1, 1, 0)]
	for i in 4:
		var x := edge_x + edge_w / 2.0 - 157.0 + i * 80.0
		var y := canvas_u.y - m - 76.0
		var p := _plate(Rect2(x, y, 74, 76), "plate%d" % i)
		var marker := _rect(R(x + 30, y + 30, 14, 14), cols[i], "mk%d" % i)
		out["plate%d" % i] = Rect2(x, y, 74, 76)
	_plate(Rect2(edge_x + edge_w - m - 72, m, 72, 72), "map")
	_rect(R(edge_x + edge_w - m - 72 + 29, m + 29, 14, 14), Color(0, 1, 1), "mkmap")
	out["map"] = Rect2(edge_x + edge_w - m - 72, m, 72, 72)
	_plate(Rect2(edge_x + m, m, 200, 40), "msgs")
	var l := _label("Ferry fare paid: 12 gold", font_read, 10, Vector2(edge_x + m + 8, m + 8), "msgtext")
	out["msgs"] = Rect2(edge_x + m, m, 200, 40)
	out["edge_x"] = edge_x
	out["edge_w"] = edge_w
	return out


func _test_layout() -> void:
	var wins: Array = WINDOWS.duplicate()
	wins.append_array([Vector2i(960, 540), Vector2i(640, 360), Vector2i(480, 270), Vector2i(3440, 1440), Vector2i(1680, 1050)])
	for win in wins:
		await _set_window(win)
		var ui := minf(win.x / 640.0, win.y / 360.0)
		var canvas_eng := _apply_way(ui)
		var canvas_u := Vector2(win) / ui
		var hud := _build_hud(ui, canvas_u)
		await _frames(3)
		var im := get_viewport().get_texture().get_image()
		var res := []
		var worst := 0.0
		# Read back the four plate markers and the map marker; the marker sits 30 units in.
		for nm in ["plate0", "plate1", "plate2", "plate3", "map"]:
			var col: Color = {"plate0": Color(1, 0, 0), "plate1": Color(0, 1, 0), "plate2": Color(0, 0, 1), "plate3": Color(1, 1, 0), "map": Color(0, 1, 1)}[nm]
			var found := _find_color(im, col, Rect2i(Vector2i.ZERO, im.get_size()))
			var r: Rect2 = hud[nm]
			var off := 29.0 if nm == "map" else 30.0  # where _build_hud put the marker
			var want := Vector2(r.position.x + off, r.position.y + off) * ui
			var err := (Vector2(found.position) - want).length()
			worst = maxf(worst, err)
			res.append("%s@%s(want %s)" % [nm, found.position, want.round()])
		# Safe margins in screen pixels, from the arithmetic and read back from the markers.
		var p0: Rect2 = hud["plate0"]
		var foot_gap_px := (canvas_u.y - (p0.position.y + 76)) * ui
		var map_r: Rect2 = hud["map"]
		var right_gap_px := (canvas_u.x - (map_r.position.x + 72)) * ui
		var lab: Label = ui_root.get_node("msgtext")
		var fs: int = lab.get_theme_font_size("font_size")
		var text_px := (fs * ui) if not rounding else float(fs)
		var floor_px := maxf(win.y / 45.0, 18.0)
		var on_screen := worst < 2.5
		print("LAYOUT|", way, "|", win, "|ui_scale=%.4f" % ui, "|canvas_u=", canvas_u.snapped(Vector2(0.01, 0.01)),
			"|engine_canvas=", canvas_eng.snapped(Vector2(0.01, 0.01)), "|edge_x=%.1f" % hud["edge_x"],
			"|foot_gap_px=%.2f" % foot_gap_px, "|right_gap_px(edge frame)=%.2f" % right_gap_px,
			"|text_px=%.2f" % text_px, "|floor_px=%.1f" % floor_px, "|floor_met=", text_px >= floor_px,
			"|marker_max_err_px=%.2f" % worst, "|", ",".join(res))
		_check(on_screen, "layout markers where the formulas put them at %s" % win)
		if out_dir != "" and win in [Vector2i(1024, 768), Vector2i(2560, 1080), Vector2i(1920, 1080), Vector2i(480, 270)]:
			var small := im.duplicate()
			small.resize(mini(960, im.get_width()), int(mini(960, im.get_width()) * im.get_height() / float(im.get_width())), Image.INTERPOLATE_BILINEAR)
			small.save_jpg(out_dir.path_join("layout_%s_%dx%d.jpg" % [way, win.x, win.y]), 0.85)


# ---------------------------------------------------------------- Q5: live change

func _test_live() -> void:
	await _set_window(Vector2i(1920, 1080))
	_apply_way(1.25)
	_build_corner()
	await _frames(4)
	# Baseline frame time with nothing changing.
	var base := []
	for i in 7:
		var t0 := Time.get_ticks_usec()
		await _frames(1)
		base.append((Time.get_ticks_usec() - t0) / 1000.0)
	var apply_ms := []
	var frame_ms := []
	var shown_next := 0
	var scales := [2.0, 1.25, 1.5, 1.1, 2.0, 1.75, 1.25, 3.0]
	for s in scales:
		var t0 := Time.get_ticks_usec()
		_apply_way(s)
		if rounding:
			_build_corner()  # way d: the kit lays itself out again in pixels
		var t1 := Time.get_ticks_usec()
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var t2 := Time.get_ticks_usec()
		apply_ms.append((t1 - t0) / 1000.0)
		frame_ms.append((t2 - t1) / 1000.0)
		# Is the new scale on the very next drawn frame? The plate's dark rim starts at 4 units.
		# Is the new scale whole on the very next drawn frame? Compare it with a frame drawn
		# three frames later: if the corner is the same, nothing was still settling.
		var area := Rect2i(0, 0, ceili(244 * 3.0), ceili(96 * 3.0))
		var im := get_viewport().get_texture().get_image()
		await _frames(3)
		var later := get_viewport().get_texture().get_image()
		var dd := _diff(im, later, area)
		if dd[0] == 0:
			shown_next += 1
		else:
			print("LIVE|not settled on next frame|s=", s, "|max diff=", dd[0], "|changed=", dd[1])
	print("LIVE|", way, "|baseline_frame_ms median=%.1f worst=%.1f" % [_median(base), _max(base)],
		"|apply_ms median=%.2f worst=%.2f" % [_median(apply_ms), _max(apply_ms)],
		"|next_frame_ms median=%.1f worst=%.1f first=%.1f" % [_median(frame_ms), _max(frame_ms), frame_ms[0]],
		"|shown_on_next_frame=", shown_next, "/", scales.size())
	_check(shown_next == scales.size(), "live rescale shows on the next frame")


func _median(a: Array) -> float:
	var b := a.duplicate()
	b.sort()
	return b[b.size() / 2]


func _max(a: Array) -> float:
	var m := -INF
	for v in a:
		m = maxf(m, v)
	return m


# ---------------------------------------------------------------- Q6: world

func _test_world() -> void:
	for cs in [[Vector2i(1920, 1080), 1.25], [Vector2i(3840, 2160), 2.0], [Vector2i(2560, 1080), 1.1]]:
		await _set_window(cs[0])
		_reset_way()
		_clear_ui()
		await _frames(4)
		var sv_size0 := world_sv.size
		var w0 := world_sv.get_texture().get_image()
		var f0 := get_viewport().get_texture().get_image()
		_apply_way(cs[1])
		_build_corner()
		await _frames(4)
		var sv_size1 := world_sv.size
		var w1 := world_sv.get_texture().get_image()
		var f1 := get_viewport().get_texture().get_image()
		# Compare the world picture itself, and the window outside the interface's corner.
		var dw := _diff(w0, w1, Rect2i(Vector2i.ZERO, w0.get_size()))
		var area := Rect2i(Vector2i(cs[0].x / 2, cs[0].y / 3), Vector2i(cs[0].x / 2 - 1, cs[0].y * 2 / 3 - 1))
		var df := _diff(f0, f1, area)
		print("WORLD|", way, "|win=", cs[0], "|s=", cs[1], "|sv_before=", sv_size0, "|sv_after=", sv_size1,
			"|world_px_diff max=%d changed=%d" % [dw[0], dw[1]], "|window_px_diff max=%d changed=%d" % [df[0], df[1]])
		_check(sv_size0 == sv_size1 and sv_size1.y == 540, "world stays 540 lines %s" % cs[0])
		_check(dw[0] == 0, "world picture unchanged %s" % cs[0])
		_check(df[0] <= 1, "window outside the interface unchanged %s" % cs[0])


func _diff(a: Image, b: Image, area: Rect2i) -> Array:
	if a.get_size() != b.get_size():
		return [999, -1]
	var mx := 0
	var n := 0
	for y in range(area.position.y, area.end.y, 2):
		for x in range(area.position.x, area.end.x, 2):
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			var d := roundi(maxf(maxf(absf(p.r - q.r), absf(p.g - q.g)), absf(p.b - q.b)) * 255.0)
			if d > 0:
				n += 1
			mx = maxi(mx, d)
	return [mx, n]


# ---------------------------------------------------------------- pictures

func _test_shots() -> void:
	for cs in [[Vector2i(1920, 1080), 1.25], [Vector2i(3840, 2160), 2.0]]:
		await _set_window(cs[0])
		_apply_way(cs[1])
		_build_corner()
		await _frames(3)
		var im := get_viewport().get_texture().get_image()
		var s: float = cs[1]
		var crop := im.get_region(Rect2i(0, 0, ceili(244 * s) + 2, ceili(96 * s) + 2))
		crop.save_png(out_dir.path_join("shot_%s_%dx%d_s%s.png" % [way, cs[0].x, cs[0].y, str(s)]))


# ---------------------------------------------------------------- the nine-slice piece

class Plate extends Control:
	var tex: Texture2D
	var src_margin := 48.0
	var margin := 4.0
	func _draw() -> void:
		var ts := tex.get_size()
		var sm := src_margin
		var m := margin
		var xs := [0.0, m, size.x - m, size.x]
		var ys := [0.0, m, size.y - m, size.y]
		var sx := [0.0, sm, ts.x - sm, ts.x]
		var sy := [0.0, sm, ts.y - sm, ts.y]
		for j in 3:
			for i in 3:
				draw_texture_rect_region(tex, Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j]),
					Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j]))

# PROTOTYPE - NOT FOR PRODUCTION
# Dynamic light spike for The Folded Kingdom: can a carried torch and the lights on shots light a
# world whose light is baked into vertex colours and drawn by the project's own shaders?
# Builds the scene named by --scene in code, takes its pictures, prints its measures and quits.
#   godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility -- --scene l1 --shots <dir>
extends Node3D

const SETTLE := 3
const SUN_FROM := Vector3(-0.5, 0.7, 0.3)
const HAZE_DAY := Vector3(0.62, 0.66, 0.70)
const HAZE_DARK := Vector3(0.06, 0.06, 0.07)
const TORCH_RGB := Color(1.0, 0.86, 0.68)
const SHOT_RGB := Color(1.0, 0.72, 0.42)

var args := {}
var shot_dir := ""
var renderer := ""
var cam: Camera3D
var sun: DirectionalLight3D
var tex := {}
var label: Label
var shaders := {}
var vertex_mode := false


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i].begins_with("--"):
			var v := "1"
			if i + 1 < a.size() and not a[i + 1].begins_with("--"):
				v = a[i + 1]
			args[a[i].substr(2)] = v
	shot_dir = args.get("shots", "")
	vertex_mode = args.has("vertex")
	renderer = RenderingServer.get_current_rendering_method()
	RenderingServer.global_shader_parameter_add("haze_colour", RenderingServer.GLOBAL_VAR_TYPE_VEC3, HAZE_DAY)
	RenderingServer.global_shader_parameter_add("haze_far", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 60.0)
	_make_textures()
	_make_label()
	print("renderer: ", renderer, " scene ", args.get("scene", "?"), " vertex_lighting ", vertex_mode)
	await call("_run_" + args.get("scene", "l1"))
	print("done")
	get_tree().quit()


# ---------------------------------------------------------------- helpers
func _arg(k: String, d: float) -> float:
	return float(args[k]) if args.has(k) else d


func _img_tex(im: Image) -> ImageTexture:
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _make_textures() -> void:
	for n in ["paving", "dressed", "timber"]:
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://textures/%s.png" % n))
		im.convert(Image.FORMAT_RGB8)
		tex[n] = _img_tex(im)
	var flat := Image.create(4, 4, false, Image.FORMAT_RGB8)
	flat.fill(Color(0.5, 0.5, 0.5))
	tex["grey"] = _img_tex(flat)
	var skin := Image.create(4, 4, false, Image.FORMAT_RGB8)
	skin.fill(Color(0.55, 0.40, 0.30))
	tex["skin"] = _img_tex(skin)
	# A standing card: blocks of leaf green with holes, cut by threshold.
	var card := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var solid := ((x / 4) * 7 + (y / 4) * 3) % 5 != 0 and x > 1 and x < 30
			card.set_pixel(x, y, Color(0.36, 0.48, 0.24, 1.0 if solid else 0.0))
	tex["card"] = ImageTexture.create_from_image(card)


func _make_label() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	label = Label.new()
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1, 1, 0.85))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 6)
	layer.add_child(label)


func _say(text: String, x := 10.0, y := 8.0) -> void:
	label.text = text
	label.position = Vector2(x, y)


func _shader(name: String) -> Shader:
	var key := name + ("_v" if vertex_mode else "")
	if not shaders.has(key):
		if vertex_mode:
			var sh := Shader.new()
			var code := FileAccess.get_file_as_string("res://shaders/%s.gdshader" % name)
			sh.code = code.replace("render_mode ", "render_mode vertex_lighting, ")
			shaders[key] = sh
		else:
			shaders[key] = load("res://shaders/%s.gdshader" % name)
	return shaders[key]


func _mat(name: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader(name)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


func _ground(tile: String, metres := 2.0) -> ShaderMaterial:
	return _mat("ground", {"tile_tex": tex[tile], "tile_metres": metres})


func _yard(tile: String, metres := 2.0) -> ShaderMaterial:
	return _mat("yardstick", {"tile_tex": tex[tile], "tile_metres": metres})


# A flat sheet cut into step-metre squares. bake(p) -> Color (vertex colour), s(p) -> float.
func _sheet(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, bake: Callable, s: Callable, step := 0.5, w: Callable = Callable()) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	# Front faces must agree with the normal, or the engine turns the normal round on them.
	var order: Array = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	if along.cross(up).dot(normal) < 0.0:
		order = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]
	var na := maxi(1, int(round(along.length() / step)))
	var nu := maxi(1, int(round(up.length() / step)))
	for iu in nu:
		for ia in na:
			for c: Vector2i in order:
				var fa := float(ia + c.x) / na
				var fu := float(iu + c.y) / nu
				var p := corner + along * fa + up * fu
				st.set_color(bake.call(p))
				st.set_uv(Vector2(fa * along.length(), fu * up.length()))
				st.set_uv2(Vector2(w.call(p) if w.is_valid() else 0.0, 0.0))
				st.set_custom(0, Color(s.call(p), 0, 0, 0))
				st.set_normal(normal)
				st.add_vertex(p)
	return st.commit()


func _mi(mesh: Mesh, mat: Material, parent: Node = null, casts := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent else self).add_child(m)
	return m


func _sun(shadow_on := true) -> void:
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = shadow_on
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)
	sun.look_at_from_position(SUN_FROM.normalized() * 30.0, Vector3.ZERO)


func _camera(at: Vector3, look: Vector3) -> Camera3D:
	cam = Camera3D.new()
	cam.fov = 70.0
	add_child(cam)
	cam.look_at_from_position(at, look)
	cam.make_current()
	return cam


func _omni(at: Vector3, energy: float, rng: float, col := Color.WHITE, atten := 1.0, parent: Node = null) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = atten
	l.light_color = col
	l.light_specular = 0.0
	l.shadow_enabled = false
	(parent if parent else self).add_child(l)
	l.position = at
	return l


func _grab(n := "") -> Image:
	for i in SETTLE:
		await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	if shot_dir != "" and n != "":
		im.save_png(shot_dir.path_join(n + ".png"))
	return im


func _lum(c: Color) -> float:
	return (c.r + c.g + c.b) / 3.0


# Mean of a (2r+1)^2 window, in 255.
func _win(im: Image, at: Vector2, r := 3) -> Vector3:
	var s := Vector3.ZERO
	var n := 0
	for y in range(int(at.y) - r, int(at.y) + r + 1):
		for x in range(int(at.x) - r, int(at.x) + r + 1):
			if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height():
				continue
			var c := im.get_pixel(x, y)
			s += Vector3(c.r, c.g, c.b)
			n += 1
	return s / maxf(n, 1) * 255.0


func _wl(im: Image, at: Vector2, r := 3) -> float:
	var v := _win(im, at, r)
	return (v.x + v.y + v.z) / 3.0


func _px(p: Vector3) -> Vector2:
	return cam.unproject_position(p)


func _diff(a: Image, b: Image) -> String:
	var tot := 0.0
	var off := 0
	var mx := 0.0
	for y in a.get_height():
		for x in a.get_width():
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			var d := maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b)))
			mx = maxf(mx, d)
			tot += (absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)) / 3.0
			if d > 12.0 / 255.0:
				off += 1
	var n := float(a.get_width() * a.get_height())
	return "mean %.3f in 255, max %d in 255, %.3f%% of pixels off by >12" % [tot / n * 255.0, int(round(mx * 255.0)), off / n * 100.0]


# Side by side: n pictures, each cropped to its middle 960/n columns.
func _compose(ims: Array, n: String) -> void:
	var w := 960 / ims.size()
	var out := Image.create(960, 540, false, Image.FORMAT_RGB8)
	for i in ims.size():
		var x0 := (960 - w) / 2
		out.blit_rect(ims[i], Rect2i(x0, 0, w, 540), Vector2i(i * w, 0))
		if i > 0:
			out.fill_rect(Rect2i(i * w - 1, 0, 2, 540), Color(1, 1, 1))
	if shot_dir != "":
		out.save_jpg(shot_dir.path_join(n + ".jpg"), 0.85)


func _crop_x(parts: int) -> float:
	return (960.0 - 960.0 / parts) / 2.0 + 8.0


func _info() -> String:
	var vp := get_viewport()
	var vis := Viewport.RENDER_INFO_TYPE_VISIBLE
	var sh := Viewport.RENDER_INFO_TYPE_SHADOW
	return "draw calls %d (shadow %d), primitives %d (shadow %d), objects %d" % [
		vp.get_render_info(vis, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
		vp.get_render_info(sh, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
		vp.get_render_info(vis, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME),
		vp.get_render_info(sh, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME),
		vp.get_render_info(vis, Viewport.RENDER_INFO_OBJECTS_IN_FRAME)]


# ---------------------------------------------------------------- probe: what light() is handed
func _run_probe() -> void:
	_sun(false)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 24.0   # 540 px over 24 m: 22.5 px per metre
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 10, 0), Vector3.ZERO, Vector3(0, 0, -1))
	cam.make_current()
	var one := func(_p): return Color(0, 0, 0)
	var zero := func(_p): return 0.0
	var pm := _mat("probe", {"mode": 2, "k": 0.25})
	_mi(_sheet(Vector3(-15, 0, -15), Vector3(30, 0, 0), Vector3(0, 0, 30), Vector3.UP, one, zero, 1.0), pm)
	var l := _omni(Vector3(0, 0.5, 0), 1.0, 10.0)
	var im := await _grab("probe_kind")
	print("PROBE LIGHT_IS_DIRECTIONAL: pixel near light rgb(255) ", _win(im, _px(Vector3(1, 0, 0)), 1), " (r 137 = omni seen as not directional, b 137 = sun seen as directional), pixel at 12 m ", _win(im, _px(Vector3(0, 0, 12)), 1))
	# LIGHT_COLOR for a few colours and energies.
	pm.set_shader_parameter("mode", 1)
	pm.set_shader_parameter("k", 0.1)
	for c in [Color(1, 1, 1), Color(0.5, 0.5, 0.5), TORCH_RGB]:
		for e: float in [1.0, 2.0]:
			l.light_color = c
			l.light_energy = e
			im = await _grab()
			var w := _win(im, _px(Vector3(1, 0, 0)), 1) / 255.0
			var v := Vector3(_lin(w.x), _lin(w.y), _lin(w.z)) / 0.1
			print("PROBE LIGHT_COLOR for colour %s energy %.1f: %.4f %.4f %.4f  (x 1/PI: %.4f %.4f %.4f)" % [c, e, v.x, v.y, v.z, v.x / PI, v.y / PI, v.z / PI])
	# ATTENUATION against distance, for several attenuation figures. Light 0.5 m above the floor.
	l.light_color = Color.WHITE
	l.light_energy = 1.0
	pm.set_shader_parameter("mode", 0)
	for att: float in [0.0, 0.5, 1.0, 2.0]:
		l.omni_attenuation = att
		for k: float in [0.25, 4.0]:
			pm.set_shader_parameter("k", k)
			im = await _grab()
			var line := ""
			var worst := 0.0
			for dd: float in [0.6, 1.0, 1.5, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 9.5, 9.9]:
				var x := sqrt(dd * dd - 0.25)
				var v: float = _lin(_wl(im, _px(Vector3(x, 0, 0)), 0) / 255.0) / k
				var nd := pow(dd / 10.0, 4.0)
				var f := pow(maxf(1.0 - nd, 0.0), 2.0) * pow(dd, -att)
				if v < 0.97 / k and v > 0.002 / k:
					worst = maxf(worst, absf(v - f))
				line += "d%.1f:%.4f(f %.4f) " % [dd, v, f]
			print("PROBE ATTENUATION omni_attenuation %.1f k %.2f: %s | max |measured - formula| where readable %.4f" % [att, k, line, worst])


# ---------------------------------------------------------------- L1: the shader, the yardstick, the sun shadow, the haze
func _l1_bake(p: Vector3) -> Color:
	var v := 0.05 + 0.9 * (0.5 + 0.5 * sin(p.x * 0.9 + p.y) * cos(p.z * 0.37))
	return Color(v * 1.04, v, v * 0.92, 0.0)


func _l1_s(p: Vector3) -> float:
	return 1.0 if p.x < 0.0 else 0.0


func _l1_world(mat: Material) -> Node3D:
	var w := Node3D.new()
	add_child(w)
	var b := Callable(self, "_l1_bake")
	var s := Callable(self, "_l1_s")
	_mi(_sheet(Vector3(-6, 0, 2), Vector3(12, 0, 0), Vector3(0, 0, -82), Vector3.UP, b, s, 0.5), mat, w)
	_mi(_sheet(Vector3(-6, 0, 2), Vector3(0, 0, -82), Vector3(0, 4, 0), Vector3.RIGHT, b, s, 0.5), mat, w)
	_mi(_sheet(Vector3(6, 0, 2), Vector3(0, 0, -82), Vector3(0, 4, 0), Vector3.LEFT, b, s, 0.5), mat, w)
	return w


func _slab(size: Vector3, at: Vector3) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	var m := MeshInstance3D.new()
	m.mesh = bm
	m.position = at
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(m)
	return m


func _changed(a: Image, b: Image, tol := 0.5) -> int:
	var n := 0
	for y in a.get_height():
		for x in a.get_width():
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			if maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b))) * 255.0 > tol:
				n += 1
	return n


func _run_l1() -> void:
	_sun(not args.has("nosunshadow"))
	_camera(Vector3(0, 1.7, 0), Vector3(0, 0.6, -20))
	# 1. the yardstick against the grounded shader, no dynamic light, no caster
	var yard := _l1_world(_yard("paving"))
	var y_img := await _grab("l1_yard")
	yard.visible = false
	var gm := _ground("paving")
	var world := _l1_world(gm)
	var names := ["bake in ALBEDO (default)", "texture as ALBEDO, exact ratio light(lit)/light(tex)", "texture as ALBEDO, baked light x 2 as it is", "texture as ALBEDO, (baked light x 2)^2.2"]
	for mode: int in [0, 1, 2, 3]:
		gm.set_shader_parameter("bake_in_albedo", mode == 0)
		gm.set_shader_parameter("bake_mode", maxi(mode - 1, 0))
		var g_img := await _grab("l1_ground_mode%d" % mode)
		print("L1 yardstick vs grounded, haze on, %s: %s" % [names[mode], _diff(y_img, g_img)])
	gm.set_shader_parameter("bake_in_albedo", true)
	gm.set_shader_parameter("bake_mode", 0)
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	yard.visible = true
	world.visible = false
	var y2 := await _grab()
	yard.visible = false
	world.visible = true
	var g2 := await _grab()
	print("L1 yardstick vs grounded, haze off, bake in ALBEDO: ", _diff(y2, g2))
	gm.set_shader_parameter("bake_in_albedo", false)
	var g3 := await _grab()
	print("L1 yardstick vs grounded, haze off, texture as ALBEDO with exact ratio: ", _diff(y2, g3))
	gm.set_shader_parameter("bake_in_albedo", true)
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
	# 2. the sun-shadow factor beside it: a slab casting over both halves (s 1 left, s 0 right)
	var off := await _grab("l1_slab_off")
	for zc: float in [-6.0, -30.0]:
		var slab := _slab(Vector3(12, 0.1, 3), Vector3(0, 2, zc))
		var on := await _grab("l1_slab_on_%d" % int(-zc))
		var zs: float = zc - 2.0 * 0.3 / 0.7
		var h := Vector3(-2.0 + 1.43, 0, zs).distance_to(cam.position) / 60.0
		var l_on := _wl(on, _px(Vector3(-2.0 + 1.43, 0, zs)), 4)
		var l_off := _wl(off, _px(Vector3(-2.0 + 1.43, 0, zs)), 4)
		var r_on := _wl(on, _px(Vector3(3.0 + 1.43, 0, zs)), 4)
		var r_off := _wl(off, _px(Vector3(3.0 + 1.43, 0, zs)), 4)
		print("L1 sun shadow, slab at z %.0f (haze share h %.2f): s=1 side %.1f -> %.1f ratio %.3f | s=0 side %.1f -> %.1f ratio %.3f" % [zc, h, l_off, l_on, l_on / l_off, r_off, r_on, r_on / r_off])
		slab.queue_free()
	# only over s = 0: no pixel may change
	var slab2 := _slab(Vector3(3, 0.1, 6), Vector3(3.5, 2, -8))
	var on2 := await _grab()
	print("L1 sun shadow, slab casting only on s=0 ground: pixels changed ", _changed(off, on2))
	slab2.queue_free()
	# 3. haze takes the lit colour: one light over the floor at several distances
	var line := ""
	for zc: float in [-5.0, -20.0, -40.0, -70.0]:
		var p := Vector3(-3, 0, zc)
		var l := _omni(p + Vector3(0, 1.0, 0), 2.0, 4.0)
		var res := []
		for far: float in [60.0, 1.0e6]:
			RenderingServer.global_shader_parameter_set("haze_far", far)
			l.visible = false
			var a := await _grab()
			l.visible = true
			var b := await _grab("l1_haze_light_%d_%d" % [int(-zc), int(far)])
			res.append(_wl(b, _px(p), 2) - _wl(a, _px(p), 2))
		var h := minf(p.distance_to(cam.position) / 60.0, 1.0)
		line += "z %.0f: h %.2f, light adds %.1f with haze, %.1f without, ratio %.3f (1-h %.3f) | " % [zc, h, res[0], res[1], res[0] / maxf(res[1], 0.001), 1.0 - h]
		l.queue_free()
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
	print("L1 haze on a light: ", line)


# ---------------------------------------------------------------- probe: what reaches the screen
func _run_probe2() -> void:
	_sun(false)
	_camera(Vector3(0, 5, 0), Vector3(0, 0, -0.001))
	var line := ""
	for v: float in [0.1, 0.25, 0.5, 0.75]:
		var q := QuadMesh.new()
		q.size = Vector2(1, 1)
		q.orientation = PlaneMesh.FACE_Y
		var a := _mi(q, _mat("probe_unshaded", {"v": v}))
		a.position = Vector3(-1, 0, 0)
		var b := _mi(q, _mat("probe_flat", {"v": v}))
		b.position = Vector3(1, 0, 0)
		var im := await _grab()
		line += "ALBEDO %.2f: unshaded %.1f, shaded x1 %.1f | " % [v, _wl(im, _px(a.position), 2), _wl(im, _px(b.position), 2)]
		a.queue_free()
		b.queue_free()
	print("PROBE2 pixel in 255 (display 0.25 = 63.8, to_srgb(0.25) = 137): ", line)


func _srgb(x: float) -> float:
	return 12.92 * x if x < 0.0031308 else 1.055 * pow(x, 1.0 / 2.4) - 0.055


func _lin(x: float) -> float:
	return x / 12.92 if x < 0.04045 else pow((x + 0.055) / 1.055, 2.4)


func _run_probe3() -> void:
	_sun(false)
	_camera(Vector3(0, 5, 0), Vector3(0, 0, -0.001))
	var q := QuadMesh.new()
	q.size = Vector2(0.5, 0.5)
	q.orientation = PlaneMesh.FACE_Y
	var al := [0.02, 0.05, 0.1, 0.2, 0.35, 0.5, 0.75, 1.0]
	var dl := [0.02, 0.05, 0.1, 0.25, 0.5, 1.0]
	var quads := []
	for i in al.size():
		for j in dl.size():
			var m := _mi(q, _mat("probe_flat", {"v": al[i], "d": dl[j]}))
			m.position = Vector3(-2.6 + i * 0.6, 0, -1.6 + j * 0.6)
			quads.append(m)
	var u := []
	for i in al.size():
		var m := _mi(q, _mat("probe_unshaded", {"v": al[i]}))
		m.position = Vector3(-2.6 + i * 0.6, 0, 2.0)
		u.append(m)
	var im := await _grab("probe3")
	var worst_a := 0.0
	var worst_b := 0.0
	for i in al.size():
		var line := "PROBE3 ALBEDO %.2f: unshaded %.1f (x255 %.1f) | " % [al[i], _wl(im, _px(u[i].position), 2), al[i] * 255.0]
		for j in dl.size():
			var got := _wl(im, _px(quads[i * dl.size() + j].position), 2)
			var fa := minf(al[i] * dl[j], 1.0) * 255.0
			var fb := _srgb(minf(_lin(al[i]) * dl[j], 1.0)) * 255.0
			worst_a = maxf(worst_a, absf(got - fa))
			worst_b = maxf(worst_b, absf(got - fb))
			line += "D %.2f: %.1f [a*D %.1f, srgb(lin(a)*D) %.1f]  " % [dl[j], got, fa, fb]
		print(line)
	print("PROBE3 worst |got - a*D| %.1f, worst |got - srgb(lin(a)*D)| %.1f (in 255)" % [worst_a, worst_b])


func _run_probe4() -> void:
	_sun(false)
	_camera(Vector3(0, 5, 0), Vector3(0, 0, -0.001))
	var q := QuadMesh.new()
	q.size = Vector2(0.5, 0.5)
	q.orientation = PlaneMesh.FACE_Y
	var line := ""
	var al := [0.02, 0.05, 0.1, 0.2, 0.35, 0.5, 0.75]
	var ms := []
	for i in al.size():
		var m := _mi(q, _mat("probe_emit", {"v": al[i]}))
		m.position = Vector3(-2.6 + i * 0.6, 0, 0)
		ms.append(m)
	var im := await _grab()
	for i in al.size():
		line += "E %.2f: %.1f [E as display %.1f, srgb(E) %.1f] | " % [al[i], _wl(im, _px(ms[i].position), 2), al[i] * 255.0, _srgb(al[i]) * 255.0]
	print("PROBE4 EMISSION: ", line)


# A ramp of unshaded ALBEDO from 0 to 0.25 across the screen: how many distinct levels reach it?
func _run_probe5() -> void:
	_sun(false)
	_camera(Vector3(0, 5, 0), Vector3(0, 0, -0.001))
	for hdr in [false, true]:
		get_viewport().use_hdr_2d = hdr
		var levels := {}
		var lv_in := {}
		var mesh := _mi(_sheet(Vector3(-4, 0, -0.5), Vector3(8, 0, 0), Vector3(0, 0, 1), Vector3.UP, func(p): return Color(0, 0, 0), func(_p): return 0.0, 0.05), _mat("probe_unshaded", {"v": 0.0}))
		mesh.queue_free()
		var q := QuadMesh.new()
		q.size = Vector2(0.03, 1)
		q.orientation = PlaneMesh.FACE_Y
		var ms := []
		for i in 251:
			var m := _mi(q, _mat("probe_unshaded", {"v": i / 1000.0}))
			m.position = Vector3(-3.75 + i * 0.03, 0, 0)
			ms.append(m)
		var im := await _grab("probe5_hdr%d" % int(hdr))
		var line := ""
		for i in 251:
			var g := int(round(_wl(im, _px(ms[i].position), 0)))
			levels[g] = true
			lv_in[int(round(i / 1000.0 * 255.0))] = true
			if i % 25 == 0:
				line += "%.3f->%d " % [i / 1000.0, g]
		print("PROBE5 hdr_2d %s: ALBEDO 0..0.25 (unshaded) gives %d distinct output levels (an exact pass-through would give %d). %s" % [hdr, levels.size(), lv_in.size(), line])
		for m in ms:
			m.queue_free()
		await get_tree().process_frame


func _run_probe6() -> void:
	_sun(true)
	_camera(Vector3(0, 5, 0), Vector3(0, 0, -0.001))
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	q.orientation = PlaneMesh.FACE_Y
	var m := _mat("probe_pass", {"sun_d": 0.1, "omni_d": 0.1, "em": 0.0})
	var mi := _mi(q, m)
	var l := _omni(Vector3(0, 1, 0), 1.0, 5.0)
	var cases := [["sun only, shadow on", true, false, false, 0.0], ["sun only, shadow off", false, false, false, 0.0],
		["sun + omni, sun shadow on", true, true, false, 0.0], ["sun + omni, sun shadow off", false, true, false, 0.0],
		["sun + omni with shadow, sun shadow off", false, true, true, 0.0],
		["sun + emission 0.1 (as light), sun shadow on", true, false, false, 0.1], ["sun + emission, sun shadow off", false, false, false, 0.1]]
	for c in cases:
		sun.shadow_enabled = c[1]
		l.visible = c[2]
		l.shadow_enabled = c[3]
		m.set_shader_parameter("em", _srgb(c[4]))
		var im := await _grab()
		var n := (1 + int(c[2]) + int(c[4] > 0.0))
		print("PROBE6 %s: %.1f in 255 | summed as light %.1f, summed as display values %.1f | %s" % [c[0], _wl(im, _px(Vector3.ZERO), 2), _srgb(0.1 * n) * 255.0, minf(_srgb(0.1) * n, 1.0) * 255.0, _info()])


# ---------------------------------------------------------------- L2: the look, a dark corridor
func _dark_bake(p: Vector3) -> Color:
	var v := 0.15 + 0.05 * sin(p.z * 0.45 + p.y * 0.8 + p.x * 0.7)
	return Color(v * 1.03, v, v * 0.94, 0.0)


func _no_sun(_p: Vector3) -> float:
	return 0.0


# A corridor 3 m wide and 3 m high, 30 m long down -z, with a figure and a standing card.
func _corridor() -> Node3D:
	var w := Node3D.new()
	w.name = "Corridor"
	add_child(w)
	var b := Callable(self, "_dark_bake")
	var s := Callable(self, "_no_sun")
	var floor_m := _ground("paving", 2.0)
	var wall_m := _ground("dressed", 1.5)
	var ceil_m := _ground("timber", 2.0)
	_mi(_sheet(Vector3(-1.5, 0, 1), Vector3(3, 0, 0), Vector3(0, 0, -31), Vector3.UP, b, s), floor_m, w)
	_mi(_sheet(Vector3(-1.5, 3, 1), Vector3(3, 0, 0), Vector3(0, 0, -31), Vector3.DOWN, b, s), ceil_m, w)
	_mi(_sheet(Vector3(-1.5, 0, 1), Vector3(0, 0, -31), Vector3(0, 3, 0), Vector3.RIGHT, b, s), wall_m, w)
	_mi(_sheet(Vector3(1.5, 0, 1), Vector3(0, 0, -31), Vector3(0, 3, 0), Vector3.LEFT, b, s), wall_m, w)
	_mi(_sheet(Vector3(-1.5, 0, -30), Vector3(3, 0, 0), Vector3(0, 3, 0), Vector3.BACK, b, s), wall_m, w)
	# the figure: a mover with its own shader, its baked light handed in as a uniform
	var fig := MeshInstance3D.new()
	fig.name = "Figure"
	var cap := CapsuleMesh.new()
	cap.radius = 0.3
	cap.height = 1.7
	fig.mesh = cap
	fig.material_override = _mat("mover", {"skin_tex": tex["skin"], "baked_light": Vector3(0.15, 0.15, 0.15)})
	fig.position = Vector3(-0.7, 0.85, -7)
	w.add_child(fig)
	# the standing cut-out card
	var card := _mi(_sheet(Vector3(0.2, 0, -10), Vector3(1.2, 0, 0), Vector3(0, 1.6, 0), Vector3.BACK, func(_p): return Color(0.15, 0.15, 0.15, 0), s, 0.4), _mat("ground_cutout", {"card_tex": tex["card"]}), w)
	card.name = "Card"
	# _sheet's UV is in metres; the card wants 0..1
	card.mesh = _sheet_uv01(Vector3(0.2, 0, -10), Vector3(1.2, 0, 0), Vector3(0, 1.6, 0), Vector3.BACK, Color(0.15, 0.15, 0.15, 0))
	return w


func _sheet_uv01(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, col: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		st.set_color(col)
		st.set_uv(Vector2(c.x, 1 - c.y))
		st.set_uv2(Vector2.ZERO)
		st.set_custom(0, Color(0, 0, 0, 0))
		st.set_normal(normal)
		st.add_vertex(corner + along * c.x + up * c.y)
	return st.commit()


func _shot_light() -> OmniLight3D:
	var l := _omni(Vector3(0.1, 1.2, -3), _arg("shot_energy", 2.0), _arg("shot_range", 4.0), SHOT_RGB, _arg("atten", 1.0))
	var core := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.08
	sm.height = 0.16
	core.mesh = sm
	core.material_override = _mat("plain_glow", {"col": Vector3(1.0, 0.8, 0.5)})
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.add_child(core)
	return l


func _torch() -> OmniLight3D:
	return _omni(Vector3(0, 1.6, 0), _arg("energy", 1.0), _arg("range", 10.0), TORCH_RGB, _arg("atten", 1.0))


func _l2_points(im: Image) -> String:
	var line := ""
	for z: float in [-3.0, -5.0, -8.0, -16.0]:
		line += "floor %dm %.1f, " % [int(-z), _wl(im, _px(Vector3(0, 0, z)), 3)]
	line += "left wall 4m %.1f, right wall 4m %.1f, " % [_wl(im, _px(Vector3(-1.5, 1.6, -4)), 3), _wl(im, _px(Vector3(1.5, 1.6, -4)), 3)]
	line += "figure %.1f, " % _wl(im, _px(Vector3(-0.7, 1.0, -6.7)), 2)
	line += "card %.1f" % _wl(im, _px(Vector3(0.8, 0.9, -10)), 2)
	return line


func _run_l2() -> void:
	_sun(not args.has("nosunshadow"))
	RenderingServer.global_shader_parameter_set("haze_colour", HAZE_DARK)
	_camera(Vector3(0, 1.6, 0), Vector3(0, 1.3, -20))
	var cor := _corridor()
	var torch := _torch()
	torch.visible = false
	_say("dark: baked light only", _crop_x(2))
	var dark := await _grab("l2_dark")
	torch.visible = true
	_say("torch at the eye", _crop_x(2))
	var lit := await _grab("l2_torch")
	_compose([dark, lit], "01_corridor_dark_and_torch")
	print("L2 dark  (display in 255): ", _l2_points(dark))
	print("L2 torch (display in 255): ", _l2_points(lit))
	print("L2 torch: energy %.2f range %.1f attenuation %.2f colour %s | %s" % [torch.light_energy, torch.omni_range, torch.omni_attenuation, torch.light_color, _info()])
	# the same torch with the other form of the shader (texture as ALBEDO): must agree
	for n in cor.get_children():
		if n is MeshInstance3D:
			n.material_override.set_shader_parameter("bake_in_albedo", false)
	var lit_b := await _grab()
	_say("torch at the eye", _crop_x(2))
	print("L2 torch-lit corridor, bake in ALBEDO against texture as ALBEDO: ", _diff(lit, lit_b))
	torch.visible = false
	_say("dark: baked light only", _crop_x(2))
	var dark_b := await _grab()
	print("L2 dark corridor, bake in ALBEDO against texture as ALBEDO: ", _diff(dark, dark_b))
	torch.visible = true
	for n in cor.get_children():
		if n is MeshInstance3D:
			n.material_override.set_shader_parameter("bake_in_albedo", true)
	# the shot flying down the corridor past the figure and the card, torch off
	torch.visible = false
	var shot := _shot_light()
	var frames := []
	var fig_line := ""
	for z: float in [-3.0, -6.6, -9.4]:
		shot.position = Vector3(0.1, 1.2, z)
		_say("shot at %d m" % int(-z), _crop_x(3))
		var im := await _grab("l2_shot_%d" % int(-z * 10))
		frames.append(im)
		fig_line += "shot at %.1f m: figure %.1f card %.1f floor under shot %.1f | " % [-z, _wl(im, _px(Vector3(-0.7, 1.0, -6.7)), 2), _wl(im, _px(Vector3(0.8, 0.9, -10)), 2), _wl(im, _px(Vector3(0.1, 0, z)), 3)]
	_compose(frames, "02_shot_passing_figure_and_card")
	print("L2 shot (display in 255): ", fig_line)
	shot.queue_free()
	# per-vertex lighting for comparison: the same corridor drawn with render_mode vertex_lighting
	torch.visible = true
	_say("per-pixel light", _crop_x(2))
	var pp := await _grab()
	cor.queue_free()
	await get_tree().process_frame
	vertex_mode = true
	var cor_v := _corridor()
	_say("per-vertex: our light() skipped", _crop_x(2))
	var pv := await _grab("l2_vertex")
	_compose([pp, pv], "03_per_pixel_against_per_vertex")
	print("L2 per-vertex (display in 255): ", _l2_points(pv))
	print("L2 per-pixel vs per-vertex, torch on: ", _diff(pp, pv))
	torch.visible = false
	var dv := await _grab()
	print("L2 per-vertex, torch off, against per-pixel torch off: ", _diff(dark, dv))
	vertex_mode = false
	cor_v.queue_free()


# ---------------------------------------------------------------- L2m: fall-off and what the screen shows
func _run_l2m() -> void:
	_sun()
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 30.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 20, 0), Vector3.ZERO, Vector3(0, 0, -1))
	cam.make_current()
	var black := func(_p): return Color(0, 0, 0, 0)
	var dim := func(_p): return Color(0.15, 0.15, 0.15, 0)
	var floor_mi := _mi(_sheet(Vector3(-30, 0, -15), Vector3(60, 0, 0), Vector3(0, 0, 30), Vector3.UP, black, _no_sun, 1.0), _ground("grey", 2.0))
	# 1. energy 1, white, straight above a mid-grey floor with no baked light, at 1, 3 and 6 m
	for att: float in [0.5, 1.0, 2.0]:
		for col: Color in [Color.WHITE, TORCH_RGB]:
			var ls := []
			var xs := [-20.0, 0.0, 20.0]
			var hs := [1.0, 3.0, 6.0]
			for i in 3:
				ls.append(_omni(Vector3(xs[i], hs[i], 0), 1.0, 10.0, col, att))
			var im := await _grab()
			var line := ""
			for i in 3:
				var v := _win(im, _px(Vector3(xs[i], 0, 0)), 1)
				line += "%.0f m: %.1f %.1f %.1f | " % [hs[i], v.x, v.y, v.z]
				ls[i].queue_free()
			print("L2m energy 1 colour %s omni_attenuation %.1f range 10, mid-grey (0.5) floor, no bake, display in 255 at the point under the light: %s" % [col, att, line])
	# 2. the pool's profile on a dim floor (bake 0.15), torch at 1.6 m: display along the floor
	floor_mi.mesh = _sheet(Vector3(-30, 0, -15), Vector3(60, 0, 0), Vector3(0, 0, 30), Vector3.UP, dim, _no_sun, 1.0)
	var base := await _grab()
	for att: float in [0.0, 0.5, 1.0, 2.0]:
		var l := _omni(Vector3(0, 1.6, 0), 1.0, 8.0, Color.WHITE, att)
		var im := await _grab("l2m_pool_att%d" % int(att * 10))
		var line := ""
		var steepest := 0.0
		var steep_at := 0.0
		var prev := -1.0
		for i in 33:
			var x := i * 0.25
			var v := _wl(im, _px(Vector3(x, 0, 0)), 0) - _wl(base, _px(Vector3(x, 0, 0)), 0)
			if prev >= 0.0 and x > 2.0 and prev - v > steepest:
				steepest = prev - v
				steep_at = x
			prev = v
			if i % 4 == 0:
				line += "%.0fm:+%.1f " % [x, v]
		print("L2m pool, torch energy 1 white range 8 at 1.6 m, omni_attenuation %.1f, light added (display in 255) along the floor: %s | steepest drop beyond 2 m: %.1f per 0.25 m at %.2f m" % [att, line, steepest, steep_at])
		l.queue_free()


# ---------------------------------------------------------------- L4: limits and cost
var l4_lights: Array = []
var l4_floor: Node3D


func _l4_floor(pieces: bool) -> Node3D:
	var w := Node3D.new()
	add_child(w)
	var b := func(_p): return Color(0.05, 0.05, 0.05, 0)
	var m := _ground("grey", 2.0)
	if pieces:
		for ix in 6:
			for iz in 5:
				_mi(_sheet(Vector3(-24 + ix * 8, 0, -20 + iz * 8), Vector3(8, 0, 0), Vector3(0, 0, 8), Vector3.UP, b, _no_sun, 2.0), m, w)
	else:
		_mi(_sheet(Vector3(-24, 0, -20), Vector3(48, 0, 0), Vector3(0, 0, 40), Vector3.UP, b, _no_sun, 2.0), m, w)
	return w


func _l4_pos(i: int) -> Vector3:
	return Vector3(-21 + (i % 8) * 6, 0.6, -12 + (i / 8) * 6)


func _l4_set(n: int) -> void:
	for i in l4_lights.size():
		l4_lights[i].visible = i < n


# Which of the lit lights show on the floor: [drawn, dropped, offscreen] index lists.
func _l4_drawn(base: Image, im: Image, n: int) -> Array:
	var drawn := []
	var dropped := []
	var off := []
	for i in n:
		var p := _l4_pos(i) * Vector3(1, 0, 1)
		if cam.is_position_behind(p):
			off.append(i)
			continue
		var px := _px(p)
		if px.x < 4 or px.y < 4 or px.x > 955 or px.y > 535:
			off.append(i)
			continue
		if _wl(im, px, 1) - _wl(base, px, 1) > 8.0:
			drawn.append(i)
		else:
			dropped.append(i)
	return [drawn, dropped, off]


func _run_l4() -> void:
	var line := ""
	for prop in ProjectSettings.get_property_list():
		var nm: String = prop["name"]
		if nm.begins_with("rendering/limits/opengl/"):
			line += "%s = %s; " % [nm, ProjectSettings.get_setting(nm)]
	print("L4 settings: ", line)
	for nm in ["rendering/limits/cluster_builder/max_clustered_elements", "rendering/limits/forward_renderer/threads", "rendering/lights_and_shadows/positional_shadow/atlas_size"]:
		if ProjectSettings.has_setting(nm):
			print("L4 setting ", nm, " = ", ProjectSettings.get_setting(nm))
	_sun(not args.has("nosunshadow"))
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 44.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 30, 0), Vector3.ZERO, Vector3(0, 0, -1))
	cam.make_current()
	for i in 40:
		l4_lights.append(_omni(_l4_pos(i), 3.0, 2.4, Color.WHITE, 1.0))
	var counts := [0, 1, 4, 8, 9, 16, 32, 40]
	if args.has("counts"):
		counts = []
		for c in String(args["counts"]).split(","):
			counts.append(int(c))
	for pieces in [false, true]:
		l4_floor = _l4_floor(pieces)
		_l4_set(0)
		var base := await _grab()
		for n: int in counts:
			_l4_set(n)
			var im := await _grab("l4_%s_%d" % ["pieces" if pieces else "one", n])
			var r := _l4_drawn(base, im, n)
			print("L4 %s floor, sun shadow %s, %d lights: drawn %d, dropped %d %s | %s" % ["8 m pieces (30 meshes)" if pieces else "one mesh", sun.shadow_enabled, n, r[0].size(), r[1].size(), str(r[1]) if r[1].size() <= 32 else "", _info()])
		l4_floor.queue_free()
		await get_tree().process_frame
	if args.has("nostab"):
		return
	# what decides which 8: the eye's place or the mesh's centre? Top-down eye moved 15 m to +x.
	l4_floor = _l4_floor(false)
	for cx: float in [0.0, 15.0, -15.0]:
		cam.look_at_from_position(Vector3(cx, 30, 0), Vector3(cx, 0, 0), Vector3(0, 0, -1))
		cam.size = 44.0
		_l4_set(0)
		var bb := await _grab()
		_l4_set(16)
		var ii := await _grab()
		var rr := _l4_drawn(bb, ii, 16)
		print("L4 which 8: eye over x = %.0f, 16 lights on one mesh (centre x = 0): drawn %s, dropped %s, off screen %s" % [cx, str(rr[0]), str(rr[1]), str(rr[2])])
	cam.look_at_from_position(Vector3(0, 30, 0), Vector3.ZERO, Vector3(0, 0, -1))
	l4_floor.queue_free()
	await get_tree().process_frame
	# stability: one floor mesh, 16 lights, the top-down eye turned and moved
	l4_floor = _l4_floor(false)
	_l4_set(0)
	var base0 := await _grab()
	var sets := {}
	for step in 8:
		_l4_set(0)
		cam.look_at_from_position(Vector3(step * 0.7 - 2.0, 30, step * 0.4), Vector3(step * 0.7 - 2.0, 0, step * 0.4), Vector3(sin(step * 0.4), 0, -cos(step * 0.4)))
		var b := await _grab()
		_l4_set(16)
		var im := await _grab()
		var r := _l4_drawn(b, im, 16)
		sets[str(r[0])] = true
	print("L4 stability, one mesh, 16 lights, top-down eye turned and moved in 8 steps: %d different sets of drawn lights" % sets.size())
	# a standing eye turning round, 40 lights, one mesh
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 70.0
	var prev := {}
	var pops := 0
	var seen := 0
	var drawn_counts := []
	for yaw in range(0, 360, 15):
		cam.position = Vector3(0, 1.7, 0)
		cam.rotation = Vector3(deg_to_rad(-35), deg_to_rad(yaw), 0)
		_l4_set(0)
		var b := await _grab()
		_l4_set(40)
		var im := await _grab("l4_turn_%d" % yaw)
		var r := _l4_drawn(b, im, 40)
		drawn_counts.append(r[0].size())
		var now := {}
		for i in r[0]: now[i] = true
		for i in r[1]: now[i] = false
		for i in now:
			if prev.has(i):
				seen += 1
				if prev[i] != now[i]:
					pops += 1
		prev = now
	print("L4 standing eye turning 360 deg in 15 deg steps, 40 lights on one mesh: lights drawn per view %s; of %d light-views seen in two neighbouring views, %d changed between drawn and dropped" % [str(drawn_counts), seen, pops])


# ---------------------------------------------------------------- L3: what takes the light
func _sprite_mesh(at: Vector3, half: float, col: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	# wound so that the face turned to the eye is the front face (else its normal is turned round)
	for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		st.set_color(col)
		st.set_uv(Vector2(c.x, 1 - c.y))
		st.set_uv2(Vector2(c.x * 2 - 1, c.y * 2 - 1) * half)
		st.set_custom(0, Color(0, 0, 0, 0))
		st.set_normal(Vector3.BACK)
		st.add_vertex(at)
	var m := st.commit()
	m.custom_aabb = AABB(at - Vector3.ONE, Vector3.ONE * 2)
	return m


func _compose_v(ims: Array, n: String) -> void:
	var out := Image.create(960, 540, false, Image.FORMAT_RGB8)
	for i in ims.size():
		var im: Image = ims[i].duplicate()
		im.resize(960, 540 / ims.size(), Image.INTERPOLATE_BILINEAR)
		out.blit_rect(im, Rect2i(0, 0, 960, 540 / ims.size()), Vector2i(0, i * 540 / ims.size()))
	out.fill_rect(Rect2i(0, 269, 960, 2), Color(1, 1, 1))
	if shot_dir != "":
		out.save_jpg(shot_dir.path_join(n + ".jpg"), 0.85)


func _run_l3() -> void:
	_sun()
	RenderingServer.global_shader_parameter_set("haze_colour", HAZE_DARK)
	_camera(Vector3(0, 1.6, 0.5), Vector3(0.2, 0.9, -3.5))
	var b := Callable(self, "_dark_bake")
	var dim := Color(0.15, 0.15, 0.15, 0)
	var s := Callable(self, "_no_sun")
	_mi(_sheet(Vector3(-4, 0, 1), Vector3(8, 0, 0), Vector3(0, 0, -6), Vector3.UP, b, s), _ground("paving", 2.0))
	var blend := _mat("ground_blend", {"base_tex": tex["paving"], "over_tex": tex["dressed"], "tile_metres": 1.5})
	_mi(_sheet(Vector3(-4, 0, -5), Vector3(8, 0, 0), Vector3(0, 3, 0), Vector3.BACK, b, s, 0.5, func(p): return clampf((p.x + 1.0) / 2.0, 0.0, 1.0)), blend)
	var objs := {}
	var card := _mi(_sheet_uv01(Vector3(-2.3, 0, -3.5), Vector3(0.9, 0, 0), Vector3(0, 1.4, 0), Vector3.BACK, dim), _mat("ground_cutout", {"card_tex": tex["card"]}))
	objs["cut-out card (grounded)"] = Vector3(-1.85, 0.8, -3.5)
	var fig := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.3
	cap.height = 1.6
	fig.mesh = cap
	fig.material_override = _mat("mover", {"skin_tex": tex["skin"], "baked_light": Vector3(0.15, 0.15, 0.15)})
	fig.position = Vector3(-0.9, 0.8, -3.3)
	add_child(fig)
	objs["mover"] = Vector3(-0.9, 0.9, -3.0)
	var wq := QuadMesh.new()
	wq.size = Vector2(1.6, 1.2)
	wq.orientation = PlaneMesh.FACE_Y
	var water := _mi(wq, _mat("plain_water", {"col": Vector3(0.10, 0.20, 0.28), "a": 0.6}))
	water.position = Vector3(1.0, 0.02, -1.6)
	objs["water (plain)"] = Vector3(1.0, 0.02, -1.6)
	var gq := QuadMesh.new()
	gq.size = Vector2(0.5, 0.5)
	var glow := _mi(gq, _mat("plain_glow", {"col": Vector3(0.25, 0.18, 0.08)}))
	glow.position = Vector3(0.2, 1.3, -3.4)
	objs["glow (plain, additive)"] = Vector3(0.2, 1.3, -3.4)
	_mi(_sprite_mesh(Vector3(1.0, 0.9, -3.4), 0.45, dim), _mat("plain_sprite", {"card_tex": tex["card"]}))
	objs["leaf sprite (plain)"] = Vector3(0.95, 0.85, -3.4)
	_mi(_sprite_mesh(Vector3(2.1, 0.9, -3.4), 0.45, dim), _mat("sprite_lit", {"card_tex": tex["card"]}))
	objs["leaf sprite made to take light"] = Vector3(2.05, 0.85, -3.4)
	objs["floor (grounded)"] = Vector3(-0.2, 0, -2.0)
	objs["blend wall, paving side (grounded blend)"] = Vector3(-2.6, 1.8, -5)
	objs["blend wall, stone side (grounded blend)"] = Vector3(2.6, 1.8, -5)
	var torch := _omni(Vector3(0, 1.6, 0.5), _arg("energy", 1.5), 8.0, TORCH_RGB, 1.0)
	torch.visible = false
	_say("torch off")
	var off := await _grab("l3_off")
	torch.visible = true
	_say("torch on")
	var on := await _grab("l3_on")
	_compose_v([off, on], "04_lit_and_unlit_surface_kinds")
	for k in objs:
		var p := _px(objs[k])
		print("L3 %s: torch off %.1f, on %.1f, added %.1f (display in 255)" % [k, _wl(off, p, 2), _wl(on, p, 2), _wl(on, p, 2) - _wl(off, p, 2)])


# ---------------------------------------------------------------- L5: through walls
func _wall_box(at: Vector3, size: Vector3, mat: Material, parent: Node = null) -> void:
	var b := Callable(self, "_dark_bake")
	var s := Callable(self, "_no_sun")
	var x0 := at.x - size.x / 2
	var x1 := at.x + size.x / 2
	var z0 := at.z - size.z / 2
	var z1 := at.z + size.z / 2
	var h := size.y
	_mi(_sheet(Vector3(x0, 0, z1), Vector3(size.x, 0, 0), Vector3(0, h, 0), Vector3.BACK, b, s, 0.25), mat, parent)
	_mi(_sheet(Vector3(x0, 0, z0), Vector3(size.x, 0, 0), Vector3(0, h, 0), Vector3.FORWARD, b, s, 0.25), mat, parent)
	_mi(_sheet(Vector3(x0, h, z0), Vector3(size.x, 0, 0), Vector3(0, 0, size.z), Vector3.UP, b, s, 0.25), mat, parent)


func _run_l5() -> void:
	_sun()
	RenderingServer.global_shader_parameter_set("haze_colour", HAZE_DARK)
	_camera(Vector3(0, 6.0, 5.0), Vector3(0, 0.0, -1.0))
	var b := Callable(self, "_dark_bake")
	var s := Callable(self, "_no_sun")
	# two rooms' floors: the eye's side (z > 0) and the far side (z < 0); a 0.3 m wall at z = 0, 2 m high
	var near_floor := _mi(_sheet(Vector3(-4, 0, 6), Vector3(8, 0, 0), Vector3(0, 0, -5.85), Vector3.UP, b, s), _ground("paving", 2.0))
	var far_floor := _mi(_sheet(Vector3(-4, 0, -0.15), Vector3(8, 0, 0), Vector3(0, 0, -5.85), Vector3.UP, b, s), _ground("paving", 2.0))
	var wall := Node3D.new()
	add_child(wall)
	_wall_box(Vector3(0, 0, 0), Vector3(8, 2.0, 0.3), _ground("dressed", 1.5), wall)
	var l := _omni(Vector3(0, 1.0, -1.15), 1.5, 5.0, TORCH_RGB, 1.0)
	var probe_pts := {"floor 0.3 m before the wall": Vector3(0, 0, 0.45), "floor 1 m before": Vector3(0, 0, 1.15), "floor 2 m before": Vector3(0, 0, 2.15), "wall top": Vector3(0, 2.0, 0.0)}
	l.visible = false
	_say("light 1 m behind a 0.3 m wall: off", _crop_x(2))
	var off := await _grab("l5_off")
	l.visible = true
	_say("on: it shines through", _crop_x(2))
	var on := await _grab("l5_on")
	var line := ""
	for k in probe_pts:
		line += "%s: %.1f -> %.1f | " % [k, _wl(off, _px(probe_pts[k]), 3), _wl(on, _px(probe_pts[k]), 3)]
	print("L5 light (energy 1.5, range 5) 1 m behind the wall, 1 m up; display in 255 on the eye's side, off -> on: ", line)
	# 1. range: shrink it to the distance to the wall
	var ims := [off, on]
	for r: float in [2.0, 1.6, 1.3]:
		l.omni_range = r
		var im := await _grab()
		print("L5 hold by range %.1f m: floor 0.3 m before the wall %.1f (off %.1f), floor 1 m before %.1f; far floor 1.45 m beyond the light %.1f (off %.1f)" % [r, _wl(im, _px(probe_pts["floor 0.3 m before the wall"]), 3), _wl(off, _px(probe_pts["floor 0.3 m before the wall"]), 3), _wl(im, _px(probe_pts["floor 1 m before"]), 3), _wl(im, _px(Vector3(0, 0, -2.6)), 3), _wl(off, _px(Vector3(0, 0, -2.6)), 3)])
	l.omni_range = 5.0
	# 2. cull mask: the eye's room on layer 2, the light lights layer 1 only (its own room)
	near_floor.layers = 2
	l.light_cull_mask = 1
	_say("held in by the light's cull mask", _crop_x(2))
	var masked := await _grab("l5_mask")
	ims.append(masked)
	print("L5 hold by cull mask (eye's floor on layer 2, light's mask layer 1): floor 0.3 m before the wall %.1f (off %.1f, unmasked %.1f), floor 1 m before %.1f; far floor 1.45 m beyond the light %.1f (unmasked %.1f)" % [_wl(masked, _px(probe_pts["floor 0.3 m before the wall"]), 3), _wl(off, _px(probe_pts["floor 0.3 m before the wall"]), 3), _wl(on, _px(probe_pts["floor 0.3 m before the wall"]), 3), _wl(masked, _px(probe_pts["floor 1 m before"]), 3), _wl(masked, _px(Vector3(0, 0, -2.6)), 3), _wl(on, _px(Vector3(0, 0, -2.6)), 3)])
	near_floor.layers = 1
	l.light_cull_mask = 0xFFFFFFFF
	# 3. the light's own shadow (only to see what it would take): the wall set to cast
	for n in wall.get_children():
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	l.shadow_enabled = true
	var shad := await _grab("l5_shadow")
	print("L5 hold by the light's shadow (wall casting): floor 0.3 m before the wall %.1f (off %.1f), floor 1 m before %.1f | %s" % [_wl(shad, _px(probe_pts["floor 0.3 m before the wall"]), 3), _wl(off, _px(probe_pts["floor 0.3 m before the wall"]), 3), _wl(shad, _px(probe_pts["floor 1 m before"]), 3), _info()])
	l.shadow_enabled = false
	_compose([off, on], "05_light_through_a_wall")
	_compose([on, masked], "06_through_wall_held_by_cull_mask")


# ---------------------------------------------------------------- L7: compare saved pictures of two renderers
func _run_cmp() -> void:
	var a: String = args["a"]
	var b: String = args["b"]
	for n in String(args["names"]).split(","):
		var ia := Image.load_from_file(a.path_join(n + ".png"))
		var ib := Image.load_from_file(b.path_join(n + ".png"))
		ia.convert(Image.FORMAT_RGB8)
		ib.convert(Image.FORMAT_RGB8)
		# the label's corner is left out: it is the same text drawn by each renderer
		ia.fill_rect(Rect2i(0, 0, 960, 40), Color.BLACK)
		ib.fill_rect(Rect2i(0, 0, 960, 40), Color.BLACK)
		print("CMP %s: %s against %s: %s" % [n, a.get_file(), b.get_file(), _diff(ia, ib)])


# ---------------------------------------------------------------- L8: flicker and flight, 120 frames
func _run_l8() -> void:
	_sun()
	RenderingServer.global_shader_parameter_set("haze_colour", HAZE_DARK)
	_camera(Vector3(0, 1.6, 0), Vector3(0, 1.3, -20))
	_corridor()
	var torch := _torch()
	var shot := _shot_light()
	var keys := {}
	for nm in ["RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS", "RENDERING_INFO_PIPELINE_COMPILATIONS_MESH", "RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE", "RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW", "RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION"]:
		if ClassDB.class_has_integer_constant("RenderingServer", nm):
			keys[nm] = ClassDB.class_get_integer_constant("RenderingServer", nm)
	for i in 10:
		await RenderingServer.frame_post_draw
	var before := {}
	for k in keys:
		before[k] = RenderingServer.get_rendering_info(keys[k])
	print("L8 start (after warm-up), pipeline compilation counters: ", before)
	var t0 := Time.get_ticks_msec()
	var energies := []
	for f in 120:
		torch.light_energy = 1.0 + 0.25 * sin(f * 1.7) + 0.1 * sin(f * 4.3)
		torch.position = Vector3(0.02 * sin(f * 2.3), 1.6 + 0.02 * sin(f * 3.1), 0)
		shot.position = Vector3(0.1, 1.2, -2.0 - f * 0.12)
		shot.light_energy = 2.0 + 0.3 * sin(f * 5.0)
		energies.append(torch.light_energy)
		await RenderingServer.frame_post_draw
	var after := {}
	for k in keys:
		after[k] = RenderingServer.get_rendering_info(keys[k])
	print("L8 after 120 frames of changing energy and place: pipeline compilation counters ", after, " | torch energy ranged %.2f..%.2f, shot flew %.1f m | %d ms" % [energies.min(), energies.max(), 119 * 0.12, Time.get_ticks_msec() - t0])


# ---------------------------------------------------------------- L6: the torch with a shadow (movers cast)
func _run_l6() -> void:
	_sun()
	RenderingServer.global_shader_parameter_set("haze_colour", HAZE_DARK)
	_camera(Vector3(0, 1.6, 0), Vector3(0, 1.1, -4))
	var b := Callable(self, "_dark_bake")
	var s := Callable(self, "_no_sun")
	_mi(_sheet(Vector3(-3, 0, 1), Vector3(6, 0, 0), Vector3(0, 0, -5), Vector3.UP, b, s), _ground("paving", 2.0))
	_mi(_sheet(Vector3(-3, 0, -4), Vector3(6, 0, 0), Vector3(0, 3, 0), Vector3.BACK, b, s), _ground("dressed", 1.5))
	var fig := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.3
	cap.height = 1.7
	fig.mesh = cap
	fig.material_override = _mat("mover", {"skin_tex": tex["skin"], "baked_light": Vector3(0.15, 0.15, 0.15)})
	fig.position = Vector3(0, 0.85, -2.5)
	fig.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fig)
	var torch := _omni(Vector3(0.4, 1.4, 0), 1.5, 9.0, TORCH_RGB, 1.0)
	var ims := []
	var extra := args.has("soft")
	var settings := [["no shadow", false, 1.0, 0.0, 2], ["shadow, blur 1", true, 1.0, 0.0, 2], ["shadow, blur 3", true, 3.0, 0.0, 2]]
	if extra:
		settings = [["blur 3 filter ultra", true, 3.0, 0.0, 5], ["size 0.3 m filter ultra", true, 1.0, 0.3, 5], ["size 0.3 m filter low", true, 1.0, 0.3, 2]]
	for setting in settings:
		torch.shadow_enabled = setting[1]
		torch.shadow_blur = setting[2]
		torch.light_size = setting[3]
		RenderingServer.positional_soft_shadow_filter_set_quality(setting[4])
		fig.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var off := await _grab()
		var info_off := _info()
		fig.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_say("torch: " + setting[0], _crop_x(3))
		var on := await _grab("l6_%s" % String(setting[0]).replace(" ", "_").replace(",", ""))
		ims.append(on)
		var info_on := _info()
		# the shadow's left edge on the wall at 1.0 m up: luminance ratio with / without the figure casting
		var ratios := []
		var xs := []
		var x := -1.3
		while x < -0.45:
			var p := _px(Vector3(x, 1.0, -4.0))
			ratios.append(_wl(on, p, 0) / maxf(_wl(off, p, 0), 0.01))
			xs.append(x)
			x += 0.005
		var core: float = ratios.min()
		var x10 := -99.0
		var x90 := -99.0
		for i in ratios.size():
			var depth: float = (1.0 - ratios[i]) / maxf(1.0 - core, 0.001)
			if x10 < -50.0 and depth >= 0.1: x10 = xs[i]
			if x90 < -50.0 and depth >= 0.9: x90 = xs[i]
		var px_per_m := absf(_px(Vector3(-1.0, 1.0, -4.0)).x - _px(Vector3(0.0, 1.0, -4.0)).x)
		print("L6 %s: darkest ratio on the wall %.3f | left edge 10-90%% width %.1f cm = %.1f px (%.0f px per m on the wall) | not casting: %s | casting: %s" % [setting[0], core, (x90 - x10) * 100.0, (x90 - x10) * px_per_m, px_per_m, info_off, info_on])
	_compose(ims, "07_torch_shadow_soft_tries" if extra else "07_torch_shadow_off_and_on")
